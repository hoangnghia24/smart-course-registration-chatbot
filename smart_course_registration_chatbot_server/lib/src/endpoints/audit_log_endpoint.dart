import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/app_errors.dart';
import '../services/audit_service.dart';

/// F35 - Admin xem nhật ký quản trị.
class AuditLogEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Lấy nhật ký, mới nhất trước, có lọc và phân trang.
  ///
  /// - [action]: mã hành động, ví dụ `REGISTRATION_CANCELLED`.
  /// - [actorAccountId]: chỉ xem thao tác của một tài khoản.
  /// - [from], [to]: khoảng thời gian.
  Future<AuditLogPageDto> getLogs(
    Session session, {
    String? action,
    int? actorAccountId,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int pageSize = 20,
  }) async {
    // 1. Chỉ Admin được xem.
    await AccountGuard.requireAdminId(session);

    requireValidPage(page, pageSize);

    // 2. Ghép điều kiện lọc.
    Expression buildFilter(AuditLogTable t) {
      Expression filter = Constant.bool(true);
      if (action != null && action.trim().isNotEmpty) {
        filter =
            filter &
            t.action.inSet(
              AuditService.storedActions(action.trim().toUpperCase()),
            );
      }
      if (actorAccountId != null) {
        filter = filter & t.actorUserAccountId.equals(actorAccountId);
      }
      if (from != null) {
        filter = filter & (t.createdAt >= from.toUtc());
      }
      if (to != null) {
        filter = filter & (t.createdAt <= to.toUtc());
      }
      return filter;
    }

    // 3. Đếm tổng và lấy một trang.
    final total = await AuditLog.db.count(session, where: buildFilter);
    final logs = await AuditLog.db.find(
      session,
      where: buildFilter,
      orderBy: (t) => t.createdAt,
      orderDescending: true,
      limit: pageSize,
      offset: (page - 1) * pageSize,
    );

    // 4. Lấy thông tin tài khoản liên quan để hiển thị tên, email.
    final accountIds = {
      for (final log in logs) log.actorUserAccountId,
      for (final log in logs)
        if (log.targetUserAccountId != null) log.targetUserAccountId!,
    };
    final accounts = accountIds.isEmpty
        ? <UserAccount>[]
        : await UserAccount.db.find(
            session,
            where: (t) => t.id.inSet(accountIds),
          );
    final accountById = {for (final a in accounts) a.id!: a};

    // 5. Chuyển sang DTO.
    final items = logs.map((log) {
      final actor = accountById[log.actorUserAccountId];
      final target = accountById[log.targetUserAccountId];
      return AuditLogDto(
        id: log.id!,
        createdAt: log.createdAt,
        action: AuditService.currentAction(log.action),
        details: log.details,
        actorAccountId: log.actorUserAccountId,
        actorName: actor?.name,
        actorEmail: actor?.schoolEmail ?? '',
        actorRole: actor?.role ?? AccountRole.admin,
        targetAccountId: log.targetUserAccountId,
        targetEmail: target?.schoolEmail,
      );
    }).toList();

    return AuditLogPageDto(
      items: items,
      total: total,
      page: page,
      pageSize: pageSize,
    );
  }
}
