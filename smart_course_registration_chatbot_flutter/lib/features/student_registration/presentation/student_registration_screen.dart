import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/widgets/app_scaffold.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/shared_app_header.dart';
import '../../auth/f01_auth_scope.dart';
import '../data/student_registration_repository.dart';
import '../domain/registration_window_policy.dart';
import 'registration_controller.dart';
import 'registration_results_section.dart';
import 'switch_section_sheet.dart';

class StudentRegistrationScreen extends StatefulWidget {
  const StudentRegistrationScreen({
    super.key,
    required this.repository,
    this.elapsed,
  });

  final StudentRegistrationRepository repository;
  final Duration Function()? elapsed;

  @override
  State<StudentRegistrationScreen> createState() =>
      _StudentRegistrationScreenState();
}

class _StudentRegistrationScreenState extends State<StudentRegistrationScreen>
    with WidgetsBindingObserver {
  late RegistrationController controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    controller = RegistrationController(
      widget.repository,
      elapsed: widget.elapsed,
    )..addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.loadContext();
    });
  }

  void _update() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) controller.onResume();
  }

  @override
  void didUpdateWidget(covariant StudentRegistrationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.repository, oldWidget.repository) ||
        !identical(widget.elapsed, oldWidget.elapsed)) {
      controller.removeListener(_update);
      controller.dispose();
      controller = RegistrationController(
        widget.repository,
        elapsed: widget.elapsed,
      )..addListener(_update);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.loadContext();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.removeListener(_update);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studentCode = F01AuthScope.maybeOf(
      context,
    )?.authenticatedUser?.studentCode?.trim();
    return AppScaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          SharedAppHeader.academic(
            sectionTitle: 'ĐĂNG KÝ HỌC PHẦN',
            identityLine: studentCode != null && studentCode.isNotEmpty
                ? 'Sinh viên $studentCode'
                : 'Sinh viên đang đăng nhập',
            onLeading: () => Navigator.of(context).maybePop(),
            leadingKey: const ValueKey('f17-back'),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
                  children: [_content()],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content() {
    if (controller.contextLoading) {
      return const _StateLine(
        key: ValueKey('f17-terms-loading'),
        message: 'Đang kiểm tra đợt đăng ký...',
        loading: true,
      );
    }
    if (controller.contextError case final error?) {
      return _StateLine(
        key: const ValueKey('f17-terms-error'),
        message: error,
        action: 'Thử lại',
        onPressed: controller.loadContext,
      );
    }
    if (controller.window.status ==
        RegistrationWindowStatus.multipleOpenTerms) {
      return _StateLine(
        key: const ValueKey('f17-multiple-terms'),
        icon: Icons.error_outline_rounded,
        message:
            'Không thể xác định học kỳ đăng ký. Vui lòng thử lại hoặc liên hệ nhà trường.',
        action: 'Thử lại',
        onPressed: controller.refresh,
      );
    }
    if (controller.window.status == RegistrationWindowStatus.closed) {
      return _StateLine(
        key: const ValueKey('f17-window-closed'),
        icon: Icons.event_busy_outlined,
        message: 'Hiện không trong thời gian đăng ký học phần.',
        detail:
            'Chức năng đăng ký học phần chỉ khả dụng trong hai đợt do nhà trường quy định.',
        action: 'Tải lại',
        onPressed: controller.refresh,
      );
    }
    if (controller.window.status == RegistrationWindowStatus.notYetOpen) {
      return _StateLine(
        key: const ValueKey('f17-window-not-yet-open'),
        icon: Icons.schedule_outlined,
        message: 'Chưa đến giờ đăng ký đợt ${controller.roundNumber} của bạn.',
        detail:
            'Bạn được đăng ký từ ${_formatDate(controller.window.windowStartAt!)}.',
        action: 'Tải lại',
        onPressed: controller.refresh,
      );
    }
    final term = controller.activeTerm!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          key: const ValueKey('f17-active-term'),
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.blueSoft,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${term.academicYear} · ${term.termName}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (controller.window.windowEndAt case final end?) ...[
                const SizedBox(height: 5),
                Text(
                  'Đợt đăng ký ${controller.roundNumber} · Mở đến: ${_formatDate(end)}',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        _resultArea(),
      ],
    );
  }

  Widget _resultArea() {
    if (controller.resultsLoading) {
      return const _StateLine(
        key: ValueKey('f17-results-loading'),
        message: 'Đang tải kết quả đăng ký...',
        loading: true,
      );
    }
    if (controller.resultsError case final error?) {
      return _StateLine(
        key: const ValueKey('f17-results-error'),
        message: error,
        action: 'Thử lại',
        onPressed: controller.refresh,
      );
    }
    final model = controller.results;
    if (model == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            key: const ValueKey('f17-refresh'),
            onPressed: controller.refresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Làm mới'),
          ),
        ),
        RegistrationResultsSection(
          key: ValueKey('f17-results-${controller.activeTerm!.id}'),
          model: model,
          onSwitchSection: (enrollment) => _openSwitchSectionSheet(enrollment),
          onCancel: _confirmCancelRegistration,
          canEditPhase: controller.canEditPhase,
          isCancelSubmitting: (id) =>
              controller.cancelSubmittingIds.contains(id),
          isCancelUncertain: controller.isCancelUncertain,
        ),
      ],
    );
  }

  Future<void> _openSwitchSectionSheet(StudentEnrollmentDto enrollment) async {
    controller.resetSwitchSheetState();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SwitchSectionSheet(
        controller: controller,
        enrollment: enrollment,
        onCompleted: (outcome) {
          if (!mounted) return;
          final msg = outcome.message;
          if (msg != null && msg.isNotEmpty) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(msg),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          }
        },
      ),
    );
  }

  Future<void> _confirmCancelRegistration(
    StudentEnrollmentDto enrollment,
  ) async {
    final activeController = controller;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AnimatedBuilder(
        animation: activeController,
        builder: (context, _) {
          final busy = activeController.cancelSubmittingIds.contains(
            enrollment.enrollmentId,
          );
          return PopScope(
            canPop: !busy,
            child: AlertDialog(
              title: const Text('Hủy đăng ký học phần'),
              content: Text(
                '${enrollment.section.courseName}\n'
                'Mã LHP: ${enrollment.section.sectionCode}\n\n'
                'Đăng ký hiện tại sẽ chuyển sang trạng thái đã hủy.',
              ),
              actions: [
                TextButton(
                  onPressed: busy
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Quay lại'),
                ),
                FilledButton(
                  key: ValueKey(
                    'f17-confirm-cancel-${enrollment.enrollmentId}',
                  ),
                  onPressed: busy
                      ? null
                      : () async {
                          final outcome = await activeController
                              .cancelRegistration(
                                enrollment,
                              );
                          if (!mounted ||
                              !identical(controller, activeController)) {
                            return;
                          }
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                          if (outcome.message case final message?) {
                            ScaffoldMessenger.of(this.context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(content: Text(message)),
                              );
                          }
                        },
                  child: Text(busy ? 'Đang xử lý...' : 'Xác nhận hủy'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _formatDate(DateTime instant) {
    final date = instant.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)}';
  }
}

class _StateLine extends StatelessWidget {
  const _StateLine({
    super.key,
    required this.message,
    this.loading = false,
    this.icon,
    this.detail,
    this.action,
    this.onPressed,
  });

  final String message;
  final bool loading;
  final IconData? icon;
  final String? detail;
  final String? action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        if (loading) ...[
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
        ],
        if (icon != null) ...[
          Icon(icon, color: AppColors.mutedText, size: 36),
          const SizedBox(height: 14),
        ],
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: 10),
          Text(
            detail!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.mutedText),
          ),
        ],
        if (action != null) ...[
          const SizedBox(height: 12),
          TextButton(onPressed: onPressed, child: Text(action!)),
        ],
      ],
    ),
  );
}
