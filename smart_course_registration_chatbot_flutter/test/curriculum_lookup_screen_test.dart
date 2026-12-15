import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_flutter/features/curriculum_lookup/curriculum_lookup_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/curriculum_lookup/data/curriculum_lookup_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_session_repository.dart';

class _FakeRepository implements CurriculumLookupRepository {
  _FakeRepository(this.load);
  final Future<CurriculumDetails?> Function() load;
  int calls = 0;

  @override
  Future<CurriculumDetails?> getMyCurriculum() {
    calls++;
    return load();
  }
}

class _FakeProgress implements AcademicProgressRepository {
  _FakeProgress(this.load);
  final Future<AcademicProgressDetails?> Function() load;
  int calls = 0;

  @override
  Future<AcademicProgressDetails?> getMyProgress() {
    calls++;
    return load();
  }
}

AcademicProgressDetails _progress({
  String creditStatus = 'CONFIRMED',
  double? total = 10,
  double? earned = 5,
  double? remaining = 5,
  List<AcademicCourseProgress>? courses,
}) => AcademicProgressDetails(
  creditStatus: creditStatus,
  totalCredits: total,
  earnedCredits: earned,
  remainingCredits: remaining,
  gpaStatus: 'NO_DATA',
  courses:
      courses ??
      const [
        AcademicCourseProgress(
          code: ' cs101 ',
          name: 'A',
          credits: 3,
          isRequired: true,
          status: 'PASSED',
          scoreStatus: 'NO_DATA',
        ),
        AcademicCourseProgress(
          code: 'CS102',
          name: 'B',
          credits: 4,
          isRequired: false,
          status: 'IN_PROGRESS',
          scoreStatus: 'NO_DATA',
        ),
        AcademicCourseProgress(
          code: 'CS103',
          name: 'C',
          credits: 3,
          isRequired: true,
          status: 'FAILED',
          scoreStatus: 'NO_DATA',
        ),
      ],
);

// Chỉ là dữ liệu test, KHÔNG được truyền vào ứng dụng chính.
const _testCurriculum = CurriculumDetails(
  code: 'CNTT',
  name: 'Công nghệ thông tin',
  majorCode: '7480201',
  versionCode: '2026',
  effectiveYear: 2026,
  versionStatus: 'published',
  items: [
    CurriculumCourse(
      code: 'CS101',
      name: 'Nhập môn lập trình',
      credits: 3,
      semester: 1,
      isRequired: true,
      groupCode: 'DC',
      groupName: 'Khối kiến thức đại cương',
      groupOrder: 1,
      itemOrder: 1,
    ),
    CurriculumCourse(
      code: 'CS102',
      name: 'Cấu trúc dữ liệu',
      credits: 4,
      semester: 1,
      isRequired: false,
      groupCode: 'CSN',
      groupName: 'Khối kiến thức cơ sở ngành',
      groupOrder: 2,
      itemOrder: 1,
    ),
    CurriculumCourse(
      code: 'CS103',
      name: 'Cơ sở dữ liệu',
      credits: 3,
      semester: 2,
      isRequired: true,
      groupCode: 'CSN',
      groupName: 'Khối kiến thức cơ sở ngành',
      groupOrder: 2,
      itemOrder: 2,
    ),
  ],
);

