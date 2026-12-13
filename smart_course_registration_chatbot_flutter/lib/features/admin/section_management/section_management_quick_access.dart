import 'package:flutter/material.dart';

import '../../../core/navigation/app_screen.dart';
import '../../auth/data/f01_auth_gateway.dart';
import '../../auth/f01_auth_scope.dart';
import 'data/section_management_repository_scope.dart';
import 'presentation/section_management_screen.dart';

abstract final class SectionManagementQuickAccess {
  static void open(BuildContext context) {
    if (!F01AuthScope.ensureRole(
      context,
      allowedRoles: const {F01Role.admin},
    )) {
      return;
    }
    final repository = SectionManagementRepositoryScope.maybeOf(context);
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chức năng quản lý lớp học phần chưa được cấu hình.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.sections.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: SectionManagementScreen(repository: repository),
        ),
      ),
    );
  }
}
