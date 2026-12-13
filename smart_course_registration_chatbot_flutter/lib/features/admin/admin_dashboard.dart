import 'package:flutter/material.dart';

import '../../core/navigation/app_screen.dart';
import '../auth/data/f01_auth_gateway.dart';
import '../auth/f01_auth_scope.dart';
import '../grade_entry/data/grade_entry_repository_scope.dart';
import '../grade_entry/presentation/admin_grade_screens.dart';
import 'dashboard/admin_dashboard_analytics.dart';
import 'dashboard/admin_dashboard_repository.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({
    super.key,
    this.onSignOut,
    this.authenticatedUser,
    this.repository,
  });

  final VoidCallback? onSignOut;
  final F01User? authenticatedUser;
  final AdminDashboardRepository? repository;

  @override
  Widget build(BuildContext context) => AdminAnalyticsDashboard(
    user: authenticatedUser,
    repository: repository,
    onSignOut: onSignOut,
  );
  static void openGradeDeadlines(BuildContext context) {
    if (!F01AuthScope.ensureRole(
      context,
      allowedRoles: const {F01Role.admin},
    )) {
      return;
    }
    final repository = GradeEntryRepositoryScope.maybeOf(context);
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chưa kết nối quản lý nhập điểm.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.gradeDeadlines.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: AdminGradeSectionsScreen(repository: repository),
        ),
      ),
    );
  }
}
