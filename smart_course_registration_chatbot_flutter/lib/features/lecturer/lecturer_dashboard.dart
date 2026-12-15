import 'package:flutter/material.dart';

import '../../core/navigation/app_screen.dart';
import '../auth/data/f01_auth_gateway.dart';
import '../auth/f01_auth_scope.dart';
import '../lecturer_timetable/lecturer_timetable_repository_scope.dart';
import '../lecturer_timetable/presentation/lecturer_timetable_screen.dart';
import '../grade_entry/data/grade_entry_repository_scope.dart';
import '../grade_entry/presentation/lecturer_grade_screens.dart';
import 'lecturer_dashboard_analytics.dart';

class LecturerDashboard extends StatelessWidget {
  const LecturerDashboard({
    super.key,
    this.onSignOut,
    this.authenticatedUser,
    this.now,
  });

  final VoidCallback? onSignOut;
  final F01User? authenticatedUser;
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context) => LecturerAnalyticsDashboard(
    user: authenticatedUser,
    onSignOut: onSignOut,
    now: now,
  );

  static void openTimetable(BuildContext context) {
    if (!F01AuthScope.ensureRole(
      context,
      allowedRoles: const {F01Role.lecturer},
    )) {
      return;
    }
    final repository = LecturerTimetableRepositoryScope.maybeOf(context);
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lịch giảng dạy chưa kết nối Serverpod.')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.teachingSchedule.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.lecturer},
          child: LecturerTimetableScreen(repository: repository),
        ),
      ),
    );
  }

  static void openGrades(BuildContext context) {
    if (!F01AuthScope.ensureRole(
      context,
      allowedRoles: const {F01Role.lecturer},
    )) {
      return;
    }
    final repository = GradeEntryRepositoryScope.maybeOf(context);
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa kết nối chức năng nhập điểm.')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.teachingSections.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.lecturer},
          child: LecturerGradeSectionsScreen(repository: repository),
        ),
      ),
    );
  }
}
