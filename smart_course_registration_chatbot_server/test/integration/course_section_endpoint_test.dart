import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/academic_term_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_section_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Course section management', (sessionBuilder, _) {
    late Session setup;
    late Session adminSession;
    late AcademicTermEndpoint termEndpoint;
    late CourseSectionEndpoint sectionEndpoint;
    late Course course;
    late Lecturer lecturer;
    late AcademicTerm term;

    setUp(() async {
      setup = sessionBuilder.build();
      await _account(setup, 'admin-course-section', AccountRole.admin);
      adminSession = sessionBuilder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              'admin-course-section',
              <Scope>{},
            ),
          )
          .build();
      final lecturerAccount = await _account(
        setup,
        'lecturer-course-section',
        AccountRole.lecturer,
      );
      lecturer = await Lecturer.db.insertRow(
        setup,
        Lecturer(
          userAccountId: lecturerAccount.id!,
          lecturerCode: 'GV-CS-01',
          teachingStatus: LecturerStatus.active,
        ),
      );
      course = await Course.db.insertRow(
        setup,
        Course(
          code: 'CS101',
          name: 'Nhập môn lập trình',
          credits: 3,
          isActive: true,
        ),
      );
      termEndpoint = AcademicTermEndpoint();
      sectionEndpoint = CourseSectionEndpoint();
      term = await termEndpoint.createTerm(adminSession, _termInput());
    });

    test('creates a term with two valid teaching phases', () async {
      expect(term.maxCreditsPerTerm, 28);
      expect(term.phase1StartAt, isNotNull);
      expect(term.phase2EndAt, isNotNull);
      expect(
        (await termEndpoint.getTermDetails(adminSession, term.id!)).termName,
        'HK1',
      );
    });

    test(
      'creates multiple sections for one course and exposes capacity',
      () async {
        final first = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-01', day: 2, start: 1),
        );
        final second = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-02', day: 3, start: 1),
        );
        expect(first.autoAssignmentCapacity, 25);
        expect(second.courseId, first.courseId);
        final page = await sectionEndpoint.getSections(
          adminSession,
          courseId: course.id,
        );
        expect(page.total, 2);
      },
    );

    test('rejects lecturer timetable conflicts in the same phase', () async {
      await sectionEndpoint.createSection(
        adminSession,
        _sectionInput(course, term, lecturer, 'CS101-01', day: 2, start: 1),
      );
      await expectLater(
        sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-02', day: 2, start: 3),
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            'LECTURER_TIMETABLE_CONFLICT',
          ),
        ),
      );
    });

    test(
      'allows the same weekday and periods in non-overlapping phases',
      () async {
        await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-01', day: 2, start: 1),
        );
        final second = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(
            course,
            term,
            lecturer,
            'CS101-02',
            day: 2,
            start: 1,
            phase: 2,
          ),
        );
        expect(second.teachingPhase, 2);
      },
    );

    test('rejects reserved seats greater than capacity', () async {
      await expectLater(
        sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-01', reserved: 31),
        ),
        throwsA(
          isA<AppException>().having((e) => e.code, 'code', 'INVALID_CAPACITY'),
        ),
      );
    });

    test('auto assignment is idempotent and respects reserved seats', () async {
      final fixture = await _studentFixture(setup, course);
      final section = await sectionEndpoint.createSection(
        adminSession,
        _sectionInput(
          course,
          term,
          lecturer,
          'CS101-AUTO',
          capacity: 2,
          reserved: 1,
        ),
      );
      final request = AutoAssignmentRequest(
        termId: term.id!,
        courseId: course.id!,
        curriculumVersionId: fixture.version.id!,
        admissionYear: 2026,
        plannedSemester: 1,
        sectionIds: [section.id],
      );
      final preview = await sectionEndpoint.previewAutoAssignment(
        adminSession,
        request,
      );
      expect(preview.assignedStudents, 1);
      expect(preview.sections.single.remainingAutoCapacity, 0);
      final confirmed = await sectionEndpoint.confirmAutoAssignment(
        adminSession,
        request,
      );
      expect(confirmed.confirmed, isTrue);
      await sectionEndpoint.confirmAutoAssignment(adminSession, request);
      expect(await Enrollment.db.count(setup), 1);
      expect(
        (await Enrollment.db.find(setup)).single.source,
        EnrollmentSource.autoAssigned,
      );
    });

    test('does not auto assign an elective', () async {
      final fixture = await _studentFixture(setup, course, required: false);
      final section = await sectionEndpoint.createSection(
        adminSession,
        _sectionInput(course, term, lecturer, 'CS101-ELECTIVE'),
      );
      final preview = await sectionEndpoint.previewAutoAssignment(
        adminSession,
        AutoAssignmentRequest(
          termId: term.id!,
          courseId: course.id!,
          curriculumVersionId: fixture.version.id!,
          admissionYear: 2026,
          plannedSemester: 1,
          sectionIds: [section.id],
        ),
      );
      expect(preview.assignedStudents, 0);
      expect(preview.unassigned.single.reason, contains('tự chọn'));
    });

    test('does not assign a student who already passed the course', () async {
      final fixture = await _studentFixture(setup, course);
      final candidate = await sectionEndpoint.createSection(
        adminSession,
        _sectionInput(course, term, lecturer, 'CS101-CANDIDATE'),
      );
      final historySection = await CourseSection.db.insertRow(
        setup,
        CourseSection(
          courseId: course.id!,
          termId: term.id!,
          teachingPhase: 2,
          lecturerId: lecturer.id!,
          sectionCode: 'CS101-HISTORY',
          capacity: 30,
          minimumEnrollment: 1,
          status: 'COMPLETED',
          createdAt: DateTime.utc(2025, 1, 1),
        ),
      );
      await Enrollment.db.insertRow(
        setup,
        Enrollment(
          studentId: fixture.student.id!,
          sectionId: historySection.id!,
          enrollmentType: 'REGULAR',
          status: 'COMPLETED',
          registrationOrigin: RegistrationOrigin.initial,
          registeredAt: DateTime.utc(2025, 1, 1),
          score: 8,
          gradeStatus: 'PUBLISHED',
          resultStatus: 'PASSED',
          publishedAt: DateTime.utc(2025, 6, 1),
        ),
      );
      final preview = await sectionEndpoint.previewAutoAssignment(
        adminSession,
        AutoAssignmentRequest(
          termId: term.id!,
          courseId: course.id!,
          curriculumVersionId: fixture.version.id!,
          admissionYear: 2026,
          plannedSemester: 1,
          sectionIds: [candidate.id],
        ),
      );
      expect(preview.assignedStudents, 0);
      expect(preview.unassigned.single.reason, contains('đã học đạt'));
    });

    test(
      'returns unassigned students when automatic capacity is exhausted',
      () async {
        final fixture = await _studentFixture(setup, course);
        final secondAccount = await _account(
          setup,
          'student-capacity-2',
          AccountRole.student,
        );
        await Student.db.insertRow(
          setup,
          Student(
            userAccountId: secondAccount.id!,
            studentCode: 'SV-CAPACITY-2',
            curriculumVersionId: fixture.version.id!,
            academicStatus: 'ACTIVE',
            admissionYear: 2026,
          ),
        );
        final section = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(
            course,
            term,
            lecturer,
            'CS101-FULL',
            capacity: 1,
            reserved: 0,
          ),
        );
        final preview = await sectionEndpoint.previewAutoAssignment(
          adminSession,
          AutoAssignmentRequest(
            termId: term.id!,
            courseId: course.id!,
            curriculumVersionId: fixture.version.id!,
            admissionYear: 2026,
            plannedSemester: 1,
            sectionIds: [section.id],
          ),
        );
        expect(preview.totalStudents, 2);
        expect(preview.assignedStudents, 1);
        expect(preview.unassignedStudents, 1);
        expect(preview.unassigned.single.reason, contains('Không còn chỗ'));
      },
    );

    test(
      'student sees open curriculum sections and lecturer sees own sections',
      () async {
        final fixture = await _studentFixture(setup, course);
        final created = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-OPEN'),
        );
        await sectionEndpoint.openSection(adminSession, created.id);
        final studentSession = sessionBuilder
            .copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                fixture.authUserId,
                <Scope>{},
              ),
            )
            .build();
        final lecturerSession = sessionBuilder
            .copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                'lecturer-course-section',
                <Scope>{},
              ),
            )
            .build();
        expect(
          (await sectionEndpoint.getAvailableSections(
            studentSession,
          )).single.id,
          created.id,
        );
        expect(
          (await sectionEndpoint.getMyTeachingSections(
            lecturerSession,
          )).single.id,
          created.id,
        );
      },
    );
  });
}

