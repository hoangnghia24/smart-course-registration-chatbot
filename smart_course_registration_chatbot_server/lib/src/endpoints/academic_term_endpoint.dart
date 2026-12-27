import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/audit_service.dart';
import '../services/db_utils.dart';
import '../services/enrollment_rules.dart';
import '../services/local_time.dart';
import '../services/term_course_service.dart';
import '../services/term_offering_service.dart';
import '../services/app_errors.dart';

class AcademicTermEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _statuses = {'PLANNED', 'ACTIVE', 'CLOSED', 'COMPLETED'};

  Future<AcademicTerm> createTerm(
    Session session,
    AcademicTermInput input,
  ) async {
    await AccountGuard.requireAdminId(session);
    if (input.id != null) {
      throw AppException(
        code: 'INVALID_ID',
        message: 'Không cung cấp ID khi tạo học kỳ.',
      );
    }
    _validate(input);
    final courseIds = input.courseIds;
    if (courseIds != null) TermCourseService.normalizeCourseIds(courseIds);
    // Hoc ky va danh sach mon luu trong cung transaction (F10).
    final (term, change) = await session.db.transaction((tx) async {
      await _lockTermCalendar(session, tx);
      await _ensureTermUnique(session, input, transaction: tx);
      await _ensureTermCalendar(session, input, null, tx);
      final inserted = await AcademicTerm.db.insertRow(
        session,
        _fromInput(input),
        transaction: tx,
      );
      final change = courseIds == null
          ? null
          : await TermCourseService.sync(
              session,
              inserted.id!,
              courseIds,
              transaction: tx,
            );
      return (inserted, change);
    });
    await AuditService.log(
      session,
      action: AuditService.termCreated,
      details: _describeTerm(term),
    );
    await _logCourseChange(session, term, change);
    return _withFixedCreditLimit(term);
  }

  Future<AcademicTerm> updateTerm(
    Session session,
    AcademicTermInput input,
  ) async {
    await AccountGuard.requireAdminId(session);
    if (input.id == null) {
      throw AppException(
        code: 'ID_REQUIRED',
        message: 'ID học kỳ là bắt buộc.',
      );
    }
    _validate(input);
    final courseIds = input.courseIds;
    if (courseIds != null) TermCourseService.normalizeCourseIds(courseIds);
    final (term, change) = await session.db.transaction((tx) async {
      await _lockTermCalendar(session, tx);
      final current = await _lockTerm(session, tx, input.id!);
      await _ensureTermUnique(session, input, transaction: tx);
      await _ensureTermCalendar(session, input, current, tx);
      final updated = await AcademicTerm.db.updateRow(
        session,
        // Input khong co truong nay: giu lan xac nhan phan lop ca ky truoc do.
        _fromInput(input).copyWith(
          autoAssignmentConfirmedAt: current.autoAssignmentConfirmedAt,
        ),
        transaction: tx,
      );
      // courseIds == null: client cu, giu nguyen danh sach mon.
      final change = courseIds == null
          ? null
          : await TermCourseService.sync(
              session,
              updated.id!,
              courseIds,
              transaction: tx,
            );
      return (updated, change);
    });
    await AuditService.log(
      session,
      action: AuditService.termUpdated,
      details: _describeTerm(term),
    );
    await _logCourseChange(session, term, change);
    return _withFixedCreditLimit(term);
  }

  /// F10 - Danh sach mon du kien mo cua hoc ky (chi Admin).
  Future<List<AcademicTermCourseDto>> getTermCourses(
    Session session,
    int termId,
  ) async {
    await AccountGuard.requireAdminId(session);
    await requireTerm(session, termId);
    return TermCourseService.load(session, termId);
  }

  /// F10 - Thay toan bo danh sach mon du kien mo cua hoc ky bang [courseIds].
  ///
  /// Nguyen tu: loi bat ky (COURSE_NOT_FOUND, COURSE_INACTIVE,
  /// COURSE_HAS_SECTIONS, INVALID_COURSE_IDS) rollback toan bo.
  Future<List<AcademicTermCourseDto>> saveTermCourses(
    Session session,
    int termId,
    List<int> courseIds,
  ) async {
    await AccountGuard.requireAdminId(session);
    TermCourseService.normalizeCourseIds(courseIds);
    final (term, change, courses) = await session.db.transaction((tx) async {
      final term = await _lockTerm(session, tx, termId);
      final change = await TermCourseService.sync(
        session,
        termId,
        courseIds,
        transaction: tx,
      );
      final courses = await TermCourseService.load(
        session,
        termId,
        transaction: tx,
      );
      return (term, change, courses);
    });
    await _logCourseChange(session, term, change);
    return courses;
  }

  /// Goi y mon mo trong hoc ky: mon ke hoach cua cac khoa (chi dem sinh vien
  /// dung tien do) va moi mon da chon mo. Chi doc; luu bang [saveTermCourses].
  Future<TermOfferingSuggestionDto> suggestTermOffering(
    Session session,
    int termId,
  ) async {
    await AccountGuard.requireAdminId(session);
    return TermOfferingService.suggest(session, termId);
  }

  /// Xep hang cac lan tao/sua hoc ky, de hai Admin khong cung luc tao ra hai
  /// hoc ky dang dien ra hoac trung thoi gian. Tu nha khi transaction ket thuc.
  static Future<void> _lockTermCalendar(Session session, Transaction tx) =>
      session.db.unsafeQuery(
        "SELECT pg_advisory_xact_lock(hashtext('app_academic_term'))::text",
        transaction: tx,
      );

  /// Quy tac giua cac hoc ky: chi mot hoc ky ACTIVE va thoi gian khong giao
  /// nhau. Chi xet phan vua doi so voi [current], de hoc ky cu dang sai van
  /// sua dan duoc.
  static Future<void> _ensureTermCalendar(
    Session session,
    AcademicTermInput input,
    AcademicTerm? current,
    Transaction tx,
  ) async {
    final activates =
        input.status.trim().toUpperCase() == 'ACTIVE' &&
        current?.status != 'ACTIVE';
    final startAt = input.startAt.toUtc();
    final endAt = input.endAt.toUtc();
    final moves = current?.startAt != startAt || current?.endAt != endAt;
    if (!activates && !moves) return;
    final others = [
      for (final term in await AcademicTerm.db.find(
        session,
        orderBy: (t) => t.startAt,
        transaction: tx,
      ))
        if (term.id != input.id) term,
    ];
    if (activates) {
      final active = others.where((t) => t.status == 'ACTIVE').firstOrNull;
      if (active != null) {
        failWith(
          'INVALID_TERM_STATUS',
          '${active.termName} ${active.academicYear} đang diễn ra. '
              'Hãy đóng học kỳ này trước khi chuyển học kỳ khác sang '
              '"Đang diễn ra".',
        );
      }
    }
    if (!moves) return;
    final overlap = others
        .where((t) => startAt.isBefore(t.endAt) && t.startAt.isBefore(endAt))
        .firstOrNull;
    if (overlap != null) {
      failWith(
        'TERM_DATES_OVERLAP',
        'Thời gian học kỳ trùng với ${overlap.termName} '
            '${overlap.academicYear} (${formatVietnamDate(overlap.startAt)} - '
            '${formatVietnamDate(overlap.endAt)}).',
      );
    }
  }

  /// Khoa dong hoc ky (quy tac khoa chung voi F11) roi doc lai.
  static Future<AcademicTerm> _lockTerm(
    Session session,
    Transaction tx,
    int termId,
  ) async {
    if (!await lockTermRow(session, tx, termId)) {
      failWith('TERM_NOT_FOUND', 'Không tìm thấy học kỳ.');
    }
    return requireTerm(session, termId, transaction: tx);
  }

  /// Nhat ky F35 (best effort, sau khi commit). Bo qua neu khong doi gi.
  static Future<void> _logCourseChange(
    Session session,
    AcademicTerm term,
    TermCourseChange? change,
  ) async {
    if (change == null || change.isEmpty) return;
    await AuditService.log(
      session,
      action: AuditService.termCoursesUpdated,
      details: change.describe(term),
    );
  }

  /// Mô tả ngắn học kỳ và cửa sổ đăng ký để ghi nhật ký.
  static String _describeTerm(AcademicTerm term) {
    const day = formatVietnamDate;
    return '${term.termName} ${term.academicYear} '
        '(${AuditService.termStatusLabel(term.status)}); '
        'đợt 1 ${day(term.round1SeniorStartAt)} (năm 1-2 '
        '${day(term.round1JuniorStartAt)}) → ${day(term.round1EndAt)}; '
        'đợt 2 ${day(term.round2SeniorStartAt)} (năm 1-2 '
        '${day(term.round2JuniorStartAt)}) → ${day(term.round2EndAt)}';
  }

  Future<List<AcademicTerm>> getTerms(Session session) async {
    await AccountGuard.requireRole(
      session,
      allowedRoles: {
        AccountRole.admin,
        AccountRole.lecturer,
        AccountRole.student,
      },
    );
    final terms = await AcademicTerm.db.find(
      session,
      orderByList: (t) => [
        Order(column: t.startAt, orderDescending: true),
        Order(column: t.id, orderDescending: true),
      ],
    );
    return terms.map(_withFixedCreditLimit).toList();
  }

  Future<AcademicTerm> getTermDetails(Session session, int termId) async {
    await AccountGuard.requireRole(
      session,
      allowedRoles: {
        AccountRole.admin,
        AccountRole.lecturer,
        AccountRole.student,
      },
    );
    return _withFixedCreditLimit(await requireTerm(session, termId));
  }

  /// Nam hoc + ten hoc ky la duy nhat (bo qua chinh hoc ky dang cap nhat).
  static Future<void> _ensureTermUnique(
    Session session,
    AcademicTermInput input, {
    Transaction? transaction,
  }) async {
    final duplicate = await AcademicTerm.db.findFirstRow(
      session,
      where: (t) =>
          t.academicYear.equals(input.academicYear.trim()) &
          t.termName.equals(input.termName.trim()) &
          (input.id == null ? t.id.notEquals(-1) : t.id.notEquals(input.id!)),
      transaction: transaction,
    );
    if (duplicate != null) {
      throw AppException(code: 'TERM_EXISTS', message: 'Học kỳ đã tồn tại.');
    }
  }

  /// Du lieu cu co the con gia tri khac 28; luon tra ve gioi han co dinh.
  static AcademicTerm _withFixedCreditLimit(AcademicTerm term) =>
      term.copyWith(maxCreditsPerTerm: kMaxCreditsPerTerm);

  /// `input.maxCreditsPerTerm` bi bo qua: gioi han tin chi khong con dieu
  /// chinh duoc, moi hoc ky luon la [kMaxCreditsPerTerm].
  static AcademicTerm _fromInput(AcademicTermInput input) => AcademicTerm(
    id: input.id,
    academicYear: input.academicYear.trim(),
    termName: input.termName.trim(),
    status: input.status.trim().toUpperCase(),
    maxCreditsPerTerm: kMaxCreditsPerTerm,
    startAt: input.startAt.toUtc(),
    endAt: input.endAt.toUtc(),
    phase1StartAt: input.phase1StartAt.toUtc(),
    phase1EndAt: input.phase1EndAt.toUtc(),
    phase2StartAt: input.phase2StartAt.toUtc(),
    phase2EndAt: input.phase2EndAt.toUtc(),
    round1SeniorStartAt: input.round1SeniorStartAt.toUtc(),
    round1JuniorStartAt: input.round1JuniorStartAt.toUtc(),
    round1EndAt: input.round1EndAt.toUtc(),
    round2SeniorStartAt: input.round2SeniorStartAt.toUtc(),
    round2JuniorStartAt: input.round2JuniorStartAt.toUtc(),
    round2EndAt: input.round2EndAt.toUtc(),
  );

  static void _validate(AcademicTermInput input) {
    final status = input.status.trim().toUpperCase();
    if (input.academicYear.trim().isEmpty || input.termName.trim().isEmpty) {
      throw AppException(
        code: 'INVALID_TERM',
        message: 'Năm học và tên học kỳ là bắt buộc.',
      );
    }
    final year = RegExp(
      r'^(\d{4})-(\d{4})$',
    ).firstMatch(input.academicYear.trim());
    if (year == null || int.parse(year[2]!) != int.parse(year[1]!) + 1) {
      throw AppException(
        code: 'INVALID_TERM',
        message:
            'Năm học phải có dạng YYYY-YYYY với hai năm liên tiếp, '
            'ví dụ 2026-2027.',
      );
    }
    if (!_statuses.contains(status)) {
      throw AppException(
        code: 'INVALID_TERM_STATUS',
        message: 'Trạng thái học kỳ không hợp lệ.',
      );
    }
    _ordered(input.startAt, input.endAt, 'học kỳ');
    _ordered(input.phase1StartAt, input.phase1EndAt, 'đợt 1');
    _ordered(input.phase2StartAt, input.phase2EndAt, 'đợt 2');
    _round(
      input.round1SeniorStartAt,
      input.round1JuniorStartAt,
      input.round1EndAt,
      'đợt đăng ký 1',
    );
    _round(
      input.round2SeniorStartAt,
      input.round2JuniorStartAt,
      input.round2EndAt,
      'đợt đăng ký 2',
    );
    if (!input.round1EndAt.isBefore(input.round2SeniorStartAt)) {
      throw AppException(
        code: 'REGISTRATION_ROUNDS_OVERLAP',
        message: 'Đợt đăng ký 1 phải kết thúc trước khi đợt đăng ký 2 mở.',
      );
    }
    if (!input.phase1EndAt.isBefore(input.phase2StartAt)) {
      throw AppException(
        code: 'TEACHING_PHASES_OVERLAP',
        message: 'Đợt 1 phải kết thúc trước khi đợt 2 bắt đầu.',
      );
    }
    for (final date in [
      input.phase1StartAt,
      input.phase1EndAt,
      input.phase2StartAt,
      input.phase2EndAt,
    ]) {
      if (date.isBefore(input.startAt) || date.isAfter(input.endAt)) {
        throw AppException(
          code: 'PHASE_OUTSIDE_TERM',
          message: 'Hai đợt giảng dạy phải nằm trong phạm vi học kỳ.',
        );
      }
    }
  }

  /// Năm 3+ mở trước (hoặc cùng lúc) năm 1, 2; cả hai kết thúc chung [end].
  static void _round(
    DateTime seniorStart,
    DateTime juniorStart,
    DateTime end,
    String label,
  ) {
    if (juniorStart.isBefore(seniorStart)) {
      throw AppException(
        code: 'INVALID_REGISTRATION_ROUND',
        message: 'Năm 1, 2 không được mở $label trước năm 3, 4.',
      );
    }
    _ordered(juniorStart, end, label);
  }

  static void _ordered(DateTime start, DateTime end, String label) {
    if (!start.isBefore(end)) {
      throw AppException(
        code: 'INVALID_TIME_RANGE',
        message: 'Thời gian bắt đầu $label phải trước thời gian kết thúc.',
      );
    }
  }
}
