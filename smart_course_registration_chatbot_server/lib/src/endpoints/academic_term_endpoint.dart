import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/audit_service.dart';
import '../services/enrollment_rules.dart';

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
    await _ensureTermUnique(session, input);
    final term = await AcademicTerm.db.insertRow(session, _fromInput(input));
    await AuditService.log(
      session,
      action: AuditService.termCreated,
      details: _describeTerm(term),
    );
    return term;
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
    await _findTerm(session, input.id!);
    await _ensureTermUnique(session, input);
    final term = await AcademicTerm.db.updateRow(session, _fromInput(input));
    await AuditService.log(
      session,
      action: AuditService.termUpdated,
      details: _describeTerm(term),
    );
    return term;
  }

  /// Mô tả ngắn học kỳ và cửa sổ đăng ký để ghi nhật ký.
  static String _describeTerm(AcademicTerm term) {
    String day(DateTime? d) =>
        d == null ? '?' : d.toIso8601String().substring(0, 10);
    return '${term.termName} ${term.academicYear} (${term.status}); '
        'đăng ký ${day(term.registrationStartAt)} → '
        '${day(term.registrationEndAt)}; '
        'điều chỉnh ${day(term.adjustmentStartAt)} → '
        '${day(term.adjustmentEndAt)}';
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
    return _withFixedCreditLimit(await _findTerm(session, termId));
  }

  static Future<AcademicTerm> _findTerm(Session session, int termId) async {
    final term = await AcademicTerm.db.findById(session, termId);
    if (term == null) {
      throw AppException(
        code: 'TERM_NOT_FOUND',
        message: 'Không tìm thấy học kỳ.',
      );
    }
    return term;
  }

  /// Nam hoc + ten hoc ky la duy nhat (bo qua chinh hoc ky dang cap nhat).
  static Future<void> _ensureTermUnique(
    Session session,
    AcademicTermInput input,
  ) async {
    final duplicate = await AcademicTerm.db.findFirstRow(
      session,
      where: (t) =>
          t.academicYear.equals(input.academicYear.trim()) &
          t.termName.equals(input.termName.trim()) &
          (input.id == null ? t.id.notEquals(-1) : t.id.notEquals(input.id!)),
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
    registrationStartAt: input.registrationStartAt.toUtc(),
    registrationEndAt: input.registrationEndAt.toUtc(),
    adjustmentStartAt: input.adjustmentStartAt.toUtc(),
    adjustmentEndAt: input.adjustmentEndAt.toUtc(),
  );

  static void _validate(AcademicTermInput input) {
    final status = input.status.trim().toUpperCase();
    if (input.academicYear.trim().isEmpty || input.termName.trim().isEmpty) {
      throw AppException(
        code: 'INVALID_TERM',
        message: 'Năm học và tên học kỳ là bắt buộc.',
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
    _ordered(input.registrationStartAt, input.registrationEndAt, 'đăng ký');
    _ordered(input.adjustmentStartAt, input.adjustmentEndAt, 'điều chỉnh');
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

  static void _ordered(DateTime start, DateTime end, String label) {
    if (!start.isBefore(end)) {
      throw AppException(
        code: 'INVALID_TIME_RANGE',
        message: 'Thời gian bắt đầu $label phải trước thời gian kết thúc.',
      );
    }
  }
}
