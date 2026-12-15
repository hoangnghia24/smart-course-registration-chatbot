import 'package:flutter/material.dart';
import '../../auth/data/f01_auth_gateway.dart';
import '../../auth/f01_auth_scope.dart';
import 'data/term_management_repository_scope.dart';
import 'presentation/term_management_screen.dart';

import '../../../core/navigation/app_screen.dart';

abstract final class TermManagementQuickAccess {
  static void open(BuildContext context) {
    if (!F01AuthScope.ensureRole(
      context,
      allowedRoles: const {F01Role.admin},
    )) {
      return;
    }
    final repository = TermManagementRepositoryScope.maybeOf(context);
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chức năng quản lý học kỳ chưa được cấu hình.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.terms.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: TermManagementScreen(repository: repository),
        ),
      ),
    );
  }
}
