import 'package:flutter/material.dart';

import '../../../core/navigation/app_screen.dart';
import '../../auth/data/f01_auth_gateway.dart';
import '../../auth/f01_auth_scope.dart';
import 'data/course_management_repository_scope.dart';
import 'presentation/course_management_screen.dart';

/// F06: khởi động màn hình từ AdminDashboard và tái sử dụng scope có sẵn.
class CourseManagementQuickAccess {
  const CourseManagementQuickAccess._();

  static void open(BuildContext context) {
    if (!F01AuthScope.ensureRole(
      context,
      allowedRoles: const {F01Role.admin},
    )) {
      return;
    }
    final repository = CourseManagementRepositoryScope.maybeOf(context);
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chức năng quản lý môn học chưa được cấu hình.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.courses.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: CourseManagementScreen(repository: repository),
        ),
      ),
    );
  }
}
