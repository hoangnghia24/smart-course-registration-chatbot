import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/dashboard_widgets.dart';
import '../../data/mock/mock_dashboard_data.dart';
import '../academic_progress/academic_progress_dashboard_card.dart';
import '../academic_progress/academic_progress_quick_access.dart';
import '../auth/data/f01_auth_gateway.dart';
import '../auth/f01_auth_scope.dart';
import '../chat/chatbot_figma_screen.dart';
import '../course_lookup/course_lookup_quick_access.dart';
import '../curriculum_lookup/curriculum_lookup_quick_access.dart';
import '../recommendation/recommendation_quick_access.dart';
import '../student_registration/student_registration_quick_access.dart';
import '../student_timetable/presentation/student_timetable_screen.dart';
import '../student_timetable/student_timetable_repository_scope.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({
    super.key,
    this.onSignOut,
    this.authenticatedUser,
  });

  final VoidCallback? onSignOut;
  final F01User? authenticatedUser;

  @override
  Widget build(BuildContext context) {
    final data = studentMockData;
    final user = authenticatedUser;
    final isRealSession = user != null;
    final realCode = user?.studentCode?.trim();
    final hasRealCode = realCode != null && realCode.isNotEmpty;

    final displayName = isRealSession
        ? (hasRealCode ? 'Sinh viên $realCode' : 'Sinh viên #${user.accountId}')
        : data.name;
    final displayId = isRealSession
        ? (hasRealCode ? 'MSSV: $realCode' : 'Mã tài khoản: #${user.accountId}')
        : data.studentId;
    final displaySubtitle = isRealSession
        ? 'Tài khoản #${user.accountId} • Đã xác thực'
        : data.semester;
    final displayProgram = isRealSession
        ? 'Xem chi tiết tại Chương trình đào tạo'
        : data.program;
    final quickAccessName = isRealSession ? 'Sinh viên đã xác thực' : data.name;
    final quickAccessCode = isRealSession
        ? (hasRealCode ? realCode : 'TK #${user.accountId}')
        : data.studentId;
    final quickAccessProgram = isRealSession ? null : data.program;

    return DashboardScaffold(
      header: DashboardHeader(
        role: 'Sinh viên',
        name: displayName,
        subtitle: displaySubtitle,
        avatarIcon: Icons.person_outline_rounded,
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
            program: displayProgram,
            avatarIcon: Icons.person_outline_rounded,
            badge: 'Đang theo học',
          ),
          const SizedBox(height: 16),
          const SectionTitle(title: 'Hồ sơ học tập'),
          const SizedBox(height: 10),
          if (isRealSession)
            const AcademicProgressDashboardCard()
          else
            Row(
              children: [
                Expanded(
                  child: StatisticCard(
                    label: 'GPA tích lũy',
                    value: data.gpa,
                    caption: 'Tốt',
                    icon: Icons.trending_up_rounded,
                    iconColor: AppColors.primary,
                    iconBackground: AppColors.blueSoft,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatisticCard(
                    label: 'Tín chỉ tích lũy',
                    value: '${data.credits}',
                    caption: 'Đã hoàn thành',
                    icon: Icons.school_outlined,
                    iconColor: AppColors.green,
                    iconBackground: AppColors.greenSoft,
                  ),
                ),
              ],
            ),
          if (!isRealSession) ...[
            const SizedBox(height: 16),
            const SectionTitle(title: 'Tiến độ chương trình đào tạo'),
            const SizedBox(height: 10),
            ProgressCard(
              title: 'Tiến độ hoàn thành',
              completed: data.credits,
              total: data.totalCredits,
              caption:
                  'Còn ${data.totalCredits - data.credits} tín chỉ để hoàn thành chương trình.',
            ),
          ],
          const SizedBox(height: 16),
          const SectionTitle(title: 'Chức năng nhanh'),
          const SizedBox(height: 10),

          const StudentRegistrationQuickAccess(),

          // F04 - Chương trình đào tạo
          const CurriculumLookupQuickAccess(),
          const SizedBox(height: 10),

          // F23 - Tiến độ học tập
          const AcademicProgressQuickAccess(),
          const SizedBox(height: 10),

          // F24/F27 - Lộ trình học tập và gợi ý học phần
          RecommendationQuickAccess(
            studentName: quickAccessName,
            studentCode: quickAccessCode,
            program: quickAccessProgram,
          ),
          const SizedBox(height: 10),

          // F03 - Tra cứu học phần
          CourseLookupQuickAccess(
            studentName: quickAccessName,
            studentCode: quickAccessCode,
            program: displayProgram,
          ),
          ...data.features
              .where((feature) => feature.title != 'Đăng ký học phần')
              .map(
                (feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FeatureCard(
                    title: feature.title,
                    subtitle: feature.subtitle,
                    icon: feature.icon,
                    iconColor: feature.iconColor,
                    iconBackground: feature.iconBackground,
                    onTap: feature.title == 'Lịch học của tôi'
                        ? () {
                            if (!F01AuthScope.ensureRole(
                              context,
                              allowedRoles: const {F01Role.student},
                            )) {
                              return;
                            }
                            final repository =
                                StudentTimetableRepositoryScope.maybeOf(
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
                                builder: (_) => F01RoleGuard(
                                  allowedRoles: const {F01Role.student},
                                  child: StudentTimetableScreen(
                                    repository: repository,
                                  ),
                                ),
                              ),
                            );
                          }
                        : feature.title == 'Trợ lý học vụ AI'
                        ? () {
                            if (!F01AuthScope.ensureRole(
                              context,
                              allowedRoles: const {F01Role.student},
                            )) {
                              return;
                            }
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const F01RoleGuard(
                                  allowedRoles: {F01Role.student},
                                  child: ChatbotFigmaScreen(),
                                ),
                              ),
                            );
                          }
                        : null,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
