import 'package:flutter/widgets.dart';

import 'audit_log_repository.dart';

class AuditLogRepositoryScope extends InheritedWidget {
  const AuditLogRepositoryScope({
    super.key,
    required this.repository,
    required super.child,
  });

  final AuditLogRepository repository;

  static AuditLogRepository? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AuditLogRepositoryScope>()
      ?.repository;

  @override
  bool updateShouldNotify(AuditLogRepositoryScope oldWidget) =>
      !identical(repository, oldWidget.repository);
}
