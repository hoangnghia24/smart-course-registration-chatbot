import 'dart:convert';

import 'package:excel/excel.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'grade_window_policy.dart';

class GradeService {
  static const headers = ['MSSV', 'Họ tên', 'Quá trình', 'Cuối kỳ', 'Tổng kết'];
  static const maxBytes = 100 * 1024;

  static Future<List<int>> downloadTemplate(
    Session session,
    CourseSection section,
  ) async {
    final roster = await _roster(session, section.id!);
    return buildTemplate(section.sectionCode, _names(roster));
  }

  /// Creates a real XLSX with blank grade columns and a section marker.
  static List<int> buildTemplate(
    String sectionCode,
    Map<String, String> names,
  ) {
    final excel = Excel.createExcel();
    excel.rename('Sheet1', 'Grades');
    final grades = excel['Grades'];
    grades.appendRow(headers.map(TextCellValue.new).toList());
    for (final entry in names.entries) {
      grades.appendRow([
        TextCellValue(entry.key),
        TextCellValue(entry.value),
        null,
        null,
        null,
      ]);
    }
    excel['Section'].appendRow([TextCellValue(sectionCode)]);
    final bytes = excel.encode();
    if (bytes == null || bytes.length > maxBytes) {
      _fail('FILE_TOO_LARGE', 'Danh sách lớp vượt giới hạn 100 KB.');
    }
    return bytes;
  }

  static Future<GradePreviewDto> validateGrades(
    Session session,
    int sectionId,
    int lecturerId,
    List<int> bytes,
  ) async {
    final section = await CourseSection.db.findById(session, sectionId);
    if (section == null || section.lecturerId != lecturerId) {
      _fail('FORBIDDEN', 'Bạn không được xem bảng điểm lớp này.');
    }
    final roster = await _roster(session, sectionId);
    return validateWorkbook(section.sectionCode, _names(roster), bytes);
  }

  static Future<int> importGrades(
    Session session,
    int sectionId,
    int lecturerId,
    List<int> bytes,
  ) => session.db.transaction((tx) async {
    final locked = await session.db.unsafeQuery(
      'SELECT id FROM app_course_section WHERE id = @id FOR UPDATE',
      transaction: tx,
      parameters: QueryParameters.named({'id': sectionId}),
    );
    if (locked.isEmpty) {
      _fail('SECTION_NOT_FOUND', 'Không tìm thấy lớp học phần.');
    }
    final section = (await CourseSection.db.findById(
      session,
      sectionId,
      transaction: tx,
    ))!;
    if (section.lecturerId != lecturerId) {
      _fail('FORBIDDEN', 'Bạn không được nhập điểm lớp này.');
    }
    final now = DateTime.now().toUtc();
    if (!GradeWindowPolicy.evaluate(section, now).canUpload) {
      _fail('GRADE_WINDOW_CLOSED', 'Đã ngoài thời gian nhập điểm.');
    }
    final roster = await _roster(session, sectionId, tx: tx);
    final preview = validateWorkbook(
      section.sectionCode,
      _names(roster),
      bytes,
    );
    if (!preview.isValid) {
      _fail('INVALID_GRADE_FILE', preview.errors.first.message);
    }
    final byCode = {
      for (final member in roster) member.student.studentCode: member,
    };
    for (final row in preview.rows) {
      final enrollment = byCode[row.studentCode]!.enrollment;
      if (enrollment.gradeStatus == 'PUBLISHED') {
        _fail('GRADE_PUBLISHED', 'Điểm đã công bố không thể thay đổi.');
      }
      enrollment.processScore = row.processScore;
      enrollment.finalExamScore = row.finalExamScore;
      // F23 continues to read score as the lecturer-entered total.
      enrollment.score = row.totalScore;
      enrollment.gradeStatus = 'FINALIZED';
      enrollment.submittedAt = now;
      enrollment.enteredByLecturerId = lecturerId;
      await Enrollment.db.updateRow(session, enrollment, transaction: tx);
    }
    final lecturer = (await Lecturer.db.findById(
      session,
      lecturerId,
      transaction: tx,
    ))!;
    await GradeEntryEvent.db.insertRow(
      session,
      GradeEntryEvent(
        sectionId: sectionId,
        actorUserAccountId: lecturer.userAccountId,
        action: 'GRADES_UPLOADED',
        createdAt: now,
        details: jsonEncode({'studentCount': roster.length}),
      ),
      transaction: tx,
    );
    return roster.length;
  });

