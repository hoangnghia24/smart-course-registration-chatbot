import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_view_models.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/admin_grade_screens.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/grade_edit_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/grade_entry_controller.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/grade_sheet_editor.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/lecturer_grade_screens.dart';

final _section = CourseSectionDto(
  id: 1,
  sectionCode: 'OOSE_01',
  courseId: 1,
  courseCode: 'OOSE',
  courseName: 'Công nghệ phần mềm',
  credits: 3,
  termId: 1,
  academicYear: '2026-2027',
  termName: 'HK1',
  teachingPhase: 1,
  lecturerId: 1,
  lecturerCode: 'GV01',
  capacity: 40,
  minimumEnrollment: 0,
  reservedSeats: 0,
  currentEnrollment: 2,
  availableSeats: 38,
  autoAssignmentCapacity: 40,
  status: 'IN_PROGRESS',
  timetable: [],
);

/// Máy chủ giả giữ đúng luật: tải một lần, lưu tạm, khóa, gia hạn.
class _Server implements GradeEntryRepository {
  String state = 'open';
  bool uploaded = false;
  bool extensionUsed = false;
  Object? saveError;
  final saves = <List<GradeDraftInput>>[];
  int locks = 0;
  int extensions = 0;
  Map<int, List<double?>> drafts = {
    1: [null, null, null],
    2: [null, null, null],
  };
  Map<int, List<double?>> official = {
    1: [null, null, null],
    2: [null, null, null],
  };

  bool get _editable => const {'open', 'extension', 'reopened'}.contains(state);

  @override
  bool get supportsF19Api => true;

  @override
  Future<GradeWindowStatus> status(int sectionId) async => GradeWindowStatus(
    sectionId: sectionId,
    state: state,
    serverNow: DateTime.utc(2026, 12, 4),
    canUpload: _editable && !uploaded,
    canEdit: _editable,
    canExtend: state == 'locked' && !extensionUsed,
    startAt: DateTime.utc(2026, 12, 1),
    endAt: DateTime.utc(2026, 12, 20),
    extensionEndAt: extensionUsed ? DateTime.utc(2026, 12, 20) : null,
    fileUploadedAt: uploaded ? DateTime.utc(2026, 12, 3) : null,
    lockedAt: state == 'locked' ? DateTime.utc(2026, 12, 4) : null,
  );

  SectionGradeSheetDto get _sheet => SectionGradeSheetDto(
    sectionId: 1,
    sectionCode: 'OOSE_01',
    courseCode: 'OOSE',
    courseName: 'Công nghệ phần mềm',
    credits: 3,
    termId: 1,
    gradeState: 'DRAFT',
    hasDraft: drafts.values.any((d) => d.any((v) => v != null)),
    rows: [
      for (final id in [1, 2])
        SectionGradeRowDto(
          enrollmentId: id,
          studentId: id,
          studentCode: '2311000$id',
          studentName: id == 1 ? 'Nguyễn Minh An' : 'Trần Bảo Bình',
          processScore: official[id]![0],
          finalExamScore: official[id]![1],
          score: official[id]![2],
          draftProcessScore: drafts[id]![0],
          draftFinalExamScore: drafts[id]![1],
          draftScore: drafts[id]![2],
          gradeStatus: 'NOT_ENTERED',
          resultStatus: 'PENDING',
        ),
    ],
  );

  @override
  Future<SectionGradeSheetDto> sectionGrades(int sectionId) async => _sheet;

  @override
  Future<SectionGradeSheetDto> saveDrafts(
    int sectionId,
    List<GradeDraftInput> rows,
  ) async {
    if (saveError case final error?) throw error;
    saves.add(rows);
    for (final row in rows) {
      drafts[row.enrollmentId] = [
        row.processScore,
        row.finalExamScore,
        row.totalScore,
      ];
    }
    return _sheet;
  }

  @override
  Future<int> lock(int sectionId) async {
    locks++;
    official = {
      for (final id in [1, 2])
        id: drafts[id]!.contains(null) ? official[id]! : drafts[id]!,
    };
    drafts = {
      1: [null, null, null],
      2: [null, null, null],
    };
    state = 'locked';
    return 2;
  }

  @override
  Future<void> extend(int sectionId) async {
    extensions++;
    extensionUsed = true;
    state = 'extension';
  }

  @override
  Future<GradeWindowStatus> decide(
    int sectionId,
    bool approve,
    String reason,
    DateTime? start,
    DateTime? end,
  ) async {
    if (saveError case final error?) throw error;
    return status(sectionId);
  }

  @override
  Future<PickedGradeFile?> pickFile() async =>
      PickedGradeFile('Diem.xlsx', Uint8List.fromList([1]));

  @override
  Future<GradePreview> validate(int sectionId, Uint8List bytes) async =>
      const GradePreview(
        totalStudents: 2,
        validRows: 2,
        errorRows: 0,
        isValid: true,
        rows: [],
        errors: [],
      );

