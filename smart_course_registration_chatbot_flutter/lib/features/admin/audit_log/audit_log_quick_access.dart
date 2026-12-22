import 'package:flutter/material.dart';

import '../../../core/navigation/app_screen.dart';
import '../../auth/data/f01_auth_gateway.dart';
import '../../auth/f01_auth_scope.dart';
import 'data/audit_log_repository_scope.dart';
import 'presentation/admin_audit_log_screen.dart';

abstract final class AuditLogQuickAccess {
  static void open(BuildContext context) {
    if (!F01AuthScope.ensureRole(
      context,
      allowedRoles: const {F01Role.admin},
    )) {
      return;
    }
    final repository = AuditLogRepositoryScope.maybeOf(context);
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nhật ký quản trị chưa được kết nối.')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.auditLogs.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: AdminAuditLogScreen(repository: repository),
        ),
      ),
    );
  }
}
