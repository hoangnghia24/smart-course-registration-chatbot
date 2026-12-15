import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/data/term_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/data/term_management_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_academic_term.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_term_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_detail_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_form_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_management_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_ui.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/term_management_quick_access.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';

class FakeTermRepository implements TermManagementRepository {
  List<AdminAcademicTerm> rows = [];
  bool failList = false;
  bool failDetails = false;
  Object? createError;
  Object? updateError;
  int lists = 0, details = 0, creates = 0, updates = 0;
  Completer<List<AdminAcademicTerm>>? pendingList;
  Completer<AdminAcademicTerm>? pendingCreate;
  Completer<AdminAcademicTerm>? pendingUpdate;
  AdminAcademicTerm? lastCreated;
  AdminAcademicTerm? lastUpdated;

  @override
  bool get supportsTermCoursePersistence => true;

  @override
  Future<List<AdminAcademicTerm>> getTerms() async {
    lists++;
    if (pendingList != null) return pendingList!.future;
    if (failList) throw StateError('offline');
    return List<AdminAcademicTerm>.from(rows);
  }

  @override
  Future<List<AdminTermCourse>> getTermCourses(int termId) async => const [];

  @override
  Future<List<AdminTermCourse>> saveTermCourses(
    int termId,
    List<int> courseIds,
  ) async => const [];

  @override
  Future<List<AdminTermCourse>> searchTermCourseCatalog({
    String query = '',
    int page = 1,
    int pageSize = 20,
  }) async => const [];

  @override
  Future<AdminAcademicTerm> getTermDetails(int termId) async {
    details++;
    if (failDetails) throw StateError('offline details');
    return rows.firstWhere((term) => term.id == termId);
  }

  @override
  Future<AdminAcademicTerm> createTerm(AdminAcademicTerm term) async {
    creates++;
    lastCreated = term;
    if (pendingCreate != null) return pendingCreate!.future;
    if (createError != null) throw createError!;
    final created = AdminAcademicTerm(
      id: rows.length + 1,
      academicYear: term.academicYear.trim(),
      termName: term.termName.trim(),
      status: term.status,
      maxCreditsPerTerm: term.maxCreditsPerTerm,
      startAt: term.startAt,
      endAt: term.endAt,
      phase1StartAt: term.phase1StartAt,
      phase1EndAt: term.phase1EndAt,
      phase2StartAt: term.phase2StartAt,
      phase2EndAt: term.phase2EndAt,
      round1SeniorStartAt: term.round1SeniorStartAt,
      round1JuniorStartAt: term.round1SeniorStartAt,
      round1EndAt: term.round1EndAt,
      round2SeniorStartAt: term.round2SeniorStartAt,
      round2JuniorStartAt: term.round2SeniorStartAt,
      round2EndAt: term.round2EndAt,
    );
    rows = [created, ...rows];
    return created;
  }

  @override
  Future<AdminAcademicTerm> updateTerm(AdminAcademicTerm term) async {
    updates++;
    lastUpdated = term;
    if (pendingUpdate != null) return pendingUpdate!.future;
    if (updateError != null) throw updateError!;
    final idx = rows.indexWhere((row) => row.id == term.id);
    if (idx != -1) {
      rows[idx] = term;
    }
    return term;
  }
}

