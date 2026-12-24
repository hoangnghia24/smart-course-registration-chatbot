import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/serverpod_academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/serverpod_section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/domain/admin_course_section.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_detail_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_error_message.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student/student_dashboard_analytics.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/data/student_registration_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/domain/registration_view_model.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/registration_results_section.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/student_registration_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/data/student_timetable_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/student_timetable_repository_scope.dart';

class _FakeCancelSectionRepo extends SectionManagementRepository {
  _FakeCancelSectionRepo(this.section);

  AdminCourseSection section;
  final List<({int sectionId, String? reason})> cancelCalls = [];

  @override
  Future<AdminCourseSection> getSectionDetails(int sectionId) async => section;

  @override
  Future<AdminCourseSection> cancelSection(
    int sectionId, {
    String? reason,
  }) async {
    cancelCalls.add((sectionId: sectionId, reason: reason));
    section = AdminCourseSection(
      id: section.id,
      sectionCode: section.sectionCode,
      courseId: section.courseId,
      courseCode: section.courseCode,
      courseName: section.courseName,
      credits: section.credits,
      termId: section.termId,
      academicYear: section.academicYear,
      termName: section.termName,
      teachingPhase: section.teachingPhase,
      lecturerId: section.lecturerId,
      lecturerCode: section.lecturerCode,
      lecturerName: section.lecturerName,
      capacity: section.capacity,
      minimumEnrollment: section.minimumEnrollment,
      currentEnrollment: section.currentEnrollment,
      availableSeats: section.availableSeats,
      status: 'CANCELLED',
      deliveryMode: section.deliveryMode,
      cancelReason: reason,
      timetable: section.timetable,
    );
    return section;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProgressAndAnalyticsRepo
    implements AcademicProgressRepository, StudentTermAnalyticsRepository {
  _FakeProgressAndAnalyticsRepo({
    required this.progressLoader,
    required this.analyticsLoader,
  });

  Future<AcademicProgressDetails?> Function() progressLoader;
  Future<StudentTermAnalyticsDto> Function({int? termId}) analyticsLoader;
  final List<int?> requestedTermIds = [];

  @override
  bool get supportsTermAnalytics => true;

  @override
  Future<AcademicProgressDetails?> getMyProgress() => progressLoader();

  @override
  Future<StudentTermAnalyticsDto> getMyTermAnalytics({int? termId}) {
    requestedTermIds.add(termId);
    return analyticsLoader(termId: termId);
  }
}

class _FakeRegistrationWithCancelledRepo
    implements
        StudentRegistrationRepository,
        StudentCancelledSectionsRepository {
  _FakeRegistrationWithCancelledRepo({
    required this.contextLoader,
    required this.cancelledLoader,
  });

  Future<RegistrationContextDto> Function() contextLoader;
  Future<List<StudentEnrollmentDto>> Function({int? termId}) cancelledLoader;
  final List<int?> requestedCancelledTermIds = [];
  int getMyRegistrationsCalls = 0;

  @override
  bool get supportsCancelledSections => true;

  @override
  Future<RegistrationContextDto> getRegistrationContext() => contextLoader();

  @override
  Future<List<StudentEnrollmentDto>> getMyCancelledSections({int? termId}) {
    requestedCancelledTermIds.add(termId);
    return cancelledLoader(termId: termId);
  }

  @override
  Future<List<StudentEnrollmentDto>> getMyRegistrations(int termId) {
    getMyRegistrationsCalls++;
    throw StateError(
      'getMyRegistrations must not be called on closed dashboard',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTimetableRepo implements StudentTimetableRepository {
  _FakeTimetableRepo({required this.terms});

  final List<AcademicTerm> terms;

  @override
  Future<List<AcademicTerm>> getTerms() async => terms;

  @override
  Future<List<StudentEnrollmentDto>> getMyTimetable(int termId) async =>
      const [];
}

AcademicTerm _term(int id, String name, DateTime startAt) => AcademicTerm(
  id: id,
  academicYear: '2026-2027',
  termName: name,
  status: 'ACTIVE',
  maxCreditsPerTerm: 28,
  startAt: startAt,
  endAt: startAt.add(const Duration(days: 120)),
);

CourseSectionDto _sectionDto({
  int id = 11,
  String sectionCode = 'CS101_01',
  String courseCode = 'CS101',
  String courseName = 'Lập trình căn bản',
  int termId = 1,
  String status = 'CANCELLED',
  String? cancelReason,
}) => CourseSectionDto(
  id: id,
  sectionCode: sectionCode,
  courseId: 1,
  courseCode: courseCode,
  courseName: courseName,
  credits: 3,
  termId: termId,
  academicYear: '2026-2027',
  termName: 'HK1',
  teachingPhase: 1,
  lecturerId: 7,
  lecturerCode: 'GV01',
  lecturerName: 'TS. Nguyễn Văn A',
  capacity: 40,
  minimumEnrollment: 10,
  reservedSeats: 0,
  currentEnrollment: 8,
  availableSeats: 32,
  autoAssignmentCapacity: 0,
  status: status,
  cancelReason: cancelReason,
  timetable: const [],
);

StudentEnrollmentDto _cancelledEnrollment({
  int enrollmentId = 501,
  int sectionId = 11,
  int termId = 1,
  String sectionCode = 'CS101_01',
  String courseCode = 'CS101',
  String courseName = 'Lập trình căn bản',
  String? cancelReason,
  DateTime? cancelledAt,
}) => StudentEnrollmentDto(
  enrollmentId: enrollmentId,
  status: 'SECTION_CANCELLED',
  isOfficial: false,
  enrollmentType: 'FIRST_TAKE',
  source: EnrollmentSource.selfRegistered,
  registrationOrigin: RegistrationOrigin.round_1,
  registeredAt: DateTime.utc(2026, 8, 15, 2, 0),
  cancelledAt: cancelledAt ?? DateTime.utc(2026, 8, 20, 1, 30),
  cancelReason: cancelReason,
  section: _sectionDto(
    id: sectionId,
    sectionCode: sectionCode,
    courseCode: courseCode,
    courseName: courseName,
    termId: termId,
    cancelReason: cancelReason,
  ),
);

AdminCourseSection _adminSection({
  int id = 11,
  String status = 'OPEN',
  String? cancelReason,
}) => AdminCourseSection(
  id: id,
  sectionCode: 'CS101_01',
  courseId: 1,
  courseCode: 'CS101',
  courseName: 'Lập trình căn bản',
  credits: 3,
  termId: 1,
  academicYear: '2026-2027',
  termName: 'HK1',
  teachingPhase: 1,
  lecturerId: 7,
  lecturerCode: 'GV01',
  lecturerName: 'TS. Nguyễn Văn A',
  capacity: 40,
  minimumEnrollment: 10,
  currentEnrollment: 8,
  availableSeats: 32,
  status: status,
  cancelReason: cancelReason,
  timetable: const [
    AdminTimetableSlot(
      dayOfWeek: 2,
      startPeriod: 1,
      endPeriod: 3,
      room: 'A101',
    ),
  ],
);

AcademicProgressDetails _progressWithTerms({
  double? gpa = 8.45,
  double? gpa4 = 3.55,
  String gpaStatus = 'AVAILABLE',
  String? academicStatus = 'STUDYING',
  String? academicStatusLabel = 'Đang học',
  List<AcademicCourseProgress>? courses,
}) => AcademicProgressDetails(
  curriculumVersionId: 1,
  totalCredits: 120,
  earnedCredits: 60,
  remainingCredits: 60,
  creditStatus: 'CONFIRMED',
  gpa: gpa,
  gpa4: gpa4,
  gpaStatus: gpaStatus,
  academicStatus: academicStatus,
  academicStatusLabel: academicStatusLabel,
  courses:
      courses ??
      [
        AcademicCourseProgress(
          courseId: 1,
          code: 'CS101',
          name: 'Lập trình căn bản',
          credits: 3,
          isRequired: true,
          status: 'PASSED',
          score: 8.5,
          scoreStatus: 'AVAILABLE',
          processScore: 8.0,
          finalExamScore: 9.0,
          totalScore: 8.5,
          gradeStatus: 'PUBLISHED',
          attempts: [
            AcademicCourseAttempt(
              enrollmentId: 1001,
              sectionId: 10,
              sectionCode: 'CS101_01',
              termId: 1,
              academicYear: '2026-2027',
              termName: 'HK1',
              termStartAt: DateTime.utc(2026, 9, 1),
              processScore: 8.0,
              finalExamScore: 9.0,
              totalScore: 8.5,
              gradeStatus: 'PUBLISHED',
              resultStatus: 'PASSED',
            ),
            AcademicCourseAttempt(
              enrollmentId: 2001,
              sectionId: 20,
              sectionCode: 'CS101_02',
              termId: 2,
              academicYear: '2026-2027',
              termName: 'HK2',
              termStartAt: DateTime.utc(2027, 2, 1),
              processScore: 7.0,
              finalExamScore: 7.5,
              totalScore: 7.3,
              gradeStatus: 'PUBLISHED',
              resultStatus: 'PASSED',
            ),
          ],
        ),
      ],
);

void main() {
  const sv1 = F01User(
    accountId: 101,
    role: F01Role.student,
    status: 'ACTIVE',
    name: 'Nguyễn Văn An',
    studentCode: '22110001',
  );
  const sv2 = F01User(
    accountId: 202,
    role: F01Role.student,
    status: 'ACTIVE',
    name: 'Trần Thị Bình',
    studentCode: '22110002',
  );

  group('B1 — Admin cancelSection with optional reason', () {
    test(
      'ServerpodSectionManagementRepository forwards trimmed reason, maps cancelReason, and rejects >500 chars',
      () async {
        String? capturedReason = 'SENTINEL';
        final repo = ServerpodSectionManagementRepository.fromRpc(
          getSections:
              ({
                termId,
                teachingPhase,
                courseId,
                lecturerId,
                status,
                query,
                required page,
                required pageSize,
              }) async => CourseSectionPageDto(
                items: const [],
                total: 0,
                page: page,
                pageSize: pageSize,
              ),
          getSectionDetails: (_) async => _sectionDto(),
          createSection: (_) async => _sectionDto(),
          updateSection: (_) async => _sectionDto(),
          openSection: (_) async => _sectionDto(status: 'OPEN'),
          closeSection: (_) async => _sectionDto(status: 'CLOSED'),
          cancelSection: (id, {reason}) async {
            capturedReason = reason;
            return _sectionDto(
              id: id,
              status: 'CANCELLED',
              cancelReason: reason,
            );
          },
          getTerms: () async => const [],
          getCoursesPage: (_, _) async => const [],
          searchCourses: (_, _, _) async => const [],
        );

        final withReason = await repo.cancelSection(
          11,
          reason: '  Không đủ sĩ số tối thiểu  ',
        );
        expect(capturedReason, 'Không đủ sĩ số tối thiểu');
        expect(withReason.cancelReason, 'Không đủ sĩ số tối thiểu');

        final withoutReason = await repo.cancelSection(11, reason: '   ');
        expect(capturedReason, isNull);
        expect(withoutReason.cancelReason, isNull);

        await expectLater(
          () => repo.cancelSection(11, reason: 'a' * 501),
          throwsArgumentError,
        );

        expect(
          sectionErrorMessage(
            AppException(
              code: 'INVALID_CANCEL_REASON',
              message: 'Lý do hủy lớp không được vượt quá 500 ký tự.',
            ),
          ),
          'Lý do hủy lớp không được vượt quá 500 ký tự.',
        );
      },
    );

    testWidgets(
      'SectionDetailScreen cancel dialog validates >500 chars, supports reason and no-reason, and renders cancelReason',
      (tester) async {
        final repo = _FakeCancelSectionRepo(_adminSection(status: 'OPEN'));

        await tester.pumpWidget(
          MaterialApp(
            home: SectionDetailScreen(repository: repo, sectionId: 11),
          ),
        );
        await tester.pumpAndSettle();

        final cancelBtn = find.byKey(const ValueKey('f11-action-cancel'));
        await tester.scrollUntilVisible(
          cancelBtn,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.drag(find.byType(ListView).first, const Offset(0, -150));
        await tester.pumpAndSettle();
        await tester.tap(cancelBtn);
        await tester.pumpAndSettle();

        // > 500 chars -> blocked with inline error, no RPC call
        final reasonInput = find.byKey(
          const ValueKey('f11-cancel-reason-input'),
        );
        await tester.enterText(reasonInput, 'x' * 501);
        await tester.tap(find.byKey(const ValueKey('f11-confirm-accept')));
        await tester.pumpAndSettle();
        expect(
          find.text('Lý do hủy lớp không được vượt quá 500 ký tự.'),
          findsOneWidget,
        );
        expect(repo.cancelCalls, isEmpty);

        // Valid reason -> forwarded & rendered in section details after reload
        await tester.enterText(reasonInput, '  Không đủ sĩ số tối thiểu  ');
        await tester.tap(find.byKey(const ValueKey('f11-confirm-accept')));
        await tester.pumpAndSettle();

        expect(repo.cancelCalls, hasLength(1));
        expect(repo.cancelCalls.single.sectionId, 11);
        expect(repo.cancelCalls.single.reason, 'Không đủ sĩ số tối thiểu');
        expect(find.text('Lý do hủy'), findsOneWidget);
        expect(find.text('Không đủ sĩ số tối thiểu'), findsOneWidget);
      },
    );

    testWidgets('SectionDetailScreen cancel dialog allows empty reason', (
      tester,
    ) async {
      final repo = _FakeCancelSectionRepo(_adminSection(status: 'OPEN'));

      await tester.pumpWidget(
        MaterialApp(
          home: SectionDetailScreen(repository: repo, sectionId: 11),
        ),
      );
      await tester.pumpAndSettle();

      final cancelBtn = find.byKey(const ValueKey('f11-action-cancel'));
      await tester.scrollUntilVisible(
        cancelBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(ListView).first, const Offset(0, -150));
      await tester.pumpAndSettle();
      await tester.tap(cancelBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f11-confirm-accept')));
      await tester.pumpAndSettle();

      expect(repo.cancelCalls, hasLength(1));
      expect(repo.cancelCalls.single.reason, isNull);
      expect(find.text('Lý do hủy'), findsNothing);
    });
  });

  group('B2 — Student Registration cancelReason display', () {
    testWidgets(
      'displays cancelReason when provided and omits it when null/empty without counting towards active credits',
      (tester) async {
        final model = RegistrationViewModel([
          _cancelledEnrollment(
            enrollmentId: 501,
            sectionCode: 'CS101_01',
            cancelReason: 'Không đủ sĩ số tối thiểu',
          ),
          _cancelledEnrollment(
            enrollmentId: 502,
            sectionCode: 'CS102_01',
            courseCode: 'CS102',
            courseName: 'Cấu trúc dữ liệu',
            cancelReason: '   ',
          ),
        ], 1);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: RegistrationResultsSection(model: model),
              ),
            ),
          ),
        );

        expect(find.text('0 tín chỉ'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('f17-cancelled-reason-501')),
          findsOneWidget,
        );
        expect(
          find.text('Lý do hủy: Không đủ sĩ số tối thiểu'),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('f17-cancelled-reason-502')),
          findsNothing,
        );
      },
    );
  });

  group('B3 — Student Dashboard getMyCancelledSections', () {
    testWidgets(
      'shows cancelled sections when registration window is closed, scopes to termId, and supports retry',
      (tester) async {
        var failFirst = true;
        final progressRepo = _FakeProgressAndAnalyticsRepo(
          progressLoader: () async => _progressWithTerms(),
          analyticsLoader: ({int? termId}) async => StudentTermAnalyticsDto(
            terms: [
              _term(2, 'HK2', DateTime.utc(2027, 2, 1)),
              _term(1, 'HK1', DateTime.utc(2026, 9, 1)),
            ],
            selectedTermId: termId ?? 2,
            termGpa: 7.3,
            termGpa4: 3.0,
            termGpaStatus: 'AVAILABLE',
            academicStatus: 'STUDYING',
            academicStatusLabel: 'Đang học',
            results: const [],
          ),
        );
        final regRepo = _FakeRegistrationWithCancelledRepo(
          contextLoader: () async => RegistrationContextDto(
            status: 'CLOSED',
            serverTime: DateTime.utc(2027, 3, 1, 2, 0),
          ),
          cancelledLoader: ({int? termId}) async {
            if (failFirst) {
              failFirst = false;
              throw Exception('network error');
            }
            if (termId == 2) {
              return [
                _cancelledEnrollment(
                  enrollmentId: 601,
                  termId: 2,
                  sectionCode: 'CS202_01',
                  courseCode: 'CS202',
                  courseName: 'Cơ sở dữ liệu',
                  cancelReason: 'Lớp dưới 10 sinh viên',
                  cancelledAt: DateTime.utc(2027, 2, 20, 1, 0),
                ),
              ];
            }
            return const [];
          },
        );
        final timetableRepo = _FakeTimetableRepo(
          terms: [_term(2, 'HK2', DateTime.utc(2027, 2, 1))],
        );

        await tester.pumpWidget(
          AcademicProgressRepositoryScope(
            repository: progressRepo,
            child: StudentRegistrationRepositoryScope(
              repository: regRepo,
              child: StudentTimetableRepositoryScope(
                repository: timetableRepo,
                child: MaterialApp(
                  home: StudentAnalyticsDashboard(
                    user: sv1,
                    now: () => DateTime.utc(2027, 3, 1, 2, 0),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Registration window is CLOSED, getMyRegistrations never called,
        // yet cancelled sections error + retry is shown independently.
        expect(find.text('Hiện không có đợt đăng ký đang mở.'), findsOneWidget);
        expect(regRepo.getMyRegistrationsCalls, 0);
        expect(regRepo.requestedCancelledTermIds, [2]);
        expect(
          find.byKey(const ValueKey('student-cancelled-sections-error')),
          findsOneWidget,
        );

        // Retry loads cancelled section for termId=2 with Vietnam time & reason.
        await tester.tap(
          find.byKey(const ValueKey('student-cancelled-sections-retry')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('dashboard-cancelled-section-601')),
          findsOneWidget,
        );
        expect(find.text('Cơ sở dữ liệu'), findsOneWidget);
        expect(find.text('Mã môn: CS202 · Mã LHP: CS202_01'), findsOneWidget);
        expect(find.text('Thời điểm hủy: 20/02/2027 08:00'), findsOneWidget);
        expect(find.text('Lý do hủy: Lớp dưới 10 sinh viên'), findsOneWidget);

        // Switching to termId=1 clears term 2's cancelled notice.
        await tester.ensureVisible(
          find.byKey(const ValueKey('student-term-selector')),
        );
        await tester.tap(find.byKey(const ValueKey('student-term-selector')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2026-2027 · HK1').last);
        await tester.pumpAndSettle();

        expect(regRepo.requestedCancelledTermIds.last, 1);
        expect(
          find.byKey(const ValueKey('dashboard-cancelled-section-601')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'clears cancelled sections and ignores stale response on account switch',
      (tester) async {
        final sv1Completer = Completer<List<StudentEnrollmentDto>>();
        var calls = 0;

        final regRepo = _FakeRegistrationWithCancelledRepo(
          contextLoader: () async => RegistrationContextDto(
            status: 'CLOSED',
            serverTime: DateTime.utc(2027, 3, 1, 2, 0),
          ),
          cancelledLoader: ({int? termId}) {
            calls++;
            if (calls == 1) return sv1Completer.future;
            return Future.value(const []);
          },
        );
        final timetableRepo = _FakeTimetableRepo(
          terms: [_term(2, 'HK2', DateTime.utc(2027, 2, 1))],
        );

        Widget buildFor(F01User user) => StudentRegistrationRepositoryScope(
          repository: regRepo,
          child: StudentTimetableRepositoryScope(
            repository: timetableRepo,
            child: MaterialApp(
              home: StudentAnalyticsDashboard(
                user: user,
                now: () => DateTime.utc(2027, 3, 1, 2, 0),
              ),
            ),
          ),
        );

        await tester.pumpWidget(buildFor(sv1));
        await tester.pump();
        await tester.pump();

        // Switch to sv2 before sv1's cancelled sections request completes
        await tester.pumpWidget(buildFor(sv2));
        await tester.pumpAndSettle();

        // Complete sv1's stale response -> must be ignored
        sv1Completer.complete([
          _cancelledEnrollment(
            enrollmentId: 999,
            termId: 2,
            courseName: 'Môn của SV1 bị hủy',
          ),
        ]);
        await tester.pumpAndSettle();

        expect(find.text('Môn của SV1 bị hủy'), findsNothing);
        expect(
          find.byKey(const ValueKey('student-cancelled-sections-card')),
          findsNothing,
        );
      },
    );
  });

  group('C — Student Dashboard Term GPA & Academic Status', () {
    test(
      'ServerpodAcademicProgressRepository maps academicStatus and academicStatusLabel',
      () async {
        final repo = ServerpodAcademicProgressRepository.fromRpc(
          () async => AcademicProgressDto(
            curriculumVersionId: 1,
            totalCredits: 120,
            earnedCredits: 60,
            remainingCredits: 60,
            creditStatus: 'CONFIRMED',
            gpa: 8.2,
            gpa4: 3.4,
            gpaStatus: 'AVAILABLE',
            academicStatus: 'SUSPENDED',
            academicStatusLabel: 'Đình chỉ học tập',
            courses: const [],
          ),
        );

        final details = await repo.getMyProgress();
        expect(details?.academicStatus, 'SUSPENDED');
        expect(details?.academicStatusLabel, 'Đình chỉ học tập');
      },
    );

    testWidgets(
      'displays Term GPA scale 10 & 4 for AVAILABLE, PARTIAL, PENDING, NO_DATA, 0.0 vs null, and academicStatusLabel',
      (tester) async {
        Future<void> pumpWithAnalytics({
          required double? termGpa,
          required double? termGpa4,
          required String termGpaStatus,
          String? academicStatus = 'STUDYING',
          String? academicStatusLabel = 'Đang học',
          double? cumulativeGpa = 8.45,
          double? cumulativeGpa4 = 3.55,
        }) async {
          final repo = _FakeProgressAndAnalyticsRepo(
            progressLoader: () async => _progressWithTerms(
              gpa: cumulativeGpa,
              gpa4: cumulativeGpa4,
              academicStatus: academicStatus,
              academicStatusLabel: academicStatusLabel,
            ),
            analyticsLoader: ({int? termId}) async => StudentTermAnalyticsDto(
              terms: [_term(2, 'HK2', DateTime.utc(2027, 2, 1))],
              selectedTermId: termId ?? 2,
              termGpa: termGpa,
              termGpa4: termGpa4,
              termGpaStatus: termGpaStatus,
              academicStatus: academicStatus,
              academicStatusLabel: academicStatusLabel,
              results: const [],
            ),
          );
          await tester.pumpWidget(
            AcademicProgressRepositoryScope(
              repository: repo,
              child: const MaterialApp(
                home: StudentAnalyticsDashboard(user: sv1),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        // 1. AVAILABLE with distinct term GPA vs cumulative GPA
        await pumpWithAnalytics(
          termGpa: 7.6,
          termGpa4: 3.05,
          termGpaStatus: 'AVAILABLE',
          academicStatus: 'STUDYING',
          academicStatusLabel: 'Đang học',
        );
        expect(find.text('Trạng thái học tập: Đang học'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('student-gpa-card')),
            matching: find.text('8.45'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('student-term-gpa-card')),
            matching: find.text('7.60'),
          ),
          findsOneWidget,
        );
        expect(
          find.text('Thang 10 · Thang 4: 3.05 · Đã công bố'),
          findsOneWidget,
        );

        // 2. PARTIAL with SUSPENDED academicStatusLabel
        await pumpWithAnalytics(
          termGpa: 6.5,
          termGpa4: 2.5,
          termGpaStatus: 'PARTIAL',
          academicStatus: 'SUSPENDED',
          academicStatusLabel: 'Đình chỉ học tập',
        );
        expect(
          find.text('Trạng thái học tập: Đình chỉ học tập'),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('student-term-gpa-card')),
            matching: find.text('6.50'),
          ),
          findsOneWidget,
        );
        expect(
          find.text('Tạm tính · Thang 4: 2.50 (một phần đã công bố)'),
          findsOneWidget,
        );

        // 3. AVAILABLE with 0.0 -> renders '0.00', not '—'
        await pumpWithAnalytics(
          termGpa: 0.0,
          termGpa4: 0.0,
          termGpaStatus: 'AVAILABLE',
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('student-term-gpa-card')),
            matching: find.text('0.00'),
          ),
          findsOneWidget,
        );
        expect(
          find.text('Thang 10 · Thang 4: 0.00 · Đã công bố'),
          findsOneWidget,
        );

        // 4. PENDING with null
        await pumpWithAnalytics(
          termGpa: null,
          termGpa4: null,
          termGpaStatus: 'PENDING',
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('student-term-gpa-card')),
            matching: find.text('—'),
          ),
          findsOneWidget,
        );
        expect(find.text('Chờ công bố điểm chính thức'), findsOneWidget);

        // 5. NO_DATA with null + null academicStatusLabel -> honest fallback
        await pumpWithAnalytics(
          termGpa: null,
          termGpa4: null,
          termGpaStatus: 'NO_DATA',
          academicStatus: null,
          academicStatusLabel: null,
        );
        expect(
          find.text('Trạng thái học tập: Chưa có dữ liệu chính thức'),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('student-term-gpa-card')),
            matching: find.text('—'),
          ),
          findsOneWidget,
        );
        expect(find.text('Chưa có điểm tính GPA trong học kỳ'), findsOneWidget);
      },
    );
  });
}
