import 'package:excel/excel.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'enrollment_rules.dart';

/// Nhap diem bang file XLSX va quan ly thoi han nhap diem cua mot lop.
///
/// Mau file: trang "Grades" co 5 cot theo [headers], trang "Section" chua
/// ma lop. Giang vien dien 3 cot diem: Qua trinh, Cuoi ky, Tong ket.
class GradeService {
  static const headers = ['MSSV', 'Họ tên', 'Quá trình', 'Cuối kỳ', 'Tổng kết'];
  static const maxBytes = 100 * 1024;

  /// Giang vien duoc tu gia han mot lan, keo dai 3 ngay.
  static const extensionDuration = Duration(days: 3);

  // ---------------------------------------------------------------------------
  // Thoi han nhap diem
  // ---------------------------------------------------------------------------

  /// Tinh trang thai nhap diem tai thoi diem [now] (gio server, UTC).
  ///
  /// [hasGrades]: lop da duoc tai diem len chua. Giang vien chi duoc gia han
  /// khi da het han ma lop van chua co diem.
  static GradeWindowStatusDto windowStatus(
    CourseSection section,
    DateTime now, {
    bool hasGrades = false,
  }) {
    final start = section.gradeEntryStartAt;
    final end = section.gradeEntryEndAt;
    final extensionEnd = section.gradeExtensionEndAt;
    final reopenStart = section.gradeReopenStartAt;
    final reopenEnd = section.gradeReopenEndAt;

    String state;
    if (section.status == 'CANCELLED') {
      state = 'cancelled';
    } else if (start == null || end == null) {
      state = 'unconfigured';
    } else if (now.isBefore(start)) {
      state = 'upcoming';
    } else if (now.isBefore(end)) {
      state = 'open';
    } else if (section.gradeExtensionActivatedAt == null) {
      state = 'expired'; // het han, chua dung luot gia han
    } else if (extensionEnd != null && now.isBefore(extensionEnd)) {
      state = 'extension';
    } else if (reopenStart != null && now.isBefore(reopenStart)) {
      state = 'reopenScheduled';
    } else if (reopenEnd != null && now.isBefore(reopenEnd)) {
      state = 'reopened';
    } else {
      state = 'awaitingAdmin'; // da het gia han, chi Admin mo lai duoc
    }

    return GradeWindowStatusDto(
      sectionId: section.id!,
      state: state,
      serverNow: now,
      canUpload: state == 'open' || state == 'extension' || state == 'reopened',
      canExtend: state == 'expired' && !hasGrades,
      startAt: start,
      endAt: end,
      extensionEndAt: extensionEnd,
      reopenStartAt: reopenStart,
      reopenEndAt: reopenEnd,
    );
  }

  /// Lop da co diem chua: co it nhat mot sinh vien dang hoc da duoc tai diem.
  static Future<bool> hasGrades(Session session, int sectionId) async {
    final graded = await Enrollment.db.count(
      session,
      where: (t) =>
          t.sectionId.equals(sectionId) &
          t.status.equals('ENROLLED') &
          t.submittedAt.notEquals(null),
    );
    return graded > 0;
  }

  // ---------------------------------------------------------------------------
  // Lich su
  // ---------------------------------------------------------------------------

  static Future<void> addEvent(
    Session session, {
    required int sectionId,
    required int actorUserAccountId,
    required String action,
    String? details,
    Transaction? transaction,
  }) async {
    await GradeEntryEvent.db.insertRow(
      session,
      GradeEntryEvent(
        sectionId: sectionId,
        actorUserAccountId: actorUserAccountId,
        action: action,
        createdAt: DateTime.now().toUtc(),
        details: details,
      ),
      transaction: transaction,
    );
  }

  /// Lich su moi nhat dung truoc.
  static Future<List<GradeHistoryDto>> history(
    Session session,
    int sectionId,
  ) async {
    final events = await GradeEntryEvent.db.find(
      session,
      where: (t) => t.sectionId.equals(sectionId),
      orderBy: (t) => t.createdAt,
      orderDescending: true,
    );
    final result = <GradeHistoryDto>[];
    for (final event in events) {
      final actor = await UserAccount.db.findById(
        session,
        event.actorUserAccountId,
      );
      result.add(
        GradeHistoryDto(
          action: event.action,
          createdAt: event.createdAt,
          actorName: actor?.name ?? actor?.schoolEmail,
          details: event.details,
        ),
      );
    }
    return result;
  }

