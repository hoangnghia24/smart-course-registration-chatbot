import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/academic_term_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_section_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('F10 AcademicTermCourse integration', (sessionBuilder, _) {
    late Session setup;
    late Session adminSession;
    late Session studentSession;
    late AcademicTermEndpoint termEndpoint;
    late CourseSectionEndpoint sectionEndpoint;
    late Course active1;
    late Course active2;
    late Course inactiveCourse;
    late Lecturer lecturer;

    setUp(() async {
      setup = sessionBuilder.build();
      await _account(setup, 'f10-admin', AccountRole.admin);
      await _account(setup, 'f10-student', AccountRole.student);
      final lecturerAccount = await _account(
        setup,
        'f10-lecturer',
        AccountRole.lecturer,
      );
      lecturer = await Lecturer.db.insertRow(
        setup,
        Lecturer(
          userAccountId: lecturerAccount.id!,
          lecturerCode: 'GV-F10-01',
          teachingStatus: LecturerStatus.active,
        ),
      );
      adminSession = sessionBuilder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              'f10-admin',
              <Scope>{},
            ),
          )
          .build();
      studentSession = sessionBuilder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              'f10-student',
              <Scope>{},
            ),
          )
          .build();

      active1 = await Course.db.insertRow(
        setup,
        Course(
          code: 'F10-101',
          name: 'Cấu trúc dữ liệu',
          credits: 3,
          isActive: true,
        ),
      );
      active2 = await Course.db.insertRow(
        setup,
        Course(
          code: 'F10-102',
          name: 'Cơ sở dữ liệu',
          credits: 3,
          isActive: true,
        ),
      );
      inactiveCourse = await Course.db.insertRow(
        setup,
        Course(
          code: 'F10-999',
          name: 'Môn đã ngừng',
          credits: 2,
          isActive: false,
        ),
      );

      termEndpoint = AcademicTermEndpoint();
      sectionEndpoint = CourseSectionEndpoint();
    });

    test('createTerm saves deduplicated courses without creating sections', () async {
      final term = await termEndpoint.createTerm(
        adminSession,
        _termInput(
          termName: 'HK1-F10',
          courseIds: [active1.id!, active2.id!, active1.id!],
        ),
      );

      final courses = await termEndpoint.getTermCourses(adminSession, term.id!);
      expect(courses.map((c) => c.courseId).toList(), [active1.id!, active2.id!]);
      expect(courses.every((c) => !c.hasSections), isTrue);

      final sections = await CourseSection.db.find(
        setup,
        where: (t) => t.termId.equals(term.id!),
      );
      expect(sections, isEmpty);
    });

    test('createTerm allows empty courseIds and legacy null preserves courses on update', () async {
      final emptyTerm = await termEndpoint.createTerm(
        adminSession,
        _termInput(termName: 'HK-EMPTY', courseIds: []),
      );
      expect(await termEndpoint.getTermCourses(adminSession, emptyTerm.id!), isEmpty);

      await termEndpoint.saveTermCourses(
        adminSession,
        emptyTerm.id!,
        [active1.id!],
      );

      // Legacy client omits courseIds (null) -> must preserve active1!
      await termEndpoint.updateTerm(
        adminSession,
        _termInput(
          id: emptyTerm.id,
          termName: 'HK-EMPTY-UPDATED',
          courseIds: null,
        ),
      );
      final afterLegacyUpdate = await termEndpoint.getTermCourses(
        adminSession,
        emptyTerm.id!,
      );
      expect(afterLegacyUpdate.map((c) => c.courseId).toList(), [active1.id!]);

      // Explicit empty list clears courses when none have sections
      await termEndpoint.updateTerm(
        adminSession,
        _termInput(
          id: emptyTerm.id,
          termName: 'HK-EMPTY-UPDATED',
          courseIds: [],
        ),
      );
      expect(await termEndpoint.getTermCourses(adminSession, emptyTerm.id!), isEmpty);
    });

    test('one course can be offered in multiple terms', () async {
      final term1 = await termEndpoint.createTerm(
        adminSession,
        _termInput(termName: 'HK1-MULTI', courseIds: [active1.id!]),
      );
      final term2 = await termEndpoint.createTerm(
        adminSession,
        _termInput(termName: 'HK2-MULTI', courseIds: [active1.id!, active2.id!]),
      );

      expect(
        (await termEndpoint.getTermCourses(adminSession, term1.id!))
            .map((c) => c.courseId),
        [active1.id!],
      );
      expect(
        (await termEndpoint.getTermCourses(adminSession, term2.id!))
            .map((c) => c.courseId),
        [active1.id!, active2.id!],
      );
    });

    test('requires admin role for saveTermCourses and searchTermCourseCatalog', () async {
      final term = await termEndpoint.createTerm(
        adminSession,
        _termInput(termName: 'HK-AUTH'),
      );

      await expectLater(
        () => termEndpoint.saveTermCourses(studentSession, term.id!, [active1.id!]),
        throwsA(isA<AppException>().having((e) => e.code, 'code', 'FORBIDDEN')),
      );
      await expectLater(
        () => termEndpoint.searchTermCourseCatalog(studentSession, 'F10', 1, 20),
        throwsA(isA<AppException>().having((e) => e.code, 'code', 'FORBIDDEN')),
      );
    });

    test('rejects newly selected inactive course and rolls back transaction', () async {
      final term = await termEndpoint.createTerm(
        adminSession,
        _termInput(termName: 'HK-INACTIVE', courseIds: [active1.id!]),
      );

      await expectLater(
        () => termEndpoint.saveTermCourses(
          adminSession,
          term.id!,
          [active2.id!, inactiveCourse.id!],
        ),
        throwsA(isA<AppException>().having((e) => e.code, 'code', 'COURSE_INACTIVE')),
      );

      // Transaction rolled back: active1 is still selected, active2 was not added
      final courses = await termEndpoint.getTermCourses(adminSession, term.id!);
      expect(courses.map((c) => c.courseId).toList(), [active1.id!]);
    });

    test('blocks unchecking course with section (including cancelled) and F11 enforces offered courses', () async {
      final term = await termEndpoint.createTerm(
        adminSession,
        _termInput(termName: 'HK-F11', courseIds: [active1.id!]),
      );

      // F11 rejects creating section for active2 (not offered in term)
      await expectLater(
        () => sectionEndpoint.createSection(
          adminSession,
          _sectionInput(active2, term, lecturer, 'F10-102-01'),
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            'COURSE_NOT_OFFERED_IN_TERM',
          ),
        ),
      );

      // F11 allows creating section for active1 (offered in term)
      final section = await sectionEndpoint.createSection(
        adminSession,
        _sectionInput(active1, term, lecturer, 'F10-101-01'),
      );
      await sectionEndpoint.cancelSection(adminSession, section.id);

      // getTermCourses marks active1 as hasSections = true even though it is CANCELLED
      final loaded = await termEndpoint.getTermCourses(adminSession, term.id!);
      expect(loaded.single.hasSections, isTrue);

      // Unchecking active1 is blocked (and adding active2 in the same call is rolled back)
      await expectLater(
        () => termEndpoint.saveTermCourses(
          adminSession,
          term.id!,
          [active2.id!],
        ),
        throwsA(
          isA<AppException>().having((e) => e.code, 'code', 'COURSE_HAS_SECTIONS'),
        ),
      );
      final afterRollback = await termEndpoint.getTermCourses(
        adminSession,
        term.id!,
      );
      expect(afterRollback.map((c) => c.courseId).toList(), [active1.id!]);
    });

    test('searchTermCourseCatalog returns only active courses with pagination', () async {
      final page1 = await termEndpoint.searchTermCourseCatalog(
        adminSession,
        'F10-',
        1,
        1,
      );
      expect(page1.map((c) => c.code).toList(), ['F10-101']);

      final page2 = await termEndpoint.searchTermCourseCatalog(
        adminSession,
        'F10-',
        2,
        1,
      );
      expect(page2.map((c) => c.code).toList(), ['F10-102']);

      final page3 = await termEndpoint.searchTermCourseCatalog(
        adminSession,
        'F10-',
        3,
        1,
      );
      expect(page3, isEmpty);
    });
  });

  withServerpod(
    'F10 concurrency',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, _) {
      test(
        'TC01: concurrent uncheck course vs create section never leaves orphan section',
        () async {
          final setup = sessionBuilder.build();
          final suffix = DateTime.now().microsecondsSinceEpoch.toString();
          final adminAId = 'f10-conc-a-$suffix';
          final adminBId = 'f10-conc-b-$suffix';
          final lecAuthId = 'f10-conc-l-$suffix';
          final termEndpoint = AcademicTermEndpoint();
          final sectionEndpoint = CourseSectionEndpoint();

          UserAccount? adminA;
          UserAccount? adminB;
          UserAccount? lecAcc;
          Lecturer? lecturer;
          Course? course;
          AcademicTerm? term;
          try {
            adminA = await _account(setup, adminAId, AccountRole.admin);
            adminB = await _account(setup, adminBId, AccountRole.admin);
            lecAcc = await _account(setup, lecAuthId, AccountRole.lecturer);
            lecturer = await Lecturer.db.insertRow(
              setup,
              Lecturer(
                userAccountId: lecAcc.id!,
                lecturerCode: 'GV-C-$suffix',
                teachingStatus: LecturerStatus.active,
              ),
            );
            course = await Course.db.insertRow(
              setup,
              Course(
                code: 'C1-$suffix',
                name: 'Concurrent Course 1',
                credits: 3,
                isActive: true,
              ),
            );
            final aSession = sessionBuilder
                .copyWith(
                  authentication: AuthenticationOverride.authenticationInfo(
                    adminAId,
                    <Scope>{},
                  ),
                )
                .build();
            final bSession = sessionBuilder
                .copyWith(
                  authentication: AuthenticationOverride.authenticationInfo(
                    adminBId,
                    <Scope>{},
                  ),
                )
                .build();
            try {
              term = await termEndpoint.createTerm(
                aSession,
                _termInput(termName: 'HK-C1-$suffix', courseIds: [course.id!]),
              );

              Future<String> uncheck() async {
                try {
                  await termEndpoint.saveTermCourses(aSession, term!.id!, []);
                  return 'OK';
                } on AppException catch (e) {
                  return e.code;
                }
              }

              Future<String> createSec() async {
                try {
                  await sectionEndpoint.createSection(
                    bSession,
                    _sectionInput(course!, term!, lecturer!, 'SEC-$suffix'),
                  );
                  return 'OK';
                } on AppException catch (e) {
                  return e.code;
                }
              }

              final results = await Future.wait([uncheck(), createSec()]);
              expect(results, contains('OK'));
              expect(
                results,
                anyOf([
                  equals(['OK', 'COURSE_NOT_OFFERED_IN_TERM']),
                  equals(['COURSE_HAS_SECTIONS', 'OK']),
                ]),
              );

              final offered = await AcademicTermCourse.db.find(
                setup,
                where: (t) => t.termId.equals(term!.id!),
              );
              final sections = await CourseSection.db.find(
                setup,
                where: (t) => t.termId.equals(term!.id!),
              );
              if (sections.isNotEmpty) {
                expect(offered.map((e) => e.courseId), contains(course.id!));
              } else {
                expect(offered, isEmpty);
              }
            } finally {
              await aSession.close();
              await bSession.close();
            }
          } finally {
            await _cleanupConcurrency(
              setup,
              termId: term?.id,
              courseIds: [if (course?.id != null) course!.id!],
              lecturerId: lecturer?.id,
              accountIds: [
                if (adminA?.id != null) adminA!.id!,
                if (adminB?.id != null) adminB!.id!,
                if (lecAcc?.id != null) lecAcc!.id!,
              ],
            );
            await setup.close();
          }
        },
      );

      test(
        'TC02 & TC03: concurrent saveTermCourses calls serialize cleanly without duplicates or partial writes',
        () async {
          final setup = sessionBuilder.build();
          final suffix = DateTime.now().microsecondsSinceEpoch.toString();
          final adminAId = 'f10-conc2-a-$suffix';
          final adminBId = 'f10-conc2-b-$suffix';
          final termEndpoint = AcademicTermEndpoint();

          UserAccount? adminA;
          UserAccount? adminB;
          Course? c1;
          Course? c2;
          AcademicTerm? term;
          try {
            adminA = await _account(setup, adminAId, AccountRole.admin);
            adminB = await _account(setup, adminBId, AccountRole.admin);
            c1 = await Course.db.insertRow(
              setup,
              Course(
                code: 'C2A-$suffix',
                name: 'Course 2A',
                credits: 3,
                isActive: true,
              ),
            );
            c2 = await Course.db.insertRow(
              setup,
              Course(
                code: 'C2B-$suffix',
                name: 'Course 2B',
                credits: 3,
                isActive: true,
              ),
            );
            final aSession = sessionBuilder
                .copyWith(
                  authentication: AuthenticationOverride.authenticationInfo(
                    adminAId,
                    <Scope>{},
                  ),
                )
                .build();
            final bSession = sessionBuilder
                .copyWith(
                  authentication: AuthenticationOverride.authenticationInfo(
                    adminBId,
                    <Scope>{},
                  ),
                )
                .build();
            try {
              term = await termEndpoint.createTerm(
                aSession,
                _termInput(termName: 'HK-C2-$suffix', courseIds: []),
              );

              // TC02: two concurrent requests adding the same course
              await Future.wait([
                termEndpoint.saveTermCourses(aSession, term.id!, [c1.id!]),
                termEndpoint.saveTermCourses(bSession, term.id!, [c1.id!]),
              ]);
              final afterSame = await AcademicTermCourse.db.find(
                setup,
                where: (t) => t.termId.equals(term!.id!),
              );
              expect(afterSame.map((e) => e.courseId).toList(), [c1.id!]);

              // TC03: two concurrent requests saving different lists ([c1] vs [c2])
              await Future.wait([
                termEndpoint.saveTermCourses(aSession, term.id!, [c1.id!]),
                termEndpoint.saveTermCourses(bSession, term.id!, [c2.id!]),
              ]);
              final afterDiff = await AcademicTermCourse.db.find(
                setup,
                where: (t) => t.termId.equals(term!.id!),
              );
              expect(
                afterDiff.map((e) => e.courseId).toList(),
                anyOf([
                  equals([c1.id!]),
                  equals([c2.id!]),
                ]),
              );
            } finally {
              await aSession.close();
              await bSession.close();
            }
          } finally {
            await _cleanupConcurrency(
              setup,
              termId: term?.id,
              courseIds: [
                if (c1?.id != null) c1!.id!,
                if (c2?.id != null) c2!.id!,
              ],
              accountIds: [
                if (adminA?.id != null) adminA!.id!,
                if (adminB?.id != null) adminB!.id!,
              ],
            );
            await setup.close();
          }
        },
      );

      test(
        'TC04 & TC05: updating existing section preserves history and cancelled section blocks unchecking without losing enrollments',
        () async {
          final setup = sessionBuilder.build();
          final suffix = DateTime.now().microsecondsSinceEpoch.toString();
          final adminId = 'f10-conc4-a-$suffix';
          final lecAuthId = 'f10-conc4-l-$suffix';
          final stuAuthId = 'f10-conc4-s-$suffix';
          final termEndpoint = AcademicTermEndpoint();
          final sectionEndpoint = CourseSectionEndpoint();

          UserAccount? adminAcc;
          UserAccount? lecAcc;
          UserAccount? stuAcc;
          Lecturer? lecturer;
          Curriculum? curriculum;
          CurriculumVersion? version;
          Student? student;
          Course? course;
          AcademicTerm? term;
          try {
            adminAcc = await _account(setup, adminId, AccountRole.admin);
            lecAcc = await _account(setup, lecAuthId, AccountRole.lecturer);
            stuAcc = await _account(setup, stuAuthId, AccountRole.student);
            lecturer = await Lecturer.db.insertRow(
              setup,
              Lecturer(
                userAccountId: lecAcc.id!,
                lecturerCode: 'GV-C4-$suffix',
                teachingStatus: LecturerStatus.active,
              ),
            );
            curriculum = await Curriculum.db.insertRow(
              setup,
              Curriculum(
                code: 'CUR-$suffix',
                name: 'Concurrent Cur',
                majorCode: 'SE',
                status: 'ACTIVE',
              ),
            );
            version = await CurriculumVersion.db.insertRow(
              setup,
              CurriculumVersion(
                curriculumId: curriculum.id!,
                versionCode: 'V-$suffix',
                effectiveYear: 2027,
                status: 'PUBLISHED',
                totalCreditsRequired: 120,
                revision: 1,
                publishedAt: DateTime.now().toUtc(),
              ),
            );
            student = await Student.db.insertRow(
              setup,
              Student(
                userAccountId: stuAcc.id!,
                studentCode: 'SV-C4-$suffix',
                curriculumVersionId: version.id!,
                academicStatus: 'STUDYING',
                admissionYear: 2027,
              ),
            );
            course = await Course.db.insertRow(
              setup,
              Course(
                code: 'C4-$suffix',
                name: 'Course 4',
                credits: 3,
                isActive: true,
              ),
            );
            final adminSession = sessionBuilder
                .copyWith(
                  authentication: AuthenticationOverride.authenticationInfo(
                    adminId,
                    <Scope>{},
                  ),
                )
                .build();
            try {
              term = await termEndpoint.createTerm(
                adminSession,
                _termInput(termName: 'HK-C4-$suffix', courseIds: [course.id!]),
              );
              final sec = await sectionEndpoint.createSection(
                adminSession,
                _sectionInput(course, term, lecturer, 'SEC4-$suffix'),
              );
              await Enrollment.db.insertRow(
                setup,
                Enrollment(
                  studentId: student.id!,
                  sectionId: sec.id,
                  enrollmentType: 'REGULAR',
                  status: 'CANCELLED',
                  registrationOrigin: RegistrationOrigin.initial,
                  source: EnrollmentSource.selfRegistered,
                  registeredAt: DateTime.now().toUtc(),
                  gradeStatus: 'NOT_ENTERED',
                  resultStatus: 'PENDING',
                ),
              );

              // TC04: update existing section capacity without changing course/term
              final updated = await sectionEndpoint.updateSection(
                adminSession,
                _sectionInput(course, term, lecturer, 'SEC4-$suffix')
                    .copyWith(id: sec.id, capacity: 55),
              );
              expect(updated.capacity, 55);

              // TC05: cancel section, verify unchecking is blocked and historical enrollment preserved
              await sectionEndpoint.cancelSection(adminSession, sec.id);
              await expectLater(
                () => termEndpoint.saveTermCourses(adminSession, term!.id!, []),
                throwsA(
                  isA<AppException>().having(
                    (e) => e.code,
                    'code',
                    'COURSE_HAS_SECTIONS',
                  ),
                ),
              );
              final enrollments = await Enrollment.db.find(
                setup,
                where: (t) => t.sectionId.equals(sec.id),
              );
              expect(enrollments.length, 1);
            } finally {
              await adminSession.close();
            }
          } finally {
            await _cleanupConcurrency(
              setup,
              termId: term?.id,
              courseIds: [if (course?.id != null) course!.id!],
              lecturerId: lecturer?.id,
              studentId: student?.id,
              curriculumVersionId: version?.id,
              curriculumId: curriculum?.id,
              accountIds: [
                if (adminAcc?.id != null) adminAcc!.id!,
                if (lecAcc?.id != null) lecAcc!.id!,
                if (stuAcc?.id != null) stuAcc!.id!,
              ],
            );
            await setup.close();
          }
        },
      );
    },
  );
}

