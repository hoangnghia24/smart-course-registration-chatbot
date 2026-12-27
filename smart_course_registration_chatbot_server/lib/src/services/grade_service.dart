import 'dart:convert';
import 'dart:math' as math;

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart' show gradePoint4, letterGrade;
import 'app_errors.dart';
import 'db_utils.dart';
import 'enrollment_rules.dart';

/// Nhap diem va quan ly thoi han nhap diem cua mot lop.
///
/// Giang vien tai file diem (moi lop mot lan) hoac nhap tren ung dung; diem chi
/// luu tam, sinh vien chua thay. Khi luu chinh thuc ([lockGrades]) diem moi
/// duoc cong bo va lop bi khoa; muon sua tiep thi gia han hoac nho Admin mo lai.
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
  /// Het han hoac da khoa diem thi giang vien duoc tu gia han mot lan, neu lop
  /// thuoc hoc ky gan nhat ([latestTerm], xem [latestGradingTermId]). Lop cua
  /// ky cu hon, hoac da dung luot gia han, phai cho Admin mo lai.
  static GradeWindowStatusDto windowStatus(
    CourseSection section,
    DateTime now, {
    required bool latestTerm,
  }) {
    final start = section.gradeEntryStartAt;
    final end = section.gradeEntryEndAt;
    final extensionEnd = section.gradeExtensionEndAt;
    final reopenStart = section.gradeReopenStartAt;
    final reopenEnd = section.gradeReopenEndAt;
    final extensionLeft =
        latestTerm &&
        section.gradeExtensionActivatedAt == null &&
        reopenEnd == null;

    String state;
    if (section.status == 'CANCELLED') {
      state = 'cancelled';
    } else if (start == null || end == null) {
      state = 'unconfigured';
    } else if (section.gradeLockedAt != null) {
      state = 'locked';
    } else if (now.isBefore(start)) {
      state = 'upcoming';
    } else if (reopenStart != null &&
        reopenEnd != null &&
        !now.isBefore(reopenStart) &&
        now.isBefore(reopenEnd)) {
      state = 'reopened';
    } else if (extensionEnd != null && now.isBefore(extensionEnd)) {
      state = 'extension';
    } else if (now.isBefore(end)) {
      state = 'open';
    } else if (extensionLeft) {
      state = 'expired'; // het han, chua dung luot gia han
    } else if (reopenStart != null && now.isBefore(reopenStart)) {
      state = 'reopenScheduled';
    } else {
      state = 'awaitingAdmin'; // het gia han hoac ky cu, chi Admin mo lai duoc
    }

    final canEdit =
        state == 'open' || state == 'extension' || state == 'reopened';
    return GradeWindowStatusDto(
      sectionId: section.id!,
      state: state,
      serverNow: now,
      canEdit: canEdit,
      canUpload: canEdit && section.gradeFileUploadedAt == null,
      canExtend: state == 'expired' || (state == 'locked' && extensionLeft),
      startAt: start,
      endAt: end,
      extensionEndAt: extensionEnd,
      reopenStartAt: reopenStart,
      reopenEndAt: reopenEnd,
      fileUploadedAt: section.gradeFileUploadedAt,
      lockedAt: section.gradeLockedAt,
    );
  }

  /// Han moi khi giang vien tu gia han luc [now]. Khoa diem som roi gia han thi
  /// khong bi mat phan han nhap diem con lai.
  static DateTime extendedUntil(CourseSection section, DateTime now) {
    final extended = now.add(extensionDuration);
    final end = section.gradeEntryEndAt;
    return end != null && end.isAfter(extended) ? end : extended;
  }

  /// Hoc ky gan nhat da toi dot nhap diem: co lop chua huy ma thoi gian nhap
  /// diem da bat dau. Khong lay hoc ky dang dien ra, vi diem ky truoc thuong
  /// con nhap khi ky moi da bat dau. Null khi chua ky nao nhap diem.
  static Future<int?> latestGradingTermId(Session session, DateTime now) async {
    final rows = await session.db.unsafeQuery(
      '''
      SELECT t.id
      FROM app_academic_term t
      WHERE EXISTS (
        SELECT 1 FROM app_course_section s
        WHERE s."termId" = t.id AND s.status <> 'CANCELLED'
          AND s."gradeEntryStartAt" <= @now)
      ORDER BY t."startAt" DESC
      LIMIT 1
    ''',
      parameters: QueryParameters.named({'now': now}),
    );
    return rows.isEmpty ? null : rows.first[0] as int;
  }

  /// Trang thai nhap diem cua cac lop, theo thu tu cua [sections].
  static Future<List<GradeWindowStatusDto>> windowStatuses(
    Session session,
    List<CourseSection> sections,
    DateTime now,
  ) async {
    final latestTermId = await latestGradingTermId(session, now);
    return [
      for (final s in sections)
        windowStatus(s, now, latestTerm: s.termId == latestTermId),
    ];
  }

  // ---------------------------------------------------------------------------
  // F21 - Bang diem lop
  // ---------------------------------------------------------------------------

  /// Bang diem cua lop, sap xep theo MSSV. [withDrafts] chi bat cho giang vien
  /// cua lop: nguoi khac khong thay diem dang luu tam.
  static Future<SectionGradeSheetDto> gradeSheet(
    Session session,
    CourseSection section, {
    required bool withDrafts,
  }) async {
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
          draftProcessScore: withDrafts ? enrollment.draftProcessScore : null,
          draftFinalExamScore: withDrafts
              ? enrollment.draftFinalExamScore
              : null,
          draftScore: withDrafts ? enrollment.draftScore : null,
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
      hasDraft: enrollments.any(_hasDraft),
      rows: rows,
    );
  }

  /// Trang thai diem cua ca lop.
  /// - NO_STUDENTS: lop khong co sinh vien.
  /// - PUBLISHED: moi sinh vien da co diem cong bo.
  /// - PARTIAL: mot phan co diem (vd du lieu cu chi FINALIZED, chua cong bo).
  /// - DRAFT: chua cong bo diem nao, giang vien dang luu tam.
  /// - NOT_ENTERED: chua co diem nao.
  static String gradeSheetState(List<Enrollment> enrollments) {
    if (enrollments.isEmpty) return 'NO_STUDENTS';
    if (enrollments.every(_isPublished)) return 'PUBLISHED';
    if (enrollments.any((e) => e.submittedAt != null || _isPublished(e))) {
      return 'PARTIAL';
    }
    return enrollments.any(_hasDraft) ? 'DRAFT' : 'NOT_ENTERED';
  }

  static bool _isPublished(Enrollment e) =>
      e.status == 'COMPLETED' &&
      e.gradeStatus == 'PUBLISHED' &&
      e.publishedAt != null;

  static bool _hasDraft(Enrollment e) =>
      e.draftProcessScore != null ||
      e.draftFinalExamScore != null ||
      e.draftScore != null;

  /// Diem giang vien dang lam viec: ban luu tam neu co, khong thi diem chinh
  /// thuc.
  static _Scores _workingScores(Enrollment e) => _hasDraft(e)
      ? (
          process: e.draftProcessScore,
          finalExam: e.draftFinalExamScore,
          total: e.draftScore,
        )
      : _officialScores(e);

  static _Scores _officialScores(Enrollment e) =>
      (process: e.processScore, finalExam: e.finalExamScore, total: e.score);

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
      final scores = _workingScores(member.enrollment);
      grades.appendRow([
        TextCellValue(member.studentCode),
        TextCellValue(member.studentName),
        _numberCell(scores.process),
        _numberCell(scores.finalExam),
        _numberCell(scores.total),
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

  /// F19 - Tai file diem len, moi lop chi mot lan. Diem chi luu tam: giang vien
  /// xem lai, sua tren ung dung roi [lockGrades]. Tra ve so sinh vien trong file.
  static Future<int> importGrades(
    Session session,
    int sectionId,
    int lecturerUserAccountId,
    List<int> bytes,
  ) => _editGrades(session, sectionId, (section, roster, now, tx) async {
    if (section.gradeFileUploadedAt != null) {
      failWith(
        'GRADE_FILE_ALREADY_UPLOADED',
        'Mỗi lớp chỉ được tải file điểm lên một lần. '
            'Hãy sửa điểm trực tiếp trên ứng dụng.',
      );
    }
    final preview = _validate(section.sectionCode, roster, bytes);
    if (!preview.isValid) {
      failWith('INVALID_GRADE_FILE', preview.errors.first.message);
    }
    final byCode = {for (final m in roster) m.studentCode: m.enrollment};
    await Enrollment.db.update(
      session,
      [
        for (final row in preview.rows)
          _withDraft(byCode[row.studentCode]!, (
            process: row.processScore,
            finalExam: row.finalExamScore,
            total: row.totalScore,
          )),
      ],
      transaction: tx,
    );
    await CourseSection.db.updateRow(
      session,
      section.copyWith(gradeFileUploadedAt: now),
      transaction: tx,
    );
    await addEvent(
      session,
      sectionId: sectionId,
      actorUserAccountId: lecturerUserAccountId,
      action: 'GRADES_UPLOADED',
      details:
          'Tải file điểm ${preview.rows.length} sinh viên, lưu tạm '
          '(chưa công bố)',
      transaction: tx,
    );
    return preview.rows.length;
  });

  /// F19 - Luu tam diem giang vien sua tren ung dung. Cho phep nhap chua du cot;
  /// sinh vien khong co trong [rows] giu nguyen diem. Tra ve so sinh vien co
  /// diem thay doi.
  static Future<int> saveDrafts(
    Session session,
    int sectionId,
    int lecturerUserAccountId,
    List<GradeDraftInput> rows,
  ) => _editGrades(session, sectionId, (section, roster, now, tx) async {
    final members = {for (final m in roster) m.enrollment.id!: m};
    final changed = <int, Enrollment>{};
    for (final row in rows) {
      final member = members[row.enrollmentId];
      if (member == null) {
        failWith(
          'INVALID_GRADE_DRAFT',
          'Có sinh viên không còn trong lớp. Vui lòng tải lại bảng điểm.',
        );
      }
      final scores = (
        process: row.processScore,
        finalExam: row.finalExamScore,
        total: row.totalScore,
      );
      if (_scoreProblem(scores) case final problem?) {
        failWith('INVALID_GRADE_DRAFT', '${member.studentCode}: $problem');
      }
      if (scores != _workingScores(member.enrollment)) {
        changed[row.enrollmentId] = _withDraft(member.enrollment, scores);
      }
    }
    if (changed.isEmpty) return 0;
    await Enrollment.db.update(
      session,
      changed.values.toList(),
      transaction: tx,
    );
    await addEvent(
      session,
      sectionId: sectionId,
      actorUserAccountId: lecturerUserAccountId,
      action: 'GRADES_SAVED',
      details: 'Lưu tạm điểm ${changed.length} sinh viên (chưa công bố)',
      transaction: tx,
    );
    return changed.length;
  });

  /// F19 - Luu chinh thuc va khoa diem: moi sinh vien phai du ba cot diem. Diem
  /// duoc cong bo ngay (COMPLETED/PUBLISHED, PASSED/FAILED) va khong sua duoc
  /// nua cho toi khi gia han hoac Admin mo lai. Tra ve so sinh vien cua lop.
  static Future<int> lockGrades(
    Session session,
    int sectionId,
    int lecturerUserAccountId,
  ) => _editGrades(session, sectionId, (section, roster, now, tx) async {
    if (roster.isEmpty) {
      failWith('GRADES_INCOMPLETE', 'Lớp chưa có sinh viên đăng ký.');
    }
    final missing = [
      for (final m in roster)
        if (!_isComplete(_workingScores(m.enrollment))) m.studentCode,
    ]..sort();
    if (missing.isNotEmpty) {
      final more = missing.length > 5 ? '…' : '';
      failWith(
        'GRADES_INCOMPLETE',
        'Còn ${missing.length} sinh viên chưa đủ điểm: '
            '${missing.take(5).join(', ')}$more',
      );
    }

    var failed = 0;
    final updates = <Enrollment>[];
    final corrections = <String>[];
    for (final m in roster) {
      final e = m.enrollment;
      final scores = _workingScores(e);
      final result = resultFor(scores.total!);
      if (result == 'FAILED') failed++;
      if (_isPublished(e) && !_hasDraft(e)) continue;
      if (_isPublished(e) && e.score != scores.total) {
        corrections.add('${m.studentCode}: ${e.score} → ${scores.total}');
      }
      updates.add(
        e.copyWith(
          processScore: scores.process,
          finalExamScore: scores.finalExam,
          score: scores.total, // score = diem tong ket
          status: 'COMPLETED',
          gradeStatus: 'PUBLISHED',
          resultStatus: result,
          submittedAt: now,
          publishedAt: now,
          enteredByLecturerId: section.lecturerId,
          draftProcessScore: null,
          draftFinalExamScore: null,
          draftScore: null,
        ),
      );
    }
    if (updates.isNotEmpty) {
      await Enrollment.db.update(session, updates, transaction: tx);
    }
    await CourseSection.db.updateRow(
      session,
      section.copyWith(gradeLockedAt: now),
      transaction: tx,
    );
    corrections.sort();
    await addEvent(
      session,
      sectionId: sectionId,
      actorUserAccountId: lecturerUserAccountId,
      action: 'GRADES_LOCKED',
      details:
          'Lưu chính thức và khóa điểm ${roster.length} sinh viên '
          '(${roster.length - failed} đạt, $failed không đạt)'
          '${corrections.isEmpty ? '' : ' · Sửa tổng kết: '
                    '${corrections.take(10).join('; ')}'
                    '${corrections.length > 10 ? '; …' : ''}'}',
      transaction: tx,
    );
    return roster.length;
  });

  /// Khoa dong lop roi chay [action] khi lop con duoc sua diem, de hai lan bam
  /// cung luc khong tai file hoac khoa diem hai lan.
  static Future<T> _editGrades<T>(
    Session session,
    int sectionId,
    Future<T> Function(
      CourseSection section,
      List<_Member> roster,
      DateTime now,
      Transaction tx,
    )
    action,
  ) => session.db.transaction((tx) async {
    await lockSectionRow(session, tx, sectionId);
    final section = (await CourseSection.db.findById(
      session,
      sectionId,
      transaction: tx,
    ))!;
    if (section.status == 'CANCELLED') {
      failWith('SECTION_CANCELLED', 'Lớp học phần đã bị hủy.');
    }
    final now = DateTime.now().toUtc();
    // Quyen sua diem khong phu thuoc hoc ky, chi quyen tu gia han moi phu thuoc.
    final window = windowStatus(section, now, latestTerm: false);
    if (window.state == 'locked') {
      failWith(
        'GRADES_LOCKED',
        'Điểm của lớp đã khóa. Hãy gia hạn hoặc liên hệ Quản trị để mở lại.',
      );
    }
    if (!window.canEdit) {
      failWith('GRADE_WINDOW_CLOSED', 'Đã ngoài thời gian nhập điểm.');
    }
    final roster = await _roster(session, sectionId, transaction: tx);
    return action(section, roster, now, tx);
  });

  /// [e] voi diem luu tam moi. Diem trung voi diem chinh thuc thi khong can ban
  /// luu tam.
  static Enrollment _withDraft(Enrollment e, _Scores scores) {
    final draft = scores == _officialScores(e)
        ? (process: null, finalExam: null, total: null)
        : scores;
    final updated = e.copyWith(
      draftProcessScore: draft.process,
      draftFinalExamScore: draft.finalExam,
      draftScore: draft.total,
    );
    // Diem da nop hoac da cong bo giu nguyen trang thai cho toi khi khoa lai.
    if (e.submittedAt != null || _isPublished(e)) return updated;
    return updated.copyWith(
      gradeStatus: _hasDraft(updated) ? 'DRAFT' : 'NOT_ENTERED',
    );
  }

  static bool _isComplete(_Scores s) =>
      s.process != null && s.finalExam != null && s.total != null;

  /// Loi cua mot dong diem nhap do; null = hop le. Cot trong la chua nhap.
  static String? _scoreProblem(_Scores scores) {
    for (final (label, value) in [
      (headers[2], scores.process),
      (headers[3], scores.finalExam),
      (headers[4], scores.total),
    ]) {
      if (value != null && !(value >= 0 && value <= 10)) {
        return 'Điểm $label phải là số từ 0 đến 10.';
      }
    }
    if (_isComplete(scores) &&
        !isConsistentTotal(scores.process!, scores.finalExam!, scores.total!)) {
      return _inconsistentTotal;
    }
    return null;
  }

  static const _inconsistentTotal =
      'Điểm Tổng kết phải nằm giữa điểm Quá trình và điểm Cuối kỳ.';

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
        addError(_inconsistentTotal, row: rowNumber, code: code);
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
  static Future<List<_Member>> _roster(
    Session session,
    int sectionId, {
    Transaction? transaction,
  }) async {
    final roster = await enrolledRoster(
      session,
      sectionId,
      transaction: transaction,
    );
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

typedef _Scores = ({double? process, double? finalExam, double? total});

class _Member {
  _Member(this.enrollment, this.studentCode, this.studentName);
  final Enrollment enrollment;
  final String studentCode;
  final String studentName;
}
