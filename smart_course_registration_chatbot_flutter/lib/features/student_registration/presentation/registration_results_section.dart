import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/registration_view_model.dart';
import 'registration_result_card.dart';

/// Shared result area for future registration tabs to reuse unchanged.
class RegistrationResultsSection extends StatelessWidget {
  const RegistrationResultsSection({
    super.key,
    required this.model,
    this.onSwitchSection,
    this.onCancel,
    this.isCancelSubmitting,
    this.isCancelUncertain,
    this.canEditPhase,
  });

  final RegistrationViewModel model;
  final ValueChanged<StudentEnrollmentDto>? onSwitchSection;
  final ValueChanged<StudentEnrollmentDto>? onCancel;
  final bool Function(int)? isCancelSubmitting;
  final bool Function(int)? isCancelUncertain;
  final bool Function(int)? canEditPhase;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Kết quả đăng ký',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.blueSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${model.activeCredits} tín chỉ',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Tổng tín chỉ đăng ký hiệu lực',
          style: TextStyle(color: AppColors.mutedText, fontSize: 12),
        ),
        const SizedBox(height: 16),
        if (model.active.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text('Chưa có học phần đăng ký trong học kỳ này.'),
          )
        else
          for (final record in model.active)
            RegistrationResultCard(
              key: ValueKey('f17-active-${record.enrollmentId}'),
              enrollment: record,
              locked:
                  !(canEditPhase?.call(record.section.teachingPhase) ?? true),
              onSwitchSection:
                  onSwitchSection == null ||
                      !(canEditPhase?.call(record.section.teachingPhase) ??
                          true)
                  ? null
                  : () => onSwitchSection!(record),
              onCancel:
                  onCancel == null ||
                      !(canEditPhase?.call(record.section.teachingPhase) ??
                          true)
                  ? null
                  : () => onCancel!(record),
              cancelSubmitting:
                  isCancelSubmitting?.call(record.enrollmentId) ?? false,
              cancelUncertain:
                  isCancelUncertain?.call(record.enrollmentId) ?? false,
            ),
      ],
    );
  }
}
