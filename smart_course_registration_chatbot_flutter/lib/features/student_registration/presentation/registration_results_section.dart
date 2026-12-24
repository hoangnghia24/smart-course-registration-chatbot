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
        if (model.sectionCancelled.isNotEmpty) ...[
          const SizedBox(height: 8),
          _SectionCancelledNoticeSection(records: model.sectionCancelled),
        ],
      ],
    );
  }
}

class _SectionCancelledNoticeSection extends StatelessWidget {
  const _SectionCancelledNoticeSection({required this.records});

  final List<StudentEnrollmentDto> records;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('f17-section-cancelled-section'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF3C6C0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFB42318),
                size: 20,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Thông báo lớp học phần bị hủy',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF912018),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Các lớp học phần dưới đây đã bị hủy, không tính vào tổng tín chỉ hiệu lực và không có trong thời khóa biểu. Nếu còn đợt đăng ký hợp lệ, bạn có thể chọn lớp thay thế ở phía trên.',
            style: TextStyle(
              color: Color(0xFF7A271A),
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < records.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _SectionCancelledNoticeCard(enrollment: records[i]),
          ],
        ],
      ),
    );
  }
}

class _SectionCancelledNoticeCard extends StatelessWidget {
  const _SectionCancelledNoticeCard({required this.enrollment});

  final StudentEnrollmentDto enrollment;

  @override
  Widget build(BuildContext context) {
    final section = enrollment.section;
    final cancelledAt = enrollment.cancelledAt;
    final cancelReason = (enrollment.cancelReason ?? section.cancelReason)
        ?.trim();
    return Container(
      key: ValueKey('f17-section-cancelled-${enrollment.enrollmentId}'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF5D0CB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  section.courseName,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                key: ValueKey(
                  'f17-cancelled-status-${enrollment.enrollmentId}',
                ),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE4E2),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Text(
                  'Lớp học phần đã bị hủy',
                  style: TextStyle(
                    color: Color(0xFFB42318),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Mã môn: ${section.courseCode} · Mã LHP: ${section.sectionCode}',
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (cancelledAt != null) ...[
            const SizedBox(height: 4),
            Text(
              'Thời điểm hủy: ${_formatCancelledAt(cancelledAt)}',
              style: const TextStyle(
                color: AppColors.mutedText,
                fontSize: 12.5,
              ),
            ),
          ],
          if (cancelReason != null && cancelReason.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Lý do hủy: $cancelReason',
              key: ValueKey('f17-cancelled-reason-${enrollment.enrollmentId}'),
              style: const TextStyle(
                color: Color(0xFF7A271A),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _formatCancelledAt(DateTime value) {
    final local = value.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
  }
}