AcademicTermInput _termInput() => AcademicTermInput(
  academicYear: '2026-2027',
  termName: 'HK1',
  status: 'PLANNED',
  maxCreditsPerTerm: 28,
  startAt: DateTime.utc(2026, 9, 1),
  endAt: DateTime.utc(2027, 1, 31),
  phase1StartAt: DateTime.utc(2026, 9, 1),
  phase1EndAt: DateTime.utc(2026, 10, 31),
  phase2StartAt: DateTime.utc(2026, 11, 1),
  phase2EndAt: DateTime.utc(2027, 1, 31),
  registrationStartAt: DateTime.utc(2026, 8, 1),
  registrationEndAt: DateTime.utc(2026, 8, 15),
  adjustmentStartAt: DateTime.utc(2026, 8, 16),
  adjustmentEndAt: DateTime.utc(2026, 8, 31),
);

CourseSectionInput _sectionInput(
  Course course,
  AcademicTerm term,
  Lecturer lecturer,
  String code, {
  int day = 2,
  int start = 1,
  int phase = 1,
  int capacity = 30,
  int reserved = 5,
}) => CourseSectionInput(
  courseId: course.id!,
  termId: term.id!,
  teachingPhase: phase,
  lecturerId: lecturer.id!,
  sectionCode: code,
  capacity: capacity,
  minimumEnrollment: 1,
  reservedSeats: reserved,
  timetable: [
    TimetableSlotInput(
      dayOfWeek: day,
      startPeriod: start,
      endPeriod: start + 2,
      room: 'A101',
    ),
  ],
);

