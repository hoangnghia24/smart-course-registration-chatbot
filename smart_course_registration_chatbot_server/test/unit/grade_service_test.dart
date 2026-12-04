import 'package:excel/excel.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/grade_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/grade_window_policy.dart';
import 'package:test/test.dart';

void main() {
  const names = {'23110001': 'Nguyễn Văn A', '23110002': 'Trần Thị B'};
  List<int> workbook({
    String section = 'OOSE_01',
    List<String> headers = GradeService.headers,
    List<List<String>> rows = const [
      ['23110001', 'Nguyễn Văn A', '8', '9', '8.5'],
      ['23110002', 'Trần Thị B', '7', '8', '7.5'],
    ],
  }) {
    final excel = Excel.createExcel()..rename('Sheet1', 'Grades');
    excel['Grades'].appendRow(headers.map(TextCellValue.new).toList());
    for (final row in rows) {
      excel['Grades'].appendRow(row.map(TextCellValue.new).toList());
    }
    excel['Section'].appendRow([TextCellValue(section)]);
    return excel.encode()!;
  }

  GradePreviewDto check(List<int> bytes) =>
      GradeService.validateWorkbook('OOSE_01', names, bytes);

  test('valid complete workbook preserves all three lecturer scores', () {
    final result = check(workbook());
    expect(result.isValid, isTrue);
    expect(result.validRows, 2);
    expect(result.rows.first.totalScore, 8.5);
    expect(result.rows.first.processScore, 8);
    expect(result.rows.first.finalExamScore, 9);
  });

  test('exported XLSX keeps roster, column order and blank grade cells', () {
    final bytes = GradeService.buildTemplate('OOSE_01', names);
    final excel = Excel.decodeBytes(bytes);
    final rows = excel.tables['Grades']!.rows;
    expect(
      rows.first
          .take(5)
          .map((cell) => (cell?.value as TextCellValue).value.toString()),
      GradeService.headers,
    );
    expect((rows[1][0]!.value as TextCellValue).value.toString(), '23110001');
    expect(
      (rows[1][1]!.value as TextCellValue).value.toString(),
      'Nguyễn Văn A',
    );
    expect(rows[1].skip(2).every((cell) => cell?.value == null), isTrue);
    expect(
      (excel.tables['Section']!.rows.first[0]!.value as TextCellValue).value
          .toString(),
      'OOSE_01',
    );
  });

  test('rejects invalid format and wrong section', () {
    expect(check([1, 2, 3]).isValid, isFalse);
    expect(
      check(workbook(section: 'OTHER')).errors.first.message,
      contains('không thuộc'),
    );
  });

  test('rejects missing or renamed columns', () {
    expect(check(workbook(headers: ['MSSV', 'Họ tên'])).isValid, isFalse);
    expect(
      check(
        workbook(headers: ['MSSV', 'Tên', 'Quá trình', 'Cuối kỳ', 'Tổng kết']),
      ).isValid,
      isFalse,
    );
  });

  test('rejects data beyond five columns, including a row without MSSV', () {
    final result = check(
      workbook(
        rows: const [
          ['23110001', 'Nguyễn Văn A', '8', '9', '8.5', '', 'unexpected'],
          ['23110002', 'Trần Thị B', '7', '8', '7.5'],
          ['', '', '', '', '', '', 'hidden value'],
        ],
      ),
    );
    expect(result.isValid, isFalse);
    expect(result.errors.any((e) => e.message.contains('ngoài 5 cột')), isTrue);
  });

  test('rejects duplicate, unknown and omitted students', () {
    final duplicate = workbook(
      rows: const [
        ['23110001', 'Nguyễn Văn A', '8', '9', '8'],
        ['23110001', 'Nguyễn Văn A', '8', '9', '8'],
      ],
    );
    expect(
      check(duplicate).errors.any((e) => e.message.contains('trùng')),
      isTrue,
    );
    final unknown = workbook(
      rows: const [
        ['99999999', 'Nguyễn Văn A', '8', '9', '8'],
      ],
    );
    expect(
      check(unknown).errors.any((e) => e.message.contains('không thuộc')),
      isTrue,
    );
    expect(
      check(unknown).errors.any((e) => e.message.contains('Thiếu sinh viên')),
      isTrue,
    );
  });

  test('rejects name mismatch and incomplete or invalid score', () {
    final result = check(
      workbook(
        rows: const [
          ['23110001', 'Sai tên', '-1', '11', 'abc'],
          ['23110002', 'Trần Thị B', '8', '9', ''],
        ],
      ),
    );
    expect(result.isValid, isFalse);
    expect(result.errors.any((e) => e.message.contains('Họ tên')), isTrue);
    expect(result.errors.any((e) => e.message.contains('0–10')), isTrue);
    expect(
      result.errors.any((e) => e.message.contains('không phải số')),
      isTrue,
    );
    expect(result.errors.any((e) => e.message.contains('Thiếu điểm')), isTrue);
  });

  test('window states use server time and extension cannot be used twice', () {
    final now = DateTime.utc(2026, 12, 4, 8);
    final section = CourseSection(
      id: 1,
      courseId: 1,
      termId: 1,
      teachingPhase: 1,
      lecturerId: 1,
      sectionCode: 'OOSE_01',
      capacity: 40,
      status: 'IN_PROGRESS',
      createdAt: now,
      gradeEntryStartAt: now.subtract(const Duration(days: 3)),
      gradeEntryEndAt: now.subtract(const Duration(hours: 1)),
    );
    expect(GradeWindowPolicy.evaluate(section, now).canExtend, isTrue);
    expect(GradeWindowPolicy.canChangeInitialWindow(section), isTrue);
    section.gradeExtensionActivatedAt = now;
    section.gradeExtensionEndAt = now.add(const Duration(days: 3));
    expect(GradeWindowPolicy.evaluate(section, now).state, 'extension');
    expect(GradeWindowPolicy.evaluate(section, now).canExtend, isFalse);
    expect(GradeWindowPolicy.canChangeInitialWindow(section), isFalse);
    expect(
      GradeWindowPolicy.evaluate(
        section,
        now.add(const Duration(days: 3)),
      ).canUpload,
      isFalse,
    );
    section.gradeReopenStartAt = now.add(const Duration(days: 4));
    section.gradeReopenEndAt = now.add(const Duration(days: 5));
    expect(
      GradeWindowPolicy.evaluate(
        section,
        now.add(const Duration(days: 4)),
      ).state,
      'reopened',
    );
    expect(
      GradeWindowPolicy.evaluate(
        section,
        now.add(const Duration(days: 5)),
      ).canUpload,
      isFalse,
    );
    section.status = 'CANCELLED';
    expect(
      GradeWindowPolicy.evaluate(
        section,
        now.add(const Duration(days: 4)),
      ).canUpload,
      isFalse,
    );
  });

  test('upcoming and active initial windows have distinct permissions', () {
    final now = DateTime.utc(2026, 12, 4);
    final section = CourseSection(
      id: 2,
      courseId: 1,
      termId: 1,
      teachingPhase: 1,
      lecturerId: 1,
      sectionCode: 'OOSE_02',
      capacity: 40,
      status: 'IN_PROGRESS',
      createdAt: now,
      gradeEntryStartAt: now.add(const Duration(days: 1)),
      gradeEntryEndAt: now.add(const Duration(days: 4)),
    );
    expect(GradeWindowPolicy.evaluate(section, now).state, 'upcoming');
    expect(GradeWindowPolicy.evaluate(section, now).canUpload, isFalse);
    expect(
      GradeWindowPolicy.evaluate(
        section,
        now.add(const Duration(days: 1)),
      ).canUpload,
      isTrue,
    );
    expect(
      GradeWindowPolicy.evaluate(
        section,
        now.add(const Duration(days: 4)),
      ).canExtend,
      isTrue,
    );
  });
}