  /// Pure workbook validation; can be tested without a database.
  static GradePreviewDto validateWorkbook(
    String sectionCode,
    Map<String, String> expected,
    List<int> bytes,
  ) {
    final errors = <GradeValidationErrorDto>[];
    final rows = <GradePreviewRowDto>[];
    final badRows = <int>{};
    void error(int? line, String? code, String message) {
      errors.add(
        GradeValidationErrorDto(
          rowNumber: line,
          studentCode: code,
          message: message,
        ),
      );
      if (line != null) badRows.add(line);
    }

    GradePreviewDto result() => GradePreviewDto(
      totalStudents: expected.length,
      validRows: rows.where((row) => !badRows.contains(row.rowNumber)).length,
      errorRows:
          badRows.length + errors.where((e) => e.rowNumber == null).length,
      isValid: errors.isEmpty && rows.length == expected.length,
      rows: rows,
      errors: errors,
    );
    if (bytes.length < 2 ||
        bytes.length > maxBytes ||
        bytes[0] != 0x50 ||
        bytes[1] != 0x4b) {
      error(null, null, 'File phải là XLSX hợp lệ, tối đa 100 KB.');
      return result();
    }
    late final Excel excel;
    try {
      excel = Excel.decodeBytes(bytes);
    } catch (_) {
      error(null, null, 'Không đọc được file XLSX.');
      return result();
    }
    final grades = excel.tables['Grades'];
    final sectionSheet = excel.tables['Section'];
    if (grades == null || grades.rows.isEmpty) {
      error(null, null, 'Thiếu trang Grades hoặc dòng tiêu đề.');
      return result();
    }
    if (sectionSheet == null ||
        sectionSheet.rows.isEmpty ||
        _cell(sectionSheet.rows.first, 0) != sectionCode) {
      error(
        null,
        null,
        'File không thuộc lớp học phần $sectionCode.',
      );
    }
    for (var i = 0; i < headers.length; i++) {
      if (_cell(grades.rows.first, i) != headers[i]) {
        error(1, null, 'Cột ${i + 1} phải là ${headers[i]}.');
      }
    }
    if (_hasContent(grades.rows.first, 5)) {
      error(1, null, 'File chỉ được có 5 cột theo mẫu.');
    }
    if (errors.isNotEmpty) return result();
    final seen = <String>{};
    for (var index = 1; index < grades.rows.length; index++) {
      final cells = grades.rows[index];
      if (!_hasContent(cells, 0)) {
        continue;
      }
      final line = index + 1;
      final code = _cell(cells, 0);
      final name = _cell(cells, 1);
      if (_hasContent(cells, 5)) {
        error(line, code, 'Dòng có dữ liệu ngoài 5 cột theo mẫu.');
      }
      if (!seen.add(code)) error(line, code, 'MSSV bị trùng.');
      final expectedName = expected[code];
      if (expectedName == null) {
        error(line, code, 'MSSV không thuộc lớp học phần.');
      } else if (_normalize(name) != _normalize(expectedName)) {
        error(line, code, 'Họ tên không khớp dữ liệu hệ thống.');
      }
      final scores = <double?>[];
      for (var column = 2; column < 5; column++) {
        final value = _cell(cells, column);
        final parsed = double.tryParse(value);
        if (value.isEmpty) {
          error(line, code, 'Thiếu điểm ${headers[column]}.');
        } else if (parsed == null || !parsed.isFinite) {
          error(line, code, 'Điểm ${headers[column]} không phải số hợp lệ.');
        } else if (parsed < 0 || parsed > 10) {
          error(line, code, 'Điểm ${headers[column]} ngoài khoảng 0–10.');
        }
        scores.add(parsed);
      }
      rows.add(
        GradePreviewRowDto(
          rowNumber: line,
          studentCode: code,
          studentName: name,
          processScore: scores[0],
          finalExamScore: scores[1],
          totalScore: scores[2],
        ),
      );
    }
    for (final code in expected.keys.where((code) => !seen.contains(code))) {
      error(null, code, 'Thiếu sinh viên trong file.');
    }
    if (expected.isEmpty) error(null, null, 'Lớp chưa có sinh viên đăng ký.');
    return result();
  }

  static Future<List<_RosterMember>> _roster(
    Session session,
    int sectionId, {
    Transaction? tx,
  }) async {
    final enrollments = await Enrollment.db.find(
      session,
      where: (t) => t.sectionId.equals(sectionId) & t.status.equals('ENROLLED'),
      orderBy: (t) => t.registeredAt,
      transaction: tx,
    );
    final roster = <_RosterMember>[];
    final codes = <String>{};
    for (final enrollment in enrollments) {
      final student = await Student.db.findById(
        session,
        enrollment.studentId,
        transaction: tx,
      );
      if (student == null) {
        _fail('ROSTER_MISMATCH', 'Hồ sơ sinh viên không tồn tại.');
      }
      final account = await UserAccount.db.findById(
        session,
        student.userAccountId,
        transaction: tx,
      );
      if (account == null ||
          account.name == null ||
          account.name!.trim().isEmpty) {
        _fail('ROSTER_MISMATCH', 'Sinh viên chưa có họ tên trong hệ thống.');
      }
      if (!codes.add(student.studentCode)) {
        _fail('ROSTER_MISMATCH', 'Danh sách lớp có MSSV đăng ký trùng.');
      }
      roster.add(_RosterMember(enrollment, student, account));
    }
    return roster;
  }

  static String _normalize(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ');
  static Map<String, String> _names(List<_RosterMember> roster) => {
    for (final member in roster)
      member.student.studentCode: member.account.name!,
  };
  static String _cell(List<Data?> row, int index) {
    if (index >= row.length) return '';
    final value = row[index]?.value;
    return switch (value) {
      TextCellValue() => value.value.toString().trim(),
      IntCellValue() => value.value.toString(),
      DoubleCellValue() => value.value.toString(),
      null => '',
      _ => value.toString().trim(),
    };
  }

  static bool _hasContent(List<Data?> row, int from) {
    for (var index = from; index < row.length; index++) {
      if (_cell(row, index).isNotEmpty) return true;
    }
    return false;
  }

  static Never _fail(String code, String message) =>
      throw AppException(code: code, message: message);
}

class _RosterMember {
  _RosterMember(this.enrollment, this.student, this.account);
  final Enrollment enrollment;
  final Student student;
  final UserAccount account;
}
