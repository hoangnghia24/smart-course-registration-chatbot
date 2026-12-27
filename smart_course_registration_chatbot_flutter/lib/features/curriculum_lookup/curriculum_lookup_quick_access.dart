import 'package:flutter/material.dart';

import '../../core/navigation/app_screen.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/dashboard_widgets.dart';
import '../auth/data/f01_auth_gateway.dart';
import '../auth/f01_auth_scope.dart';
import '../academic_progress/academic_progress_repository_scope.dart';
import 'curriculum_lookup_repository_scope.dart';
import 'curriculum_lookup_screen.dart';

/// Thẻ F04 có thể gắn vào StudentDashboard mà không phá luồng F03.
class CurriculumLookupQuickAccess extends StatelessWidget {
  const CurriculumLookupQuickAccess({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FeatureCard(
        title: 'Chương trình đào tạo',
        subtitle: 'Xem môn học theo CTĐT và phiên bản được gán',
        icon: Icons.account_tree_outlined,
        iconColor: AppColors.primary,
        iconBackground: AppColors.blueSoft,
        onTap: () => open(context),
      ),
    );
  }

  static void open(BuildContext context) {
    final repository = CurriculumLookupRepositoryScope.maybeOf(context);
    final progressRepository = AcademicProgressRepositoryScope.maybeOf(context);
    if (!F01AuthScope.ensureRole(
      context,
      allowedRoles: const {F01Role.student},
    )) {
      return;
    }
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chức năng F04 chưa được kết nối Serverpod.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.curriculum.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.student},
          child: CurriculumLookupScreen(
            repository: repository,
            progressRepository: progressRepository,
          ),
        ),
      ),
    );
  }
}
