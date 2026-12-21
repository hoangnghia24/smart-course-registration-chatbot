import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/registration_lecturer_formatter.dart';
import '../domain/registration_window_policy.dart';
import 'registration_controller.dart';

class SwitchSectionSheet extends StatefulWidget {
  const SwitchSectionSheet({
    super.key,
    required this.controller,
    required this.enrollment,
    this.onCompleted,
  });

  final RegistrationController controller;
  final StudentEnrollmentDto enrollment;
  final ValueChanged<SwitchSectionOutcome>? onCompleted;

  @override
  State<SwitchSectionSheet> createState() => _SwitchSectionSheetState();
}

class _SwitchSectionSheetState extends State<SwitchSectionSheet> {
  int? _selectedSectionId;
  bool _autoClosed = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.controller.loadSwitchCandidates(widget.enrollment);
    });
  }

  @override
  void didUpdateWidget(covariant SwitchSectionSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  bool get _windowValidForCurrent =>
      widget.controller.window.status == RegistrationWindowStatus.open &&
      widget.controller.activeTerm?.id == widget.enrollment.section.termId;

  void _onControllerChanged() {
    if (!mounted) return;
    final lateOutcome = widget.controller.consumeLateSheetOutcome();
    if (lateOutcome != null) {
      _handleOutcome(lateOutcome);
      return;
    }
    if (!_windowValidForCurrent &&
        !widget.controller.contextLoading &&
        !widget.controller.switchSubmitting &&
        !widget.controller.switchReconciling) {
      _closeSheetIfPossible();
    }
    setState(() {
      if (_selectedSectionId != null) {
        final stillSelectable = widget.controller.switchCandidates.any(
          (candidate) =>
              candidate.id == _selectedSectionId && !isSectionFull(candidate),
        );
        if (!stillSelectable && !widget.controller.switchCandidatesLoading) {
          _selectedSectionId = null;
        }
      }
    });
  }

  void _closeSheetIfPossible() {
    if (_autoClosed) return;
    _autoClosed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.pop();
      }
    });
  }

  Future<void> _submit() async {
    final targetId = _selectedSectionId;
    if (targetId == null) return;
    final outcome = await widget.controller.submitSectionSwitch(
      current: widget.enrollment,
      targetSectionId: targetId,
    );
    if (!mounted) return;
    _handleOutcome(outcome);
  }

  Future<void> _reconcile() async {
    final outcome = await widget.controller.reconcileUncertainSwitch(
      widget.enrollment,
    );
    if (!mounted) return;
    _handleOutcome(outcome);
  }

  void _handleOutcome(SwitchSectionOutcome outcome) {
    switch (outcome.kind) {
      case SwitchSectionResultKind.succeeded:
      case SwitchSectionResultKind.uncertainConfirmedSucceeded:
        widget.onCompleted?.call(outcome);
        _closeSheetIfPossible();
      case SwitchSectionResultKind.windowInvalidated:
        widget.onCompleted?.call(outcome);
        _closeSheetIfPossible();
      case SwitchSectionResultKind.confirmedRejected:
      case SwitchSectionResultKind.uncertainNeedsRefresh:
      case SwitchSectionResultKind.uncertainConfirmedUnchanged:
      case SwitchSectionResultKind.cancelled:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final current = widget.enrollment.section;
    final windowValid = _windowValidForCurrent;
    final selectedCandidateValid =
        _selectedSectionId != null &&
        ctrl.switchCandidates.any(
          (candidate) =>
              candidate.id == _selectedSectionId && !isSectionFull(candidate),
        );
    final canConfirm =
        windowValid &&
        !ctrl.switchCandidatesLoading &&
        !ctrl.switchSubmitting &&
        !ctrl.switchReconciling &&
        !ctrl.switchOutcomeUncertain &&
        selectedCandidateValid;

    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Color(0xFFF7F8FA),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Chuyển nhóm học phần',
                            style: TextStyle(
                              color: AppColors.text,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  current.courseName,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.blueSoft,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${current.credits} TC',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('f16-close'),
                      tooltip: 'Đóng',
                      onPressed: ctrl.switchSubmitting || ctrl.switchReconciling
                          ? null
                          : () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              key: const ValueKey('f16-sheet-scroll'),
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CurrentSectionBox(section: current),
                  if (!windowValid) ...[
                    const SizedBox(height: 12),
                    _BannerMessage(
                      key: const ValueKey('f16-window-closed'),
                      icon: Icons.event_busy_rounded,
                      background: const Color(0xFFFEE5E5),
                      foreground: const Color(0xFFD12727),
                      message:
                          'Đợt đăng ký hiện không còn mở hoặc học kỳ đã thay đổi.',
                    ),
                  ],
                  if (ctrl.switchSubmitError case final errorText?) ...[
                    const SizedBox(height: 12),
                    _BannerMessage(
                      key: ValueKey(
                        ctrl.switchOutcomeUncertain
                            ? 'f16-switch-uncertain'
                            : 'f16-switch-error',
                      ),
                      icon: ctrl.switchOutcomeUncertain
                          ? Icons.help_outline_rounded
                          : Icons.error_outline_rounded,
                      background: ctrl.switchOutcomeUncertain
                          ? const Color(0xFFFFF4E5)
                          : const Color(0xFFFEE5E5),
                      foreground: ctrl.switchOutcomeUncertain
                          ? const Color(0xFF9A5B13)
                          : const Color(0xFFD12727),
                      message: errorText,
                      actionLabel: ctrl.switchOutcomeUncertain
                          ? (ctrl.switchReconciling
                                ? 'Đang kiểm tra...'
                                : 'Kiểm tra lại kết quả')
                          : null,
                      actionKey: const ValueKey('f16-reconcile-btn'),
                      onAction:
                          ctrl.switchOutcomeUncertain && !ctrl.switchReconciling
                          ? _reconcile
                          : null,
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Text(
                    'Chọn nhóm thay thế',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (ctrl.switchCandidatesLoading)
                    const _SheetStatusCard(
                      key: ValueKey('f16-candidates-loading'),
                      loading: true,
                      message: 'Đang tải danh sách nhóm lớp thay thế...',
                    )
                  else if (ctrl.switchCandidatesError case final loadError?)
                    _SheetStatusCard(
                      key: const ValueKey('f16-candidates-error'),
                      icon: Icons.wifi_off_rounded,
                      message: loadError,
                      actionLabel: 'Thử lại',
                      actionKey: const ValueKey('f16-candidates-retry'),
                      onAction: windowValid
                          ? () => ctrl.loadSwitchCandidates(
                              widget.enrollment,
                              keepSubmitError: true,
                            )
                          : null,
                    )
                  else if (ctrl.switchCandidates.isEmpty)
                    const _SheetStatusCard(
                      key: ValueKey('f16-candidates-empty'),
                      icon: Icons.info_outline_rounded,
                      message:
                          'Hiện chưa có nhóm lớp khác đang mở cho học phần này.',
                    )
                  else
                    for (final candidate in ctrl.switchCandidates)
                      _CandidateRadioCard(
                        key: ValueKey('f16-candidate-${candidate.id}'),
                        section: candidate,
                        selected: _selectedSectionId == candidate.id,
                        enabled:
                            windowValid &&
                            !isSectionFull(candidate) &&
                            !ctrl.switchSubmitting &&
                            !ctrl.switchReconciling &&
                            !ctrl.switchOutcomeUncertain,
                        onTap: () {
                          setState(() {
                            _selectedSectionId = candidate.id;
                          });
                        },
                      ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  key: const ValueKey('f16-confirm-switch'),
                  onPressed: canConfirm ? _submit : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: const Color(0xFFD7DFE9),
                    foregroundColor: Colors.white,
                    disabledForegroundColor: const Color(0xFF7B8798),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: ctrl.switchSubmitting
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text('Đang chuyển nhóm...'),
                          ],
                        )
                      : const Text(
                          'Xác nhận chuyển nhóm',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentSectionBox extends StatelessWidget {
  const _CurrentSectionBox({required this.section});

  final CourseSectionDto section;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('f16-current-section'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.blueSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC6DBFA)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nhóm hiện tại: ${section.sectionCode}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatRegistrationLecturerLine(section),
              style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              'Đợt giảng dạy: ${section.teachingPhase}',
              style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
            ),
            const SizedBox(height: 2),
            if (section.timetable.isEmpty)
              const Text(
                'Lịch học: Chưa có thông tin lịch học',
                style: TextStyle(color: AppColors.mutedText, fontSize: 12),
              )
            else
              for (final slot in section.timetable)
                Text(
                  'Lịch học: ${formatRegistrationSchedule(slot, isOnline: section.deliveryMode.toUpperCase() == 'ONLINE')}',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _CandidateRadioCard extends StatelessWidget {
  const _CandidateRadioCard({
    super.key,
    required this.section,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final CourseSectionDto section;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final full = isSectionFull(section);
    final interactive = enabled && !full;
    final borderColor = selected
        ? const Color(0xFFC6DBFA)
        : full
        ? const Color(0xFFE5EAF0)
        : const Color(0xFFD8E2F0);
    final background = selected
        ? const Color(0xFFF1F6FF)
        : full
        ? const Color(0xFFF8FAFC)
        : Colors.white;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        selected: selected,
        enabled: interactive,
        child: Material(
          color: background,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: interactive ? onTap : null,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: borderColor,
                  width: selected ? 1.4 : 1,
                ),
              ),
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2, right: 10),
                    child: _RadioDot(
                      selected: selected,
                      disabled: full || !enabled,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                section.sectionCode,
                                style: TextStyle(
                                  color: selected
                                      ? AppColors.primary
                                      : full
                                      ? const Color(0xFF99A3B2)
                                      : AppColors.text,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: full
                                    ? const Color(0xFFFEE5E5)
                                    : const Color(0xFFDCF7E8),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                full
                                    ? 'Hết chỗ · ${section.currentEnrollment}/${section.capacity}'
                                    : 'Còn ${section.availableSeats}/${section.capacity} chỗ',
                                style: TextStyle(
                                  color: full
                                      ? const Color(0xFFD12727)
                                      : const Color(0xFF08694E),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          formatRegistrationLecturerLine(section),
                          style: TextStyle(
                            color: full
                                ? const Color(0xFF9CA6B4)
                                : AppColors.mutedText,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Đợt giảng dạy: ${section.teachingPhase}',
                          style: TextStyle(
                            color: full
                                ? const Color(0xFF9CA6B4)
                                : AppColors.mutedText,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        if (section.timetable.isEmpty)
                          Text(
                            'Lịch học: Chưa có thông tin lịch học',
                            style: TextStyle(
                              color: full
                                  ? const Color(0xFF9CA6B4)
                                  : AppColors.mutedText,
                              fontSize: 12,
                            ),
                          )
                        else
                          for (final slot in section.timetable)
                            Text(
                              'Lịch học: ${formatRegistrationSchedule(slot, isOnline: section.deliveryMode.toUpperCase() == 'ONLINE')}',
                              style: TextStyle(
                                color: full
                                    ? const Color(0xFF9CA6B4)
                                    : AppColors.mutedText,
                                fontSize: 12,
                              ),
                            ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected, required this.disabled});

  final bool selected;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return Container(
        width: 18,
        height: 18,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary,
        ),
        child: Center(
          child: Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ),
      );
    }
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: disabled ? const Color(0xFFF8FAFC) : Colors.white,
        border: Border.all(
          color: disabled ? const Color(0xFFDCE1E8) : const Color(0xFF9AA6B4),
          width: 1.8,
        ),
      ),
    );
  }
}

class _BannerMessage extends StatelessWidget {
  const _BannerMessage({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.message,
    this.actionLabel,
    this.actionKey,
    this.onAction,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final String message;
  final String? actionLabel;
  final Key? actionKey;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: foreground, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 6),
            TextButton(
              key: actionKey,
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class _SheetStatusCard extends StatelessWidget {
  const _SheetStatusCard({
    super.key,
    required this.message,
    this.loading = false,
    this.icon,
    this.actionLabel,
    this.actionKey,
    this.onAction,
  });

  final String message;
  final bool loading;
  final IconData? icon;
  final String? actionLabel;
  final Key? actionKey;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EAF0)),
      ),
      child: Column(
        children: [
          if (loading) ...[
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(height: 10),
          ] else if (icon != null) ...[
            Icon(icon, color: AppColors.mutedText, size: 28),
            const SizedBox(height: 8),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 13),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 8),
            TextButton(
              key: actionKey,
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
