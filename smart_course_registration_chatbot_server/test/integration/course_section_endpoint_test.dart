import 'package:serverpod/serverpod.dart';
import 'package:excel/excel.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/academic_term_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_section_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/student_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/academic_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/lecturer_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/academic_progress_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/audit_service.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';
import 'test_tools/contract_examples.dart';

void main() {
  withServerpod('Course section management', (sessionBuilder, endpoints) {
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
      // R19: chi mo duoc lop co phong nam trong danh sach phong.
      await Room.db.insertRow(setup, Room(code: 'A101', capacity: 500));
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
      // F10: chon mon du kien mo truoc khi F11 tao lop.
      term = await termEndpoint.createTerm(
        adminSession,
        _termInput().copyWith(courseIds: [course.id!]),
      );
    });

    test(
      'lecturer catalog searches, pages, and returns assignable IDs',
      () async {
        final account = await UserAccount.db.findById(
          setup,
          lecturer.userAccountId,
        );
        await UserAccount.db.updateRow(
          setup,
          account!.copyWith(name: 'Nguyễn An'),
        );
        final admin = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            'admin-course-section',
            <Scope>{},
          ),
        );
        for (final query in ['gv-cs-01', 'Nguyễn An', account.schoolEmail]) {
          final page = await endpoints.lecturer.getLecturersPage(
            admin,
            query,
            1,
            20,
          );
          expect(page.items.single.lecturerId, lecturer.id);
          expect(page.items.single.fullName, 'Nguyễn An');
          expect(page.items.single.isActive, isTrue);
          expect(page.totalItems, 1);
          expect(page.hasMore, isFalse);
          expect(
            page.items.single.toJson().keys,
            unorderedEquals([
              '__className__',
              'lecturerId',
              'lecturerCode',
              'fullName',
              'email',
              'isActive',
            ]),
          );
        }
        final page = await endpoints.lecturer.getLecturersPage(
          admin,
          null,
          1,
          20,
        );
        final created = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(
            course,
            term,
            lecturer,
            'FROM-CATALOG',
          ).copyWith(lecturerId: page.items.single.lecturerId),
        );
        expect(created.lecturerId, lecturer.id);
        await saveContractExample('lecturer_page', page);
        final updated = await sectionEndpoint.updateSection(
          adminSession,
          _sectionInput(
            course,
            term,
            lecturer,
            'FROM-CATALOG',
          ).copyWith(id: created.id, lecturerId: page.items.single.lecturerId),
        );
        expect(updated.lecturerId, lecturer.id);

        for (var i = 2; i <= 3; i++) {
          final a = await _account(setup, 'catalog-$i', AccountRole.lecturer);
          await Lecturer.db.insertRow(
            setup,
            Lecturer(
              userAccountId: a.id!,
              lecturerCode: 'GV-CS-0$i',
              teachingStatus: LecturerStatus.resigned,
            ),
          );
        }
        for (final role in [AccountRole.student, AccountRole.admin]) {
          final a = await _account(setup, 'catalog-${role.name}', role);
          await Lecturer.db.insertRow(
            setup,
            Lecturer(
              userAccountId: a.id!,
              lecturerCode: 'GV-CS-${role.name}',
              teachingStatus: LecturerStatus.active,
            ),
          );
        }
        final first = await endpoints.lecturer.getLecturersPage(
          admin,
          'GV-CS',
          1,
          2,
        );
        final last = await endpoints.lecturer.getLecturersPage(
          admin,
          'GV-CS',
          2,
          2,
        );
        expect(first.totalItems, 3);
        expect(first.hasMore, isTrue);
        expect(last.items.single.lecturerCode, 'GV-CS-03');
        expect(last.items.single.isActive, isFalse);
        expect(last.hasMore, isFalse);
        expect(
          (await endpoints.lecturer.getLecturersPage(
            admin,
            'GV-CS',
            3,
            2,
          )).items,
          isEmpty,
        );
        for (final query in ['not-found', '%', '_', "' OR 1=1 --"]) {
          final empty = await endpoints.lecturer.getLecturersPage(
            admin,
            query,
            1,
            20,
          );
          expect(empty.items, isEmpty);
          expect(empty.totalItems, 0);
          expect(empty.hasMore, isFalse);
        }
      },
    );

    test('lecturer catalog enforces role and pagination', () async {
      final endpoint = LecturerEndpoint();
      await expectLater(
        endpoint.getLecturersPage(setup, null, 1, 20),
        throwsA(
          isA<AppException>().having((e) => e.code, 'code', 'AUTH_REQUIRED'),
        ),
      );
      await _account(setup, 'catalog-student', AccountRole.student);
      for (final authId in ['lecturer-course-section', 'catalog-student']) {
        final caller = sessionBuilder
            .copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                authId,
                <Scope>{},
              ),
            )
            .build();
        await expectLater(
          endpoint.getLecturersPage(caller, null, 1, 20),
          throwsA(
            isA<AppException>().having((e) => e.code, 'code', 'FORBIDDEN'),
          ),
        );
      }
      for (final (page, size) in [(0, 20), (1, 0), (1, 101)]) {
        await expectLater(
          endpoint.getLecturersPage(adminSession, null, page, size),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'INVALID_PAGINATION',
            ),
          ),
        );
      }
    });

    test(
      'assignment rejects invalid lecturer profile and account on create/update',
      () async {
        final input = _sectionInput(course, term, lecturer, 'VALID-LECTURER');
        final created = await sectionEndpoint.createSection(
          adminSession,
          input,
        );
        final account = (await UserAccount.db.findById(
          setup,
          lecturer.userAccountId,
        ))!;
        for (final invalid in [
          account.copyWith(status: AccountStatus.inactive),
          account.copyWith(role: AccountRole.student),
          account.copyWith(role: AccountRole.admin),
        ]) {
          await UserAccount.db.updateRow(setup, invalid);
          final catalog = await LecturerEndpoint().getLecturersPage(
            adminSession,
            'GV-CS-01',
            1,
            20,
          );
          if (invalid.role == AccountRole.lecturer) {
            expect(catalog.items.single.isActive, isFalse);
          } else {
            expect(catalog.items, isEmpty);
          }
          await expectLater(
            sectionEndpoint.createSection(
              adminSession,
              input.copyWith(sectionCode: 'INVALID'),
            ),
            throwsA(
              isA<AppException>().having(
                (e) => e.code,
                'code',
                'LECTURER_NOT_AVAILABLE',
              ),
            ),
          );
          await expectLater(
            sectionEndpoint.updateSection(
              adminSession,
              input.copyWith(id: created.id),
            ),
            throwsA(
              isA<AppException>().having(
                (e) => e.code,
                'code',
                'LECTURER_NOT_AVAILABLE',
              ),
            ),
          );
        }
        await UserAccount.db.updateRow(setup, account);
        await Lecturer.db.updateRow(
          setup,
          lecturer.copyWith(teachingStatus: LecturerStatus.retired),
        );
        await expectLater(
          sectionEndpoint.createSection(
            adminSession,
            input.copyWith(sectionCode: 'RETIRED'),
          ),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'LECTURER_NOT_AVAILABLE',
            ),
          ),
        );
        await expectLater(
          sectionEndpoint.createSection(
            adminSession,
            input.copyWith(lecturerId: -1),
          ),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'LECTURER_NOT_AVAILABLE',
            ),
          ),
        );
        expect(
          (await CourseSection.db.findById(setup, created.id))!.lecturerId,
          lecturer.id,
        );
      },
    );

    test(
      'cancelling through updateSection cancels enrollments like cancelSection',
      () async {
        final input = _sectionInput(course, term, lecturer, 'EDIT-CANCEL');
        final created = await sectionEndpoint.createSection(
          adminSession,
          input,
        );
        final fixture = await _studentFixture(setup, course);
        Future<Enrollment> enroll(String status) => Enrollment.db.insertRow(
          setup,
          Enrollment(
            studentId: fixture.student.id!,
            sectionId: created.id!,
            enrollmentType: 'REGULAR',
            status: status,
            registrationOrigin: RegistrationOrigin.initial,
            registeredAt: DateTime.utc(2026, 8, 20),
            cancelledAt: status == 'CANCELLED'
                ? DateTime.utc(2026, 8, 21)
                : null,
            gradeStatus: 'NOT_ENTERED',
            resultStatus: 'PENDING',
          ),
        );
        final active = await enroll('ENROLLED');
        final selfCancelled = await enroll('CANCELLED');

        final dto = await sectionEndpoint.updateSection(
          adminSession,
          input.copyWith(
            id: created.id,
            status: 'CANCELLED',
            cancelReason: '  Không đủ sĩ số ',
          ),
        );
        expect(dto.status, 'CANCELLED');
        expect(dto.cancelReason, 'Không đủ sĩ số');
        final activeAfter = await Enrollment.db.findById(setup, active.id!);
        expect(activeAfter!.status, 'SECTION_CANCELLED');
        expect(activeAfter.cancelledAt, isNotNull);
        // Dang ky sinh vien tu huy truoc do giu nguyen lich su.
        final selfAfter = await Enrollment.db.findById(
          setup,
          selfCancelled.id!,
        );
        expect(selfAfter!.status, 'CANCELLED');
        expect(selfAfter.cancelledAt, DateTime.utc(2026, 8, 21));
        final audit = await AuditLog.db.find(
          setup,
          where: (t) => t.action.equals(AuditService.sectionCancelled),
        );
        expect(audit, hasLength(1));
        expect(audit.single.details, contains('Không đủ sĩ số'));

        // Sua lai lop da huy (van CANCELLED) giu ly do huy va khong ghi
        // them nhat ky huy lop.
        final edited = await sectionEndpoint.updateSection(
          adminSession,
          input.copyWith(id: created.id, status: 'CANCELLED', capacity: 35),
        );
        expect(edited.cancelReason, 'Không đủ sĩ số');
        expect(
          await AuditLog.db.count(
            setup,
            where: (t) => t.action.equals(AuditService.sectionCancelled),
          ),
          1,
        );
      },
    );

    test('ignores the submitted credit limit and keeps 28', () async {
      final input = _termInput(year: 2027);
      final created = await termEndpoint.createTerm(
        adminSession,
        input.copyWith(termName: 'HK-CREDIT', maxCreditsPerTerm: 40),
      );
      expect(created.maxCreditsPerTerm, 28);
      final updated = await termEndpoint.updateTerm(
        adminSession,
        input.copyWith(
          id: created.id,
          termName: 'HK-CREDIT',
          maxCreditsPerTerm: 10,
        ),
      );
      expect(updated.maxCreditsPerTerm, 28);
      expect(
        (await termEndpoint.getTermDetails(
          adminSession,
          created.id!,
        )).maxCreditsPerTerm,
        28,
      );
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
      // Lop nhap khong nhan sinh vien; mo lop roi moi phan lop duoc.
      final request = AutoAssignmentRequest(
        termId: term.id!,
        courseId: course.id!,
        curriculumVersionId: fixture.version.id!,
        admissionYear: 2026,
        plannedSemester: 1,
        sectionIds: [section.id],
      );
      final draft = await sectionEndpoint.previewAutoAssignment(
        adminSession,
        request,
      );
      expect(draft.assignedStudents, 0);
      expect(draft.skippedSections.single.reason, contains('bản nháp'));
      await _markOpen(setup, section.id);
      final preview = await sectionEndpoint.previewAutoAssignment(
        adminSession,
        request,
      );
      expect(preview.assignedStudents, 1);
      expect(preview.sections.single.remainingAutoCapacity, 0);
      term = await AcademicTerm.db.updateRow(
        setup,
        term.copyWith(
          round1SeniorStartAt: DateTime.now().toUtc().add(
            const Duration(days: 1),
          ),
        ),
      );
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
            academicStatus: 'STUDYING',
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
        await _markOpen(setup, section.id);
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
        final now = DateTime.now().toUtc();
        term = await AcademicTerm.db.updateRow(
          setup,
          term.copyWith(
            round1SeniorStartAt: now.subtract(const Duration(days: 1)),
            round1JuniorStartAt: now.subtract(const Duration(days: 1)),
            round1EndAt: now.add(const Duration(days: 1)),
          ),
        );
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

    test(
      'F05/F18: browse sections outside registration rounds, by curriculum',
      () async {
        // Hoc ky mac dinh co dot dang ky trong qua khu (thang 8/2026):
        // ngoai dot dang ky van tra cuu duoc lop.
        final fixture = await _studentFixture(setup, course);
        final otherCourse = await Course.db.insertRow(
          setup,
          Course(code: 'XX900', name: 'Ngoài CTĐT', credits: 2, isActive: true),
        );
        term = await termEndpoint
            .saveTermCourses(adminSession, term.id!, [
              course.id!,
              otherCourse.id!,
            ])
            .then((_) => term);
        final open = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-B1'),
        );
        await sectionEndpoint.openSection(adminSession, open.id);
        final draft = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-B2', day: 3),
        );
        final outside = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(otherCourse, term, lecturer, 'XX900-B1', day: 4),
        );
        await sectionEndpoint.openSection(adminSession, outside.id);

        Session sessionOf(String authId) => sessionBuilder
            .copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                authId,
                <Scope>{},
              ),
            )
            .build();
        final studentSession = sessionOf(fixture.authUserId);
        final lecturerSession = sessionOf('lecturer-course-section');

        // Ngoai dot dang ky, lop "dang ky" khong mo nhung tra cuu van duoc.
        await expectLater(
          sectionEndpoint.getAvailableSections(studentSession),
          throwsA(isA<AppException>()),
        );
        final seen = await sectionEndpoint.browseSections(
          studentSession,
          term.id!,
        );
        // Chi lop cong khai cua mon thuoc CTDT; khong co lop nhap/ngoai CTDT.
        expect(seen.map((s) => s.sectionCode).toList(), ['CS101-B1']);
        expect(seen.single.capacity, 30);
        expect(seen.single.availableSeats, isNonNegative);
        expect(seen.single.timetable, isNotEmpty);
        expect(
          (await sectionEndpoint.getSectionDetails(
            studentSession,
            open.id,
          )).sectionCode,
          'CS101-B1',
        );
        for (final hidden in [draft.id, outside.id]) {
          await expectLater(
            sectionEndpoint.getSectionDetails(studentSession, hidden),
            throwsA(
              isA<AppException>().having((e) => e.code, 'code', 'FORBIDDEN'),
            ),
          );
        }
        // Student khong xem duoc danh sach sinh vien cua lop.
        await expectLater(
          sectionEndpoint.getRegisteredStudents(studentSession, open.id),
          throwsA(isA<AppException>()),
        );

        // Lecturer tra cuu moi lop cong khai, loc theo mon.
        expect(
          (await sectionEndpoint.browseSections(
            lecturerSession,
            term.id!,
          )).map((s) => s.sectionCode).toSet(),
          {'CS101-B1', 'XX900-B1'},
        );
        expect(
          (await sectionEndpoint.browseSections(
            lecturerSession,
            term.id!,
            courseId: otherCourse.id,
          )).single.sectionCode,
          'XX900-B1',
        );

        // F18: thoi khoa bieu giang vien theo hoc ky.
        final nextTerm = await termEndpoint.createTerm(
          adminSession,
          _termInput(year: 2027).copyWith(
            courseIds: [course.id!],
          ),
        );
        await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, nextTerm, lecturer, 'CS101-NEXT', day: 5),
        );
        expect(
          (await sectionEndpoint.getMyTeachingSections(lecturerSession)).length,
          4,
        );
        expect(
          (await sectionEndpoint.getMyTeachingSections(
            lecturerSession,
            termId: nextTerm.id,
          )).map((s) => s.sectionCode).toList(),
          ['CS101-NEXT'],
        );
      },
    );

    test(
      'student registers, switches, cancels and sees official timetable',
      () async {
        final fixture = await _studentFixture(setup, course);
        final now = DateTime.now().toUtc();
        term = await AcademicTerm.db.updateRow(
          setup,
          term.copyWith(
            round1SeniorStartAt: now.subtract(const Duration(days: 1)),
            round1JuniorStartAt: now.subtract(const Duration(days: 1)),
            round1EndAt: now.add(const Duration(days: 1)),
          ),
        );
        final first = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-REG-1'),
        );
        final second = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(
            course,
            term,
            lecturer,
            'CS101-REG-2',
            day: 3,
            capacity: 1,
            reserved: 0,
          ),
        );
        await sectionEndpoint.openSection(adminSession, first.id);
        await sectionEndpoint.openSection(adminSession, second.id);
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
        final endpoint = StudentEndpoint();
        final registered = await endpoint.registerSection(
          studentSession,
          first.id,
        );
        expect(registered.isOfficial, isTrue);
        expect(registered.section.id, first.id);
        expect(
          (await sectionEndpoint.getRegisteredStudents(
            lecturerSession,
            first.id,
          )).single.studentCode,
          fixture.student.studentCode,
        );
        await expectLater(
          endpoint.registerSection(studentSession, first.id),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'COURSE_IN_PROGRESS',
            ),
          ),
        );
        final otherAccount = await _account(
          setup,
          'student-switch-seat',
          AccountRole.student,
        );
        final otherStudent = await Student.db.insertRow(
          setup,
          Student(
            userAccountId: otherAccount.id!,
            studentCode: 'SV-SWITCH-SEAT',
            curriculumVersionId: fixture.version.id!,
            academicStatus: 'STUDYING',
          ),
        );
        final seat = await Enrollment.db.insertRow(
          setup,
          Enrollment(
            studentId: otherStudent.id!,
            sectionId: second.id,
            enrollmentType: 'REGULAR',
            status: 'ENROLLED',
            registrationOrigin: RegistrationOrigin.initial,
            registeredAt: now,
            gradeStatus: 'NOT_ENTERED',
            resultStatus: 'PENDING',
          ),
        );
        await expectLater(
          endpoint.switchSection(
            studentSession,
            registered.enrollmentId,
            second.id,
          ),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'SECTION_FULL',
            ),
          ),
        );
        expect(
          (await endpoint.getMyTimetable(
            studentSession,
            term.id!,
          )).single.section.id,
          first.id,
        );
        await Enrollment.db.updateRow(
          setup,
          seat.copyWith(
            status: 'CANCELLED',
            cancelledAt: now,
          ),
        );
        final switched = await endpoint.switchSection(
          studentSession,
          registered.enrollmentId,
          second.id,
        );
        expect(switched.section.id, second.id);
        expect(
          (await endpoint.getMyTimetable(
            studentSession,
            term.id!,
          )).single.section.id,
          second.id,
        );
        expect(
          (await endpoint.getMyRegistrations(
            studentSession,
            termId: term.id,
          )).length,
          2,
        );
        expect(
          await sectionEndpoint.getRegisteredStudents(
            lecturerSession,
            first.id,
          ),
          isEmpty,
        );
        final cancelled = await endpoint.cancelRegistration(
          studentSession,
          switched.enrollmentId,
        );
        expect(cancelled.isOfficial, isFalse);
        expect(
          await endpoint.getMyTimetable(studentSession, term.id!),
          isEmpty,
        );
      },
    );

    test(
      'registration requires open course and section, deadline and seats',
      () async {
        final fixture = await _studentFixture(setup, course);
        final studentSession = sessionBuilder
            .copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                fixture.authUserId,
                <Scope>{},
              ),
            )
            .build();
        final endpoint = StudentEndpoint();
        final section = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(
            course,
            term,
            lecturer,
            'CS101-GATE',
            capacity: 1,
            reserved: 0,
          ),
        );
        final now = DateTime.now().toUtc();
        term = await AcademicTerm.db.updateRow(
          setup,
          term.copyWith(
            round1SeniorStartAt: now.add(const Duration(days: 2)),
            round1JuniorStartAt: now.add(const Duration(days: 2)),
            round1EndAt: now.add(const Duration(days: 3)),
            round2SeniorStartAt: now.add(const Duration(days: 4)),
            round2JuniorStartAt: now.add(const Duration(days: 4)),
            round2EndAt: now.add(const Duration(days: 5)),
          ),
        );
        await expectLater(
          endpoint.registerSection(studentSession, section.id),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'REGISTRATION_CLOSED',
            ),
          ),
        );
        term = await AcademicTerm.db.updateRow(
          setup,
          term.copyWith(
            round1SeniorStartAt: now.subtract(const Duration(days: 1)),
            round1JuniorStartAt: now.subtract(const Duration(days: 1)),
            round1EndAt: now.add(const Duration(days: 1)),
          ),
        );
        await expectLater(
          endpoint.registerSection(studentSession, section.id),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'SECTION_NOT_OPEN',
            ),
          ),
        );
        await sectionEndpoint.openSection(adminSession, section.id);
        await Course.db.updateRow(setup, course.copyWith(isActive: false));
        await expectLater(
          endpoint.registerSection(studentSession, section.id),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'COURSE_NOT_OPEN',
            ),
          ),
        );
        await Course.db.updateRow(setup, course.copyWith(isActive: true));
        await Enrollment.db.insertRow(
          setup,
          Enrollment(
            studentId: fixture.student.id!,
            sectionId: section.id,
            enrollmentType: 'REGULAR',
            status: 'ENROLLED',
            registrationOrigin: RegistrationOrigin.initial,
            registeredAt: now,
            gradeStatus: 'NOT_ENTERED',
            resultStatus: 'PENDING',
          ),
        );
        final otherAccount = await _account(
          setup,
          'student-seat',
          AccountRole.student,
        );
        final otherStudent = await Student.db.insertRow(
          setup,
          Student(
            userAccountId: otherAccount.id!,
            studentCode: 'SV-SEAT',
            curriculumVersionId: fixture.version.id!,
            academicStatus: 'STUDYING',
          ),
        );
        final otherSession = sessionBuilder
            .copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                'student-seat',
                <Scope>{},
              ),
            )
            .build();
        expect(otherStudent.id, isNotNull);
        await expectLater(
          endpoint.registerSection(otherSession, section.id),
          throwsA(
            isA<AppException>().having((e) => e.code, 'code', 'SECTION_FULL'),
          ),
        );
      },
    );
    test(
      'registration rejects unmet prerequisites and schedule overlap',
      () async {
        final fixture = await _studentFixture(setup, course);
        final now = DateTime.now().toUtc();
        term = await AcademicTerm.db.updateRow(
          setup,
          term.copyWith(
            round1SeniorStartAt: now.subtract(const Duration(days: 1)),
            round1JuniorStartAt: now.subtract(const Duration(days: 1)),
            round1EndAt: now.add(const Duration(days: 1)),
          ),
        );
        final candidate = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-CHECK'),
        );
        await sectionEndpoint.openSection(adminSession, candidate.id);
        final prerequisiteCourse = await Course.db.insertRow(
          setup,
          Course(
            code: 'CS090',
            name: 'Nhập môn',
            credits: 2,
            isActive: true,
          ),
        );
        await Prerequisite.db.insertRow(
          setup,
          Prerequisite(
            courseId: course.id!,
            prerequisiteCourseId: prerequisiteCourse.id!,
          ),
        );
        final studentSession = sessionBuilder
            .copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                fixture.authUserId,
                <Scope>{},
              ),
            )
            .build();
        final endpoint = StudentEndpoint();
        await expectLater(
          endpoint.registerSection(studentSession, candidate.id),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'PREREQUISITE_NOT_MET',
            ),
          ),
        );
        final completed = await CourseSection.db.insertRow(
          setup,
          CourseSection(
            courseId: prerequisiteCourse.id!,
            termId: term.id!,
            teachingPhase: 1,
            lecturerId: lecturer.id!,
            sectionCode: 'CS090-OLD',
            capacity: 30,
            status: 'COMPLETED',
            createdAt: now,
          ),
        );
        await Enrollment.db.insertRow(
          setup,
          Enrollment(
            studentId: fixture.student.id!,
            sectionId: completed.id!,
            enrollmentType: 'REGULAR',
            status: 'COMPLETED',
            registrationOrigin: RegistrationOrigin.initial,
            registeredAt: now.subtract(const Duration(days: 30)),
            gradeStatus: 'PUBLISHED',
            resultStatus: 'PASSED',
            publishedAt: now.subtract(const Duration(days: 2)),
          ),
        );
        final otherCourse = await Course.db.insertRow(
          setup,
          Course(
            code: 'CS102',
            name: 'Môn khác',
            credits: 3,
            isActive: true,
          ),
        );
        final conflict = await CourseSection.db.insertRow(
          setup,
          CourseSection(
            courseId: otherCourse.id!,
            termId: term.id!,
            teachingPhase: 1,
            lecturerId: lecturer.id!,
            sectionCode: 'CS102-CONFLICT',
            capacity: 30,
            status: 'OPEN',
            createdAt: now,
          ),
        );
        await TimetableSlot.db.insertRow(
          setup,
          TimetableSlot(
            courseSectionId: conflict.id!,
            dayOfWeek: 2,
            startPeriod: 3,
            endPeriod: 5,
            room: 'B101',
          ),
        );
        final active = await Enrollment.db.insertRow(
          setup,
          Enrollment(
            studentId: fixture.student.id!,
            sectionId: conflict.id!,
            enrollmentType: 'REGULAR',
            status: 'ENROLLED',
            registrationOrigin: RegistrationOrigin.initial,
            registeredAt: now,
            gradeStatus: 'NOT_ENTERED',
            resultStatus: 'PENDING',
          ),
        );
        await expectLater(
          endpoint.registerSection(studentSession, candidate.id),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'TIMETABLE_CONFLICT',
            ),
          ),
        );
        await Enrollment.db.updateRow(
          setup,
          active.copyWith(
            status: 'CANCELLED',
            cancelledAt: now,
          ),
        );
        expect(
          (await endpoint.registerSection(
            studentSession,
            candidate.id,
          )).isOfficial,
          isTrue,
        );
      },
    );

    test(
      'progress uses published results and curriculum credit snapshots',
      () async {
        final fixture = await _studentFixture(setup, course);
        final section = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'PROGRESS-01'),
        );
        // Sửa danh mục môn không được làm đổi tín chỉ đã chốt trong CTĐT.
        await Course.db.updateRow(setup, course.copyWith(credits: 4));
        var progress = (await AcademicProgressService.getProgress(
          setup,
          fixture.student,
        ))!;
        expect(progress.courses.single.status, 'NOT_STARTED');
        // F22: tong = tin chi toi thieu cua phien ban CTDT (fixture: 120).
        expect(progress.totalCredits, 120);
        expect(progress.earnedCredits, 0);
        expect(progress.remainingCredits, 120);

        var enrollment = await Enrollment.db.insertRow(
          setup,
          Enrollment(
            studentId: fixture.student.id!,
            sectionId: section.id,
            enrollmentType: 'REGULAR',
            status: 'ENROLLED',
            registrationOrigin: RegistrationOrigin.initial,
            registeredAt: DateTime.now().toUtc(),
            gradeStatus: 'NOT_ENTERED',
            resultStatus: 'PENDING',
          ),
        );
        progress = (await AcademicProgressService.getProgress(
          setup,
          fixture.student,
        ))!;
        expect(progress.courses.single.status, 'IN_PROGRESS');
        expect(progress.courses.single.statusDetail, 'CURRENTLY_ENROLLED');

        enrollment = await Enrollment.db.updateRow(
          setup,
          enrollment.copyWith(status: 'COMPLETED', gradeStatus: 'DRAFT'),
        );
        progress = (await AcademicProgressService.getProgress(
          setup,
          fixture.student,
        ))!;
        expect(progress.courses.single.statusDetail, 'PENDING_GRADE');
        expect(progress.courses.single.scoreStatus, 'NOT_PUBLISHED');

        enrollment = await Enrollment.db.updateRow(
          setup,
          enrollment.copyWith(
            gradeStatus: 'PUBLISHED',
            resultStatus: 'PASSED',
            score: 8,
          ),
        );
        progress = (await AcademicProgressService.getProgress(
          setup,
          fixture.student,
        ))!;
        expect(progress.courses.single.status, 'IN_PROGRESS');
        expect(progress.earnedCredits, 0);

        enrollment = await Enrollment.db.updateRow(
          setup,
          enrollment.copyWith(publishedAt: DateTime.now().toUtc()),
        );
        progress = (await AcademicProgressService.getProgress(
          setup,
          fixture.student,
        ))!;
        expect(progress.courses.single.status, 'PASSED');
        expect(progress.courses.single.score, 8);
        expect(progress.courses.single.scoreStatus, 'AVAILABLE');
        expect(progress.earnedCredits, 3);
        expect(
          progress.remainingCredits,
          117,
        ); // 120 - 3 tin chi chot trong CTDT

        final failedAttempt = await Enrollment.db.insertRow(
          setup,
          Enrollment(
            studentId: fixture.student.id!,
            sectionId: section.id,
            enrollmentType: 'REGULAR',
            status: 'COMPLETED',
            registrationOrigin: RegistrationOrigin.initial,
            registeredAt: DateTime.now().toUtc(),
            gradeStatus: 'PUBLISHED',
            resultStatus: 'FAILED',
            score: 4,
            publishedAt: DateTime.now().toUtc(),
          ),
        );
        progress = (await AcademicProgressService.getProgress(
          setup,
          fixture.student,
        ))!;
        expect(progress.courses.single.status, 'PASSED');
        expect(progress.courses.single.score, 4);
        expect(progress.courses.single.scoreStatus, 'AVAILABLE');
        expect(progress.earnedCredits, 3);

        await Enrollment.db.updateRow(
          setup,
          enrollment.copyWith(status: 'CANCELLED'),
        );
        progress = (await AcademicProgressService.getProgress(
          setup,
          fixture.student,
        ))!;
        expect(progress.courses.single.status, 'FAILED');
        expect(progress.courses.single.score, 4);
        expect(progress.earnedCredits, 0);

        await Enrollment.db.updateRow(
          setup,
          failedAttempt.copyWith(status: 'SECTION_CANCELLED'),
        );
        progress = (await AcademicProgressService.getProgress(
          setup,
          fixture.student,
        ))!;
        expect(progress.courses.single.status, 'NOT_STARTED');
        expect(progress.courses.single.scoreStatus, 'NO_DATA');

        final item = (await CurriculumItem.db.findFirstRow(
          setup,
          where: (t) => t.curriculumVersionId.equals(fixture.version.id!),
        ))!;
        await CurriculumItem.db.updateRow(
          setup,
          item.copyWith(isRequired: false),
        );
        progress = (await AcademicProgressService.getProgress(
          setup,
          fixture.student,
        ))!;
        // F22: tong tin chi lay tu phien ban CTDT (fixture: 120) ke ca khi
        // co mon tu chon; chua dat mon nao nen con thieu ca 120.
        expect(progress.creditStatus, 'CONFIRMED');
        expect(progress.totalCredits, 120);
        expect(progress.earnedCredits, 0);
        expect(progress.remainingCredits, 120);
      },
    );

    test('registration enforces the absolute 28 credit limit', () async {
      final fixture = await _studentFixture(setup, course);
      final now = DateTime.now().toUtc();
      term = await AcademicTerm.db.updateRow(
        setup,
        term.copyWith(
          maxCreditsPerTerm: 40,
          round1SeniorStartAt: now.subtract(const Duration(days: 1)),
          round1JuniorStartAt: now.subtract(const Duration(days: 1)),
          round1EndAt: now.add(const Duration(days: 1)),
        ),
      );
      final candidate = await sectionEndpoint.createSection(
        adminSession,
        _sectionInput(course, term, lecturer, 'CS101-LIMIT'),
      );
      await sectionEndpoint.openSection(adminSession, candidate.id);
      for (var i = 0; i < 3; i++) {
        final extra = await Course.db.insertRow(
          setup,
          Course(
            code: 'EXTRA-$i',
            name: 'Môn $i',
            credits: i == 2 ? 2 : 12,
            isActive: true,
          ),
        );
        final section = await CourseSection.db.insertRow(
          setup,
          CourseSection(
            courseId: extra.id!,
            termId: term.id!,
            teachingPhase: 1,
            lecturerId: lecturer.id!,
            sectionCode: 'EXTRA-SECTION-$i',
            capacity: 30,
            status: 'OPEN',
            createdAt: now,
          ),
        );
        await Enrollment.db.insertRow(
          setup,
          Enrollment(
            studentId: fixture.student.id!,
            sectionId: section.id!,
            enrollmentType: 'REGULAR',
            status: 'ENROLLED',
            registrationOrigin: RegistrationOrigin.initial,
            registeredAt: now,
            gradeStatus: 'NOT_ENTERED',
            resultStatus: 'PENDING',
          ),
        );
      }
      final studentSession = sessionBuilder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              fixture.authUserId,
              <Scope>{},
            ),
          )
          .build();
      await expectLater(
        StudentEndpoint().registerSection(studentSession, candidate.id),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            'CREDIT_LIMIT_EXCEEDED',
          ),
        ),
      );
    });
    test(
      'recommends only registerable sections and removes enrolled courses',
      () async {
        final fixture = await _studentFixture(setup, course);
        final now = DateTime.now().toUtc();
        term = await AcademicTerm.db.updateRow(
          setup,
          term.copyWith(
            round1SeniorStartAt: now.subtract(const Duration(days: 1)),
            round1JuniorStartAt: now.subtract(const Duration(days: 1)),
            round1EndAt: now.add(const Duration(days: 1)),
          ),
        );
        final requiredSection = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-SUGGEST'),
        );
        final fullSection = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(
            course,
            term,
            lecturer,
            'CS101-FULL-SUGGEST',
            day: 3,
            capacity: 1,
            reserved: 0,
          ),
        );
        await sectionEndpoint.openSection(adminSession, requiredSection.id);
        await sectionEndpoint.openSection(adminSession, fullSection.id);
        final otherAccount = await _account(
          setup,
          'student-suggest-seat',
          AccountRole.student,
        );
        final otherStudent = await Student.db.insertRow(
          setup,
          Student(
            userAccountId: otherAccount.id!,
            studentCode: 'SV-SUGGEST-SEAT',
            curriculumVersionId: fixture.version.id!,
            academicStatus: 'STUDYING',
          ),
        );
        await Enrollment.db.insertRow(
          setup,
          Enrollment(
            studentId: otherStudent.id!,
            sectionId: fullSection.id,
            enrollmentType: 'REGULAR',
            status: 'ENROLLED',
            registrationOrigin: RegistrationOrigin.initial,
            registeredAt: now,
            gradeStatus: 'NOT_ENTERED',
            resultStatus: 'PENDING',
          ),
        );
        final elective = await Course.db.insertRow(
          setup,
          Course(
            code: 'CS103',
            name: 'Môn tự chọn',
            credits: 2,
            isActive: true,
          ),
        );
        await CurriculumItem.db.insertRow(
          setup,
          CurriculumItem(
            curriculumVersionId: fixture.version.id!,
            courseId: elective.id!,
            semester: 1,
            isRequired: false,
            credits: 2,
          ),
        );
        await termEndpoint.saveTermCourses(adminSession, term.id!, [
          course.id!,
          elective.id!,
        ]);
        final electiveSection = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(
            elective,
            term,
            lecturer,
            'CS103-SUGGEST',
            day: 4,
          ),
        );
        await sectionEndpoint.openSection(adminSession, electiveSection.id);
        final studentSession = sessionBuilder
            .copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                fixture.authUserId,
                <Scope>{},
              ),
            )
            .build();
        final endpoint = StudentEndpoint();
        final suggestions = await endpoint.getRegistrationRecommendations(
          studentSession,
          term.id!,
        );
        expect(suggestions.map((e) => e.courseId).toList(), [
          course.id,
          elective.id,
        ]);
        expect(suggestions.first.reasonCode, 'REQUIRED_CURRICULUM');
        expect(suggestions.first.sections.single.id, requiredSection.id);
        await endpoint.registerSection(studentSession, requiredSection.id);
        final after = await endpoint.getRegistrationRecommendations(
          studentSession,
          term.id!,
        );
        expect(after.map((e) => e.courseId).toList(), [elective.id]);
      },
    );
    test(
      'lecturer imports 3 grade columns and self-extends 3 days once',
      () async {
        final fixture = await _studentFixture(setup, course);
        final section = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-GRADES'),
        );
        final enrollment = await Enrollment.db.insertRow(
          setup,
          Enrollment(
            studentId: fixture.student.id!,
            sectionId: section.id,
            enrollmentType: 'REGULAR',
            status: 'ENROLLED',
            registrationOrigin: RegistrationOrigin.initial,
            registeredAt: DateTime.now().toUtc(),
            gradeStatus: 'NOT_ENTERED',
            resultStatus: 'PENDING',
          ),
        );
        final lecturerSession = sessionBuilder
            .copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                'lecturer-course-section',
                <Scope>{},
              ),
            )
            .build();
        final now = DateTime.now().toUtc();
        await sectionEndpoint.setGradeEntryWindow(
          adminSession,
          section.id,
          now.subtract(const Duration(days: 2)),
          now.subtract(const Duration(days: 1)),
        );
        final bytes = await sectionEndpoint.downloadGradeTemplate(
          lecturerSession,
          section.id,
        );
        final excel = Excel.decodeBytes(bytes);
        excel['Grades']
          ..updateCell(CellIndex.indexByString('C2'), DoubleCellValue(8))
          ..updateCell(CellIndex.indexByString('D2'), DoubleCellValue(9))
          ..updateCell(CellIndex.indexByString('E2'), DoubleCellValue(8.5));
        final filled = excel.encode()!;
        final preview = await sectionEndpoint.validateGradeFile(
          lecturerSession,
          section.id,
          filled,
        );
        expect(preview.isValid, isTrue);
        expect(preview.rows.single.totalScore, 8.5);
        await expectLater(
          sectionEndpoint.uploadGrades(lecturerSession, section.id, filled),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'GRADE_WINDOW_CLOSED',
            ),
          ),
        );
        expect(
          (await sectionEndpoint.getGradeWindowStatus(
            lecturerSession,
            section.id,
          )).canExtend,
          isTrue,
        );
        await sectionEndpoint.requestGradeExtension(
          lecturerSession,
          section.id,
        );
        final status = await sectionEndpoint.getGradeWindowStatus(
          adminSession,
          section.id,
        );
        expect(status.state, 'extension');
        expect(
          status.extensionEndAt!.isAfter(now.add(const Duration(days: 2))),
          isTrue,
        );
        // Chi duoc gia han mot lan.
        await expectLater(
          sectionEndpoint.requestGradeExtension(lecturerSession, section.id),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'EXTENSION_UNAVAILABLE',
            ),
          ),
        );
        final invalidExcel = Excel.decodeBytes(bytes);
        invalidExcel['Grades'].updateCell(
          CellIndex.indexByString('C2'),
          DoubleCellValue(11),
        );
        await expectLater(
          sectionEndpoint.uploadGrades(
            lecturerSession,
            section.id,
            invalidExcel.encode()!,
          ),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'INVALID_GRADE_FILE',
            ),
          ),
        );
        expect(
          (await Enrollment.db.findById(setup, enrollment.id!))!.score,
          isNull,
        );
        expect(
          await sectionEndpoint.uploadGrades(
            lecturerSession,
            section.id,
            filled,
          ),
          1,
        );
        // F19: file chi luu tam; khoa diem moi cong bo.
        final draft = (await Enrollment.db.findById(setup, enrollment.id!))!;
        expect((draft.score, draft.draftScore), (null, 8.5));
        expect((draft.gradeStatus, draft.status), ('DRAFT', 'ENROLLED'));
        expect(
          await sectionEndpoint.lockGrades(lecturerSession, section.id),
          1,
        );
        final saved = await Enrollment.db.findById(setup, enrollment.id!);
        expect(saved!.score, 8.5);
        expect(saved.draftScore, isNull);
        expect(saved.gradeStatus, 'PUBLISHED');
        expect(saved.status, 'COMPLETED');
        expect(saved.resultStatus, 'PASSED');
        expect(saved.publishedAt, saved.submittedAt);
        expect(saved.processScore, 8);
        expect(saved.finalExamScore, 9);
        expect(saved.enteredByLecturerId, lecturer.id);
        final studentSession = sessionBuilder
            .copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                fixture.authUserId,
                <Scope>{},
              ),
            )
            .build();
        final progress = (await AcademicEndpoint().getMyProgress(
          studentSession,
        ))!;
        final result = progress.courses.single;
        expect(result.processScore, 8);
        expect(result.finalExamScore, 9);
        expect(result.totalScore, 8.5);
        expect(result.gradeStatus, 'PUBLISHED');
        expect(result.submittedAt, saved.submittedAt);
        expect(result.score, 8.5);
        expect(result.status, 'PASSED');
        expect(progress.gpa, 8.5);
        expect(progress.gpa4, 3.7);
        expect(progress.earnedCredits, 3);
        final history = await sectionEndpoint.getGradeHistory(
          adminSession,
          section.id,
        );
        expect(history.map((e) => e.action).toSet(), {
          'WINDOW_SET',
          'EXTENSION_ACTIVATED',
          'GRADES_UPLOADED',
          'GRADES_LOCKED',
        });
      },
    );

    test(
      'F19/F21: one upload saved as draft, edited in the app, then locked',
      () async {
        final passing = await _studentFixture(setup, course);
        final failing = await _studentFixture(setup, course, required: false);
        final section = await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturer, 'CS101-PUBLISH'),
        );
        final enrollmentIds = <int>[];
        for (final student in [passing.student, failing.student]) {
          final e = await Enrollment.db.insertRow(
            setup,
            Enrollment(
              studentId: student.id!,
              sectionId: section.id,
              enrollmentType: 'REGULAR',
              status: 'ENROLLED',
              registrationOrigin: RegistrationOrigin.initial,
              registeredAt: DateTime.now().toUtc(),
              gradeStatus: 'NOT_ENTERED',
              resultStatus: 'PENDING',
            ),
          );
          enrollmentIds.add(e.id!);
        }
        Session sessionOf(String authId) => sessionBuilder
            .copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                authId,
                <Scope>{},
              ),
            )
            .build();
        final lecturerSession = sessionOf('lecturer-course-section');
        final studentSession = sessionOf(passing.authUserId);
        Matcher fails(String code) => throwsA(
          isA<AppException>().having((e) => e.code, 'code', code),
        );

        // Sinh vien khong duoc xem bang diem cua lop.
        await expectLater(
          sectionEndpoint.getSectionGrades(studentSession, section.id),
          fails('FORBIDDEN'),
        );
        var sheet = await sectionEndpoint.getSectionGrades(
          lecturerSession,
          section.id,
        );
        expect(sheet.gradeState, 'NOT_ENTERED');
        expect(sheet.publishedAt, isNull);
        expect(sheet.rows.map((r) => r.studentCode).toList(), [
          'SV-elective',
          'SV-required',
        ]);
        expect(sheet.rows.every((r) => r.letterGrade == null), isTrue);
        expect(sheet.rows.every((r) => r.gradePoint4 == null), isTrue);

        final now = DateTime.now().toUtc();
        await sectionEndpoint.setGradeEntryWindow(
          adminSession,
          section.id,
          now.subtract(const Duration(days: 1)),
          now.add(const Duration(days: 1)),
        );
        Future<List<int>> fileWith(Map<String, double> totals) async {
          final excel = Excel.decodeBytes(
            await sectionEndpoint.downloadGradeTemplate(
              lecturerSession,
              section.id,
            ),
          );
          final grades = excel['Grades'];
          for (var row = 1; row < grades.maxRows; row++) {
            final cell = grades
                .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
                .value;
            final code = cell is TextCellValue ? cell.value.toString() : '';
            for (var col = 2; col <= 4; col++) {
              grades.updateCell(
                CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row),
                DoubleCellValue(totals[code]!),
              );
            }
          }
          return excel.encode()!;
        }

        Future<Map<String, Enrollment>> stored() async => {
          for (final e in await Enrollment.db.find(
            setup,
            where: (t) => t.id.inSet(enrollmentIds.toSet()),
          ))
            e.studentId == passing.student.id ? 'pass' : 'fail': e,
        };
        Future<GradeWindowStatusDto> window([Session? session]) =>
            sectionEndpoint.getGradeWindowStatus(
              session ?? lecturerSession,
              section.id,
            );
        GradeDraftInput edit(int index, double? p, double? f, double? t) =>
            GradeDraftInput(
              enrollmentId: enrollmentIds[index],
              processScore: p,
              finalExamScore: f,
              totalScore: t,
            );

        // Chua du diem thi chua khoa duoc.
        await expectLater(
          sectionEndpoint.lockGrades(lecturerSession, section.id),
          throwsA(
            isA<AppException>()
                .having((e) => e.code, 'code', 'GRADES_INCOMPLETE')
                .having((e) => e.message, 'message', contains('SV-elective')),
          ),
        );
        expect((await window()).canUpload, isTrue);

        // Tai file len: chi luu tam, chi giang vien thay.
        final file = await fileWith({'SV-required': 8, 'SV-elective': 3});
        expect(
          await sectionEndpoint.uploadGrades(lecturerSession, section.id, file),
          2,
        );
        await expectLater(
          sectionEndpoint.uploadGrades(lecturerSession, section.id, file),
          fails('GRADE_FILE_ALREADY_UPLOADED'),
        );
        var saved = await stored();
        expect(saved.values.map((e) => e.status).toSet(), {'ENROLLED'});
        expect(saved.values.map((e) => e.gradeStatus).toSet(), {'DRAFT'});
        expect(saved.values.every((e) => e.score == null), isTrue);
        sheet = await sectionEndpoint.getSectionGrades(
          lecturerSession,
          section.id,
        );
        expect((sheet.gradeState, sheet.hasDraft), ('DRAFT', true));
        expect(
          {for (final r in sheet.rows) r.studentCode: r.draftScore},
          {'SV-required': 8.0, 'SV-elective': 3.0},
        );
        expect(sheet.rows.every((r) => r.score == null), isTrue);
        final adminSheet = await sectionEndpoint.getSectionGrades(
          adminSession,
          section.id,
        );
        expect((adminSheet.gradeState, adminSheet.hasDraft), ('DRAFT', true));
        expect(adminSheet.rows.every((r) => r.draftScore == null), isTrue);
        final hidden = (await AcademicEndpoint().getMyProgress(
          studentSession,
        ))!;
        expect(hidden.gpa, isNull);
        expect(hidden.earnedCredits, 0);
        expect(hidden.courses.single.totalScore, isNull);
        expect(hidden.courses.single.status, 'IN_PROGRESS');

        // Tai file mot lan thoi; van sua duoc tren ung dung.
        var state = await window();
        expect(state.state, 'open');
        expect((state.canUpload, state.canEdit), (false, true));
        expect(state.fileUploadedAt, isNotNull);

        // Sua tren ung dung: sai thi khong luu gi, thieu cot van luu tam duoc.
        for (final (rows, message) in [
          ([edit(0, 11, 8, 8)], 'Quá trình'),
          ([edit(0, 8, -1, 8)], 'Cuối kỳ'),
          ([edit(0, 8, 9, 5)], 'nằm giữa'),
          ([edit(0, 9, 9, 9), edit(1, double.nan, 4, 4)], 'SV-elective'),
        ]) {
          await expectLater(
            sectionEndpoint.saveGradeDrafts(lecturerSession, section.id, rows),
            throwsA(
              isA<AppException>()
                  .having((e) => e.code, 'code', 'INVALID_GRADE_DRAFT')
                  .having((e) => e.message, 'message', contains(message)),
            ),
          );
        }
        expect((await stored())['pass']!.draftScore, 8);
        await expectLater(
          sectionEndpoint.saveGradeDrafts(studentSession, section.id, []),
          fails('FORBIDDEN'),
        );
        sheet = await sectionEndpoint.saveGradeDrafts(
          lecturerSession,
          section.id,
          [edit(0, 8, 9, 8.5), edit(1, 3, null, null)],
        );
        expect(
          {for (final r in sheet.rows) r.studentCode: r.draftScore},
          {'SV-required': 8.5, 'SV-elective': null},
        );
        await expectLater(
          sectionEndpoint.lockGrades(lecturerSession, section.id),
          fails('GRADES_INCOMPLETE'),
        );
        await sectionEndpoint.saveGradeDrafts(lecturerSession, section.id, [
          edit(1, 3, 3, 3),
        ]);

        // Luu chinh thuc: cong bo diem va khoa lop.
        await expectLater(
          sectionEndpoint.lockGrades(adminSession, section.id),
          fails('FORBIDDEN'),
        );
        expect(
          await sectionEndpoint.lockGrades(lecturerSession, section.id),
          2,
        );
        saved = await stored();
        expect(saved.values.map((e) => e.status).toSet(), {'COMPLETED'});
        expect(saved.values.map((e) => e.gradeStatus).toSet(), {'PUBLISHED'});
        expect(saved.values.every((e) => e.publishedAt != null), isTrue);
        expect(saved.values.every((e) => e.draftScore == null), isTrue);
        expect(
          (saved['pass']!.resultStatus, saved['fail']!.resultStatus),
          ('PASSED', 'FAILED'),
        );
        sheet = await sectionEndpoint.getSectionGrades(
          adminSession,
          section.id,
        );
        expect((sheet.gradeState, sheet.hasDraft), ('PUBLISHED', false));
        expect(sheet.publishedAt, isNotNull);
        expect(sheet.courseCode, 'CS101');
        expect(
          {for (final r in sheet.rows) r.studentCode: r.score},
          {'SV-required': 8.5, 'SV-elective': 3.0},
        );
        expect(
          {for (final r in sheet.rows) r.studentCode: r.letterGrade},
          {'SV-required': 'A', 'SV-elective': 'F'},
        );
        expect(
          {for (final r in sheet.rows) r.studentCode: r.gradePoint4},
          {'SV-required': 3.7, 'SV-elective': 0.0},
        );

        // Sinh vien thay ket qua chinh thuc ngay.
        final own = (await AcademicEndpoint().getMyProgress(studentSession))!;
        expect(own.earnedCredits, 3);
        // Admin xem bang diem cua sinh vien theo MSSV.
        final viewed = (await AcademicEndpoint().getStudentProgress(
          adminSession,
          'SV-required',
        ))!;
        expect(viewed.earnedCredits, 3);
        expect(viewed.courses.single.totalScore, 8.5);
        await expectLater(
          AcademicEndpoint().getStudentProgress(lecturerSession, 'SV-required'),
          fails('FORBIDDEN'),
        );
        await expectLater(
          AcademicEndpoint().getStudentProgress(adminSession, 'SV-none'),
          fails('STUDENT_NOT_FOUND'),
        );

        // Da khoa: con trong han cung khong sua, tai hay khoa lai duoc.
        state = await window();
        expect(state.state, 'locked');
        expect(state.lockedAt, isNotNull);
        expect(
          (state.canUpload, state.canEdit, state.canExtend),
          (false, false, true),
        );
        for (final call in [
          () => sectionEndpoint.uploadGrades(lecturerSession, section.id, file),
          () => sectionEndpoint.saveGradeDrafts(lecturerSession, section.id, [
            edit(0, 1, 1, 1),
          ]),
          () => sectionEndpoint.lockGrades(lecturerSession, section.id),
        ]) {
          await expectLater(call(), fails('GRADES_LOCKED'));
        }
        await expectLater(
          sectionEndpoint.setGradeEntryWindow(
            adminSession,
            section.id,
            now,
            now.add(const Duration(days: 9)),
          ),
          fails('GRADE_WINDOW_LOCKED'),
        );

        // Gia han mo khoa: diem chinh thuc giu nguyen toi khi khoa lai.
        await sectionEndpoint.requestGradeExtension(
          lecturerSession,
          section.id,
        );
        state = await window();
        expect(state.state, 'extension');
        expect((state.canUpload, state.canEdit), (false, true));
        expect(state.lockedAt, isNull);
        expect(
          state.extensionEndAt!.isAfter(now.add(const Duration(days: 2))),
          isTrue,
        );
        sheet = await sectionEndpoint.saveGradeDrafts(
          lecturerSession,
          section.id,
          [edit(0, 8, 9, 8.5), edit(1, 6, 6, 6)],
        );
        // Dong nhap lai dung diem cu thi khong can luu tam.
        expect(
          {for (final r in sheet.rows) r.studentCode: r.draftScore},
          {'SV-required': null, 'SV-elective': 6.0},
        );
        expect(sheet.gradeState, 'PUBLISHED');
        expect((await stored())['fail']!.score, 3);
        final firstPublished = (await stored())['pass']!.publishedAt;
        expect(
          await sectionEndpoint.lockGrades(lecturerSession, section.id),
          2,
        );
        saved = await stored();
        expect(saved['fail']!.score, 6);
        expect(saved['fail']!.resultStatus, 'PASSED');
        expect(saved['pass']!.publishedAt, firstPublished);

        // Het luot gia han: chi Admin mo lai duoc.
        state = await window();
        expect((state.state, state.canExtend), ('locked', false));
        await expectLater(
          sectionEndpoint.requestGradeExtension(lecturerSession, section.id),
          fails('EXTENSION_UNAVAILABLE'),
        );
        final denied = await sectionEndpoint.decideGradeReopen(
          adminSession,
          section.id,
          false,
          'Không đủ căn cứ',
          null,
          null,
        );
        expect(denied.state, 'locked');
        final reopened = await sectionEndpoint.decideGradeReopen(
          adminSession,
          section.id,
          true,
          'Phúc khảo',
          now.subtract(const Duration(hours: 1)),
          now.add(const Duration(days: 1)),
        );
        expect(reopened.state, 'reopened');
        expect((reopened.canUpload, reopened.canEdit), (false, true));

        // Sua thong tin lop khong lam mat dau vet tai file va khoa diem.
        await sectionEndpoint.lockGrades(lecturerSession, section.id);
        await sectionEndpoint.updateSection(
          adminSession,
          _sectionInput(
            course,
            term,
            lecturer,
            'CS101-PUBLISH',
            capacity: 31,
          ).copyWith(id: section.id),
        );
        state = await window(adminSession);
        expect(state.state, 'locked');
        expect(state.fileUploadedAt, isNotNull);

        final history = await sectionEndpoint.getGradeHistory(
          adminSession,
          section.id,
        );
        int count(String action) =>
            history.where((e) => e.action == action).length;
        expect(count('GRADES_UPLOADED'), 1);
        expect(count('GRADES_SAVED'), 3);
        expect(count('GRADES_LOCKED'), 3);
        expect(
          history.any(
            (e) => e.details?.contains('SV-elective: 3.0 → 6.0') ?? false,
          ),
          isTrue,
        );
        Future<int> audits(String action) =>
            AuditLog.db.count(setup, where: (t) => t.action.equals(action));
        expect(await audits(AuditService.gradesUploaded), 1);
        expect(await audits(AuditService.gradesLocked), 3);
      },
    );
  });
}

