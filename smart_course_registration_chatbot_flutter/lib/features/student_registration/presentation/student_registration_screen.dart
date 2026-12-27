import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/shared_app_header.dart';
import '../../academic_progress/academic_progress_repository_scope.dart';
import '../../academic_progress/data/academic_progress_repository.dart';
import '../../academic_progress/data/academic_progress_session_repository.dart';
import '../../auth/f01_auth_scope.dart';
import '../data/student_registration_repository.dart';
import '../domain/registration_plan_models.dart';
import '../domain/registration_window_policy.dart';
import 'registration_controller.dart';
import 'registration_outside_curriculum_tab.dart';
import 'registration_outside_plan_tab.dart';
import 'registration_plan_tab.dart';
import 'registration_results_section.dart';
import 'registration_selection_summary.dart';
import 'switch_section_sheet.dart';

class StudentRegistrationScreen extends StatefulWidget {
  const StudentRegistrationScreen({
    super.key,
    required this.repository,
    this.progressRepository,
    this.elapsed,
  });

  final StudentRegistrationRepository repository;
  final AcademicProgressRepository? progressRepository;
  final Duration Function()? elapsed;

  @override
  State<StudentRegistrationScreen> createState() =>
      _StudentRegistrationScreenState();
}

class _StudentRegistrationScreenState extends State<StudentRegistrationScreen>
    with WidgetsBindingObserver {
  late RegistrationController controller;
  final ScrollController _scrollController = ScrollController();
  double? _pendingScrollOffset;
  int? _pendingScrollTermId;
  RegistrationWorkflowTab? _pendingScrollTab;
  AcademicProgressRepository? _progressSource;
  AcademicProgressSessionRepository? _progressSession;
  bool _ownsProgressSession = false;
  int? _lastAccountId;
  bool _hasObservedAuth = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    controller = _createController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.loadContext();
    });
  }

  RegistrationController _createController() {
    final created = RegistrationController(
      widget.repository,
      elapsed: widget.elapsed,
    )..addListener(_onControllerUpdated);
    created.onAcademicDataMutated = _refreshProgressIfConnected;
    return created;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = F01AuthScope.maybeOf(context);
    final currentAccountId = auth?.authenticatedUser?.accountId;
    if (_hasObservedAuth && currentAccountId != _lastAccountId) {
      _clearPendingScrollRestore();
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      controller.resetForAccountChange();
      if (currentAccountId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) controller.loadContext();
        });
      }
    }
    _hasObservedAuth = true;
    _lastAccountId = currentAccountId;

    _bindProgressRepository();
  }

  void _bindProgressRepository() {
    final source =
        widget.progressRepository ??
        AcademicProgressRepositoryScope.maybeOf(context);
    if (identical(source, _progressSource)) return;
    _progressSession?.removeListener(_syncProgressToController);
    if (_ownsProgressSession) _progressSession?.dispose();
    _progressSource = source;
    _ownsProgressSession =
        source != null && source is! AcademicProgressSessionRepository;
    _progressSession = source == null
        ? null
        : source is AcademicProgressSessionRepository
        ? source
        : AcademicProgressSessionRepository(source);
    _progressSession?.addListener(_syncProgressToController);
    _syncProgressToController();
    if (controller.window.status == RegistrationWindowStatus.open) {
      _ensureProgressLoaded();
    }
  }

  void _ensureProgressLoaded() {
    final session = _progressSession;
    if (session == null || session.loading || session.hasLoaded) return;
    unawaited(session.getMyProgress().then((_) {}, onError: (Object _) {}));
  }

  void _refreshProgressIfConnected() {
    final session = _progressSession;
    if (session == null) return;
    unawaited(session.refresh().then((_) {}, onError: (Object _) {}));
  }

  void _syncProgressToController() {
    final session = _progressSession;
    if (session == null) {
      controller.updateAcademicProgress(
        progress: null,
        loading: false,
        error: null,
      );
      return;
    }
    controller.updateAcademicProgress(
      progress: session.snapshot,
      loading: session.loading,
      error: session.error?.toString(),
    );
  }

  void _captureScrollPositionForMutation() {
    if (!_scrollController.hasClients) return;
    _pendingScrollOffset = _scrollController.offset;
    _pendingScrollTermId = controller.activeTerm?.id;
    _pendingScrollTab = controller.activeTab;
  }

  void _clearPendingScrollRestore() {
    _pendingScrollOffset = null;
    _pendingScrollTermId = null;
    _pendingScrollTab = null;
  }

  void _maybeRestoreScrollPosition() {
    final target = _pendingScrollOffset;
    if (target == null) return;
    if (controller.contextLoading || controller.resultsLoading) return;
    if (controller.window.status != RegistrationWindowStatus.open ||
        controller.results == null) {
      _clearPendingScrollRestore();
      return;
    }
    if (controller.activeTerm?.id != _pendingScrollTermId ||
        controller.activeTab != _pendingScrollTab) {
      _clearPendingScrollRestore();
      return;
    }
    _clearPendingScrollRestore();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final maxExtent = _scrollController.position.maxScrollExtent;
      final clamped = target.clamp(0.0, maxExtent).toDouble();
      _scrollController.jumpTo(clamped);
    });
  }

  void _onControllerUpdated() {
    if (!mounted) return;
    if (controller.window.status == RegistrationWindowStatus.open) {
      _ensureProgressLoaded();
    }
    setState(() {});
    _maybeRestoreScrollPosition();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) controller.onResume();
  }

  @override
  void didUpdateWidget(covariant StudentRegistrationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.progressRepository, widget.progressRepository)) {
      _bindProgressRepository();
    }
    if (!identical(widget.repository, oldWidget.repository) ||
        !identical(widget.elapsed, oldWidget.elapsed)) {
      _clearPendingScrollRestore();
      controller.removeListener(_onControllerUpdated);
      controller.dispose();
      controller = _createController();
      _syncProgressToController();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.loadContext();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _progressSession?.removeListener(_syncProgressToController);
    if (_ownsProgressSession) _progressSession?.dispose();
    controller.removeListener(_onControllerUpdated);
    controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = F01AuthScope.maybeOf(context)?.authenticatedUser;
    final studentCode = user?.studentCode?.trim();
    final fullName = user?.name?.trim();
    final identityLine =
        fullName != null &&
            fullName.isNotEmpty &&
            studentCode != null &&
            studentCode.isNotEmpty
        ? '$fullName - $studentCode'
        : studentCode != null && studentCode.isNotEmpty
        ? 'Sinh viên $studentCode'
        : 'Sinh viên đang đăng nhập';

    final isOpen =
        !controller.contextLoading &&
        controller.contextError == null &&
        controller.window.status == RegistrationWindowStatus.open;

    return AppScaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          SharedAppHeader.academic(
            sectionTitle: 'ĐĂNG KÝ HỌC PHẦN',
            identityLine: identityLine,
            onLeading: () => Navigator.of(context).maybePop(),
            leadingKey: const ValueKey('f17-back'),
          ),
          if (isOpen)
            _RegistrationTabBar(
              activeTab: controller.activeTab,
              onSelect: (tab) {
                if (controller.activeTab != tab) {
                  _clearPendingScrollRestore();
                  controller.setActiveTab(tab);
                  if (_scrollController.hasClients) {
                    _scrollController.jumpTo(0);
                  }
                }
              },
            ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
                  child: _content(),
                ),
              ),
            ),
          ),
          if (isOpen)
            RegistrationSelectionSummaryBar(
              selectedItems: controller.selectedItems,
              selectedCredits: controller.selectedCredits,
              registeredCredits: controller.authoritativeRegisteredCredits,
              maxAllowedCredits: controller.maxAllowedCredits,
              submitting: controller.batchSubmitting,
              uncertainLocked: controller.hasUncertainBatchLock,
              onRemoveCourse: controller.removeSelectedCourse,
              onSubmit: _handleBatchSubmit,
            ),
        ],
      ),
    );
  }

  Future<void> _handleBatchSubmit() async {
    await controller.submitSelectedRegistrations();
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
        const SizedBox(height: 10),
        if (controller.lastBatchSummary case final summary?)
          RegistrationBatchOutcomeBanner(
            summary: summary,
            onDismiss: controller.dismissBatchSummary,
          ),
        switch (controller.activeTab) {
          RegistrationWorkflowTab.planned => RegistrationPlanTab(
            controller: controller,
            term: term,
          ),
          RegistrationWorkflowTab.outsidePlan => RegistrationOutsidePlanTab(
            controller: controller,
            onRetryF23: _progressSession == null
                ? null
                : _refreshProgressIfConnected,
          ),
          RegistrationWorkflowTab.outsideCurriculum =>
            RegistrationOutsideCurriculumTab(controller: controller),
        },
        const SizedBox(height: 10),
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
    _captureScrollPositionForMutation();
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
          _refreshProgressIfConnected();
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
    _captureScrollPositionForMutation();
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
                              .cancelRegistration(enrollment);
                          if (!mounted ||
                              !identical(controller, activeController)) {
                            return;
                          }
                          if (outcome.kind ==
                                  CancelRegistrationResultKind.succeeded ||
                              outcome.kind ==
                                  CancelRegistrationResultKind
                                      .succeededUnsynced) {
                            _refreshProgressIfConnected();
                          }
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                          if (outcome.message case final message?) {
                            ScaffoldMessenger.of(this.context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(SnackBar(content: Text(message)));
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

class _RegistrationTabBar extends StatelessWidget {
  const _RegistrationTabBar({
    required this.activeTab,
    required this.onSelect,
  });

  final RegistrationWorkflowTab activeTab;
  final ValueChanged<RegistrationWorkflowTab> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('reg-tab-bar'),
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Expanded(
                  child: _TabItem(
                    key: const ValueKey('reg-tab-planned'),
                    label: 'Theo kế hoạch',
                    selected: activeTab == RegistrationWorkflowTab.planned,
                    onTap: () => onSelect(RegistrationWorkflowTab.planned),
                  ),
                ),
                Expanded(
                  child: _TabItem(
                    key: const ValueKey('reg-tab-outside-plan'),
                    label: 'Ngoài KH',
                    selected: activeTab == RegistrationWorkflowTab.outsidePlan,
                    onTap: () => onSelect(RegistrationWorkflowTab.outsidePlan),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: _TabItem(
                    key: const ValueKey('reg-tab-outside-curriculum'),
                    label: 'Ngoài chương trình',
                    selected:
                        activeTab == RegistrationWorkflowTab.outsideCurriculum,
                    onTap: () =>
                        onSelect(RegistrationWorkflowTab.outsideCurriculum),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 13),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.primary : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: selected ? AppColors.primary : const Color(0xFF6B7280),
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _StateLine extends StatelessWidget {
  const _StateLine({
    super.key,
    required this.message,
    this.detail,
    this.icon = Icons.info_outline_rounded,
    this.loading = false,
    this.action,
    this.onPressed,
  });

  final String message;
  final String? detail;
  final IconData icon;
  final bool loading;
  final String? action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          if (loading)
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            )
          else
            Icon(icon, color: AppColors.primary, size: 32),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (detail != null) ...[
            const SizedBox(height: 6),
            Text(
              detail!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.mutedText,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
          if (action != null && onPressed != null) ...[
            const SizedBox(height: 14),
            OutlinedButton(onPressed: onPressed, child: Text(action!)),
          ],
        ],
      ),
    );
  }
}
