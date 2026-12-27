import 'package:flutter/material.dart';

import '../../core/navigation/app_screen.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/dashboard_widgets.dart';
import '../auth/data/f01_auth_gateway.dart';
import '../auth/f01_auth_scope.dart';
import 'academic_progress_repository_scope.dart';
import 'academic_progress_screen.dart';
import 'data/academic_progress_repository.dart';

void openAcademicProgress(
  BuildContext context,
  AcademicProgressRepository? repository,
) {
  if (!F01AuthScope.ensureRole(
    context,
    allowedRoles: const {F01Role.student},
  )) {
    return;
  }
  if (repository == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kết quả học tập chưa được kết nối máy chủ.'),
      ),
    );
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: AppScreen.progress.settings,
      builder: (_) => F01RoleGuard(
        allowedRoles: const {F01Role.student},
        child: AcademicProgressScreen(repository: repository),
      ),
    ),
  );
}

/// Thẻ F23 để thêm vào StudentDashboard, không thay đổi các thẻ F01/F03/F04.
class AcademicProgressQuickAccess extends StatelessWidget {
  const AcademicProgressQuickAccess({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = AcademicProgressRepositoryScope.maybeOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FeatureCard(
        title: 'Kết quả học tập',
        subtitle: 'Xem tiến độ tín chỉ, điểm và trạng thái học phần',
        icon: Icons.fact_check_outlined,
        iconColor: AppColors.primary,
        iconBackground: AppColors.blueSoft,
        onTap: () => openAcademicProgress(context, repository),
      ),
    );
  }
}