  @override
  Future<int> upload(int sectionId, Uint8List bytes) async {
    uploaded = true;
    drafts = {
      1: [8, 9, 8.5],
      2: [6, 7, 6.5],
    };
    return 2;
  }

  @override
  Future<List<RegisteredStudentDto>> students(int sectionId) async => [];

  @override
  Future<List<GradeHistory>> history(int sectionId) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Finder _field(String column, String code) =>
    find.byKey(ValueKey('grade-$column-$code'));

final _save = find.byKey(const ValueKey('grade-edit-save'));
final _lock = find.byKey(const ValueKey('grade-edit-lock'));

bool _enabled(WidgetTester tester, Finder finder) =>
    tester.widget<ButtonStyleButton>(finder).onPressed != null;

Future<GradeEntryController> _open(WidgetTester tester, _Server server) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final controller = GradeEntryController(server, _section);
  await controller.refreshWindow();
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => GradeEditScreen(controller: controller),
            ),
          ),
          child: const Text('mở'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('mở'));
  await tester.pumpAndSettle();
  return controller;
}

Future<void> _fill(
  WidgetTester tester,
  String code,
  List<String> scores,
) async {
  const columns = ['process', 'final', 'total'];
  for (var i = 0; i < 3; i++) {
    await tester.enterText(_field(columns[i], code), scores[i]);
  }
  await tester.pump();
}

