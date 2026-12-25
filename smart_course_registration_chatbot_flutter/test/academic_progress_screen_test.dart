import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/core/widgets/shared_app_header.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_repository.dart';

class _FakeRepository implements AcademicProgressRepository {
  _FakeRepository(this.call);
  final Future<AcademicProgressDetails?> Function() call;
  int count = 0;

  @override
  Future<AcademicProgressDetails?> getMyProgress() {
    count++;
    return call();
  }
}

// Dữ liệu chỉ trong TEST, không được đưa vào luồng chạy thật.
const _data = AcademicProgressDetails(
  totalCredits: 150,
  earnedCredits: 86,
  remainingCredits: 64,
  creditStatus: 'CONFIRMED',
  gpa: null,
  gpaStatus: 'POLICY_PENDING',
  courses: [
    AcademicCourseProgress(
      code: 'CS101',
      name: 'Lập trình hướng đối tượng',
      credits: 3,
      semester: 1,
      isRequired: true,
      groupCode: 'CSN',
      groupName: 'Cơ sở ngành',
      groupOrder: 1,
      itemOrder: 1,
      status: 'PASSED',
      score: 9,
      scoreStatus: 'AVAILABLE',
    ),
    AcademicCourseProgress(
      code: 'CS102',
      name: 'Toán rời rạc',
      credits: 3,
      semester: 2,
      isRequired: true,
      groupCode: 'CSN',
      groupName: 'Cơ sở ngành',
      groupOrder: 1,
      itemOrder: 2,
      status: 'FAILED',
      score: null,
      scoreStatus: 'NOT_PUBLISHED',
    ),
    AcademicCourseProgress(
      code: 'CS103',
      name: 'Hệ quản trị CSDL',
      credits: 3,
      semester: 3,
      isRequired: true,
      groupCode: 'CN',
      groupName: 'Chuyên ngành',
      groupOrder: 2,
      itemOrder: 1,
      status: 'IN_PROGRESS',
      score: null,
      scoreStatus: 'NO_DATA',
    ),
    AcademicCourseProgress(
      code: 'CS104',
      name: 'Bảo mật mạng',
      credits: 3,
      semester: 4,
      isRequired: false,
      groupCode: 'CN',
      groupName: 'Chuyên ngành',
      groupOrder: 2,
      itemOrder: 2,
      status: 'NOT_STARTED',
      score: null,
      scoreStatus: 'POLICY_PENDING',
    ),
  ],
);

