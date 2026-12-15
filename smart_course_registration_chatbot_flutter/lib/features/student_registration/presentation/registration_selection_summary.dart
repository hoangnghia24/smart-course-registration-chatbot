import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/registration_plan_models.dart';

class RegistrationSelectionSummaryBar extends StatelessWidget {
  const RegistrationSelectionSummaryBar({
    super.key,
    required this.selectedItems,
    required this.selectedCredits,
    required this.registeredCredits,
    this.maxAllowedCredits,
    required this.submitting,
    required this.uncertainLocked,
    required this.onRemoveCourse,
    required this.onSubmit,
  });

  final List<SelectedRegistrationItem> selectedItems;
  final int selectedCredits;
  final double registeredCredits;
  final double? maxAllowedCredits;
  final bool submitting;
  final bool uncertainLocked;
  final ValueChanged<int> onRemoveCourse;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    if (selectedItems.isEmpty && !submitting) {
      return const SizedBox.shrink();
    }
    final projected = registeredCredits + selectedCredits;
    final overLimit =
        maxAllowedCredits != null &&
        maxAllowedCredits! > 0 &&
        projected > maxAllowedCredits!;

    return Container(
      key: const ValueKey('reg-selection-summary-bar'),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
        boxShadow: [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (selectedItems.isNotEmpty) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final item in selectedItems)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InputChip(
                            key: ValueKey('reg-selected-chip-${item.courseId}'),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: AppColors.blueSoft,
                            label: Text(
                              '${item.section.sectionCode} (${item.credits} TC)',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onDeleted: submitting
                                ? null
                                : () => onRemoveCourse(item.courseId),
                            deleteIconColor: AppColors.primary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
              ],
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Đã chọn đợt này:',
                          style: TextStyle(
                            color: AppColors.mutedText,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$selectedCredits Tín chỉ',
                          key: const ValueKey('reg-selected-credits'),
                          style: TextStyle(
                            color: overLimit
                                ? const Color(0xFFB91C1C)
                                : AppColors.primary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (maxAllowedCredits != null && maxAllowedCredits! > 0)
                          Text(
                            'Dự kiến: ${_fmt(projected)}/${_fmt(maxAllowedCredits!)} TC',
                            style: TextStyle(
                              color: overLimit
                                  ? const Color(0xFFB91C1C)
                                  : AppColors.mutedText,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    key: const ValueKey('reg-submit-batch-btn'),
                    onPressed:
                        submitting || selectedItems.isEmpty || uncertainLocked
                        ? null
                        : onSubmit,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF119C49),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Đăng ký (${selectedItems.length})',
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _fmt(double value) => value == value.truncateToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
}

class RegistrationBatchOutcomeBanner extends StatelessWidget {
  const RegistrationBatchOutcomeBanner({
    super.key,
    required this.summary,
    required this.onDismiss,
  });

  final BatchRegistrationSummary summary;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final succeeded = summary.succeeded;
    final failed = summary.failedOrStopped;

    return Container(
      key: const ValueKey('reg-batch-outcome-banner'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: failed.isEmpty
              ? const Color(0xFFA7F3D0)
              : const Color(0xFFFECACA),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  failed.isEmpty
                      ? 'Kết quả gửi đăng ký (${succeeded.length} thành công)'
                      : 'Kết quả gửi đăng ký (${succeeded.length} thành công · ${failed.length} chưa hoàn tất)',
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('reg-batch-outcome-dismiss'),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, size: 18),
                onPressed: onDismiss,
              ),
            ],
          ),
          if (succeeded.isNotEmpty) ...[
            const SizedBox(height: 6),
            for (final item in succeeded)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: Color(0xFF08694E),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${item.item.courseName} (${item.item.section.sectionCode}): ${item.message}',
                        style: const TextStyle(
                          color: Color(0xFF08694E),
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (failed.isNotEmpty) ...[
            const SizedBox(height: 6),
            for (final item in failed)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      item.kind == BatchItemOutcomeKind.uncertain
                          ? Icons.warning_amber_rounded
                          : Icons.error_outline,
                      size: 16,
                      color: item.kind == BatchItemOutcomeKind.uncertain
                          ? const Color(0xFFB45309)
                          : const Color(0xFFB91C1C),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${item.item.courseName} (${item.item.section.sectionCode}): ${item.message}',
                        style: TextStyle(
                          color: item.kind == BatchItemOutcomeKind.uncertain
                              ? const Color(0xFFB45309)
                              : const Color(0xFFB91C1C),
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
