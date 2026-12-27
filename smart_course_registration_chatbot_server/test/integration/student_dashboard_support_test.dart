import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/academic_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_section_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/curriculum_admin_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/student_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Student dashboard support APIs', (builder, _) {
    late Session session;
    late DateTime now;
    late String suffix;

    Future<UserAccount> account(String code, AccountRole role) =>
        UserAccount.db.insertRow(
          session,
          UserAccount(
            authUserId: '$code-$suffix',
            schoolEmail: '$code-$suffix@example.edu',
            role: role,
            status: AccountStatus.active,
            createdAt: now,
            updatedAt: now,
          ),
        );
    Session asUser(String code) => builder
        .copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            '$code-$suffix',
            <Scope>{},
          ),
        )
        .build();
    Matcher appError(String code) =>
        throwsA(isA<AppException>().having((e) => e.code, 'code', code));

    setUp(() async {
      session = builder.build();
      now = DateTime.now().toUtc();
      suffix = now.microsecondsSinceEpoch.toString();
    });

    test('cancelled sections stay readable after the registration window '
        'closes, with the cancel reason and term GPA', () async {
      await account('admin', AccountRole.admin);
      final lecturerAccount = await account('lecturer', AccountRole.lecturer);
      final lecturer = await Lecturer.db.insertRow(
        session,
        Lecturer(
          userAccountId: lecturerAccount.id!,
          lecturerCode: 'GV-$suffix',
          teachingStatus: LecturerStatus.active,
        ),
      );
      final studentAccount = await account('student', AccountRole.student);
      final student = await Student.db.insertRow(
        session,
        Student(
          userAccountId: studentAccount.id!,
          studentCode: 'SV-$suffix',
          academicStatus: 'STUDYING',
          admissionYear: 2025,
        ),
      );
      Future<Course> course(String code, int credits) => Course.db.insertRow(
        session,
        Course(
          code: '$code-$suffix',
          name: code,
          credits: credits,
          isActive: true,
        ),
      );
      final math = await course('MATH', 3);
      final code = await course('CODE', 2);
      final art = await course('ART', 4);
      // Registration window already closed.
      final term = await AcademicTerm.db.insertRow(
        session,
        AcademicTerm(
          academicYear: suffix,
          termName: 'HK1',
          status: 'ACTIVE',
          maxCreditsPerTerm: 28,
          startAt: now.subtract(const Duration(days: 30)),
          endAt: now.add(const Duration(days: 60)),
          round1SeniorStartAt: now.subtract(const Duration(days: 20)),
          round1JuniorStartAt: now.subtract(const Duration(days: 20)),
          round1EndAt: now.subtract(const Duration(days: 10)),
        ),
      );
      Future<CourseSection> section(Course c, String status) =>
          CourseSection.db.insertRow(
            session,
            CourseSection(
              courseId: c.id!,
              termId: term.id!,
              teachingPhase: 1,
              lecturerId: lecturer.id!,
              sectionCode: '${c.code}-01',
              capacity: 40,
              status: status,
              createdAt: now,
            ),
          );
      Future<Enrollment> enroll(
        CourseSection s, {
        double? score,
        String gradeStatus = 'NOT_ENTERED',
        String resultStatus = 'PENDING',
      }) => Enrollment.db.insertRow(
        session,
        Enrollment(
          studentId: student.id!,
          sectionId: s.id!,
          enrollmentType: 'REGULAR',
          status: score == null ? 'ENROLLED' : 'COMPLETED',
          registrationOrigin: RegistrationOrigin.initial,
          registeredAt: now,
          submittedAt: score == null ? null : now,
          score: score,
          gradeStatus: gradeStatus,
          resultStatus: resultStatus,
          publishedAt: gradeStatus == 'PUBLISHED' ? now : null,
        ),
      );
      final mathSection = await section(math, 'OPEN');
      final codeSection = await section(code, 'OPEN');
      final artSection = await section(art, 'OPEN');
      await enroll(
        mathSection,
        score: 8.6,
        gradeStatus: 'PUBLISHED',
        resultStatus: 'PASSED',
      );
      await enroll(
        codeSection,
        score: 6.0,
        gradeStatus: 'FINALIZED',
        resultStatus: 'PASSED',
      );
      final cancelled = await enroll(artSection);

      final sections = CourseSectionEndpoint();
      await expectLater(
        sections.cancelSection(
          asUser('admin'),
          artSection.id!,
          reason: 'x' * 501,
        ),
        appError('INVALID_CANCEL_REASON'),
      );
      final dto = await sections.cancelSection(
        asUser('admin'),
        artSection.id!,
        reason: '  Không đủ sĩ số tối thiểu  ',
      );
      expect(dto.status, 'CANCELLED');
      expect(dto.cancelReason, 'Không đủ sĩ số tối thiểu');

      final students = StudentEndpoint();
      // F17 still requires the open window.
      await expectLater(
        students.getMyRegistrations(asUser('student'), termId: term.id),
        throwsA(isA<AppException>()),
      );
      final rows = await students.getMyCancelledSections(
        asUser('student'),
        termId: term.id,
      );
      expect(rows, hasLength(1));
      expect(rows.single.enrollmentId, cancelled.id);
      expect(rows.single.status, 'SECTION_CANCELLED');
      expect(rows.single.isOfficial, isFalse);
      expect(rows.single.cancelledAt, isNotNull);
      expect(rows.single.cancelReason, 'Không đủ sĩ số tối thiểu');
      expect(rows.single.section.cancelReason, 'Không đủ sĩ số tối thiểu');
      expect(
        await students.getMyCancelledSections(asUser('student')),
        hasLength(1),
      );
      await expectLater(
        students.getMyCancelledSections(asUser('student'), termId: -1),
        appError('TERM_NOT_FOUND'),
      );
      await expectLater(
        students.getMyCancelledSections(asUser('admin')),
        appError('FORBIDDEN'),
      );

      // Only the published 3-credit result counts: 8.6 -> A (3.7).
      final analytics = await AcademicEndpoint().getMyTermAnalytics(
        asUser('student'),
        termId: term.id,
      );
      expect(analytics.results, hasLength(2));
      expect(analytics.termGpa, 8.6);
      expect(analytics.termGpa4, 3.7);
      expect(analytics.termGpaStatus, 'PARTIAL');
      expect(analytics.termClassification, 'Xuất sắc');
      expect(analytics.academicStatus, 'STUDYING');
      expect(analytics.academicStatusLabel, 'Đang học');
    });

    test('admin saves a curriculum draft with optimistic locking', () async {
      await account('admin', AccountRole.admin);
      await account('student', AccountRole.student);
      final course = await Course.db.insertRow(
        session,
        Course(code: 'CT-$suffix', name: 'Course', credits: 3, isActive: true),
      );
      final curriculum = await Curriculum.db.insertRow(
        session,
        Curriculum(
          code: 'CTDT-$suffix',
          name: 'Test',
          majorCode: 'TEST',
          status: 'ACTIVE',
        ),
      );
      final draft = await CurriculumVersion.db.insertRow(
        session,
        CurriculumVersion(
          curriculumId: curriculum.id!,
          versionCode: 'V1',
          effectiveYear: 2026,
          status: 'DRAFT',
        ),
      );
      CurriculumDraftInput input(int revision) => CurriculumDraftInput(
        versionId: draft.id!,
        expectedRevision: revision,
        versionCode: 'V1A',
        effectiveYear: 2026,
        totalCreditsRequired: 120,
        groups: [
          AdminCurriculumGroupDto(
            groupCode: 'CORE',
            groupName: 'Cơ sở',
            groupOrder: 1,
          ),
        ],
        items: [
          AdminCurriculumItemDto(
            courseId: course.id!,
            semester: 1,
            isRequired: true,
            groupCode: 'CORE',
          ),
        ],
      );

      final endpoint = CurriculumAdminEndpoint();
      final saved = await endpoint.saveDraftVersion(asUser('admin'), input(1));
      expect(saved.summary.versionCode, 'V1A');
      expect(saved.summary.revision, 2);
      expect(saved.summary.totalCreditsRequired, 120);
      expect(saved.items.single.courseId, course.id);
      expect(saved.items.single.credits, 3);
      expect(saved.groups.single.groupCode, 'CORE');

      await expectLater(
        endpoint.saveDraftVersion(asUser('admin'), input(1)),
        appError('VERSION_CONFLICT'),
      );
      await expectLater(
        endpoint.saveDraftVersion(asUser('student'), input(2)),
        appError('FORBIDDEN'),
      );
    });
  });
}