Future<UserAccount> _account(
  Session session,
  String authId,
  AccountRole role,
) => UserAccount.db.insertRow(
  session,
  UserAccount(
    authUserId: authId,
    schoolEmail: '$authId@example.edu.vn',
    role: role,
    status: AccountStatus.active,
    createdAt: DateTime.now().toUtc(),
    updatedAt: DateTime.now().toUtc(),
  ),
);

Future<({CurriculumVersion version, Student student, String authUserId})>
_studentFixture(
  Session session,
  Course course, {
  bool required = true,
}) async {
  final suffix = required ? 'required' : 'elective';
  final curriculum = await Curriculum.db.insertRow(
    session,
    Curriculum(
      code: 'CT-$suffix',
      name: 'CT $suffix',
      majorCode: 'CNTT',
      status: 'ACTIVE',
    ),
  );
  final version = await CurriculumVersion.db.insertRow(
    session,
    CurriculumVersion(
      curriculumId: curriculum.id!,
      versionCode: '2026-$suffix',
      effectiveYear: 2026,
      status: 'PUBLISHED',
      totalCreditsRequired: 120,
      revision: 1,
      publishedAt: DateTime.now().toUtc(),
    ),
  );
  await CurriculumItem.db.insertRow(
    session,
    CurriculumItem(
      curriculumVersionId: version.id!,
      courseId: course.id!,
      semester: 1,
      isRequired: required,
      credits: course.credits,
    ),
  );
  final authUserId = 'student-$suffix';
  final account = await _account(session, authUserId, AccountRole.student);
  final student = await Student.db.insertRow(
    session,
    Student(
      userAccountId: account.id!,
      studentCode: 'SV-$suffix',
      curriculumVersionId: version.id!,
      academicStatus: 'ACTIVE',
      admissionYear: 2026,
    ),
  );
  return (version: version, student: student, authUserId: authUserId);
}