  // ---------------------------------------------------------------------------
  // File Excel
  // ---------------------------------------------------------------------------

  static Future<List<int>> downloadTemplate(
    Session session,
    CourseSection section,
  ) async {
    final roster = await _roster(session, section.id!);
    final excel = Excel.createExcel();
    excel.rename('Sheet1', 'Grades');
    final grades = excel['Grades'];
    grades.appendRow(headers.map(TextCellValue.new).toList());
    for (final member in roster) {
      final e = member.enrollment;
      grades.appendRow([
        TextCellValue(member.studentCode),
        TextCellValue(member.studentName),
        _numberCell(e.processScore),
        _numberCell(e.finalExamScore),
        _numberCell(e.score),
      ]);
    }
    excel['Section'].appendRow([TextCellValue(section.sectionCode)]);

    final bytes = excel.encode();
    if (bytes == null || bytes.length > maxBytes) {
      _fail('FILE_TOO_LARGE', 'Danh sách lớp vượt giới hạn 100 KB.');
    }
    return bytes;
  }

  /// Kiem tra file ma khong luu gi. Loi duoc tra ve trong ket qua.
  static Future<GradePreviewDto> validateFile(
    Session session,
    CourseSection section,
    List<int> bytes,
  ) async {
    final roster = await _roster(session, section.id!);
    return _validate(section.sectionCode, roster, bytes);
  }

  /// Luu diem khi file hop le va lop dang trong thoi han nhap diem.
  /// Tra ve so sinh vien duoc cap nhat.
  static Future<int> importGrades(
    Session session,
    CourseSection section,
    int lecturerUserAccountId,
    List<int> bytes,
  ) async {
    final now = DateTime.now().toUtc();
    if (!windowStatus(section, now).canUpload) {
      _fail('GRADE_WINDOW_CLOSED', 'Đã ngoài thời gian nhập điểm.');
    }
    final roster = await _roster(session, section.id!);
    final preview = _validate(section.sectionCode, roster, bytes);
    if (!preview.isValid) {
      _fail('INVALID_GRADE_FILE', preview.errors.first.message);
    }
    if (roster.any((m) => m.enrollment.gradeStatus == 'PUBLISHED')) {
      _fail('GRADE_PUBLISHED', 'Điểm đã công bố không thể thay đổi.');
    }

    final byCode = {for (final m in roster) m.studentCode: m.enrollment};
    await session.db.transaction((tx) async {
      for (final row in preview.rows) {
        final enrollment = byCode[row.studentCode]!;
        enrollment.processScore = row.processScore;
        enrollment.finalExamScore = row.finalExamScore;
        enrollment.score = row.totalScore; // score = diem tong ket
        enrollment.gradeStatus = 'FINALIZED';
        enrollment.submittedAt = now;
        enrollment.enteredByLecturerId = section.lecturerId;
        await Enrollment.db.updateRow(session, enrollment, transaction: tx);
      }
      await addEvent(
        session,
        sectionId: section.id!,
        actorUserAccountId: lecturerUserAccountId,
        action: 'GRADES_UPLOADED',
        details: 'Cập nhật điểm ${preview.rows.length} sinh viên',
        transaction: tx,
      );
    });
    return preview.rows.length;
  }