Future<void> _render(
  WidgetTester tester,
  CurriculumLookupRepository repo, [
  AcademicProgressRepository? progress,
]) async {
  await tester.pumpWidget(
    MaterialApp(
      home: CurriculumLookupScreen(
        repository: repo,
        progressRepository: progress,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'F04 combines confirmed F23 credits and normalized course statuses',
    (tester) async {
      await _render(
        tester,
        _FakeRepository(() async => _testCurriculum),
        _FakeProgress(() async => _progress()),
      );
      expect(find.text('50% hoàn thành'), findsOneWidget);
      expect(find.text('Tổng tín chỉ CTĐT: 10 TC'), findsOneWidget);
      expect(find.text('Đã tích lũy: 5 TC'), findsOneWidget);
      expect(find.text('Còn lại: 5 TC'), findsOneWidget);
      expect(find.byKey(const ValueKey('f04-progress-bar')), findsOneWidget);
      expect(find.text('Đã đạt'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('f04-group-group:CSN')),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Khối kiến thức cơ sở ngành'));
      await tester.pumpAndSettle();
      expect(find.text('Đang học'), findsOneWidget);
      expect(find.text('Chưa đạt'), findsOneWidget);
    },
  );

  testWidgets(
    'F23 policy pending never displays confirmed numbers or zero percent',
    (tester) async {
      await _render(
        tester,
        _FakeRepository(() async => _testCurriculum),
        _FakeProgress(() async => _progress(creditStatus: 'POLICY_PENDING')),
      );
      expect(
        find.byKey(const ValueKey('f04-progress-unconfirmed')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('f04-progress-percent')), findsNothing);
      expect(find.byKey(const ValueKey('f04-progress-bar')), findsNothing);
      expect(find.text('Đã tích lũy: Chưa xác định'), findsOneWidget);
      expect(find.text('Đã đạt'), findsOneWidget);
    },
  );

  testWidgets('F23 error leaves F04 visible and retry succeeds', (
    tester,
  ) async {
    var attempt = 0;
    final progress = _FakeProgress(() async {
      if (++attempt == 1) throw Exception('Network offline');
      return _progress();
    });
    await _render(
      tester,
      _FakeRepository(() async => _testCurriculum),
      progress,
    );
    expect(find.text('Công nghệ thông tin'), findsOneWidget);
    expect(find.byKey(const ValueKey('f04-progress-error')), findsOneWidget);
    expect(find.text('Chưa xác định'), findsOneWidget);
    await tester.tap(find.text('Tải lại tiến độ'));
    await tester.pumpAndSettle();
    expect(find.text('50% hoàn thành'), findsOneWidget);
    expect(progress.calls, 2);
  });

  testWidgets('F23 null and missing course remain unknown', (tester) async {
    await _render(
      tester,
      _FakeRepository(() async => _testCurriculum),
      _FakeProgress(() async => null),
    );
    expect(
      find.byKey(const ValueKey('f04-progress-unavailable')),
      findsOneWidget,
    );
    expect(find.text('Chưa xác định'), findsOneWidget);
    expect(find.text('Chưa học'), findsNothing);
  });

  testWidgets('F04 renders while F23 is still loading', (tester) async {
    final pending = Completer<AcademicProgressDetails?>();
    await tester.pumpWidget(
      MaterialApp(
        home: CurriculumLookupScreen(
          repository: _FakeRepository(() async => _testCurriculum),
          progressRepository: _FakeProgress(() => pending.future),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Công nghệ thông tin'), findsOneWidget);
    expect(find.byKey(const ValueKey('f04-progress-loading')), findsOneWidget);
    pending.complete(_progress());
    await tester.pumpAndSettle();
    expect(find.text('50% hoàn thành'), findsOneWidget);
  });

  testWidgets('confirmed but incomplete credits do not show a percent', (
    tester,
  ) async {
    await _render(
      tester,
      _FakeRepository(() async => _testCurriculum),
      _FakeProgress(() async => _progress(earned: null)),
    );
    expect(find.byKey(const ValueKey('f04-progress-percent')), findsNothing);
    expect(find.text('Tổng tín chỉ CTĐT: 10 TC'), findsOneWidget);
    expect(find.text('Đã tích lũy: Chưa xác định'), findsOneWidget);
  });

  testWidgets('expired F23 session has a specific message and keeps F04', (
    tester,
  ) async {
    await _render(
      tester,
      _FakeRepository(() async => _testCurriculum),
      _FakeProgress(() async => throw Exception('AUTH_REQUIRED')),
    );
    expect(find.text('Công nghệ thông tin'), findsOneWidget);
    expect(find.textContaining('Phiên đăng nhập đã hết hạn'), findsOneWidget);
    expect(find.text('Chưa xác định'), findsOneWidget);
  });

  testWidgets(
    'duplicate F23 code is ambiguous, official NOT_STARTED is shown',
    (tester) async {
      final data = _progress(
        courses: const [
          AcademicCourseProgress(
            code: 'CS101',
            name: 'A',
            credits: 3,
            isRequired: true,
            status: 'PASSED',
            scoreStatus: 'NO_DATA',
          ),
          AcademicCourseProgress(
            code: ' cs101 ',
            name: 'A',
            credits: 3,
            isRequired: true,
            status: 'FAILED',
            scoreStatus: 'NO_DATA',
          ),
          AcademicCourseProgress(
            code: 'CS102',
            name: 'B',
            credits: 4,
            isRequired: false,
            status: 'NOT_STARTED',
            scoreStatus: 'NO_DATA',
          ),
        ],
      );
      await _render(
        tester,
        _FakeRepository(() async => _testCurriculum),
        _FakeProgress(() async => data),
      );
      expect(find.text('Chưa xác định'), findsOneWidget);
      expect(find.text('Đã đạt'), findsNothing);
      await tester.tap(find.text('Tự chọn'));
      await tester.pumpAndSettle();
      expect(find.text('Chưa học'), findsOneWidget);
    },
  );

  testWidgets('duplicate F04 code never borrows a course status', (
    tester,
  ) async {
    final duplicated = CurriculumDetails(
      code: _testCurriculum.code,
      name: _testCurriculum.name,
      majorCode: _testCurriculum.majorCode,
      versionCode: _testCurriculum.versionCode,
      effectiveYear: _testCurriculum.effectiveYear,
      versionStatus: _testCurriculum.versionStatus,
      items: [_testCurriculum.items.first, _testCurriculum.items.first],
    );
    await _render(
      tester,
      _FakeRepository(() async => duplicated),
      _FakeProgress(() async => _progress()),
    );
    expect(find.text('Đã đạt'), findsNothing);
    expect(find.text('Chưa xác định'), findsNWidgets(2));
  });

  testWidgets('changing progress source clears old student data', (
    tester,
  ) async {
    final oldResponse = Completer<AcademicProgressDetails?>();
    final old = _FakeProgress(() => oldResponse.future);
    final next = _FakeProgress(() async => _progress(earned: 8, remaining: 2));
    final curriculum = _FakeRepository(() async => _testCurriculum);
    await tester.pumpWidget(
      MaterialApp(
        home: CurriculumLookupScreen(
          repository: curriculum,
          progressRepository: old,
        ),
      ),
    );
    await tester.pump();
    await tester.pumpWidget(
      MaterialApp(
        home: CurriculumLookupScreen(
          repository: curriculum,
          progressRepository: next,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('80% hoàn thành'), findsOneWidget);
    oldResponse.complete(_progress(earned: 1, remaining: 9));
    await tester.pumpAndSettle();
    expect(find.text('80% hoàn thành'), findsOneWidget);
    expect(find.text('10% hoàn thành'), findsNothing);
  });

  testWidgets('shared session avoids a duplicate progress request', (
    tester,
  ) async {
    final source = _FakeProgress(() async => _progress());
    final session = AcademicProgressSessionRepository(source);
    await session.getMyProgress();
    await _render(
      tester,
      _FakeRepository(() async => _testCurriculum),
      session,
    );
    expect(source.calls, 1);
    expect(find.text('50% hoàn thành'), findsOneWidget);
    session.dispose();
  });

  testWidgets('F04 hiển thị CTĐT và học phần từ repository', (tester) async {
    await _render(tester, _FakeRepository(() async => _testCurriculum));

    expect(find.text('Công nghệ thông tin'), findsOneWidget);
    expect(find.text('Bản 2026'), findsOneWidget);
    expect(find.text('Khối kiến thức đại cương'), findsOneWidget);
    expect(find.text('Nhập môn lập trình'), findsOneWidget);
    expect(
      find.textContaining('CS101 · 3 TC · Bắt buộc · HK 1'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('f04-progress-card')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('f04-progress-unavailable')),
      findsOneWidget,
    );
    expect(find.textContaining('57%'), findsNothing);
  });

  testWidgets('F04 lọc đúng học phần bắt buộc và tự chọn', (tester) async {
    await _render(tester, _FakeRepository(() async => _testCurriculum));

    await tester.tap(find.text('Tự chọn'));
    await tester.pumpAndSettle();
    // Khối tự chọn phải tự mở khi là khối đầu tiên của bộ lọc.
    expect(find.byKey(const ValueKey('f04-group-group:CSN')), findsOneWidget);
    expect(find.text('Cấu trúc dữ liệu'), findsOneWidget);
    expect(find.text('Nhập môn lập trình'), findsNothing);
    expect(find.byKey(const ValueKey('f04-filter-bar')), findsOneWidget);

    await tester.tap(find.text('Bắt buộc'));
    await tester.pumpAndSettle();
    expect(find.text('Nhập môn lập trình'), findsOneWidget);
    expect(find.text('Cấu trúc dữ liệu'), findsNothing);
  });

  testWidgets('F04 có trạng thái loading', (tester) async {
    final completer = Completer<CurriculumDetails?>();
    await tester.pumpWidget(
      MaterialApp(
        home: CurriculumLookupScreen(
          repository: _FakeRepository(() => completer.future),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('f04-loading')), findsOneWidget);
    completer.complete(_testCurriculum);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f04-curriculum-name')), findsOneWidget);
  });

  testWidgets('F04 thông báo chưa gán CTĐT', (tester) async {
    await _render(tester, _FakeRepository(() async => null));
    expect(find.byKey(const ValueKey('f04-unassigned')), findsOneWidget);
  });

  testWidgets('F04 hiển thị CTĐT không có học phần', (tester) async {
    const emptyCurriculum = CurriculumDetails(
      code: 'CNTT',
      name: 'Công nghệ thông tin',
      majorCode: '7480201',
      versionCode: '2026',
      effectiveYear: 2026,
      versionStatus: 'published',
      items: [],
    );
    await _render(tester, _FakeRepository(() async => emptyCurriculum));
    expect(find.byKey(const ValueKey('f04-empty-items')), findsOneWidget);
  });

  testWidgets('F04 thông báo sai quyền', (tester) async {
    await _render(
      tester,
      _FakeRepository(() async => throw Exception('FORBIDDEN')),
    );
    expect(find.byKey(const ValueKey('f04-error')), findsOneWidget);
    expect(find.textContaining('không có quyền'), findsOneWidget);
    expect(find.text('Công nghệ thông tin'), findsNothing);
  });

  testWidgets('F04 nhóm theo khối kiến thức và không gộp theo học kỳ', (
    tester,
  ) async {
    await _render(tester, _FakeRepository(() async => _testCurriculum));
    expect(find.text('Khối kiến thức đại cương'), findsOneWidget);
    expect(find.byKey(const ValueKey('f04-group-group:DC')), findsOneWidget);
    // ListView chỉ dựng những mục đang gần vùng nhìn thấy; khối thứ hai
    // có thể chưa được dựng, nên cần cuộn tới nó trước khi tìm tên.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('f04-group-group:CSN')),
      160,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 12,
    );
    await tester.pumpAndSettle();
    expect(find.text('Khối kiến thức cơ sở ngành'), findsOneWidget);
    expect(find.byKey(const ValueKey('f04-group-group:CSN')), findsOneWidget);
    await tester.tap(find.text('Khối kiến thức cơ sở ngành'));
    await tester.pumpAndSettle();
    expect(find.text('Cơ sở dữ liệu'), findsOneWidget);
  });

  testWidgets('F04 chưa có nhóm thì hiện chú thích không tự đoán nhóm', (
    tester,
  ) async {
    const noGroup = CurriculumDetails(
      code: 'CNTT',
      name: 'Công nghệ thông tin',
      majorCode: '7480201',
      versionCode: '2026',
      effectiveYear: 2026,
      versionStatus: 'published',
      items: [
        CurriculumCourse(
          code: 'CS999',
          name: 'Học phần chưa phân nhóm',
          credits: 2,
          semester: 3,
          isRequired: true,
        ),
      ],
    );
    await _render(tester, _FakeRepository(() async => noGroup));
    expect(find.text('Học kỳ 3 (chưa phân nhóm)'), findsOneWidget);
    expect(find.text('Học phần chưa phân nhóm'), findsOneWidget);
  });

  testWidgets('F04 lỗi mạng và thử lại thành công', (tester) async {
    var attempt = 0;
    final repo = _FakeRepository(() async {
      attempt++;
      if (attempt == 1) throw Exception('Network offline');
      return _testCurriculum;
    });
    await _render(tester, repo);
    expect(find.byKey(const ValueKey('f04-error')), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Công nghệ thông tin'), findsOneWidget);
    expect(repo.calls, 2);
  });
}
