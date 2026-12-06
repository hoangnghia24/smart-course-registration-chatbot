import 'package:excel/excel.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Bang diem XLSX cua mot lop. Chi cot Score duoc giang vien dien.
class GradeService {
  static Future<List<int>> downloadTemplate(
    Session session,
    CourseSection section,
  ) async {
    final enrollments = await Enrollment.db.find(
      session,
      where: (t) =>
          t.sectionId.equals(section.id!) & t.status.equals('ENROLLED'),
    );
    final excel = Excel.createExcel();
    excel.rename('Sheet1', 'Grades');
    final sheet = excel['Grades'];
    sheet.appendRow([
      TextCellValue('Section'),
      TextCellValue(section.sectionCode),
    ]);
    sheet.appendRow([
      TextCellValue('Student code'),
      TextCellValue('Email'),
      TextCellValue('Score'),
    ]);
    for (final enrollment in enrollments) {
      final student = await Student.db.findById(session, enrollment.studentId);
      if (student == null) continue;
      final account = await UserAccount.db.findById(
        session,
        student.userAccountId,
      );
      sheet.appendRow([
        TextCellValue(student.studentCode),
        TextCellValue(account?.schoolEmail ?? ''),
        enrollment.score == null ? null : DoubleCellValue(enrollment.score!),
      ]);
    }
    final bytes = excel.encode()!;
    if (bytes.length > 100 * 1024) {
      _fail('FILE_TOO_LARGE', 'Danh sach lop vuot gioi han file 100 KB.');
    }
    return bytes;
  }

  static Future<int> importGrades(
    Session session,
    int sectionId,
    int lecturerId,
    List<int> bytes,
  ) async {
    // Serverpod nhan List<int> qua JSON; 100 KB bytes van nam trong
    // maxRequestSize 512 KB hien tai, ke ca khi moi byte thanh 4 ky tu.
    if (bytes.isEmpty || bytes.length > 100 * 1024) {
      _fail('INVALID_FILE', 'File Excel phai co dung luong toi da 100 KB.');
    }
    late final Excel excel;
    try {
      excel = Excel.decodeBytes(bytes);
    } catch (_) {
      _fail('INVALID_FILE', 'File XLSX khong hop le.');
    }
    final sheet = excel.tables['Grades'];
    if (sheet == null ||
        sheet.rows.length < 2 ||
        _cell(sheet.rows[1], 0) != 'Student code' ||
        _cell(sheet.rows[1], 1) != 'Email' ||
        _cell(sheet.rows[1], 2) != 'Score') {
      _fail('INVALID_TEMPLATE', 'Hay su dung file Excel tai tu lop hoc phan.');
    }
    final scores = <String, double>{};
    for (var i = 2; i < sheet.rows.length; i++) {
      final row = sheet.rows[i];
      final code = _cell(row, 0);
      final scoreText = _cell(row, 2);
      if (code.isEmpty && scoreText.isEmpty) continue;
      final score = double.tryParse(scoreText);
      if (code.isEmpty ||
          scores.containsKey(code) ||
          score == null ||
          !score.isFinite ||
          score < 0 ||
          score > 10) {
        _fail(
          'INVALID_GRADE',
          'Dong ${i + 1}: ma sinh vien hoac diem khong hop le (0-10).',
        );
      }
      scores[code] = score;
    }
    return session.db.transaction((tx) async {
      final section = await CourseSection.db.findById(
        session,
        sectionId,
        transaction: tx,
      );
      if (section == null || section.lecturerId != lecturerId) {
        _fail('FORBIDDEN', 'Ban khong duoc nhap diem cho lop nay.');
      }
      if (_cell(sheet.rows[0], 0) != 'Section' ||
          _cell(sheet.rows[0], 1) != section.sectionCode) {
        _fail('INVALID_TEMPLATE', 'File Excel khong thuoc lop hoc phan nay.');
      }
      final now = DateTime.now().toUtc();
      if (section.gradeEntryStartAt == null ||
          section.gradeEntryEndAt == null ||
          now.isBefore(section.gradeEntryStartAt!) ||
          now.isAfter(section.gradeEntryEndAt!)) {
        _fail('GRADE_WINDOW_CLOSED', 'Da ngoai thoi gian nhap diem.');
      }
      final enrollments = await Enrollment.db.find(
        session,
        where: (t) =>
            t.sectionId.equals(sectionId) & t.status.equals('ENROLLED'),
        transaction: tx,
      );
      if (enrollments.length != scores.length) {
        _fail(
          'ROSTER_MISMATCH',
          'File phai co du diem cua tat ca sinh vien trong lop.',
        );
      }
      for (final enrollment in enrollments) {
        final student = await Student.db.findById(
          session,
          enrollment.studentId,
          transaction: tx,
        );
        final score = student == null ? null : scores[student.studentCode];
        if (score == null || enrollment.gradeStatus == 'PUBLISHED') {
          _fail(
            'ROSTER_MISMATCH',
            'Danh sach sinh vien khong khop hoac diem da cong bo.',
          );
        }
        enrollment.score = score;
        enrollment.gradeStatus = 'FINALIZED';
        enrollment.submittedAt = now;
        enrollment.enteredByLecturerId = lecturerId;
        await Enrollment.db.updateRow(session, enrollment, transaction: tx);
      }
      return enrollments.length;
    });
  }

  static String _cell(List<Data?> row, int index) {
    if (index >= row.length) return '';
    final value = row[index]?.value;
    return switch (value) {
      TextCellValue() => value.value.toString().trim(),
      IntCellValue() => value.value.toString(),
      DoubleCellValue() => value.value.toString(),
      _ => '',
    };
  }

  static Never _fail(String code, String message) =>
      throw AppException(code: code, message: message);
}
