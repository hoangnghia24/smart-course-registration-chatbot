import 'package:flutter/material.dart';

import '../../core/navigation/app_screen.dart';
import '../auth/data/f01_auth_gateway.dart';
import '../auth/f01_auth_scope.dart';
import '../chat/chatbot_figma_screen.dart';
import '../student_timetable/presentation/student_timetable_screen.dart';
import '../student_timetable/student_timetable_repository_scope.dart';
import 'student_dashboard_analytics.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({
    super.key,
    this.onSignOut,
    this.authenticatedUser,
    this.now,
  });

  final VoidCallback? onSignOut;
  final F01User? authenticatedUser;
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context) => StudentAnalyticsDashboard(
    user: authenticatedUser,
    onSignOut: onSignOut,
    now: now,
  );
  static void openTimetable(BuildContext context) {
    if (!F01AuthScope.ensureRole(
      context,
      allowedRoles: const {F01Role.student},
    )) {
      return;
    }
    final repository = StudentTimetableRepositoryScope.maybeOf(
      context,
    );
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Thời khóa biểu chưa kết nối Serverpod.',
          ),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.studentSchedule.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.student},
          child: StudentTimetableScreen(
            repository: repository,
          ),
        ),
      ),
    );
  }

  static void openChatbot(BuildContext context) {
    if (!F01AuthScope.ensureRole(
      context,
      allowedRoles: const {F01Role.student},
    )) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.chatbot.settings,
        builder: (_) => const F01RoleGuard(
          allowedRoles: {F01Role.student},
          child: ChatbotFigmaScreen(),
        ),
      ),
    );
  }
}
