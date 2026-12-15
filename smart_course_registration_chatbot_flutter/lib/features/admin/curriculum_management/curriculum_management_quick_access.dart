import 'package:flutter/material.dart';

import '../../../core/navigation/app_screen.dart';
import '../../auth/data/f01_auth_gateway.dart';
import '../../auth/f01_auth_scope.dart';
import 'data/curriculum_management_repository_scope.dart';
import 'presentation/curriculum_management_screen.dart';

/// Safe entry point once a real F07 repository is registered.
/// Intentionally does not construct mock repositories in production.
abstract final class CurriculumManagementQuickAccess {
  static void open(BuildContext context) {
    if (!F01AuthScope.ensureRole(
      context,
      allowedRoles: const {F01Role.admin},
    )) {
      return;
    }
    final repository = CurriculumManagementRepositoryScope.maybeOf(context);
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('F07 đang chờ API quản lý chương trình đào tạo.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.adminCurricula.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: CurriculumManagementScreen(repository: repository),
        ),
      ),
    );
  }
}