Future<void> _cleanupConcurrency(
  Session session, {
  int? termId,
  List<int> courseIds = const [],
  int? lecturerId,
  int? studentId,
  int? curriculumVersionId,
  int? curriculumId,
  List<int> accountIds = const [],
}) async {
  if (termId != null) {
    final sections = await CourseSection.db.find(
      session,
      where: (t) => t.termId.equals(termId),
    );
    final sectionIds = sections.map((e) => e.id!).toSet();
    if (sectionIds.isNotEmpty) {
      await Enrollment.db.deleteWhere(
        session,
        where: (t) => t.sectionId.inSet(sectionIds),
      );
      await TimetableSlot.db.deleteWhere(
        session,
        where: (t) => t.courseSectionId.inSet(sectionIds),
      );
      await CourseSection.db.deleteWhere(
        session,
        where: (t) => t.id.inSet(sectionIds),
      );
    }
    await AcademicTermCourse.db.deleteWhere(
      session,
      where: (t) => t.termId.equals(termId),
    );
    await AcademicTerm.db.deleteWhere(
      session,
      where: (t) => t.id.equals(termId),
    );
  }
  if (courseIds.isNotEmpty) {
    await Course.db.deleteWhere(
      session,
      where: (t) => t.id.inSet(courseIds.toSet()),
    );
  }
  if (studentId != null) {
    await Student.db.deleteWhere(session, where: (t) => t.id.equals(studentId));
  }
  if (curriculumVersionId != null) {
    await CurriculumVersion.db.deleteWhere(
      session,
      where: (t) => t.id.equals(curriculumVersionId),
    );
  }
  if (curriculumId != null) {
    await Curriculum.db.deleteWhere(
      session,
      where: (t) => t.id.equals(curriculumId),
    );
  }
  if (lecturerId != null) {
    await Lecturer.db.deleteWhere(session, where: (t) => t.id.equals(lecturerId));
  }
  if (accountIds.isNotEmpty) {
    await AuditLog.db.deleteWhere(
      session,
      where: (t) => t.actorUserAccountId.inSet(accountIds.toSet()),
    );
    await UserAccount.db.deleteWhere(
      session,
      where: (t) => t.id.inSet(accountIds.toSet()),
    );
  }
}

