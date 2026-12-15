import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/registration_lecturer_formatter.dart';
import '../domain/registration_plan_models.dart';

class RegistrationSectionOptionTile extends StatelessWidget {
  const RegistrationSectionOptionTile({
    super.key,
    required this.section,
    required this.selected,
    required this.selectable,
    required this.phaseEditable,
    this.onTap,
  });

  final CourseSectionDto section;
  final bool selected;
  final bool selectable;
  final bool phaseEditable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final full = isSectionFull(section);
    final disabled = !selectable && !selected;
    final primaryInk = disabled
        ? const Color(0xFF9CA3AF)
        : selected
        ? AppColors.primary
        : AppColors.text;
    final mutedInk = disabled ? const Color(0xFFB0B8C4) : AppColors.mutedText;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Material(
        color: selected ? const Color(0xFFF1F6FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          key: ValueKey('reg-section-tile-${section.id}'),
          onTap: (selectable || selected) ? onTap : null,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: selected
                  ? Border.all(color: const Color(0xFFC6DBFA))
                  : null,
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (selected)
                    Container(
                      width: 3.5,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        selected ? 10 : 4,
                        10,
                        10,
                        10,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: _RadioDot(
                              selected: selected,
                              disabled: disabled,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Mã lớp: ${section.sectionCode}',
                                        style: TextStyle(
                                          color: primaryInk,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    if (selected)
                                      const Icon(
                                        Icons.check_circle,
                                        size: 16,
                                        color: AppColors.primary,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  formatRegistrationLecturerLine(section),
                                  style: TextStyle(
                                    color: mutedInk,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  formatCompactSectionSchedule(section),
                                  style: TextStyle(
                                    color: mutedInk,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    _SeatStatusPill(
                                      section: section,
                                      full: full,
                                      phaseEditable: phaseEditable,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
        alignment: Alignment.center,
        child: Container(
          width: 6.5,
          height: 6.5,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
        ),
      );
    }
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: disabled ? const Color(0xFFD1D5DB) : const Color(0xFF9CA3AF),
          width: 1.6,
        ),
      ),
    );
  }
}

class _SeatStatusPill extends StatelessWidget {
  const _SeatStatusPill({
    required this.section,
    required this.full,
    required this.phaseEditable,
  });

  final CourseSectionDto section;
  final bool full;
  final bool phaseEditable;

  @override
  Widget build(BuildContext context) {
    if (!phaseEditable) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'Khóa đợt ${section.teachingPhase}',
          style: const TextStyle(
            color: Color(0xFFB45309),
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    if (full) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'Hết chỗ · ${section.currentEnrollment}/${section.capacity}',
          style: const TextStyle(
            color: Color(0xFFB91C1C),
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    final remaining = section.availableSeats > 0
        ? section.availableSeats
        : (section.capacity - section.currentEnrollment);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFD9F5E7),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'Còn: $remaining / ${section.capacity}',
        style: const TextStyle(
          color: Color(0xFF08694E),
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
