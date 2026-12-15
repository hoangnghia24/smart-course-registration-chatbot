import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_credit_presentation.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/serverpod_academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student/student_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student/student_dashboard_charts.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student/student_dashboard_grade_policy.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/data/student_registration_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/student_registration_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/data/student_timetable_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/student_timetable_repository_scope.dart';

class _ProgressRepo implements AcademicProgressRepository {
  _ProgressRepo(this.data);
  final AcademicProgressDetails? data;
  int calls = 0;

  @override
  Future<AcademicProgressDetails?> getMyProgress() async {
    calls++;
    return data;
  }
}

class _RegistrationRepo implements StudentRegistrationRepository {
  _RegistrationRepo(this.context);
  final RegistrationContextDto context;

  @override
  Future<RegistrationContextDto> getRegistrationContext() async => context;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyTimetableRepo implements StudentTimetableRepository {
  @override
  Future<List<AcademicTerm>> getTerms() async => [];

  @override
  Future<List<StudentEnrollmentDto>> getMyTimetable(int termId) async => [];
}

const _user = F01User(
  accountId: 101,
  role: F01Role.student,
  status: 'STUDYING',
  name: 'Sinh viên kiểm thử',
  studentCode: '23110001',
);

AcademicCourseAttempt _attempt(int id, int term, String gradeStatus) =>
    AcademicCourseAttempt(
      enrollmentId: id,
      sectionId: id + 100,
      sectionCode: 'SEC-$id',
      termId: term,
      academicYear: '2026–2027',
      termName: 'Học kỳ $term',
      termStartAt: DateTime.utc(2026, term == 1 ? 8 : 12, 1),
      processScore: 8,
      finalExamScore: 7,
      totalScore: term == 1 ? 7.4 : 8.2,
      gradeStatus: gradeStatus,
      resultStatus: gradeStatus == 'PUBLISHED' ? 'PASSED' : 'PENDING',
      submittedAt: DateTime.utc(2026, 12, 2),
    );

AcademicProgressDetails _progress({String creditStatus = 'CONFIRMED'}) =>
    AcademicProgressDetails(
      totalCredits: 150,
      earnedCredits: 30,
      remainingCredits: 120,
      creditStatus: creditStatus,
      gpa: 7.65,
      gpaStatus: 'AVAILABLE',
      courses: [
        AcademicCourseProgress(
          courseId: 1,
          code: 'MATH01',
          name: 'Giải tích',
          credits: 3,
          isRequired: true,
          status: 'PASSED',
          scoreStatus: 'AVAILABLE',
          attempts: [
            _attempt(11, 1, 'FINALIZED'),
            _attempt(12, 2, 'PUBLISHED'),
          ],
        ),
      ],
    );

RegistrationContextDto _openRegistrationContext() {
  final serverNow = DateTime.utc(2026, 12, 12, 8);
  final start = serverNow.subtract(const Duration(days: 1));
  final end = serverNow.add(const Duration(days: 1));
  return RegistrationContextDto(
    status: 'OPEN',
    serverTime: serverNow,
    roundNumber: 1,
    editablePhases: const [1, 2],
    windowStartAt: start,
    windowEndAt: end,
    term: AcademicTerm(
      id: 1,
      academicYear: '2026–2027',
      termName: 'Học kỳ 1',
      status: 'ACTIVE',
      maxCreditsPerTerm: 24,
      startAt: DateTime.utc(2026, 8),
      endAt: DateTime.utc(2027, 1),
      round1SeniorStartAt: start,
      round1JuniorStartAt: start,
      round1EndAt: end,
    ),
  );
}

Future<void> _pumpDashboard(
  WidgetTester tester,
  AcademicProgressDetails data, {
  double width = 393,
  double scale = 1,
  RegistrationContextDto? context,
}) async {
  tester.view.physicalSize = Size(width, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final progress = _ProgressRepo(data);
  await tester.pumpWidget(
    AcademicProgressRepositoryScope(
      repository: progress,
      child: StudentRegistrationRepositoryScope(
        repository: _RegistrationRepo(
          context ??
              RegistrationContextDto(
                status: 'CLOSED',
                serverTime: DateTime.utc(2026, 12, 12),
              ),
        ),
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: const StudentDashboard(authenticatedUser: _user),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(progress.calls, 1);
}

void main() {
  test(
    'maps P1 credits, GPA and distinct attempts without combining grades',
    () async {
      final dto = AcademicProgressDto(
        curriculumVersionId: 9,
        totalCredits: 150,
        earnedCredits: 30,
        remainingCredits: 120,
        creditStatus: 'CONFIRMED',
        gpa: 7.65,
        gpaStatus: 'AVAILABLE',
        courses: [
          AcademicCourseProgressDto(
            courseId: 1,
            course: CourseItemDto(
              code: 'MATH01',
              name: 'Giải tích',
              credits: 3,
            ),
            semester: 1,
            isRequired: true,
            status: 'PASSED',
            scoreStatus: 'AVAILABLE',
            attempts: [
              for (final (id, term, status) in [
                (11, 1, 'FINALIZED'),
                (12, 2, 'PUBLISHED'),
              ])
                AcademicCourseAttemptDto(
                  enrollmentId: id,
                  sectionId: id + 100,
                  sectionCode: 'SEC-$id',
                  termId: term,
                  academicYear: '2026–2027',
                  termName: 'Học kỳ $term',
                  termStartAt: DateTime.utc(2026, 8, 1),
                  processScore: 8,
                  finalExamScore: 7,
                  totalScore: term == 1 ? 7.4 : 8.2,
                  gradeStatus: status,
                  resultStatus: status == 'PUBLISHED' ? 'PASSED' : 'PENDING',
                  submittedAt: DateTime.utc(2026, 12, 2),
                ),
            ],
          ),
        ],
      );
      final result = await ServerpodAcademicProgressRepository.fromRpc(
        () async => dto,
      ).getMyProgress();
      expect(result?.totalCredits, 150);
      expect(result?.earnedCredits, 30);
      expect(result?.remainingCredits, 120);
      expect(result?.gpa, 7.65);
      expect(result?.gpaStatus, 'AVAILABLE');
      final attempts = result!.courses.single.attempts;
      expect(attempts.map((item) => item.enrollmentId), [11, 12]);
      expect(attempts.map((item) => item.sectionId), [111, 112]);
      expect(attempts.map((item) => item.termId), [1, 2]);
      expect(attempts.map((item) => item.gradeStatus), [
        'FINALIZED',
        'PUBLISHED',
      ]);
      expect(attempts.map((item) => item.totalScore), [7.4, 8.2]);
      expect(attempts.map((item) => item.resultStatus), ['PENDING', 'PASSED']);
    },
  );

  test('credit ratio only uses confirmed valid values', () {
    expect(_progress().completionRatio, 0.2);
    expect(_progress(creditStatus: 'POLICY_PENDING').completionRatio, isNull);
    expect(
      const AcademicProgressDetails(
        totalCredits: 0,
        earnedCredits: 5,
        creditStatus: 'CONFIRMED',
        gpaStatus: 'NO_DATA',
        courses: [],
      ).completionRatio,
      isNull,
    );
  });

  test(
    'P1 only exposes submitted FINALIZED and official PUBLISHED attempts',
    () {
      final finalized = _attempt(1, 1, 'FINALIZED');
      final published = _attempt(2, 2, 'PUBLISHED');
      expect(isVisibleStudentAttempt(finalized), isTrue);
      expect(isVisibleStudentAttempt(published), isTrue);
      expect(studentAttemptStatusLabel(finalized), 'Đã nộp · Chưa tính GPA');
      expect(studentAttemptStatusLabel(published), 'Đã công bố');
      expect(
        isVisibleStudentAttempt(
          AcademicCourseAttempt(
            enrollmentId: 3,
            sectionId: 3,
            sectionCode: 'SEC-3',
            termId: 3,
            academicYear: '2026–2027',
            termName: 'Học kỳ 3',
            termStartAt: DateTime.utc(2026, 12),
            gradeStatus: 'FINALIZED',
            resultStatus: 'PENDING',
            totalScore: 9,
          ),
        ),
        isFalse,
      );
      expect(
        isVisibleStudentAttempt(_attempt(4, 1, 'DRAFT')),
        isFalse,
      );
    },
  );

  testWidgets('dashboard shows confirmed donut, GPA and server window state', (
    tester,
  ) async {
    await _pumpDashboard(tester, _progress());
    expect(find.byKey(const ValueKey('student-credit-donut')), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
    expect(find.text('30 TC'), findsOneWidget);
    expect(find.text('120 TC'), findsOneWidget);
    expect(find.text('7.65'), findsOneWidget);
    expect(find.text('Hiện không có đợt đăng ký đang mở.'), findsOneWidget);
    expect(find.text('Sinh viên kiểm thử'), findsWidgets);
    expect(find.text('MSSV: 23110001'), findsWidgets);
    expect(
      find.text('Trạng thái học tập: Chưa có dữ liệu chính thức'),
      findsOneWidget,
    );
    expect(find.text('3.42'), findsNothing);
    expect(find.text('Lộ trình học tập'), findsNothing);
    expect(find.text('Trợ lý học vụ AI'), findsNothing);
  });

  testWidgets('pending credits hide donut and fabricated numbers', (
    tester,
  ) async {
    await _pumpDashboard(tester, _progress(creditStatus: 'POLICY_PENDING'));
    expect(find.byKey(const ValueKey('student-credit-donut')), findsNothing);
    expect(find.textContaining('quy tắc môn tự chọn'), findsOneWidget);
    expect(find.text('30 TC'), findsNothing);
  });

  testWidgets('open registration uses server window and actual term', (
    tester,
  ) async {
    await _pumpDashboard(
      tester,
      _progress(),
      context: _openRegistrationContext(),
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('student-registration-card')),
    );
    expect(find.text('Đang mở đăng ký đợt 1'), findsOneWidget);
    expect(find.text('2026–2027 · Học kỳ 1'), findsWidgets);
    expect(find.textContaining('Theo giờ máy chủ:'), findsOneWidget);
  });

  testWidgets(
    'today schedule has full-width empty state without fake classes',
    (
      tester,
    ) async {
      await tester.pumpWidget(
        StudentTimetableRepositoryScope(
          repository: _EmptyTimetableRepo(),
          child: const MaterialApp(
            home: StudentDashboard(authenticatedUser: _user),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hôm nay không có lịch học.'), findsOneWidget);
      expect(find.text('Lập trình Web'), findsNothing);
    },
  );

  testWidgets('chart supports two values and shows missing average clearly', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CourseComparisonChart(
            items: const [
              CourseScoreComparison(
                enrollmentId: 1,
                courseName: 'Giải tích',
                sectionCode: 'SEC-1',
                gradeStatus: 'PUBLISHED',
                personalScore: 8,
                classAverageScore: 7,
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      find.textContaining('Điểm của bạn', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('Trung bình lớp', findRichText: true),
      findsOneWidget,
    );
    expect(
      tester
          .getSize(find.byKey(const ValueKey('student-personal-score-1')))
          .height,
      greaterThan(
        tester
            .getSize(find.byKey(const ValueKey('student-class-score-1')))
            .height,
      ),
    );
    expect(find.text('8'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('student-class-average-unavailable')),
      findsNothing,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CourseComparisonChart(
            items: [
              CourseScoreComparison(
                enrollmentId: 2,
                courseName: 'Vật lý',
                sectionCode: 'SEC-2',
                gradeStatus: 'FINALIZED',
                personalScore: 6,
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      find.byKey(const ValueKey('student-class-average-unavailable')),
      findsOneWidget,
    );
    expect(
      tester
          .getSize(find.byKey(const ValueKey('student-personal-score-2')))
          .height,
      greaterThan(3),
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('student-class-score-2')))
          .data,
      '—',
    );
  });

  testWidgets('semester selection keeps repeat attempts separate', (
    tester,
  ) async {
    await _pumpDashboard(tester, _progress());
    await tester.ensureVisible(
      find.byKey(const ValueKey('student-term-selector')),
    );
    expect(find.byKey(const ValueKey('student-result-12')), findsOneWidget);
    expect(find.byKey(const ValueKey('student-result-11')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('student-term-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2026–2027 · Học kỳ 1').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('student-result-11')), findsOneWidget);
    expect(find.byKey(const ValueKey('student-result-12')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('student-result-11')));
    await tester.pumpAndSettle();
    expect(find.text('Đã nộp · Chưa tính GPA'), findsWidgets);
    expect(find.text('Tổng kết: 7.4/10'), findsOneWidget);
  });

  testWidgets('ineligible grade attempts never enter semester chart', (
    tester,
  ) async {
    final invalid = AcademicCourseAttempt(
      enrollmentId: 99,
      sectionId: 199,
      sectionCode: 'SEC-99',
      termId: 3,
      academicYear: '2026–2027',
      termName: 'Học kỳ 3',
      termStartAt: DateTime.utc(2026, 12),
      totalScore: 9,
      gradeStatus: 'FINALIZED',
      resultStatus: 'PENDING',
    );
    final data = AcademicProgressDetails(
      totalCredits: 150,
      earnedCredits: 30,
      remainingCredits: 120,
      creditStatus: 'CONFIRMED',
      gpaStatus: 'NO_DATA',
      courses: [
        AcademicCourseProgress(
          code: 'MATH01',
          name: 'Giải tích',
          credits: 3,
          isRequired: true,
          status: 'IN_PROGRESS',
          scoreStatus: 'NOT_PUBLISHED',
          attempts: [invalid],
        ),
      ],
    );
    await _pumpDashboard(tester, data);
    expect(find.byKey(const ValueKey('student-result-99')), findsNothing);
    expect(find.byKey(const ValueKey('student-term-selector')), findsNothing);
    expect(
      find.text('Chưa có lần học nào có điểm được phép xem.'),
      findsOneWidget,
    );
  });

  testWidgets('all main cards fill width and scroll below the header', (
    tester,
  ) async {
    await _pumpDashboard(tester, _progress());
    final creditWidth = tester
        .getSize(find.byKey(const ValueKey('student-credit-card')))
        .width;
    expect(
      tester.getSize(find.byKey(const ValueKey('student-today-card'))).width,
      creditWidth,
    );
    expect(
      tester
          .getSize(find.byKey(const ValueKey('student-registration-card')))
          .width,
      creditWidth,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('student-registration-card')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Trạng thái đăng ký học phần'), findsOneWidget);
    expect(
      tester
          .getTopLeft(find.byKey(const ValueKey('student-registration-card')))
          .dy,
      greaterThanOrEqualTo(0),
    );
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 360.0, 393.0, 432.0]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('student dashboard fits ${width.toInt()}px at ${scale}x', (
        tester,
      ) async {
        await _pumpDashboard(tester, _progress(), width: width, scale: scale);
        await tester.ensureVisible(
          find.byKey(const ValueKey('student-results-card')),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
