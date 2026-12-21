import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/registration_lecturer_formatter.dart';

class RegistrationResultCard extends StatelessWidget {
  const RegistrationResultCard({
    super.key,
    required this.enrollment,
    this.onSwitchSection,
    this.onCancel,
    this.cancelSubmitting = false,
    this.cancelUncertain = false,
    this.locked = false,
  });

  final StudentEnrollmentDto enrollment;
  final VoidCallback? onSwitchSection;
  final VoidCallback? onCancel;
  final bool cancelSubmitting;
  final bool cancelUncertain;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final section = enrollment.section;
    final lecturerLine = formatRegistrationLecturerLine(section);
    final canSwitch = onSwitchSection != null && enrollment.isOfficial;
    final canCancel =
        onCancel != null &&
        enrollment.isOfficial &&
        enrollment.status.toUpperCase() == 'ENROLLED';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: const Border(
          left: BorderSide(color: AppColors.primary, width: 3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _badge(
                  '${section.credits} TC',
                  key: ValueKey('f17-card-credits-${enrollment.enrollmentId}'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text.rich(
              key: ValueKey('f17-card-course-code-${enrollment.enrollmentId}'),
              TextSpan(
                children: [
                  const TextSpan(text: 'Mã môn: '),
                  TextSpan(
                    text: section.courseCode,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              style: const TextStyle(color: AppColors.text, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text.rich(
              key: ValueKey('f17-card-section-code-${enrollment.enrollmentId}'),
              TextSpan(
                children: [
                  const TextSpan(text: 'Mã LHP: '),
                  TextSpan(
                    text: section.sectionCode,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              style: const TextStyle(color: AppColors.text, fontSize: 14),
            ),
            const SizedBox(height: 6),
            _textLine(lecturerLine),
            _line('Đợt giảng dạy', '${section.teachingPhase}'),
            if (locked)
              _line(
                'Thao tác',
                'Đã khóa (đợt giảng dạy ${section.teachingPhase})',
              ),
            if (section.timetable.isEmpty)
              _line('Lịch học', 'Chưa có thông tin lịch học')
            else
              for (final slot in section.timetable)
                _line(
                  'Lịch học',
                  formatRegistrationSchedule(
                    slot,
                    isOnline: section.deliveryMode.toUpperCase() == 'ONLINE',
                  ),
                ),
            const Divider(height: 22),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _badge(
                  enrollment.status.toUpperCase() == 'ENROLLED'
                      ? 'Đã đăng ký'
                      : enrollment.status,
                  key: ValueKey('f17-card-status-${enrollment.enrollmentId}'),
                ),
                _badge(switch (enrollment.source) {
                  EnrollmentSource.selfRegistered => 'Tự đăng ký',
                  EnrollmentSource.autoAssigned => 'Phân lớp tự động',
                }),
                if (enrollment.enrollmentType.toUpperCase() == 'IMPROVEMENT')
                  _badge('Học cải thiện'),
              ],
            ),
            if (canSwitch) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  key: ValueKey('f17-switch-btn-${enrollment.enrollmentId}'),
                  onPressed: onSwitchSection,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF4C5B70),
                    side: const BorderSide(
                      color: Color(0xFFCAD4E1),
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    minimumSize: const Size(0, 44),
                  ),
                  icon: const Icon(
                    Icons.swap_horiz_rounded,
                    size: 18,
                    color: Color(0xFF5C6A7D),
                  ),
                  label: const Text(
                    'Chuyển nhóm',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFF4C5B70),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
            if (canCancel) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  key: ValueKey('f17-cancel-btn-${enrollment.enrollmentId}'),
                  onPressed: cancelSubmitting || cancelUncertain
                      ? null
                      : onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB42318),
                    side: const BorderSide(color: Color(0xFFD6A8A3)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: cancelSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cancel_outlined, size: 18),
                  label: Text(
                    cancelSubmitting
                        ? 'Đang hủy...'
                        : cancelUncertain
                        ? 'Chưa xác định · Làm mới để kiểm tra'
                        : 'Hủy đăng ký',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Widget _line(String label, String value) =>
      _textLine('$label: $value');

  static Widget _textLine(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text,
      style: const TextStyle(color: AppColors.mutedText, fontSize: 13),
    ),
  );

  static Widget _badge(
    String label, {
    Key? key,
    Color color = AppColors.blueSoft,
    Color textColor = AppColors.primary,
  }) => Container(
    key: key,
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: textColor,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