void main() {
  testWidgets('lưu tạm chỉ gửi dòng đã sửa và chưa khóa điểm', (tester) async {
    final server = _Server();
    final controller = await _open(tester, server);
    expect(_enabled(tester, _save), isFalse);

    await _fill(tester, '23110001', ['8,5', '9', '8.8']);
    expect(find.textContaining('chưa lưu'), findsOneWidget);
    await tester.tap(_save);
    await tester.pumpAndSettle();

    final row = server.saves.single.single;
    expect(row.enrollmentId, 1);
    expect(
      [row.processScore, row.finalExamScore, row.totalScore],
      [8.5, 9, 8.8],
    );
    expect(server.locks, 0);
    expect(find.textContaining('Đã lưu tạm'), findsOneWidget);
    expect(_enabled(tester, _save), isFalse);
    // Vẫn sửa tiếp được sau khi lưu tạm.
    expect(_field('process', '23110001'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('điểm sai bị báo ngay và không lưu được', (tester) async {
    final server = _Server();
    final controller = await _open(tester, server);

    await tester.enterText(_field('process', '23110001'), '11');
    await tester.pump();
    expect(find.text('Điểm Quá trình phải là số từ 0 đến 10.'), findsOneWidget);
    expect(_enabled(tester, _save), isFalse);
    expect(_enabled(tester, _lock), isFalse);

    await _fill(tester, '23110001', ['5', '6', '9']);
    expect(
      find.text('Điểm Tổng kết phải nằm giữa điểm Quá trình và điểm Cuối kỳ.'),
      findsOneWidget,
    );
    expect(_enabled(tester, _save), isFalse);

    // Chữ cái không gõ vào được.
    await tester.enterText(_field('total', '23110001'), 'abc');
    await tester.pump();
    expect(server.saves, isEmpty);
    controller.dispose();
  });

  testWidgets('còn sinh viên thiếu điểm thì không khóa được', (tester) async {
    final server = _Server();
    final controller = await _open(tester, server);
    await _fill(tester, '23110001', ['8', '9', '8.5']);

    await tester.tap(_lock);
    await tester.pumpAndSettle();
    expect(server.locks, 0);
    expect(
      find.textContaining('Còn 1 sinh viên chưa đủ điểm'),
      findsOneWidget,
    );
    // Danh sách tự lọc còn sinh viên thiếu điểm.
    expect(find.text('Trần Bảo Bình'), findsOneWidget);
    expect(find.text('Nguyễn Minh An'), findsNothing);
    controller.dispose();
  });

  testWidgets('lưu chính thức khóa điểm, muốn sửa phải gia hạn', (
    tester,
  ) async {
    final server = _Server();
    final controller = await _open(tester, server);
    await _fill(tester, '23110001', ['8', '9', '8.5']);
    await _fill(tester, '23110002', ['6', '7', '6.5']);

    await tester.tap(_lock);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem lại'));
    await tester.pumpAndSettle();
    expect(server.locks, 0);

    await tester.tap(_lock);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Khóa điểm'));
    await tester.pumpAndSettle();
    expect(server.saves.single, hasLength(2));
    expect(server.locks, 1);
    expect(find.text('Đã khóa điểm'), findsOneWidget);
    expect(_field('process', '23110001'), findsNothing);
    expect(_save, findsNothing);
    expect(_lock, findsNothing);
    expect(find.text('8.5'), findsOneWidget);

    await tester.tap(find.text('Gia hạn tự động 3 ngày'));
    await tester.pumpAndSettle();
    expect(server.extensions, 1);
    expect(_field('process', '23110001'), findsOneWidget);
    expect(_lock, findsOneWidget);
    controller.dispose();
  });

  testWidgets('rời màn hình khi chưa lưu thì phải xác nhận', (tester) async {
    final server = _Server();
    final controller = await _open(tester, server);
    await tester.enterText(_field('process', '23110001'), '7');
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Thay đổi chưa được lưu'), findsOneWidget);
    await tester.tap(find.text('Ở lại'));
    await tester.pumpAndSettle();
    expect(find.byType(GradeEditScreen), findsOneWidget);
    expect(server.saves, isEmpty);
    controller.dispose();
  });

  testWidgets('máy chủ từ chối thì giữ điểm đang gõ và hiện lý do', (
    tester,
  ) async {
    final server = _Server()
      ..saveError = AppException(
        code: 'GRADE_WINDOW_CLOSED',
        message: 'Đã hết hạn nhập điểm.',
      );
    final controller = await _open(tester, server);
    await _fill(tester, '23110001', ['8', '9', '8.5']);
    await tester.tap(_save);
    await tester.pumpAndSettle();
    expect(find.text('Đã hết hạn nhập điểm.'), findsOneWidget);
    expect(find.text('8.5'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('tải file xong thì nút tải file bị khóa', (tester) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final server = _Server();
    await tester.pumpWidget(
      MaterialApp(
        home: LecturerRosterScreen(repository: server, section: _section),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tải bảng điểm Excel lên'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn tệp Excel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kiểm tra dữ liệu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Lưu tạm điểm từ file'));
    await tester.tap(find.text('Lưu tạm điểm từ file'));
    await tester.pumpAndSettle();
    expect(find.text('Đã lưu tạm điểm từ file'), findsOneWidget);
    expect(server.locks, 0);

    // Từ kết quả đi thẳng tới màn hình sửa, có sẵn điểm của file.
    await tester.ensureVisible(find.text('Xem và sửa điểm'));
    await tester.tap(find.text('Xem và sửa điểm'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Đủ điểm 2/2 sinh viên · đang lưu tạm, sinh viên chưa thấy phần đang lưu tạm',
      ),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    final upload = find.ancestor(
      of: find.text('Tải bảng điểm Excel lên'),
      matching: find.bySubtype<ButtonStyleButton>(),
    );
    expect(_enabled(tester, upload), isFalse);
    expect(find.textContaining('Đã tải file lúc'), findsOneWidget);
    expect(find.text('Nhập và sửa điểm'), findsOneWidget);
  });

  testWidgets('admin mở lại được lớp đã khóa điểm', (tester) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final server = _Server()
      ..state = 'locked'
      ..uploaded = true;
    await tester.pumpWidget(
      MaterialApp(
        home: AdminGradeDetailScreen(repository: server, section: _section),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Đã khóa điểm'), findsOneWidget);
    expect(find.text('QUYẾT ĐỊNH CỦA ADMIN'), findsOneWidget);
    expect(
      _enabled(
        tester,
        find.widgetWithText(FilledButton, 'Lưu thời hạn nhập điểm'),
      ),
      isFalse,
    );
  });

  testWidgets('kết quả quyết định của admin hiện ngay trên nút lưu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final server = _Server()
      ..state = 'awaitingAdmin'
      ..extensionUsed = true
      ..saveError = StateError('Lớp đã bị hủy.');
    await tester.pumpWidget(
      MaterialApp(
        home: AdminGradeDetailScreen(repository: server, section: _section),
      ),
    );
    await tester.pumpAndSettle();
    final button = find.widgetWithText(
      FilledButton,
      'Lưu quyết định của Admin',
    );

    void expectAboveButton(String message) {
      expect(find.text(message), findsOneWidget);
      final gap =
          tester.getTopLeft(button).dy -
          tester.getBottomLeft(find.text(message)).dy;
      expect(gap, inInclusiveRange(0, 24));
    }

    await tester.tap(find.text('Không cho phép cập nhật'));
    await tester.enterText(find.byType(TextField), 'Quá hạn chốt điểm');
    await tester.tap(button);
    await tester.pumpAndSettle();
    expectAboveButton('Lớp đã bị hủy.');

    server.saveError = null;
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Lớp đã bị hủy.'), findsNothing);
    expectAboveButton('Đã lưu quyết định của Admin.');
  });

  test('đọc và hiện điểm', () {
    expect(parseGrade('8,5'), 8.5);
    expect(parseGrade(' 10 '), 10);
    expect(parseGrade('10.1'), isNull);
    expect(parseGrade('-1'), isNull);
    expect(parseGrade(''), isNull);
    expect(gradeInputText(8), '8');
    expect(gradeInputText(8.25), '8.25');
    expect(gradeInputText(null), '');
  });
}
