import 'dart:convert';
import 'dart:math' as math;

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart' show gradePoint4, letterGrade;
import 'enrollment_rules.dart';
import 'app_errors.dart';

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
  /// Het han thi giang vien duoc tu gia han mot lan, ke ca khi lop da co diem.
  static GradeWindowStatusDto windowStatus(
    CourseSection section,
    DateTime now,
  ) {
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
      canExtend: state == 'expired',
      startAt: start,
      endAt: end,
      extensionEndAt: extensionEnd,
      reopenStartAt: reopenStart,
      reopenEndAt: reopenEnd,
    );
  }

  /// Lop da co diem chua: co it nhat mot sinh vien dang hoc (hoac da hoan
  /// thanh sau khi cong bo) da duoc tai diem.
  static Future<bool> hasGrades(Session session, int sectionId) async {
    final graded = await Enrollment.db.count(
      session,
      where: (t) =>
          t.sectionId.equals(sectionId) &
          t.status.inSet(kSectionMemberStatuses) &
          t.submittedAt.notEquals(null),
    );
    return graded > 0;
  }

  // ---------------------------------------------------------------------------
  // F21 - Bang diem lop
  // ---------------------------------------------------------------------------

  /// Bang diem cua lop, sap xep theo MSSV.
  static Future<SectionGradeSheetDto> gradeSheet(
    Session session,
    CourseSection section,
  ) async {
    final roster = await enrolledRoster(session, section.id!);
    final rows = [
      for (final (:enrollment, :student, :account) in roster)
        SectionGradeRowDto(
          enrollmentId: enrollment.id!,
          studentId: student.id!,
          studentCode: student.studentCode,
          studentName: account?.name,
          processScore: enrollment.processScore,
          finalExamScore: enrollment.finalExamScore,
          score: enrollment.score,
          letterGrade: enrollment.score == null
              ? null
              : letterGrade(enrollment.score!),
          gradePoint4: enrollment.score == null
              ? null
              : gradePoint4(enrollment.score!),
          gradeStatus: enrollment.gradeStatus,
          resultStatus: enrollment.resultStatus,
          submittedAt: enrollment.submittedAt,
          publishedAt: enrollment.publishedAt,
        ),
    ]..sort((a, b) => a.studentCode.compareTo(b.studentCode));

    final enrollments = [for (final m in roster) m.enrollment];
    final course = await Course.db.findById(session, section.courseId);
    final state = gradeSheetState(enrollments);
    DateTime? latestPublishedAt;
    for (final at in enrollments.map((e) => e.publishedAt)) {
      if (at != null &&
          (latestPublishedAt == null || at.isAfter(latestPublishedAt))) {
        latestPublishedAt = at;
      }
    }
    return SectionGradeSheetDto(
      sectionId: section.id!,
      sectionCode: section.sectionCode,
      courseCode: course?.code ?? '',
      courseName: course?.name ?? '',
      credits: course?.credits ?? 0,
      termId: section.termId,
      gradeState: state,
      publishedAt: latestPublishedAt,
      rows: rows,
    );
  }

  /// Trang thai diem cua ca lop.
  /// - NO_STUDENTS: lop khong co sinh vien.
  /// - PUBLISHED: moi sinh vien da co diem cong bo.
  /// - PARTIAL: mot phan co diem (vd du lieu cu chi FINALIZED, chua cong bo).
  /// - NOT_ENTERED: chua co diem nao.
  static String gradeSheetState(List<Enrollment> enrollments) {
    if (enrollments.isEmpty) return 'NO_STUDENTS';
    if (enrollments.every(_isPublished)) return 'PUBLISHED';
    if (enrollments.any((e) => e.submittedAt != null || _isPublished(e))) {
      return 'PARTIAL';
    }
    return 'NOT_ENTERED';
  }

  static bool _isPublished(Enrollment e) =>
      e.status == 'COMPLETED' &&
      e.gradeStatus == 'PUBLISHED' &&
      e.publishedAt != null;

  /// Ket qua dat/khong dat theo diem tong ket thang 10.
  static String resultFor(double score) =>
      score >= kPassingScore ? 'PASSED' : 'FAILED';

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
      failWith('FILE_TOO_LARGE', 'Danh sách lớp vượt giới hạn 100 KB.');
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

  /// F19 - Luu va cong bo diem ngay khi file hop le va lop dang trong thoi
  /// han nhap diem; khong can buoc xac nhan thu cong. Luot hoc chuyen sang
  /// COMPLETED/PUBLISHED, ket qua PASSED/FAILED thanh chinh thuc ngay.
  ///
  /// Trong thoi han, giang vien tai file lai de sua diem (ke ca diem da cong
  /// bo); het han thi chi sua duoc khi Admin mo lai (gia han/decideGradeReopen),
  /// moi lan deu ghi lich su. Tra ve so sinh vien duoc cap nhat.
  static Future<int> importGrades(
    Session session,
    CourseSection section,
    int lecturerUserAccountId,
    List<int> bytes,
  ) async {
    final now = DateTime.now().toUtc();
    if (section.status == 'CANCELLED') {
      failWith('SECTION_CANCELLED', 'Lớp học phần đã bị hủy.');
    }
    if (!windowStatus(section, now).canUpload) {
      failWith('GRADE_WINDOW_CLOSED', 'Đã ngoài thời gian nhập điểm.');
    }
    final roster = await _roster(session, section.id!);
    final preview = _validate(section.sectionCode, roster, bytes);
    if (!preview.isValid) {
      failWith('INVALID_GRADE_FILE', preview.errors.first.message);
    }

    final byCode = {for (final m in roster) m.studentCode: m.enrollment};
    var failed = 0;
    await session.db.transaction((tx) async {
      for (final row in preview.rows) {
        final total = row.totalScore!; // _validate bao dam du 3 cot diem
        final result = resultFor(total);
        if (result == 'FAILED') failed++;
        final enrollment = byCode[row.studentCode]!.copyWith(
          processScore: row.processScore,
          finalExamScore: row.finalExamScore,
          score: total, // score = diem tong ket
          status: 'COMPLETED',
          gradeStatus: 'PUBLISHED',
          resultStatus: result,
          submittedAt: now,
          publishedAt: now,
          enteredByLecturerId: section.lecturerId,
        );
        await Enrollment.db.updateRow(session, enrollment, transaction: tx);
      }
      await addEvent(
        session,
        sectionId: section.id!,
        actorUserAccountId: lecturerUserAccountId,
        action: 'GRADES_UPLOADED',
        details:
            'Cập nhật và công bố điểm ${preview.rows.length} sinh viên '
            '(${preview.rows.length - failed} đạt, $failed không đạt)',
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
      excel = _decodeWorkbook(bytes);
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
      final [process, finalExam, total] = scores;
      if (process != null &&
          finalExam != null &&
          total != null &&
          !isConsistentTotal(process, finalExam, total)) {
        addError(
          'Điểm Tổng kết phải nằm giữa điểm Quá trình và điểm Cuối kỳ.',
          row: rowNumber,
          code: code,
        );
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

  /// Sinh vien trong bang diem (dang hoc hoac da hoan thanh), theo thoi gian
  /// dang ky.
  static Future<List<_Member>> _roster(Session session, int sectionId) async {
    final roster = await enrolledRoster(session, sectionId);
    return [
      for (final (:enrollment, :student, :account) in roster)
        _Member(enrollment, student.studentCode, account?.name ?? ''),
    ];
  }

  /// Tong ket la trung binh co trong so cua hai diem thanh phan. He thong khong
  /// luu trong so tung mon, nhung voi trong so nao thi tong ket cung nam giua
  /// hai diem do; cho lech 0.05 do lam tron mot chu so thap phan.
  static bool isConsistentTotal(
    double process,
    double finalExam,
    double total,
  ) {
    const tolerance = 0.05 + 1e-9;
    return total >= math.min(process, finalExam) - tolerance &&
        total <= math.max(process, finalExam) + tolerance;
  }

  /// Doc file XLSX. Mot so thu vien (vd openpyxl) ghi duong dan tuyet doi
  /// "/xl/..." trong workbook.xml.rels: dung chuan nhung package `excel` khong
  /// hieu, nen doi sang duong dan tuong doi roi doc lai.
  static Excel _decodeWorkbook(List<int> bytes) {
    const relsPath = 'xl/_rels/workbook.xml.rels';
    final archive = ZipDecoder().decodeBytes(bytes);
    final rels = archive.findFile(relsPath);
    if (rels == null) return Excel.decodeBytes(bytes);
    final xml = utf8.decode(rels.content as List<int>);
    if (!xml.contains('Target="/xl/')) return Excel.decodeBytes(bytes);
    final fixed = utf8.encode(xml.replaceAll('Target="/xl/', 'Target="'));
    final relative = Archive();
    for (final file in archive.files) {
      relative.addFile(
        file.name == relsPath
            ? ArchiveFile(relsPath, fixed.length, fixed)
            : file,
      );
    }
    return Excel.decodeBytes(ZipEncoder().encode(relative)!);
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
}

class _Member {
  _Member(this.enrollment, this.studentCode, this.studentName);
  final Enrollment enrollment;
  final String studentCode;
  final String studentName;
}
