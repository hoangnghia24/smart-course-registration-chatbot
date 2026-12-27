import 'dart:async';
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

    await tester.ensureVisible(find.text('Lưu tạm điểm từ file'));
    await tester.tap(find.text('Lưu tạm điểm từ file'));
    await tester.pumpAndSettle();
    expect(repo.uploads, 1);
    // Tải xong phải đọc lại trạng thái để khóa nút tải file.
    expect(repo.statusCalls, 2);
    expect(controller.error, isNull);
    expect(find.text('Đã lưu tạm điểm từ file'), findsOneWidget);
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

  testWidgets('grades already entered disable the extension action', (
    tester,
  ) async {
    final repo = _FakeGradeRepository()
      ..windowState = 'expired'
      ..gradesEntered = true;
    final controller = GradeEntryController(repo, section());
    await controller.refreshWindow();
    await tester.pumpWidget(
      MaterialApp(home: GradeUploadScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(controller.canRequestExtension, isFalse);
    expect(find.text('Gia hạn tự động 3 ngày'), findsNothing);
    await controller.extend();
    expect(repo.extensions, 0);
    controller.dispose();
  });

  test('backend grade rejection refreshes status and does not retry', () async {
    final repo = _FakeGradeRepository()..windowState = 'expired';
    final controller = GradeEntryController(repo, section());
    addTearDown(controller.dispose);
    await controller.refreshWindow();
    expect(controller.canRequestExtension, isTrue);

    repo.gradesEntered = true;
    await controller.extend();

    expect(repo.extensions, 1);
    expect(repo.statusCalls, 2);
    expect(controller.extensionActivatedLocally, isFalse);
    expect(controller.window?.canExtend, isFalse);
    expect(controller.canRequestExtension, isFalse);
    expect(controller.error, contains('không thể gia hạn'));
    await controller.extend();
    expect(repo.extensions, 1);
  });

  test(
    'unknown extension result requires successful status verification',
    () async {
      final repo = _FakeGradeRepository()
        ..windowState = 'expired'
        ..extensionError = StateError('connection lost');
      final controller = GradeEntryController(repo, section());
      addTearDown(controller.dispose);
      await controller.refreshWindow();

      repo.failStatus = true;
      await controller.extend();
      expect(repo.extensions, 1);
      expect(controller.extensionActivatedLocally, isFalse);
      expect(controller.canRequestExtension, isFalse);
      await controller.extend();
      expect(repo.extensions, 1);

      repo.failStatus = false;
      await controller.refreshWindow();
      expect(controller.canRequestExtension, isTrue);
    },
  );

  test('concurrent extension submissions send one request', () async {
    final pending = Completer<void>();
    final repo = _FakeGradeRepository()
      ..windowState = 'expired'
      ..pendingExtension = pending;
    final controller = GradeEntryController(repo, section());
    addTearDown(controller.dispose);
    await controller.refreshWindow();

    final first = controller.extend();
    final second = controller.extend();
    expect(repo.extensions, 1);
    expect(controller.extensionActivatedLocally, isFalse);
    pending.complete();
    await Future.wait([first, second]);
    expect(repo.extensions, 1);
    expect(controller.extensionActivatedLocally, isTrue);
    expect(controller.canRequestExtension, isFalse);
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

  test('ServerpodGradeEntryRepository maps F19 DTOs and enables F19 API', () {
    final repo = ServerpodGradeEntryRepository(
      Client('http://localhost:8080/'),
    );
    expect(repo.supportsF19Api, isTrue);

    final status = ServerpodGradeEntryRepository.mapWindowStatus(
      GradeWindowStatusDto(
        sectionId: 33,
        state: 'reopened',
        serverNow: DateTime.utc(2026, 12, 6, 10),
        canUpload: true,
        canEdit: true,
        canExtend: false,
        fileUploadedAt: DateTime.utc(2026, 12, 2),
        lockedAt: DateTime.utc(2026, 12, 3),
        startAt: DateTime.utc(2026, 12, 1),
        endAt: DateTime.utc(2026, 12, 3),
        extensionEndAt: DateTime.utc(2026, 12, 6),
        reopenStartAt: DateTime.utc(2026, 12, 6, 8),
        reopenEndAt: DateTime.utc(2026, 12, 7, 8),
      ),
    );
    expect(status.sectionId, 33);
    expect(status.state, 'reopened');
    expect(status.canUpload, isTrue);
    expect(status.canEdit, isTrue);
    expect(status.fileUploadedAt, DateTime.utc(2026, 12, 2));
    expect(status.lockedAt, DateTime.utc(2026, 12, 3));
    expect(status.reopenEndAt, DateTime.utc(2026, 12, 7, 8));

    final history = ServerpodGradeEntryRepository.mapHistory(
      GradeHistoryDto(
        action: 'GRADES_UPLOADED',
        createdAt: DateTime.utc(2026, 12, 6, 11),
        actorName: 'Giảng viên DEV PDF 3',
        details: 'Cập nhật 1 sinh viên',
      ),
    );
    expect(history.action, 'GRADES_UPLOADED');
    expect(history.actorName, 'Giảng viên DEV PDF 3');

    final preview = ServerpodGradeEntryRepository.mapPreview(
      GradePreviewDto(
        totalStudents: 2,
        validRows: 1,
        errorRows: 1,
        isValid: false,
        rows: [
          GradePreviewRowDto(
            rowNumber: 2,
            studentCode: '23110001',
            studentName: 'Nguyễn Văn A',
            processScore: 7.5,
            finalExamScore: 8.5,
            totalScore: 8.0,
          ),
        ],
        errors: [
          GradeValidationErrorDto(
            rowNumber: 3,
            studentCode: '23110002',
            message: 'Thiếu điểm cuối kỳ.',
          ),
        ],
      ),
    );
    expect(preview.isValid, isFalse);
    expect(preview.rows.single.processScore, 7.5);
    expect(preview.rows.single.finalExamScore, 8.5);
    expect(preview.rows.single.totalScore, 8.0);
    expect(preview.errors.single.message, 'Thiếu điểm cuối kỳ.');
  });

  testWidgets('LecturerRosterScreen shows studentName and filters by name', (
    tester,
  ) async {
    final repo = _FakeGradeRepository()
      ..roster = [
        RegisteredStudentDto(
          studentId: 1,
          studentCode: '23110001',
          studentName: 'Nguyễn Minh An',
          schoolEmail: '23110001@hcmute.edu.vn',
          enrollmentId: 10,
          registeredAt: DateTime.utc(2026, 9, 1),
          status: 'ENROLLED',
        ),
        RegisteredStudentDto(
          studentId: 2,
          studentCode: '23110002',
          studentName: 'Trần Bảo Bình',
          schoolEmail: '23110002@hcmute.edu.vn',
          enrollmentId: 11,
          registeredAt: DateTime.utc(2026, 9, 1),
          status: 'ENROLLED',
        ),
      ];

    await tester.pumpWidget(
      MaterialApp(
        home: LecturerRosterScreen(repository: repo, section: section()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nguyễn Minh An'), findsOneWidget);
    expect(find.textContaining('MSSV: 23110001'), findsOneWidget);
    expect(find.text('Trần Bảo Bình'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Bảo Bình');
    await tester.pumpAndSettle();
    expect(find.text('Trần Bảo Bình'), findsOneWidget);
    expect(find.text('Nguyễn Minh An'), findsNothing);
  });

  testWidgets(
    'invalid preview shows errors without upload and double tap sends one upload',
    (tester) async {
      final pendingUpload = Completer<int>();
      final repo = _FakeGradeRepository()
        ..customPreview = const GradePreview(
          totalStudents: 1,
          validRows: 0,
          errorRows: 1,
          isValid: false,
          rows: [],
          errors: [
            GradeValidationError(
              rowNumber: 2,
              studentCode: '23110001',
              message: 'Điểm tổng kết ngoài khoảng 0..10.',
            ),
          ],
        );
      final controller = GradeEntryController(repo, section());
      await controller.refreshWindow();
      addTearDown(() {
        if (!pendingUpload.isCompleted) pendingUpload.complete(1);
      });

      await tester.pumpWidget(
        MaterialApp(home: GradeUploadScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chọn tệp Excel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kiểm tra dữ liệu'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Điểm tổng kết ngoài khoảng 0..10.'),
        findsOneWidget,
      );
      expect(find.text('Lưu tạm điểm từ file'), findsNothing);
      expect(repo.uploads, 0);

      repo.customPreview = null;
      repo.pendingUpload = pendingUpload;
      await tester.tap(find.text('Chọn file khác'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kiểm tra dữ liệu'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Lưu tạm điểm từ file'));
      await tester.tap(find.text('Lưu tạm điểm từ file'));
      await tester.pump();
      await tester.tap(
        find.text('Lưu tạm điểm từ file'),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(repo.uploads, 1);

      pendingUpload.complete(1);
      await tester.pumpAndSettle();
      expect(find.text('Đã lưu tạm điểm từ file'), findsOneWidget);
      controller.dispose();
    },
  );
}

class _FakeGradeRepository implements GradeEntryRepository {
  @override
  Future<List<AcademicTerm>> gradeTerms() async => [];
  @override
  Future<List<CourseSectionDto>> gradeSections(int termId) async => [];
  @override
  Future<SectionGradeSheetDto> sectionGrades(int sectionId) =>
      throw UnimplementedError();
  @override
  bool get supportsF19Api => f19ApiAvailable;

  bool f19ApiAvailable = true;
  int uploads = 0;
  int extensions = 0;
  int statusCalls = 0;
  bool failStatusAfterFirst = false;
  bool failStatus = false;
  bool gradesEntered = false;
  Object? extensionError;
  Completer<void>? pendingExtension;
  String windowState = 'open';
  DateTime endAt = DateTime.utc(2026, 12, 20);
  List<CourseSectionDto> sections = [];
  List<RegisteredStudentDto> roster = [];
  GradePreview? customPreview;
  Completer<int>? pendingUpload;
  @override
  Future<PickedGradeFile?> pickFile() async =>
      PickedGradeFile('Diem_OOSE_01.xlsx', Uint8List.fromList([1, 2]));
  @override
  Future<GradePreview> validate(int sectionId, Uint8List bytes) async =>
      customPreview ??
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
    if (pendingUpload != null) return pendingUpload!.future;
    return 1;
  }

  @override
  Future<SectionGradeSheetDto> saveDrafts(
    int sectionId,
    List<GradeDraftInput> rows,
  ) => throw UnimplementedError();
  @override
  Future<int> lock(int sectionId) => throw UnimplementedError();

  @override
  Future<List<GradeWindowStatus>> termStatuses(int termId) async => [
    for (final section in await adminSections()) await status(section.id),
  ];

  @override
  Future<GradeWindowStatus> status(int sectionId) async {
    statusCalls++;
    if (failStatus || (failStatusAfterFirst && statusCalls > 1)) {
      throw StateError('status connection lost');
    }
    return GradeWindowStatus(
      sectionId: sectionId,
      state: windowState,
      serverNow: DateTime.utc(2026, 12, 4),
      canUpload: windowState == 'open' || windowState == 'extension',
      canEdit: windowState == 'open' || windowState == 'extension',
      canExtend: windowState == 'expired' && !gradesEntered,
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
    if (pendingExtension != null) await pendingExtension!.future;
    if (gradesEntered) {
      throw AppException(
        code: 'GRADES_ALREADY_ENTERED',
        message: 'Grades already entered',
      );
    }
    if (extensionError case final failure?) throw failure;
    windowState = 'extension';
  }

  @override
  Future<List<GradeHistory>> history(int sectionId) async => [];
  @override
  Future<List<CourseSectionDto>> mySections() async => [];
  @override
  Future<List<CourseSectionDto>> adminSections() async => sections;
  @override
  Future<List<RegisteredStudentDto>> students(int sectionId) async => roster;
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