/// Cac hoc ky khong duoc trung thoi gian: hoc ky thu hai dung [year] khac.
AcademicTermInput _termInput({int year = 2026}) => AcademicTermInput(
  academicYear: '$year-${year + 1}',
  termName: 'HK1',
  status: 'PLANNED',
  maxCreditsPerTerm: 28,
  startAt: DateTime.utc(year, 9, 1),
  endAt: DateTime.utc(year + 1, 1, 31),
  phase1StartAt: DateTime.utc(year, 9, 1),
  phase1EndAt: DateTime.utc(year, 10, 31),
  phase2StartAt: DateTime.utc(year, 11, 1),
  phase2EndAt: DateTime.utc(year + 1, 1, 31),
  round1SeniorStartAt: DateTime.utc(year, 8, 1),
  round1JuniorStartAt: DateTime.utc(year, 8, 1),
  round1EndAt: DateTime.utc(year, 8, 15),
  round2SeniorStartAt: DateTime.utc(year, 8, 16),
  round2JuniorStartAt: DateTime.utc(year, 8, 16),
  round2EndAt: DateTime.utc(year, 8, 31),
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
    TimetableSlotDto(
      dayOfWeek: day,
      startPeriod: start,
      endPeriod: start + 2,
      room: 'A101',
    ),
  ],
);

Future<void> _markOpen(Session session, int sectionId) async {
  final row = await CourseSection.db.findById(session, sectionId);
  await CourseSection.db.updateRow(session, row!.copyWith(status: 'OPEN'));
}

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
      academicStatus: 'STUDYING',
      admissionYear: 2026,
    ),
  );
  return (version: version, student: student, authUserId: authUserId);
}
