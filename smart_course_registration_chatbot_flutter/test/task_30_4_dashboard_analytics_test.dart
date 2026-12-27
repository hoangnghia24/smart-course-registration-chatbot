import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_view_models.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer/lecturer_dashboard_analytics.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/data/lecturer_timetable_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/lecturer_timetable_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student/student_dashboard_analytics.dart';

class _FakeStudentProgressAndAnalyticsRepo
    implements AcademicProgressRepository, StudentTermAnalyticsRepository {
  _FakeStudentProgressAndAnalyticsRepo({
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

class _FakeLecturerTimetableRepo implements LecturerTimetableRepository {
  _FakeLecturerTimetableRepo({required this.terms, required this.sections});

  final List<AcademicTerm> terms;
  final List<CourseSectionDto> sections;

  @override
  Future<List<AcademicTerm>> getTerms() async => terms;

  @override
  Future<List<CourseSectionDto>> getMyTeachingSections() async => sections;
}

class _FakeGradeEntryRepo implements GradeEntryRepository {
  _FakeGradeEntryRepo(this.statuses);

  final Map<int, GradeWindowStatus> statuses;

  @override
  Future<GradeWindowStatus> status(int sectionId) async => statuses[sectionId]!;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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

CourseSectionDto _section(int id, int termId, String code, String name) =>
    CourseSectionDto(
      id: id,
      sectionCode: code,
      courseId: id,
      courseCode: 'CS$id',
      courseName: name,
      credits: 3,
      termId: termId,
      academicYear: '2026-2027',
      termName: 'HK1',
      teachingPhase: 1,
      lecturerId: 1,
      lecturerCode: 'GV01',
      capacity: 40,
      minimumEnrollment: 10,
      reservedSeats: 0,
      currentEnrollment: 20,
      availableSeats: 20,
      autoAssignmentCapacity: 0,
      status: 'OPEN',
      timetable: const [],
    );

AcademicProgressDetails _progress({
  double? gpa = 8.45,
  double? gpa4 = 3.55,
  String gpaStatus = 'AVAILABLE',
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
  group('TASK 30.4 — Student Dashboard (Bug 10)', () {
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

    testWidgets(
      'displays cumulative GPA (scale 10 & 4) distinctly from term GPA, and shows classAverageScore from getMyTermAnalytics',
      (tester) async {
        final repo = _FakeStudentProgressAndAnalyticsRepo(
          progressLoader: () async => _progress(gpa: 8.45, gpa4: 3.55),
          analyticsLoader: ({int? termId}) async => StudentTermAnalyticsDto(
            terms: [_term(2, 'HK2', DateTime.utc(2027, 2, 1))],
            selectedTermId: termId ?? 2,
            results: [
              StudentTermResultDto(
                enrollmentId: 2001,
                sectionId: 20,
                courseId: 1,
                courseCode: 'CS101',
                courseName: 'Lập trình căn bản',
                processScore: 7.0,
                finalExamScore: 7.5,
                totalScore: 7.3,
                gradeStatus: 'PUBLISHED',
                resultStatus: 'PASSED',
                classAverageScore: 7.85,
                validGradedCount: 18,
                comparisonStatus: 'AVAILABLE',
              ),
            ],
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

        // Cumulative GPA shows both scale 10 and scale 4; Term GPA never copies 8.45.
        expect(find.byKey(const ValueKey('student-gpa-value')), findsOneWidget);
        expect(find.text('8.45'), findsOneWidget);
        expect(find.text('Thang 10 · Thang 4: 3.55'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('student-term-gpa-card')),
            matching: find.text('8.45'),
          ),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('student-class-average-unavailable')),
          findsNothing,
        );

        // Open score details bottom sheet to verify classAverageScore + validGradedCount.
        await tester.ensureVisible(find.text('Lập trình căn bản'));
        await tester.tap(find.text('Lập trình căn bản'));
        await tester.pumpAndSettle();
        expect(find.text('Trung bình lớp: 7.85/10 (18 SV)'), findsOneWidget);
      },
    );

    testWidgets(
      'distinguishes 0.00 GPA from null/NO_DATA and unpublished term grades',
      (tester) async {
        // Case 1: GPA = 0.0 (AVAILABLE) -> must display '0.00', not '—'
        final zeroRepo = _FakeStudentProgressAndAnalyticsRepo(
          progressLoader: () async => _progress(
            gpa: 0.0,
            gpa4: 0.0,
            gpaStatus: 'AVAILABLE',
            courses: [
              AcademicCourseProgress(
                courseId: 1,
                code: 'CS101',
                name: 'Môn chưa công bố',
                credits: 3,
                isRequired: true,
                status: 'IN_PROGRESS',
                scoreStatus: 'NOT_PUBLISHED',
                gradeStatus: 'FINALIZED',
                submittedAt: DateTime.utc(2026, 12, 1),
                attempts: [
                  AcademicCourseAttempt(
                    enrollmentId: 3001,
                    sectionId: 30,
                    sectionCode: 'CS101_03',
                    termId: 1,
                    academicYear: '2026-2027',
                    termName: 'HK1',
                    termStartAt: DateTime.utc(2026, 9, 1),
                    totalScore: 0.0,
                    gradeStatus: 'FINALIZED',
                    resultStatus: 'PENDING',
                    submittedAt: DateTime.utc(2026, 12, 1),
                  ),
                ],
              ),
            ],
          ),
          analyticsLoader: ({int? termId}) async => StudentTermAnalyticsDto(
            terms: [_term(1, 'HK1', DateTime.utc(2026, 9, 1))],
            selectedTermId: 1,
            results: [
              StudentTermResultDto(
                enrollmentId: 3001,
                sectionId: 30,
                courseId: 1,
                courseCode: 'CS101',
                courseName: 'Môn chưa công bố',
                totalScore: 0.0,
                gradeStatus: 'FINALIZED',
                resultStatus: 'PENDING',
                classAverageScore: null,
                validGradedCount: 0,
                comparisonStatus: 'PERSONAL_NOT_PUBLISHED',
              ),
            ],
          ),
        );

        await tester.pumpWidget(
          AcademicProgressRepositoryScope(
            repository: zeroRepo,
            child: const MaterialApp(
              home: StudentAnalyticsDashboard(user: sv1),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('0.00'), findsOneWidget);
        expect(find.text('Thang 10 · Thang 4: 0.00'), findsOneWidget);
        expect(find.text('Chưa có điểm công bố trong học kỳ'), findsOneWidget);

        // Case 2: GPA = null (NO_DATA) -> must display '—'
        final nullRepo = _FakeStudentProgressAndAnalyticsRepo(
          progressLoader: () async => _progress(
            gpa: null,
            gpa4: null,
            gpaStatus: 'NO_DATA',
            courses: const [],
          ),
          analyticsLoader: ({int? termId}) async => StudentTermAnalyticsDto(
            terms: const [],
            selectedTermId: null,
            results: const [],
          ),
        );
        await tester.pumpWidget(
          AcademicProgressRepositoryScope(
            repository: nullRepo,
            child: const MaterialApp(
              home: StudentAnalyticsDashboard(user: sv1),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byKey(const ValueKey('student-gpa-card')),
            matching: find.text('—'),
          ),
          findsOneWidget,
        );
        expect(find.text('Chưa có dữ liệu công bố'), findsOneWidget);
      },
    );

    testWidgets(
      'term switch ignores stale late response and supports error + retry',
      (tester) async {
        final slowTerm1 = Completer<StudentTermAnalyticsDto>();
        var failNext = false;
        final repo = _FakeStudentProgressAndAnalyticsRepo(
          progressLoader: () async => _progress(),
          analyticsLoader: ({int? termId}) {
            if (failNext) {
              failNext = false;
              return Future<StudentTermAnalyticsDto>.error(Exception('net'));
            }
            if (termId == 1) return slowTerm1.future;
            return Future.value(
              StudentTermAnalyticsDto(
                terms: [
                  _term(2, 'HK2', DateTime.utc(2027, 2, 1)),
                  _term(1, 'HK1', DateTime.utc(2026, 9, 1)),
                ],
                selectedTermId: 2,
                results: [
                  StudentTermResultDto(
                    enrollmentId: 2001,
                    sectionId: 20,
                    courseId: 1,
                    courseCode: 'CS101',
                    courseName: 'Lập trình căn bản',
                    totalScore: 7.3,
                    gradeStatus: 'PUBLISHED',
                    resultStatus: 'PASSED',
                    classAverageScore: 7.5,
                    validGradedCount: 12,
                    comparisonStatus: 'AVAILABLE',
                  ),
                ],
              ),
            );
          },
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

        // Switch to term 1 (stays loading), then immediately switch back to term 2.
        final selector = find.byKey(const ValueKey('student-term-selector'));
        await tester.ensureVisible(selector);
        await tester.tap(selector);
        await tester.pumpAndSettle();
        await tester.tap(find.text('2026-2027 · HK1').last);
        await tester.pump();
        expect(
          find.byKey(const ValueKey('student-term-analytics-loading')),
          findsOneWidget,
        );

        // Switch back to term 2 before term 1 finishes.
        await tester.tap(selector);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text('2026-2027 · HK2').last);
        await tester.pumpAndSettle();

        // Now complete late term 1 response -> must be ignored.
        slowTerm1.complete(
          StudentTermAnalyticsDto(
            terms: [_term(1, 'HK1', DateTime.utc(2026, 9, 1))],
            selectedTermId: 1,
            results: [
              StudentTermResultDto(
                enrollmentId: 1001,
                sectionId: 10,
                courseId: 1,
                courseCode: 'CS101',
                courseName: 'Lập trình căn bản',
                totalScore: 8.5,
                gradeStatus: 'PUBLISHED',
                resultStatus: 'PASSED',
                classAverageScore: 9.99,
                validGradedCount: 20,
                comparisonStatus: 'AVAILABLE',
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Lập trình căn bản'));
        await tester.tap(find.text('Lập trình căn bản'));
        await tester.pumpAndSettle();
        expect(find.text('Trung bình lớp: 7.5/10 (12 SV)'), findsOneWidget);
        expect(find.textContaining('9.99'), findsNothing);
        Navigator.of(
          tester.element(find.text('Trung bình lớp: 7.5/10 (12 SV)')),
        ).pop();
        await tester.pumpAndSettle();

        // Trigger error on refresh and recover via Retry button.
        failNext = true;
        final refreshBtn = find.byKey(
          const ValueKey('student-dashboard-refresh'),
        );
        await tester.ensureVisible(refreshBtn);
        await tester.tap(refreshBtn);
        await tester.pumpAndSettle();
        final errRow = find.byKey(
          const ValueKey('student-term-analytics-error'),
        );
        await tester.ensureVisible(errRow);
        expect(errRow, findsOneWidget);

        final retryBtn = find.byKey(
          const ValueKey('student-term-analytics-retry'),
        );
        await tester.ensureVisible(retryBtn);
        await tester.tap(retryBtn);
        await tester.pumpAndSettle();
        expect(errRow, findsNothing);
      },
    );

    testWidgets(
      'account switch clears previous student progress and analytics data',
      (tester) async {
        var currentAccount = 101;
        final repo = _FakeStudentProgressAndAnalyticsRepo(
          progressLoader: () async => currentAccount == 101
              ? _progress(gpa: 9.10, gpa4: 3.80)
              : _progress(gpa: 6.20, gpa4: 2.40, courses: const []),
          analyticsLoader: ({int? termId}) async => StudentTermAnalyticsDto(
            terms: const [],
            selectedTermId: null,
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
        expect(find.text('9.10'), findsOneWidget);

        currentAccount = 202;
        await tester.pumpWidget(
          AcademicProgressRepositoryScope(
            repository: repo,
            child: const MaterialApp(
              home: StudentAnalyticsDashboard(user: sv2),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('9.10'), findsNothing);
        expect(find.text('6.20'), findsOneWidget);
      },
    );
  });

  group('TASK 30.4 — Lecturer Dashboard grade window states (Bug 13)', () {
    const gv = F01User(
      accountId: 500,
      role: F01Role.lecturer,
      status: 'ACTIVE',
      name: 'TS. Lê Văn Minh',
      lecturerCode: 'GV01',
    );

    testWidgets(
      'displays awaitingAdmin, reopenScheduled, cancelled, and all existing states accurately without altering upload permission',
      (tester) async {
        final now = DateTime.utc(2026, 12, 21, 4, 0);
        final activeTerm = _term(1, 'HK1', DateTime.utc(2026, 9, 1));
        final sections = [
          _section(1, 1, 'SEC_WAIT', 'Môn chờ Admin'),
          _section(2, 1, 'SEC_SCHED', 'Môn lên lịch mở lại'),
          _section(3, 1, 'SEC_CANCEL', 'Môn đã hủy'),
          _section(4, 1, 'SEC_OPEN', 'Môn đang mở'),
          _section(5, 1, 'SEC_EXT', 'Môn gia hạn'),
          _section(6, 1, 'SEC_REOPEN', 'Môn mở lại'),
          _section(7, 1, 'SEC_UP', 'Môn sắp mở'),
          _section(8, 1, 'SEC_EXP', 'Môn quá hạn'),
          _section(9, 1, 'SEC_UNCONF', 'Môn chưa cấu hình'),
        ];

        final gradeRepo = _FakeGradeEntryRepo({
          1: GradeWindowStatus(
            sectionId: 1,
            state: 'awaitingAdmin',
            serverNow: now,
            canUpload: false,
            canExtend: false,
          ),
          2: GradeWindowStatus(
            sectionId: 2,
            state: 'reopenScheduled',
            serverNow: now,
            canUpload: false,
            canExtend: false,
            reopenStartAt: DateTime.utc(2026, 12, 25, 1, 0),
            reopenEndAt: DateTime.utc(2026, 12, 28, 16, 0),
          ),
          3: GradeWindowStatus(
            sectionId: 3,
            state: 'cancelled',
            serverNow: now,
            canUpload: false,
            canExtend: false,
          ),
          4: GradeWindowStatus(
            sectionId: 4,
            state: 'open',
            serverNow: now,
            canUpload: true,
            canExtend: false,
          ),
          5: GradeWindowStatus(
            sectionId: 5,
            state: 'extension',
            serverNow: now,
            canUpload: true,
            canExtend: false,
            extensionEndAt: DateTime.utc(2026, 12, 24, 16, 0),
          ),
          6: GradeWindowStatus(
            sectionId: 6,
            state: 'reopened',
            serverNow: now,
            canUpload: true,
            canExtend: false,
          ),
          7: GradeWindowStatus(
            sectionId: 7,
            state: 'upcoming',
            serverNow: now,
            canUpload: false,
            canExtend: false,
          ),
          8: GradeWindowStatus(
            sectionId: 8,
            state: 'expired',
            serverNow: now,
            canUpload: false,
            canExtend: true,
          ),
          9: GradeWindowStatus(
            sectionId: 9,
            state: 'unconfigured',
            serverNow: now,
            canUpload: false,
            canExtend: false,
          ),
        });

        await tester.pumpWidget(
          LecturerTimetableRepositoryScope(
            repository: _FakeLecturerTimetableRepo(
              terms: [activeTerm],
              sections: sections,
            ),
            child: GradeEntryRepositoryScope(
              repository: gradeRepo,
              child: MaterialApp(
                home: LecturerAnalyticsDashboard(user: gv, now: () => now),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Chờ Admin xử lý'), findsOneWidget);
        expect(find.text('Đã lên lịch mở lại'), findsOneWidget);
        expect(find.text('Đã hủy'), findsOneWidget);
        expect(find.text('Đang trong hạn'), findsOneWidget);
        expect(find.text('Đang gia hạn'), findsOneWidget);
        expect(find.text('Được mở lại'), findsOneWidget);
        expect(find.text('Chưa đến hạn'), findsOneWidget);
        expect(find.text('Đã quá hạn'), findsOneWidget);
        expect(find.text('Chưa thiết lập thời hạn'), findsOneWidget);
        expect(find.text('Cửa sổ nhập điểm chưa mở'), findsNothing);
        // reopenScheduled displays scheduled reopen start/end timestamps.
        expect(find.textContaining('Mở lại từ:'), findsOneWidget);
        expect(find.textContaining('Mở lại đến:'), findsOneWidget);
      },
    );
  });
}
