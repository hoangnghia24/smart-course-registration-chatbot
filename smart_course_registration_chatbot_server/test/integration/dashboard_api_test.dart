import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/academic_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/account_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/admin_dashboard_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/lecturer_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Dashboard APIs', (builder, _) {
    test('admin sees aggregates and other roles are rejected', () async {
      final session = builder.build();
      final now = DateTime.now().toUtc();
      final suffix = now.microsecondsSinceEpoch.toString();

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
      final curriculum = await Curriculum.db.insertRow(
        session,
        Curriculum(
          code: 'CT-$suffix',
          name: 'Test',
          majorCode: 'TEST',
          status: 'ACTIVE',
        ),
      );
      final version = await CurriculumVersion.db.insertRow(
        session,
        CurriculumVersion(
          curriculumId: curriculum.id!,
          versionCode: 'V-$suffix',
          effectiveYear: 2026,
          status: 'PUBLISHED',
        ),
      );
      final students = <Student>[];
      for (var i = 0; i < 5; i++) {
        final user = await account('student$i', AccountRole.student);
        students.add(
          await Student.db.insertRow(
            session,
            Student(
              userAccountId: user.id!,
              studentCode: 'SV-$suffix-$i',
              curriculumVersionId: version.id!,
              academicStatus: 'STUDYING',
              admissionYear: 2025,
            ),
          ),
        );
      }
      final course = await Course.db.insertRow(
        session,
        Course(
          code: 'C-$suffix',
          name: 'Course',
          credits: 3,
          isActive: true,
        ),
      );
      final term = await AcademicTerm.db.insertRow(
        session,
        AcademicTerm(
          academicYear: suffix,
          termName: 'HK1',
          status: 'ACTIVE',
          maxCreditsPerTerm: 28,
          startAt: now.subtract(const Duration(days: 1)),
          endAt: now.add(const Duration(days: 90)),
          round1SeniorStartAt: now.subtract(const Duration(hours: 1)),
          round1JuniorStartAt: now.subtract(const Duration(hours: 1)),
          round1EndAt: now.add(const Duration(hours: 1)),
        ),
      );
      Future<CourseSection> section(String code, int capacity, String status) =>
          CourseSection.db.insertRow(
            session,
            CourseSection(
              courseId: course.id!,
              termId: term.id!,
              teachingPhase: 1,
              lecturerId: lecturer.id!,
              sectionCode: '$code-$suffix',
              capacity: capacity,
              status: status,
              createdAt: now,
            ),
          );
      final graded = await section('graded', 10, 'OPEN');
      await section('empty', 0, 'OPEN');
      await section('cancelled', 5, 'CANCELLED');
      await section('draft', 30, 'DRAFT');
      final over = await section('over', 2, 'COMPLETED');
      for (final student in students) {
        await Enrollment.db.insertRow(
          session,
          Enrollment(
            studentId: student.id!,
            sectionId: graded.id!,
            enrollmentType: 'REGULAR',
            status: 'COMPLETED',
            registrationOrigin: RegistrationOrigin.initial,
            registeredAt: now,
            submittedAt: now,
            processScore: 8,
            finalExamScore: 8,
            score: 8,
            gradeStatus: 'PUBLISHED',
            resultStatus: 'PASSED',
            publishedAt: now,
          ),
        );
      }
      for (final student in students.take(3)) {
        await Enrollment.db.insertRow(
          session,
          Enrollment(
            studentId: student.id!,
            sectionId: over.id!,
            enrollmentType: 'REGULAR',
            status: 'ENROLLED',
            registrationOrigin: RegistrationOrigin.initial,
            registeredAt: now,
            gradeStatus: 'NOT_ENTERED',
            resultStatus: 'PENDING',
          ),
        );
      }
      // A canceled enrollment must not affect the class mean or counts.
      await Enrollment.db.insertRow(
        session,
        Enrollment(
          studentId: students.first.id!,
          sectionId: graded.id!,
          enrollmentType: 'REGULAR',
          status: 'CANCELLED',
          registrationOrigin: RegistrationOrigin.initial,
          registeredAt: now,
          score: 0,
          gradeStatus: 'PUBLISHED',
          resultStatus: 'FAILED',
          publishedAt: now,
        ),
      );

      final dashboard = AdminDashboardEndpoint();
      final global = await dashboard.getSummary(asUser('admin'));
      expect(global.termSummary, isNull);
      expect(global.accounts.studentCount, greaterThanOrEqualTo(5));
      final summary = (await dashboard.getSummary(
        asUser('admin'),
        termId: term.id,
      )).termSummary!;
      expect(summary.totalSectionCount, 5);
      expect(summary.sectionCountsByStatus.length, 6);
      expect(
        summary.sectionCountsByStatus
            .firstWhere((s) => s.statusCode == 'CANCELLED')
            .count,
        1,
      );
      expect(summary.officialEnrollmentCount, 8);
      // Lớp đã hủy (5 chỗ) và lớp nháp (30 chỗ) không tính vào sức chứa và phân bố sĩ số.
      expect(summary.totalCapacity, 12);
      expect(summary.fillRatePercent, closeTo(800 / 12, 0.01));
      expect(summary.occupancyDistribution.zeroCapacity, 1);
      expect(summary.occupancyDistribution.under50, 0);
      expect(summary.occupancyDistribution.from50To79, 1);
      expect(summary.occupancyDistribution.overCapacity, 1);
      expect(summary.registrationWindow.status, 'OPEN');
      expect(summary.gradeCompletedCount, 1);
      expect(summary.gradeNotStartedCount, 3);

      final emptyTerm = await AcademicTerm.db.insertRow(
        session,
        AcademicTerm(
          academicYear: suffix,
          termName: 'HK2',
          status: 'PLANNED',
          maxCreditsPerTerm: 28,
          startAt: now.add(const Duration(days: 100)),
          endAt: now.add(const Duration(days: 190)),
        ),
      );
      final empty = (await dashboard.getSummary(
        asUser('admin'),
        termId: emptyTerm.id,
      )).termSummary!;
      expect(empty.totalSectionCount, 0);
      expect(empty.officialEnrollmentCount, 0);
      expect(empty.fillRatePercent, isNull);
      expect(empty.sectionCountsByStatus.every((s) => s.count == 0), isTrue);
      expect(empty.registrationWindow.status, 'NOT_CONFIGURED');
      await expectLater(
        dashboard.getSummary(asUser('admin'), termId: -1),
        throwsA(
          isA<AppException>().having((e) => e.code, 'code', 'TERM_NOT_FOUND'),
        ),
      );

      for (final role in ['student0', 'lecturer']) {
        await expectLater(
          dashboard.getSummary(asUser(role), termId: term.id),
          throwsA(
            isA<AppException>().having((e) => e.code, 'code', 'FORBIDDEN'),
          ),
        );
      }
      final lecturerSummary = await LecturerEndpoint().getMyGradeSummary(
        asUser('lecturer'),
        termId: term.id!,
      );
      expect(lecturerSummary.completedCount, 1);
      expect(lecturerSummary.notStartedCount, 3);
      expect(lecturerSummary.sections.length, 4);
      await expectLater(
        LecturerEndpoint().getMyGradeSummary(
          asUser('student0'),
          termId: term.id!,
        ),
        throwsA(isA<AppException>().having((e) => e.code, 'code', 'FORBIDDEN')),
      );

      final analytics = await AcademicEndpoint().getMyTermAnalytics(
        asUser('student0'),
        termId: term.id,
      );
      expect(analytics.results.length, 1);
      expect(analytics.results.single.classAverageScore, 8);
      expect(analytics.results.single.validGradedCount, 5);
      expect(analytics.results.single.comparisonStatus, 'AVAILABLE');
      expect(
        (await AccountEndpoint().me(asUser('student0'))).admissionYear,
        2025,
      );
      await expectLater(
        AcademicEndpoint().getMyTermAnalytics(
          asUser('lecturer'),
          termId: term.id,
        ),
        throwsA(isA<AppException>().having((e) => e.code, 'code', 'FORBIDDEN')),
      );
    });
  });
}
