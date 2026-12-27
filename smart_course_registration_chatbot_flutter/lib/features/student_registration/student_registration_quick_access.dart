import 'package:flutter/material.dart';

import '../../core/navigation/app_screen.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/dashboard_widgets.dart';
import '../auth/data/f01_auth_gateway.dart';
import '../auth/f01_auth_scope.dart';
import 'presentation/student_registration_screen.dart';
import 'student_registration_repository_scope.dart';

class StudentRegistrationQuickAccess extends StatelessWidget {
  const StudentRegistrationQuickAccess({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FeatureCard(
        title: 'Đăng ký học phần',
        subtitle: 'Tìm kiếm, chọn lớp theo kế hoạch và quản lý kết quả đăng ký',
        icon: Icons.app_registration_rounded,
        iconColor: AppColors.primary,
        iconBackground: AppColors.blueSoft,
        onTap: () => open(context),
      ),
    );
  }

  static void open(BuildContext context) {
    final repository = StudentRegistrationRepositoryScope.maybeOf(context);
    if (!F01AuthScope.ensureRole(
      context,
      allowedRoles: const {F01Role.student},
    )) {
      return;
    }
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Chức năng đăng ký học phần chưa kết nối Serverpod.',
          ),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.registration.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.student},
          child: StudentRegistrationScreen(repository: repository),
        ),
      ),
    );
  }
}