  static GradePreviewDto _validate(
    String sectionCode,
    List<_Member> roster,
    List<int> bytes,
  ) {
    final rows = <GradePreviewRowDto>[];
    final errors = <GradeValidationErrorDto>[];

    void addError(String message, {int? row, String? code}) {
      errors.add(
        GradeValidationErrorDto(
          rowNumber: row,
          studentCode: code,
          message: message,
        ),
      );
    }

    GradePreviewDto result() {
      final badRows = errors
          .where((e) => e.rowNumber != null)
          .map((e) => e.rowNumber)
          .toSet();
      return GradePreviewDto(
        totalStudents: roster.length,
        validRows: rows.where((r) => !badRows.contains(r.rowNumber)).length,
        errorRows: badRows.length,
        isValid: errors.isEmpty,
        rows: rows,
        errors: errors,
      );
    }

    // 1. Doc file
    if (bytes.isEmpty || bytes.length > maxBytes) {
      addError('File phải là XLSX, dung lượng tối đa 100 KB.');
      return result();
    }
    Excel excel;
    try {
      excel = Excel.decodeBytes(bytes);
    } catch (_) {
      addError('Không đọc được file XLSX.');
      return result();
    }

    // 2. Kiem tra dung mau va dung lop
    final grades = excel.tables['Grades'];
    if (grades == null || grades.rows.isEmpty) {
      addError('Thiếu trang Grades. Hãy dùng file mẫu tải từ hệ thống.');
      return result();
    }
    final sectionSheet = excel.tables['Section'];
    if (sectionSheet == null ||
        sectionSheet.rows.isEmpty ||
        _cell(sectionSheet.rows.first, 0) != sectionCode) {
      addError('File không thuộc lớp học phần $sectionCode.');
      return result();
    }
    for (var i = 0; i < headers.length; i++) {
      if (_cell(grades.rows.first, i) != headers[i]) {
        addError('Cột ${i + 1} phải là "${headers[i]}".', row: 1);
      }
    }
    if (errors.isNotEmpty) return result();

    // 3. Kiem tra tung dong
    final names = {for (final m in roster) m.studentCode: m.studentName};
    final seen = <String>{};
    for (var i = 1; i < grades.rows.length; i++) {
      final cells = grades.rows[i];
      final code = _cell(cells, 0);
      if (code.isEmpty) continue; // bo qua dong trong
      final rowNumber = i + 1;

      if (!names.containsKey(code)) {
        addError('MSSV không thuộc lớp học phần.', row: rowNumber, code: code);
      } else if (!seen.add(code)) {
        addError('MSSV bị trùng.', row: rowNumber, code: code);
      }

      final scores = <double?>[];
      for (var col = 2; col < 5; col++) {
        final score = _parseScore(_cell(cells, col));
        if (score == null) {
          addError(
            'Điểm ${headers[col]} phải là số từ 0 đến 10.',
            row: rowNumber,
            code: code,
          );
        }
        scores.add(score);
      }

      rows.add(
        GradePreviewRowDto(
          rowNumber: rowNumber,
          studentCode: code,
          studentName: names[code] ?? _cell(cells, 1),
          processScore: scores[0],
          finalExamScore: scores[1],
          totalScore: scores[2],
        ),
      );
    }

    // 4. Moi sinh vien trong lop phai co trong file
    if (roster.isEmpty) addError('Lớp chưa có sinh viên đăng ký.');
    for (final code in names.keys) {
      if (!seen.contains(code)) {
        addError('Thiếu sinh viên trong file.', code: code);
      }
    }
    return result();
  }

  /// Danh sach sinh vien dang hoc lop, sap xep theo thoi gian dang ky.
  static Future<List<_Member>> _roster(Session session, int sectionId) async {
    final roster = await enrolledRoster(session, sectionId);
    return [
      for (final (:enrollment, :student, :account) in roster)
        _Member(enrollment, student.studentCode, account?.name ?? ''),
    ];
  }

  /// Tra ve diem 0-10, hoac null neu trong/khong hop le.
  static double? _parseScore(String text) {
    final value = double.tryParse(text.replaceAll(',', '.'));
    if (value == null || value < 0 || value > 10) return null;
    return value;
  }

  static CellValue? _numberCell(double? value) =>
      value == null ? null : DoubleCellValue(value);

  static String _cell(List<Data?> row, int index) {
    if (index >= row.length) return '';
    final value = row[index]?.value;
    return switch (value) {
      null => '',
      TextCellValue() => value.value.toString().trim(),
      IntCellValue() => value.value.toString(),
      DoubleCellValue() => value.value.toString(),
      _ => value.toString().trim(),
    };
  }

  static Never _fail(String code, String message) =>
      throw AppException(code: code, message: message);
}

class _Member {
  _Member(this.enrollment, this.studentCode, this.studentName);
  final Enrollment enrollment;
  final String studentCode;
  final String studentName;
}