Future<void> _show(WidgetTester tester, _FakeRepository repository) async {
  await tester.pumpWidget(
    MaterialApp(
      home: AcademicProgressScreen(repository: repository),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(
  WidgetTester tester,
  Finder target,
) async {
  await tester.scrollUntilVisible(
    target,
    190,
    scrollable: find
        .descendant(
          of: find.byKey(const ValueKey('f23-scroll-view')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('hiện điểm trung bình và xếp loại từng học kỳ, cả năm', (
    tester,
  ) async {
    final data = AcademicProgressDetails(
      creditStatus: 'CONFIRMED',
      gpa: 7.4,
      gpa4: 2.94,
      gpaStatus: 'AVAILABLE',
      courses: const [],
      years: [
        AcademicYearSummaryDto(
          academicYear: '2025-2026',
          gpa: 7.41,
          gpa4: 2.95,
          classification: 'Khá',
          status: 'PARTIAL',
          registeredCredits: 36,
          passedCredits: 15,
          terms: [
            AcademicTermSummaryDto(
              termIds: [1],
              termName: 'HK1',
              gpa: 8.35,
              gpa4: 3.62,
              classification: 'Xuất sắc',
              status: 'AVAILABLE',
              registeredCredits: 18,
              passedCredits: 15,
            ),
            AcademicTermSummaryDto(
              termIds: [2],
              termName: 'HK2',
              status: 'PENDING',
              registeredCredits: 18,
              passedCredits: 0,
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: AcademicProgressScreen(
          repository: _FakeRepository(() async => data),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Cả năm'), 200);
    expect(find.text('Thang 4: 2.94'), findsOneWidget);
    expect(find.text('Năm học 2025-2026'), findsOneWidget);
    expect(find.text('ĐTB 8.35 · thang 4: 3.62'), findsOneWidget);
    expect(find.text('Xuất sắc'), findsOneWidget);
    expect(find.text('Chưa có điểm công bố'), findsOneWidget);
    expect(find.text('Đạt 0/18 tín chỉ · chờ công bố điểm'), findsOneWidget);
    expect(find.text('ĐTB 7.41 · thang 4: 2.95'), findsOneWidget);
    expect(find.text('Khá'), findsOneWidget);
    expect(find.text('Đạt 15/36 tín chỉ · tạm tính'), findsOneWidget);
  });

  testWidgets('F23 sử dụng SharedAppHeader dùng chung', (tester) async {
    await _show(tester, _FakeRepository(() async => _data));
    expect(find.byType(SharedAppHeader), findsOneWidget);
    expect(find.byKey(const ValueKey('f23-back')), findsOneWidget);
    expect(find.text('KẾT QUẢ HỌC TẬP'), findsOneWidget);
  });

  testWidgets('F23 hiển thị tín chỉ thực và GPA đang chờ quy chế', (
    tester,
  ) async {
    await _show(tester, _FakeRepository(() async => _data));
    expect(find.text('Bảng điểm học tập'), findsOneWidget);
    expect(find.byKey(const ValueKey('f23-gpa')), findsOneWidget);
    expect(find.byKey(const ValueKey('f23-credits')), findsOneWidget);
    expect(find.text('Chờ quy chế tính GPA'), findsOneWidget);
    expect(find.text('86'), findsOneWidget);
    expect(find.text('Trong 150 tín chỉ CTĐT'), findsOneWidget);
    expect(find.text('3.24'), findsNothing); // Không dùng số mẫu trong Figma.
  });

  testWidgets('F23 không bịa số tín chỉ khi backend trả null', (tester) async {
    final nullCredits = AcademicProgressDetails(
      totalCredits: null,
      earnedCredits: null,
      remainingCredits: null,
      creditStatus: 'POLICY_PENDING',
      gpa: null,
      gpaStatus: 'NO_DATA',
      courses: _data.courses,
    );
    await _show(tester, _FakeRepository(() async => nullCredits));
    expect(find.text('Tổng tín chỉ chưa xác định'), findsOneWidget);
    expect(find.text('Chưa có môn nào đạt'), findsOneWidget);
    expect(find.text('86'), findsNothing);
    expect(find.text('150'), findsNothing);
  });

  testWidgets('F23 ẩn số dù backend gửi số khi chính sách chờ xác nhận', (
    tester,
  ) async {
    await _show(
      tester,
      _FakeRepository(
        () async => const AcademicProgressDetails(
          totalCredits: 150,
          earnedCredits: 86,
          remainingCredits: 64,
          creditStatus: 'POLICY_PENDING',
          gpaStatus: 'NO_DATA',
          courses: [],
        ),
      ),
    );
    expect(find.text('86'), findsNothing);
    expect(find.text('Trong 150 tín chỉ CTĐT'), findsNothing);
    expect(find.byKey(const ValueKey('f23-remaining-credits')), findsNothing);
    expect(find.textContaining('quy tắc môn tự chọn'), findsOneWidget);
  });

  testWidgets('F23 fail-safe với creditStatus lạ và NO_DATA', (tester) async {
    for (final status in ['NO_DATA', 'UNKNOWN']) {
      await _show(
        tester,
        _FakeRepository(
          () async => AcademicProgressDetails(
            totalCredits: 150,
            earnedCredits: 86,
            remainingCredits: 64,
            creditStatus: status,
            gpaStatus: 'NO_DATA',
            courses: const [],
          ),
        ),
      );
      expect(find.text('86'), findsNothing);
      expect(find.text('Trong 150 tín chỉ CTĐT'), findsNothing);
    }
  });

  testWidgets('F23 giữ tín chỉ thập phân và số không được xác nhận', (
    tester,
  ) async {
    await _show(
      tester,
      _FakeRepository(
        () async => const AcademicProgressDetails(
          totalCredits: 150.5,
          earnedCredits: 0,
          remainingCredits: 150.5,
          creditStatus: 'CONFIRMED',
          gpaStatus: 'NO_DATA',
          courses: [],
        ),
      ),
    );
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Trong 150.5 tín chỉ CTĐT'), findsOneWidget);
    expect(find.text('Tín chỉ còn thiếu: 150.5'), findsOneWidget);
    expect(find.text('Chưa có môn nào đạt'), findsOneWidget);
  });

  testWidgets('F23 hiển thị đầy đủ bốn trạng thái học phần', (tester) async {
    await _show(tester, _FakeRepository(() async => _data));
    expect(find.text('Đã đạt (1)'), findsOneWidget);
    expect(find.text('Chưa đạt (1)'), findsOneWidget);
    expect(find.text('Đang học (1)'), findsOneWidget);
    expect(find.text('Chưa học (1)'), findsOneWidget);
    await _scrollTo(tester, find.byKey(const ValueKey('f23-course-CS104')));
    expect(find.byKey(const ValueKey('f23-course-CS104')), findsOneWidget);
  });

  testWidgets('F23 lọc đúng môn chưa đạt', (tester) async {
    await _show(tester, _FakeRepository(() async => _data));
    await _scrollTo(tester, find.byKey(const ValueKey('f23-filter-failed')));
    await tester.tap(find.byKey(const ValueKey('f23-filter-failed')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f23-course-CS102')), findsOneWidget);
    expect(find.byKey(const ValueKey('f23-course-CS101')), findsNothing);
  });

  testWidgets('F23 không hiển thị điểm khi chưa công bố', (tester) async {
    await _show(tester, _FakeRepository(() async => _data));
    await _scrollTo(tester, find.byKey(const ValueKey('f23-course-CS102')));
    expect(find.byKey(const ValueKey('f23-score-CS102')), findsOneWidget);
    expect(find.text('Chưa công bố'), findsOneWidget);
  });

  testWidgets('F23 có trạng thái đang tải', (tester) async {
    final completer = Completer<AcademicProgressDetails?>();
    await tester.pumpWidget(
      MaterialApp(
        home: AcademicProgressScreen(
          repository: _FakeRepository(() => completer.future),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('f23-loading')), findsOneWidget);
    completer.complete(_data);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f23-credits')), findsOneWidget);
  });

  testWidgets('F23 xử lý sinh viên chưa có dữ liệu tiến độ', (tester) async {
    await _show(tester, _FakeRepository(() async => null));
    expect(find.byKey(const ValueKey('f23-unavailable')), findsOneWidget);
  });

  testWidgets('F23 xử lý sai quyền', (tester) async {
    await _show(
      tester,
      _FakeRepository(() async => throw Exception('FORBIDDEN')),
    );
    expect(find.byKey(const ValueKey('f23-error')), findsOneWidget);
    expect(find.textContaining('không có quyền'), findsOneWidget);
  });

  testWidgets('F23 phân biệt hết phiên và tài khoản ngừng hoạt động', (
    tester,
  ) async {
    await _show(
      tester,
      _FakeRepository(() async => throw Exception('AUTH_REQUIRED')),
    );
    expect(find.textContaining('đăng nhập đã hết hạn'), findsOneWidget);
    await _show(
      tester,
      _FakeRepository(() async => throw Exception('ACCOUNT_INACTIVE')),
    );
    expect(find.textContaining('không có quyền'), findsOneWidget);
  });

  testWidgets('F23 có thể thử lại sau lỗi mạng', (tester) async {
    var fail = true;
    final repo = _FakeRepository(() async {
      if (fail) throw Exception('network error');
      return _data;
    });
    await _show(tester, repo);
    expect(find.byKey(const ValueKey('f23-error')), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f23-credits')), findsOneWidget);
    expect(repo.count, 2);
  });

  testWidgets('F23 hiển thị đủ năm bộ lọc trên màn hình 390px', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _show(tester, _FakeRepository(() async => _data));

    final first = find.byKey(const ValueKey('f23-filter-all'));
    final last = find.byKey(const ValueKey('f23-filter-notStarted'));
    expect(find.byKey(const ValueKey('f23-status-filters')), findsOneWidget);
    for (final name in [
      'all',
      'passed',
      'failed',
      'inProgress',
      'notStarted',
    ]) {
      final rect = tester.getRect(find.byKey(ValueKey('f23-filter-$name')));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(390));
    }
    // Hai trạng thái mở rộng xuống hàng thay vì bị cắt ở mép phải.
    expect(
      tester.getTopLeft(last).dy,
      greaterThan(tester.getTopLeft(first).dy),
    );
  });

  testWidgets('F23 không tràn bố cục ở 320dp', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _show(tester, _FakeRepository(() async => _data));
    expect(tester.takeException(), isNull);
    for (final name in [
      'all',
      'passed',
      'failed',
      'inProgress',
      'notStarted',
    ]) {
      final rect = tester.getRect(find.byKey(ValueKey('f23-filter-$name')));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(320));
    }
  });

  testWidgets('F23 có vạch trạng thái xanh và đỏ theo kết quả API', (
    tester,
  ) async {
    await _show(tester, _FakeRepository(() async => _data));
    final passed = find.byKey(const ValueKey('f23-status-stripe-CS101'));
    final failed = find.byKey(const ValueKey('f23-status-stripe-CS102'));
    await _scrollTo(tester, passed);
    expect(tester.widget<ColoredBox>(passed).color, const Color(0xFF16865B));
    await _scrollTo(tester, failed);
    expect(tester.widget<ColoredBox>(failed).color, const Color(0xFFD93448));
  });

  testWidgets(
    'F21/F23 hiển thị 3 thành phần điểm cho FINALIZED, không hiện Điểm tạm thời và không đổi GPA/tín chỉ',
    (tester) async {
      final data = AcademicProgressDetails(
        curriculumVersionId: 1,
        totalCredits: 150,
        earnedCredits: 106,
        remainingCredits: 44,
        creditStatus: 'CONFIRMED',
        gpa: null,
        gpaStatus: 'POLICY_PENDING',
        courses: [
          AcademicCourseProgress(
            code: 'ITIN421085',
            name: 'Thực tập Tốt Nghiệp',
            credits: 2,
            semester: 7,
            isRequired: true,
            status: 'IN_PROGRESS',
            statusDetail: 'CURRENTLY_ENROLLED',
            score: null,
            scoreStatus: 'NOT_PUBLISHED',
            processScore: 8.0,
            finalExamScore: 9.0,
            totalScore: 8.7,
            gradeStatus: 'FINALIZED',
            submittedAt: DateTime.utc(2026, 12, 6, 11, 10),
          ),
          const AcademicCourseProgress(
            code: 'DRAFT01',
            name: 'Môn đang nháp điểm',
            credits: 3,
            semester: 7,
            isRequired: true,
            status: 'IN_PROGRESS',
            statusDetail: 'CURRENTLY_ENROLLED',
            score: null,
            scoreStatus: 'NOT_PUBLISHED',
            gradeStatus: 'DRAFT',
          ),
          const AcademicCourseProgress(
            code: 'NONE01',
            name: 'Môn chưa nhập điểm',
            credits: 3,
            semester: 7,
            isRequired: true,
            status: 'IN_PROGRESS',
            statusDetail: 'CURRENTLY_ENROLLED',
            score: null,
            scoreStatus: 'NOT_PUBLISHED',
            gradeStatus: 'NOT_ENTERED',
          ),
        ],
      );

      await _show(tester, _FakeRepository(() async => data));

      // GPA và tín chỉ tích lũy không bị thay đổi.
      expect(find.text('106'), findsOneWidget);
      expect(find.text('Chờ quy chế tính GPA'), findsOneWidget);
      expect(find.textContaining('Điểm tạm thời'), findsNothing);

      final itin = find.byKey(
        const ValueKey('f21-grade-components-ITIN421085'),
      );
      await _scrollTo(tester, itin);
      expect(itin, findsOneWidget);
      expect(find.text('Quá trình: 8.0'), findsOneWidget);
      expect(find.text('Cuối kỳ: 9.0'), findsOneWidget);
      expect(find.text('Tổng kết: 8.7'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('f23-score-ITIN421085')))
            .data,
        '—',
      );

      // DRAFT và NOT_ENTERED không hiển thị bảng điểm thành phần và vẫn hiện dấu gạch ngang.
      expect(
        find.byKey(const ValueKey('f21-grade-components-DRAFT01')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('f21-grade-components-NONE01')),
        findsNothing,
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('f23-score-DRAFT01')))
            .data,
        '—',
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('f23-score-NONE01')))
            .data,
        '—',
      );
    },
  );

  testWidgets('F21 chỉ hiện thành phần do API cấp và giữ điểm 0 hợp lệ', (
    tester,
  ) async {
    const data = AcademicProgressDetails(
      creditStatus: 'NO_DATA',
      gpaStatus: 'POLICY_PENDING',
      courses: [
        AcademicCourseProgress(
          code: 'ZERO',
          name: 'Môn có điểm không',
          credits: 3,
          isRequired: true,
          status: 'FAILED',
          score: 0,
          scoreStatus: 'AVAILABLE',
        ),
        AcademicCourseProgress(
          code: 'HIDDEN',
          name: 'Môn chưa công bố',
          credits: 3,
          isRequired: true,
          status: 'IN_PROGRESS',
          score: 7,
          scoreStatus: 'NOT_PUBLISHED',
        ),
      ],
    );
    await _show(tester, _FakeRepository(() async => data));

    await _scrollTo(tester, find.byKey(const ValueKey('f23-course-ZERO')));
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('f23-score-ZERO'))).data,
      '0',
    );
    expect(
      find.byKey(const ValueKey('f21-grade-components-ZERO')),
      findsNothing,
    );
    await _scrollTo(tester, find.byKey(const ValueKey('f23-course-HIDDEN')));
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('f23-score-HIDDEN'))).data,
      '—',
    );
    expect(
      find.byKey(const ValueKey('f21-grade-components-HIDDEN')),
      findsNothing,
    );
  });
}
