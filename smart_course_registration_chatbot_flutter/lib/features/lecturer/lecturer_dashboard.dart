import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/dashboard_widgets.dart';
import '../../data/mock/mock_dashboard_data.dart';
import '../auth/data/f01_auth_gateway.dart';
import '../auth/f01_auth_scope.dart';
import '../lecturer_timetable/lecturer_timetable_repository_scope.dart';
import '../lecturer_timetable/presentation/lecturer_timetable_screen.dart';
import '../grade_entry/data/grade_entry_repository_scope.dart';
import '../grade_entry/presentation/lecturer_grade_screens.dart';

class LecturerDashboard extends StatelessWidget {
  const LecturerDashboard({
    super.key,
    this.onSignOut,
    this.authenticatedUser,
  });

  final VoidCallback? onSignOut;
  final F01User? authenticatedUser;

  @override
  Widget build(BuildContext context) {
    final data = lecturerMockData;
    final user = authenticatedUser;
    final isRealSession = user != null;
    final realCode = user?.lecturerCode?.trim();
    final hasRealCode = realCode != null && realCode.isNotEmpty;

    final displayName = isRealSession
        ? (hasRealCode
              ? 'Giảng viên $realCode'
              : 'Giảng viên #${user.accountId}')
        : data.name;
    final displayId = isRealSession
        ? (hasRealCode ? 'MSGV: $realCode' : 'Mã tài khoản: #${user.accountId}')
        : data.staffId;
    final displaySubtitle = isRealSession
        ? 'Tài khoản #${user.accountId} • Đã xác thực'
        : data.department;

    return DashboardScaffold(
      header: DashboardHeader(
        role: 'Giảng viên',
        name: displayName,
        subtitle: displaySubtitle,
        avatarIcon: Icons.co_present_outlined,
        onSignOut: onSignOut,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const InfoPill(
            label: 'Học kỳ hiện tại',
            icon: Icons.calendar_today_outlined,
          ),
          const SizedBox(height: 10),
          ProfileCard(
            name: displayName,
            id: displayId,
            program: displaySubtitle,
            avatarIcon: Icons.co_present_outlined,
            badge: 'Đang công tác',
          ),
          const SizedBox(height: 16),
          const SectionTitle(title: 'Tổng quan lớp học phần'),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: data.stats.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.95,
            ),
            itemBuilder: (context, index) {
              final stat = data.stats[index];
              final values = ['04', '126', '48', '4.6/5'];
              return StatisticCard(
                label: stat.title,
                value: values[index],
                caption: stat.subtitle,
                icon: stat.icon,
                iconColor: stat.iconColor,
                iconBackground: stat.iconBackground,
              );
            },
          ),
          const SizedBox(height: 16),
          InkWell(
            key: const ValueKey('f18-lecturer-open'),
            onTap: () => _openTimetable(context),
            child: const SectionTitle(
              title: 'Lịch giảng dạy',
              trailing: 'Xem tất cả',
            ),
          ),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                for (var index = 0; index < data.schedule.length; index++) ...[
                  ListTile(
                    dense: true,
                    onTap: () => _openTimetable(context),
                    leading: CircleAvatar(
                      radius: 17,
                      backgroundColor: AppColors.blueSoft,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    title: Text(
                      data.schedule[index],
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF8EA0B6),
                    ),
                  ),
                  if (index != data.schedule.length - 1)
                    const Divider(height: 1, indent: 58, endIndent: 12),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionTitle(title: 'Nhu cầu mở lớp', trailing: 'Tuần 5'),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                for (var index = 0; index < data.demands.length; index++)
                  ListTile(
                    dense: true,
                    leading: Icon(
                      Icons.bar_chart_rounded,
                      color: index == 0 ? AppColors.primary : AppColors.amber,
                    ),
                    title: Text(
                      data.demands[index],
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      'Dữ liệu mẫu • Chưa gửi yêu cầu thật',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 10,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF8EA0B6),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionTitle(title: 'Chức năng nhanh'),
          const SizedBox(height: 10),
          FeatureCard(
            title: 'Quản lý lớp học phần',
            subtitle: 'Theo dõi lớp và danh sách sinh viên',
            icon: Icons.class_outlined,
            iconColor: AppColors.purple,
            iconBackground: AppColors.purpleSoft,
            onTap: () => _openGrades(context),
          ),
        ],
      ),
    );
  }

  void _openTimetable(BuildContext context) {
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
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.lecturer},
          child: LecturerTimetableScreen(repository: repository),
        ),
      ),
    );
  }

  void _openGrades(BuildContext context) {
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
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.lecturer},
          child: LecturerGradeSectionsScreen(repository: repository),
        ),
      ),
    );
  }
}
