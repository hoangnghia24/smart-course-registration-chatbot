import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_view_models.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/grade_entry_controller.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/admin_grade_screens.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/lecturer_grade_screens.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  CourseSectionDto section() => CourseSectionDto(
    id: 1,
    sectionCode: 'OOSE_01',
    courseId: 1,
    courseCode: 'OOSE',
    courseName: 'Công nghệ Phần mềm HĐT',
    credits: 3,
    termId: 1,
    academicYear: '2026–2027',
    termName: 'HK1',
    teachingPhase: 1,
    lecturerId: 1,
    lecturerCode: 'GV01',
    capacity: 40,
    minimumEnrollment: 0,
    reservedSeats: 0,
    currentEnrollment: 1,
    availableSeats: 39,
    autoAssignmentCapacity: 40,
    status: 'IN_PROGRESS',
    timetable: [],
  );

  testWidgets('valid file is previewed before upload confirmation', (
    tester,
  ) async {
    final repo = _FakeGradeRepository()..failStatusAfterFirst = true;
    final controller = GradeEntryController(repo, section());
    await controller.refreshWindow();
    await tester.pumpWidget(
      MaterialApp(home: GradeUploadScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chọn tệp Excel'), findsOneWidget);
    expect(repo.uploads, 0);

    await tester.tap(find.text('Chọn tệp Excel'));
    await tester.pumpAndSettle();
    expect(find.text('Diem_OOSE_01.xlsx'), findsOneWidget);
    await tester.tap(find.text('Kiểm tra dữ liệu'));
    await tester.pumpAndSettle();
    expect(find.text('File hợp lệ · Xem trước điểm'), findsOneWidget);
    expect(repo.uploads, 0);

    await tester.ensureVisible(find.text('Xác nhận cập nhật điểm'));
    await tester.tap(find.text('Xác nhận cập nhật điểm'));
    await tester.pumpAndSettle();
    expect(repo.uploads, 1);
    expect(repo.statusCalls, 1);
    expect(controller.error, isNull);
    expect(find.text('Cập nhật điểm thành công'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('expired lecturer can activate only the first extension', (
    tester,
  ) async {
    final repo = _FakeGradeRepository()..windowState = 'expired';
    final controller = GradeEntryController(repo, section());
    await controller.refreshWindow();
    await tester.pumpWidget(
      MaterialApp(home: GradeUploadScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gia hạn tự động 3 ngày'), findsOneWidget);
    expect(find.text('Chọn tệp Excel'), findsNothing);
    await tester.tap(find.text('Gia hạn tự động 3 ngày'));
    await tester.pumpAndSettle();
    expect(repo.extensions, 1);
    expect(find.text('Gia hạn tự động 3 ngày'), findsNothing);
    expect(find.text('Chọn tệp Excel'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('committed extension stays activated when status refresh fails', (
    tester,
  ) async {
    final repo = _FakeGradeRepository()
      ..windowState = 'expired'
      ..failStatusAfterFirst = true;
    final controller = GradeEntryController(repo, section());
    await controller.refreshWindow();
    await tester.pumpWidget(
      MaterialApp(home: GradeUploadScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gia hạn tự động 3 ngày'));
    await tester.pumpAndSettle();
    expect(repo.extensions, 1);
    expect(controller.extensionActivatedLocally, isTrue);
    expect(controller.error, isNull);
    expect(find.text('Gia hạn tự động 3 ngày'), findsNothing);
    expect(find.text('Tải lại trạng thái'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('admin sees backend state and opens deadline form', (
    tester,
  ) async {
    final repo = _FakeGradeRepository()..sections = [section()];
    await tester.pumpWidget(
      MaterialApp(home: AdminGradeSectionsScreen(repository: repo)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Công nghệ Phần mềm HĐT'), findsOneWidget);
    expect(find.text('Đang trong hạn'), findsOneWidget);
    await tester.tap(find.text('Thiết lập / điều chỉnh thời hạn'));
    await tester.pumpAndSettle();
    expect(find.text('THỜI GIAN NHẬP ĐIỂM'), findsOneWidget);
    expect(find.text('Lưu thời hạn nhập điểm'), findsOneWidget);
  });

  testWidgets('stale open status cannot enable upload after server deadline', (
    tester,
  ) async {
    final repo = _FakeGradeRepository()..endAt = DateTime.utc(2026, 12, 4);
    final controller = GradeEntryController(repo, section());
    await controller.refreshWindow();
    expect(controller.canUploadNow, isFalse);
    await tester.pumpWidget(
      MaterialApp(home: GradeUploadScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chọn tệp Excel'), findsNothing);
    expect(find.text('Đã hết hạn · đang làm mới trạng thái'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('admin cannot reset initial deadline after extension', (
    tester,
  ) async {
    final repo = _FakeGradeRepository()
      ..sections = [section()]
      ..windowState = 'extension';
    await tester.pumpWidget(
      MaterialApp(home: AdminGradeSectionsScreen(repository: repo)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thiết lập / điều chỉnh thời hạn'));
    await tester.pumpAndSettle();
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Lưu thời hạn nhập điểm'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets(
    'admin keeps section list visible when F19 status API is absent',
    (
      tester,
    ) async {
      final repo = _FakeGradeRepository()
        ..sections = [section()]
        ..f19ApiAvailable = false;
      await tester.pumpWidget(
        MaterialApp(home: AdminGradeSectionsScreen(repository: repo)),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('OOSE_01'), findsWidgets);
      expect(find.text('Trạng thái F19 chưa có API'), findsOneWidget);
      expect(repo.statusCalls, 0);
    },
  );

  test(
    'lecturer does not request unavailable F19 status during roster load',
    () async {
      final repo = _FakeGradeRepository()..f19ApiAvailable = false;
      final controller = GradeEntryController(repo, section());
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.error, isNull);
      expect(controller.canUploadNow, isFalse);
      expect(repo.statusCalls, 0);
    },
  );
}

class _FakeGradeRepository implements GradeEntryRepository {
  @override
  bool get supportsF19Api => f19ApiAvailable;

  bool f19ApiAvailable = true;
  int uploads = 0;
  int extensions = 0;
  int statusCalls = 0;
  bool failStatusAfterFirst = false;
  String windowState = 'open';
  DateTime endAt = DateTime.utc(2026, 12, 20);
  List<CourseSectionDto> sections = [];
  @override
  Future<PickedGradeFile?> pickFile() async =>
      PickedGradeFile('Diem_OOSE_01.xlsx', Uint8List.fromList([1, 2]));
  @override
  Future<GradePreview> validate(int sectionId, Uint8List bytes) async =>
      GradePreview(
        totalStudents: 1,
        validRows: 1,
        errorRows: 0,
        isValid: true,
        rows: [
          GradePreviewRow(
            rowNumber: 2,
            studentCode: '23110001',
            studentName: 'Nguyễn Văn A',
            processScore: 8,
            finalExamScore: 9,
            totalScore: 8.5,
          ),
        ],
        errors: [],
      );
  @override
  Future<int> upload(int sectionId, Uint8List bytes) async {
    uploads++;
    return 1;
  }

  @override
  Future<GradeWindowStatus> status(int sectionId) async {
    statusCalls++;
    if (failStatusAfterFirst && statusCalls > 1) {
      throw StateError('status connection lost');
    }
    return GradeWindowStatus(
      sectionId: sectionId,
      state: windowState,
      serverNow: DateTime.utc(2026, 12, 4),
      canUpload: windowState == 'open' || windowState == 'extension',
      canExtend: windowState == 'expired',
      startAt: DateTime.utc(2026, 12, 1),
      endAt: endAt,
      extensionEndAt: windowState == 'extension'
          ? DateTime.utc(2026, 12, 7)
          : null,
    );
  }

  @override
  Future<void> download(int sectionId, String sectionCode) async {}
  @override
  Future<void> extend(int sectionId) async {
    extensions++;
    windowState = 'extension';
  }

  @override
  Future<List<GradeHistory>> history(int sectionId) async => [];
  @override
  Future<List<CourseSectionDto>> mySections() async => [];
  @override
  Future<List<CourseSectionDto>> adminSections() async => sections;
  @override
  Future<List<RegisteredStudentDto>> students(int sectionId) async => [];
  @override
  Future<void> setWindow(int sectionId, DateTime start, DateTime end) async {}
  @override
  Future<GradeWindowStatus> decide(
    int sectionId,
    bool approve,
    String reason,
    DateTime? start,
    DateTime? end,
  ) => status(sectionId);
}