Future<UserAccount> _account(
  Session session,
  String authUserId,
  AccountRole role,
) => UserAccount.db.insertRow(
  session,
  UserAccount(
    authUserId: authUserId,
    schoolEmail: '$authUserId@test.local',
    name: authUserId,
    role: role,
    status: AccountStatus.active,
    createdAt: DateTime.now().toUtc(),
    updatedAt: DateTime.now().toUtc(),
  ),
);

AcademicTermInput _termInput({
  int? id,
  required String termName,
  List<int>? courseIds,
}) => AcademicTermInput(
  id: id,
  academicYear: '2027-2028',
  termName: termName,
  status: 'PLANNED',
  maxCreditsPerTerm: 28,
  startAt: DateTime.utc(2027, 9, 1),
  endAt: DateTime.utc(2028, 1, 15),
  phase1StartAt: DateTime.utc(2027, 9, 1),
  phase1EndAt: DateTime.utc(2027, 11, 1),
  phase2StartAt: DateTime.utc(2027, 11, 2),
  phase2EndAt: DateTime.utc(2028, 1, 15),
  registrationStartAt: DateTime.utc(2027, 8, 10),
  registrationEndAt: DateTime.utc(2027, 8, 20),
  adjustmentStartAt: DateTime.utc(2027, 8, 21),
  adjustmentEndAt: DateTime.utc(2027, 8, 28),
  courseIds: courseIds,
);

CourseSectionInput _sectionInput(
  Course course,
  AcademicTerm term,
  Lecturer lecturer,
  String sectionCode,
) => CourseSectionInput(
  courseId: course.id!,
  termId: term.id!,
  teachingPhase: 1,
  lecturerId: lecturer.id!,
  sectionCode: sectionCode,
  capacity: 40,
  minimumEnrollment: 10,
  reservedSeats: 0,
  status: 'DRAFT',
  timetable: const [],
);
