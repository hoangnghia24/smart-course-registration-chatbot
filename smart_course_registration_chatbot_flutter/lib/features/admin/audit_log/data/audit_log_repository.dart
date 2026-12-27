import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

class AuditLogQuery {
  const AuditLogQuery({
    this.action,
    this.actorAccountId,
    this.from,
    this.to,
    this.page = 1,
    this.pageSize = 20,
  });

  final String? action;
  final int? actorAccountId;
  final DateTime? from;
  final DateTime? to;
  final int page;
  final int pageSize;

  AuditLogQuery withPage(int value) => AuditLogQuery(
    action: action,
    actorAccountId: actorAccountId,
    from: from,
    to: to,
    page: value,
    pageSize: pageSize,
  );
}

class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.createdAt,
    required this.action,
    required this.actorAccountId,
    required this.actorEmail,
    required this.actorRole,
    this.actorName,
    this.targetAccountId,
    this.targetEmail,
    this.details,
  });

  factory AuditLogEntry.fromDto(AuditLogDto dto) => AuditLogEntry(
    id: dto.id,
    createdAt: dto.createdAt,
    action: dto.action,
    actorAccountId: dto.actorAccountId,
    actorName: dto.actorName,
    actorEmail: dto.actorEmail,
    actorRole: dto.actorRole,
    targetAccountId: dto.targetAccountId,
    targetEmail: dto.targetEmail,
    details: dto.details,
  );

  final int id;
  final DateTime createdAt;
  final String action;
  final int actorAccountId;
  final String? actorName;
  final String actorEmail;
  final AccountRole actorRole;
  final int? targetAccountId;
  final String? targetEmail;
  final String? details;

  String get actorLabel {
    final name = actorName?.trim();
    if (name != null && name.isNotEmpty) return name;
    if (actorEmail.trim().isNotEmpty) return actorEmail;
    return 'Tài khoản #$actorAccountId';
  }

  String get targetLabel {
    final email = targetEmail?.trim();
    if (email != null && email.isNotEmpty) return email;
    if (targetAccountId != null) return 'Tài khoản #$targetAccountId';
    return 'Không có tài khoản đích';
  }
}

class AuditLogPage {
  const AuditLogPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory AuditLogPage.fromDto(AuditLogPageDto dto) => AuditLogPage(
    items: List.unmodifiable(dto.items.map(AuditLogEntry.fromDto)),
    total: dto.total,
    page: dto.page,
    pageSize: dto.pageSize,
  );

  final List<AuditLogEntry> items;
  final int total;
  final int page;
  final int pageSize;

  int get pageCount => total == 0 ? 1 : (total + pageSize - 1) ~/ pageSize;
}

abstract interface class AuditLogRepository {
  Future<AuditLogPage> getLogs(AuditLogQuery query);
}

class ServerpodAuditLogRepository implements AuditLogRepository {
  ServerpodAuditLogRepository(Client client)
    : this.fromRpc(
        ({
          action,
          actorAccountId,
          from,
          to,
          required page,
          required pageSize,
        }) => client.auditLog.getLogs(
          action: action,
          actorAccountId: actorAccountId,
          from: from,
          to: to,
          page: page,
          pageSize: pageSize,
        ),
      );

  const ServerpodAuditLogRepository.fromRpc(this._getLogs);

  final Future<AuditLogPageDto> Function({
    String? action,
    int? actorAccountId,
    DateTime? from,
    DateTime? to,
    required int page,
    required int pageSize,
  })
  _getLogs;

  @override
  Future<AuditLogPage> getLogs(AuditLogQuery query) async {
    final response = await _getLogs(
      action: query.action,
      actorAccountId: query.actorAccountId,
      from: query.from?.toUtc(),
      to: query.to?.toUtc(),
      page: query.page,
      pageSize: query.pageSize,
    );
    return AuditLogPage.fromDto(response);
  }
}