AdminAcademicTerm sample({
  int id = 1,
  String name = 'Học kỳ 1',
  String year = '2026–2027',
  String status = 'ACTIVE',
  double credits = 24,
  bool legacy = false,
}) => AdminAcademicTerm(
  id: id,
  academicYear: year,
  termName: name,
  status: status,
  maxCreditsPerTerm: credits,
  startAt: DateTime.utc(2026, 8, 16, 17),
  endAt: DateTime.utc(2027, 1, 16, 16, 59, 59, 999),
  phase1StartAt: legacy ? null : DateTime.utc(2026, 8, 16, 17),
  phase1EndAt: legacy ? null : DateTime.utc(2026, 10, 31, 16, 59, 59, 999),
  phase2StartAt: legacy ? null : DateTime.utc(2026, 11, 1, 17),
  phase2EndAt: legacy ? null : DateTime.utc(2027, 1, 16, 16, 59, 59, 999),
  round1SeniorStartAt: legacy ? null : DateTime.utc(2026, 8, 10, 2, 15),
  round1JuniorStartAt: legacy ? null : DateTime.utc(2026, 8, 10, 2, 15),
  round1EndAt: legacy ? null : DateTime.utc(2026, 8, 15, 10, 30),
  round2SeniorStartAt: legacy ? null : DateTime.utc(2026, 8, 17, 2, 45),
  round2JuniorStartAt: legacy ? null : DateTime.utc(2026, 8, 17, 2, 45),
  round2EndAt: legacy ? null : DateTime.utc(2026, 8, 22, 10, 0),
);

Future<void> _pickDateAndTime(
  WidgetTester tester, {
  required String key,
  required int day,
  String? confirmTimeText,
  String? hourText,
  String? minuteText,
}) async {
  final button = find.byKey(ValueKey('f10-date-$key'));
  if (button.evaluate().isEmpty) {
    final delta = (key == 'startAt' || key == 'endAt') ? -150.0 : 150.0;
    await tester.scrollUntilVisible(
      button,
      delta,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();

  await tester.tap(find.text('$day').last);
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();

  final hasTime = key.startsWith('round');
  if (hasTime) {
    if (hourText != null && minuteText != null) {
      final switchButton = find.byIcon(Icons.keyboard_outlined);
      if (switchButton.evaluate().isNotEmpty) {
        await tester.tap(switchButton);
        await tester.pumpAndSettle();
      }
      final timeFields = find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(timeFields.at(0), hourText);
      await tester.enterText(timeFields.at(1), minuteText);
      await tester.pump();
    }
    await tester.tap(find.text(confirmTimeText ?? 'OK'));
    await tester.pumpAndSettle();
  }
}

void main() {
  late FakeTermRepository repo;
  setUp(() => repo = FakeTermRepository());

  testWidgets('danh sách hiển thị Loading, lỗi, retry và trạng thái rỗng', (
    tester,
  ) async {
    repo.pendingList = Completer<List<AdminAcademicTerm>>();
    await tester.pumpWidget(
      MaterialApp(home: TermManagementScreen(repository: repo)),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repo.pendingList!.completeError(StateError('offline'));
    repo.pendingList = null;
    await tester.pumpAndSettle();
    expect(find.text('Thử lại'), findsOneWidget);

    repo.failList = false;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có học kỳ nào.'), findsOneWidget);
  });

  testWidgets(
    'hiển thị đủ 4 trạng thái Backend, kết hợp đồng thời từ khóa + năm học + trạng thái và báo không tìm thấy khi lọc rỗng',
    (tester) async {
      repo.rows = [
        sample(id: 1, name: 'Học kỳ 1', year: '2026–2027', status: 'ACTIVE'),
        sample(id: 2, name: 'Học kỳ 2', year: '2026–2027', status: 'PLANNED'),
        sample(id: 3, name: 'Học kỳ 3', year: '2025–2026', status: 'CLOSED'),
        sample(
          id: 4,
          name: 'Học kỳ hè',
          year: '2025–2026',
          status: 'COMPLETED',
        ),
      ];
      await tester.pumpWidget(
        MaterialApp(home: TermManagementScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      expect(find.text('4 học kỳ'), findsOneWidget);
      expect(find.text('Đang diễn ra'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Dự kiến'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Dự kiến'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('Đã đóng'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Đã đóng'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('Hoàn thành'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Hoàn thành'), findsWidgets);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('f10-search')),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('f10-search')),
        'Học kỳ',
      );
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Năm học: Tất cả'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2025–2026').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trạng thái: Tất cả'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hoàn thành').last);
      await tester.pumpAndSettle();

      expect(find.text('Học kỳ hè'), findsOneWidget);
      expect(find.text('Học kỳ 1'), findsNothing);
      expect(find.text('Học kỳ 3'), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey('f10-search')),
        'không tồn tại',
      );
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy học kỳ phù hợp.'), findsOneWidget);
    },
  );

  testWidgets(
    'chi tiết hiển thị lỗi khi getTermDetails thất bại, bấm Thử lại tải được chi tiết và dữ liệu legacy hiện Chưa cấu hình',
    (tester) async {
      repo.rows = [sample(legacy: true)];
      repo.failDetails = true;
      await tester.pumpWidget(
        MaterialApp(home: TermDetailScreen(repository: repo, termId: 1)),
      );
      await tester.pumpAndSettle();

      expect(repo.details, 1);
      expect(find.textContaining('Không thể kết nối'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);

      repo.failDetails = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(repo.details, 2);
      expect(find.text('Chưa cấu hình'), findsWidgets);
      expect(find.text('24 tín chỉ'), findsOneWidget);
    },
  );

  testWidgets(
    'mở chi tiết rồi quay về không chỉnh sửa (bằng nút Header và Back hệ thống) không gọi lại getTerms()',
    (tester) async {
      repo.rows = [sample()];
      await tester.pumpWidget(
        MaterialApp(home: TermManagementScreen(repository: repo)),
      );
      await tester.pumpAndSettle();
      expect(repo.lists, 1);

      // Quay về bằng nút trở về trên Header
      await tester.tap(find.text('Xem chi tiết'));
      await tester.pumpAndSettle();
      expect(repo.details, 1);
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();
      expect(repo.lists, 1);

      // Quay về bằng Back button của hệ thống
      await tester.tap(find.text('Xem chi tiết'));
      await tester.pumpAndSettle();
      expect(repo.details, 2);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(repo.lists, 1);
      expect(find.text('Danh sách học kỳ'), findsOneWidget);
    },
  );

  testWidgets(
    'chỉnh sửa từ chi tiết thành công, quay về bằng Back hệ thống vẫn refresh danh sách',
    (tester) async {
      repo.rows = [sample()];
      await tester.pumpWidget(
        MaterialApp(home: TermManagementScreen(repository: repo)),
      );
      await tester.pumpAndSettle();
      expect(repo.lists, 1);

      await tester.tap(find.text('Xem chi tiết'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chỉnh sửa học kỳ'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Học kỳ 1'),
        'Học kỳ 1 Cập nhật',
      );
      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pumpAndSettle();

      expect(repo.updates, 1);
      expect(find.text('Học kỳ 1 Cập nhật'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(repo.lists, 2);
      expect(find.text('Học kỳ 1 Cập nhật'), findsOneWidget);
    },
  );

  testWidgets(
    'cập nhật thành công nhưng refresh chi tiết thất bại: báo lỗi tải lại riêng và khi quay về danh sách vẫn refresh',
    (tester) async {
      repo.rows = [sample()];
      await tester.pumpWidget(
        MaterialApp(home: TermManagementScreen(repository: repo)),
      );
      await tester.pumpAndSettle();
      expect(repo.lists, 1);

      await tester.tap(find.text('Xem chi tiết'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chỉnh sửa học kỳ'));
      await tester.pumpAndSettle();

      // Khi form lưu thành công và pop về TermDetailScreen, lần gọi getTermDetails kế tiếp sẽ lỗi
      repo.failDetails = true;
      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pumpAndSettle();

      expect(repo.updates, 1);
      expect(
        find.textContaining(
          'Đã lưu thay đổi nhưng không tải lại được chi tiết.',
        ),
        findsOneWidget,
      );

      // Quay về danh sách vẫn nhận biết _changed == true và gọi getTerms()
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();
      expect(repo.lists, 2);
    },
  );

  testWidgets(
    'form thêm mặc định PLANNED và 28 tín chỉ, chặn thiếu mốc, bấm Hủy không gọi RPC và không overflow ở màn hình hẹp',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(home: TermFormScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dự kiến'), findsOneWidget);
      expect(find.text('28'), findsWidgets);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('f10-date-round2EndAt')),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pump();
      expect(repo.creates, 0);
      await tester.scrollUntilVisible(
        find.text('Vui lòng chọn ngày bắt đầu và kết thúc học kỳ.'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Vui lòng chọn ngày bắt đầu và kết thúc học kỳ.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(repo.creates, 0);
    },
  );

  testWidgets(
    'Date Picker và Time Picker: hủy không đổi dữ liệu, mặc định 00:00 và 23:59, chọn đầy đủ 10 mốc và tạo học kỳ thành công đóng form refresh danh sách',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(home: TermManagementScreen(repository: repo)),
      );
      await tester.pumpAndSettle();
      expect(repo.lists, 1);

      await tester.tap(find.byKey(const ValueKey('f10-add')));
      await tester.pumpAndSettle();

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), '2027–2028');
      await tester.enterText(textFields.at(1), 'Học kỳ Mới');
      await tester.enterText(textFields.at(2), '24.25');

      // Chọn trạng thái ACTIVE
      await tester.tap(find.text('Dự kiến'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đang diễn ra').last);
      await tester.pumpAndSettle();

      // Thử mở DatePicker rồi Hủy -> vẫn hiển thị dd/mm/yyyy
      await tester.tap(find.byKey(const ValueKey('f10-date-startAt')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('dd/mm/yyyy'), findsNWidgets(6));

      // Thử mở DatePicker chọn ngày rồi Hủy ở TimePicker -> không lưu mốc đăng ký
      final regStartBtn = find.byKey(
        const ValueKey('f10-date-round1SeniorStartAt'),
      );
      await tester.scrollUntilVisible(
        regStartBtn,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(regStartBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('10').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('dd/mm/yyyy hh:mm'), findsNWidgets(6));

      // Chọn đầy đủ 10 mốc hợp lệ trong cùng tháng hiện tại của DatePicker
      await _pickDateAndTime(tester, key: 'startAt', day: 5);
      await _pickDateAndTime(tester, key: 'endAt', day: 25);
      await _pickDateAndTime(tester, key: 'phase1StartAt', day: 5);
      await _pickDateAndTime(tester, key: 'phase1EndAt', day: 12);
      await _pickDateAndTime(tester, key: 'phase2StartAt', day: 15);
      await _pickDateAndTime(tester, key: 'phase2EndAt', day: 25);

      // Đăng ký bắt đầu và kết thúc cùng ngày 2 (mặc định bắt đầu 00:00, kết thúc 23:59)
      await _pickDateAndTime(tester, key: 'round1SeniorStartAt', day: 2);
      await _pickDateAndTime(tester, key: 'round1JuniorStartAt', day: 2);
      await _pickDateAndTime(tester, key: 'round1EndAt', day: 2);

      // Điều chỉnh bắt đầu ngày 3 (00:00) và kết thúc ngày 4 (23:59)
      await _pickDateAndTime(tester, key: 'round2SeniorStartAt', day: 3);
      await _pickDateAndTime(tester, key: 'round2JuniorStartAt', day: 3);
      await _pickDateAndTime(tester, key: 'round2EndAt', day: 4);

      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pumpAndSettle();

      expect(repo.creates, 1);
      expect(repo.lists, 2);
      expect(find.text('Học kỳ Mới'), findsOneWidget);

      final created = repo.lastCreated!;
      expect(created.id, isNull);
      expect(created.academicYear, '2027–2028');
      expect(created.termName, 'Học kỳ Mới');
      expect(created.status, 'ACTIVE');
      expect(created.maxCreditsPerTerm, 28);

      final regStartVn = TermTime.inVietnam(created.round1SeniorStartAt!);
      final regEndVn = TermTime.inVietnam(created.round1EndAt!);
      expect(regStartVn.day, 2);
      expect(regStartVn.hour, 0);
      expect(regStartVn.minute, 0);
      expect(regEndVn.day, 2);
      expect(regEndVn.hour, 23);
      expect(regEndVn.minute, 59);
      expect(created.round1SeniorStartAt!.isUtc, isTrue);
      expect(created.round1EndAt!.isUtc, isTrue);
    },
  );

  testWidgets(
    'createTerm gặp lỗi TERM_EXISTS và chống double-submit giữ nguyên dữ liệu đã nhập',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      repo.pendingCreate = Completer<AdminAcademicTerm>();
      await tester.pumpWidget(
        MaterialApp(home: TermFormScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), '2026–2027');
      await tester.enterText(textFields.at(1), 'Học kỳ Trùng');

      await _pickDateAndTime(tester, key: 'startAt', day: 5);
      await _pickDateAndTime(tester, key: 'endAt', day: 25);
      await _pickDateAndTime(tester, key: 'phase1StartAt', day: 5);
      await _pickDateAndTime(tester, key: 'phase1EndAt', day: 12);
      await _pickDateAndTime(tester, key: 'phase2StartAt', day: 15);
      await _pickDateAndTime(tester, key: 'phase2EndAt', day: 25);
      await _pickDateAndTime(tester, key: 'round1SeniorStartAt', day: 1);
      await _pickDateAndTime(tester, key: 'round1JuniorStartAt', day: 1);
      await _pickDateAndTime(tester, key: 'round1EndAt', day: 2);
      await _pickDateAndTime(tester, key: 'round2SeniorStartAt', day: 3);
      await _pickDateAndTime(tester, key: 'round2JuniorStartAt', day: 3);
      await _pickDateAndTime(tester, key: 'round2EndAt', day: 4);

      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pump();
      expect(repo.creates, 1);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('f10-save')))
            .onPressed,
        isNull,
      );

      repo.pendingCreate!.completeError(
        AppException(code: 'TERM_EXISTS', message: 'Duplicate'),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Học kỳ đã tồn tại trong năm học này.'),
        findsWidgets,
      );
      expect(find.text('Học kỳ Trùng'), findsOneWidget);
      expect(repo.creates, 1);
    },
  );

  testWidgets(
    'form sửa nạp dữ liệu hiện có, hiển thị giờ hiện có trong picker, giữ nguyên 10 timestamp và tín chỉ 24.25 khi chỉ đổi tên, bấm Hủy không gọi updateTerm',
    (tester) async {
      final original = sample(credits: 24.25);
      repo.rows = [original];
      await tester.pumpWidget(
        MaterialApp(home: TermFormScreen(repository: repo, termId: 1)),
      );
      await tester.pumpAndSettle();

      expect(repo.details, 1);
      expect(find.text('2026–2027'), findsOneWidget);
      expect(find.text('Học kỳ 1'), findsOneWidget);
      expect(find.text('24.25'), findsOneWidget);
      // 2026-08-10 02:15 UTC == 10/08/2026 09:15 giờ Việt Nam
      final regStartBtn = find.byKey(
        const ValueKey('f10-date-round1SeniorStartAt'),
      );
      await tester.scrollUntilVisible(
        regStartBtn,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('10/08/2026 09:15'), findsNWidgets(2));

      // Mở picker cho trường đã có giá trị và bấm OK ngay -> phải giữ giờ hiện có 09:15
      await tester.tap(regStartBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('10/08/2026 09:15'), findsNWidgets(2));

      // Cuộn lên đầu form để chỉnh sửa tên học kỳ
      await tester.scrollUntilVisible(
        find.widgetWithText(TextField, 'Học kỳ 1'),
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Học kỳ 1'),
        'Học kỳ 1 Mới',
      );
      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pumpAndSettle();

      expect(repo.updates, 1);
      final updated = repo.lastUpdated!;
      expect(updated.id, 1);
      expect(updated.termName, 'Học kỳ 1 Mới');
      expect(updated.maxCreditsPerTerm, 24.25);
      expect(updated.startAt, original.startAt);
      expect(updated.endAt, original.endAt);
      expect(updated.phase1StartAt, original.phase1StartAt);
      expect(updated.phase1EndAt, original.phase1EndAt);
      expect(updated.phase2StartAt, original.phase2StartAt);
      expect(updated.phase2EndAt, original.phase2EndAt);
      expect(updated.round1SeniorStartAt, original.round1SeniorStartAt);
      expect(updated.round1EndAt, original.round1EndAt);
      expect(updated.round2SeniorStartAt, original.round2SeniorStartAt);
      expect(updated.round2EndAt, original.round2EndAt);
    },
  );

  testWidgets(
    'form sửa: dữ liệu legacy thiếu mốc bị yêu cầu bổ sung trước khi lưu và bấm Hủy không gọi updateTerm',
    (tester) async {
      repo.rows = [sample(legacy: true)];
      await tester.pumpWidget(
        MaterialApp(home: TermFormScreen(repository: repo, termId: 1)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pump();
      expect(repo.updates, 0);
      await tester.scrollUntilVisible(
        find.text(
          'Vui lòng cấu hình đầy đủ hai đợt giảng dạy và sáu mốc đăng ký.',
        ),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text(
          'Vui lòng cấu hình đầy đủ hai đợt giảng dạy và sáu mốc đăng ký.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(repo.updates, 0);
    },
  );

  testWidgets(
    'form sửa khóa gửi trùng trong lúc đang lưu và giữ nguyên dữ liệu khi RPC lỗi',
    (tester) async {
      repo.rows = [sample()];
      repo.pendingUpdate = Completer<AdminAcademicTerm>();
      await tester.pumpWidget(
        MaterialApp(home: TermFormScreen(repository: repo, termId: 1)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pump();
      expect(repo.updates, 1);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('f10-save')))
            .onPressed,
        isNull,
      );
      repo.pendingUpdate!.completeError(StateError('offline'));
      await tester.pumpAndSettle();
      expect(find.text('2026–2027'), findsWidgets);
      await tester.scrollUntilVisible(
        find.textContaining('Không thể kết nối'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Không thể kết nối'), findsWidgets);
      expect(repo.updates, 1);
    },
  );

  testWidgets('Student và Lecturer bị chặn trên toàn bộ màn hình F10', (
    tester,
  ) async {
    repo.rows = [sample()];
    final screens = <Widget>[
      TermManagementScreen(repository: repo),
      TermDetailScreen(repository: repo, termId: 1),
      TermFormScreen(repository: repo),
      TermFormScreen(repository: repo, termId: 1),
    ];

    for (final role in [F01Role.student, F01Role.lecturer]) {
      for (final screen in screens) {
        await tester.pumpWidget(
          MaterialApp(
            home: F01AuthScope(
              currentRole: role,
              authenticatedUser: null,
              isServerMode: false,
              child: F01RoleGuard(
                allowedRoles: const {F01Role.admin},
                child: screen,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f01-role-guard-blocked')),
          findsOneWidget,
        );
        expect(repo.lists, 0);
        expect(repo.details, 0);
        expect(repo.creates, 0);
        expect(repo.updates, 0);
      }
    }
  });

  testWidgets('Admin mở F10 qua route nghiệp vụ', (tester) async {
    repo.rows = [sample()];
    await tester.pumpWidget(
      MaterialApp(
        home: TermManagementRepositoryScope(
          repository: repo,
          child: F01AuthScope(
            currentRole: F01Role.admin,
            authenticatedUser: null,
            isServerMode: false,
            child: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => TermManagementQuickAccess.open(context),
                  child: const Text('Open F10'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open F10'));
    await tester.pumpAndSettle();
    expect(find.text('Danh sách học kỳ'), findsOneWidget);
    expect(repo.lists, 1);
  });
}
