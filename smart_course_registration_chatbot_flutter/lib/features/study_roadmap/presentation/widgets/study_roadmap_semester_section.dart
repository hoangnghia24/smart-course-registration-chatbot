import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/study_roadmap_models.dart';
import 'study_roadmap_course_table.dart';
import 'study_roadmap_elective_group.dart';

class StudyRoadmapSemesterSection extends StatelessWidget {
  const StudyRoadmapSemesterSection({
    super.key,
    required this.semester,
    required this.expanded,
    required this.onToggle,
  });

  final StudyRoadmapSemesterInfo semester;
  final bool expanded;
  final VoidCallback onToggle;

  String? _buildOverviewSubtitle() {
    if (!semester.hasAnyCourse && semester.electiveGroups.isEmpty) {
      return null;
    }
    final parts = <String>[];
    if (semester.requiredCourses.isNotEmpty) {
      parts.add(
        '${semester.requiredCourses.length} học phần bắt buộc (${semester.requiredCreditsSum} TC)',
      );
    }
    if (semester.electiveGroups.isNotEmpty) {
      final quotaParts = semester.electiveGroups
          .where((g) => g.requiredCredits != null)
          .fold<int>(0, (sum, g) => sum + g.requiredCredits!);
      final hasAllQuotas = semester.electiveGroups.every(
        (g) => g.requiredCredits != null,
      );
      parts.add(
        hasAllQuotas && quotaParts > 0
            ? '${semester.electiveGroups.length} nhóm tự chọn (định mức $quotaParts TC)'
            : '${semester.electiveGroups.length} nhóm tự chọn',
      );
    }
    return parts.isEmpty ? null : parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = _buildOverviewSubtitle();
    final badgeText = semester.semesterCode?.trim().isNotEmpty == true
        ? semester.semesterCode!.trim()
        : 'HK${semester.semesterNumber}';

    final requiredRows = <StudyRoadmapTableRowData>[
      for (var i = 0; i < semester.requiredCourses.length; i++)
        StudyRoadmapTableRowData(
          stt: i + 1,
          course: semester.requiredCourses[i],
          isRequired: true,
        ),
    ];

    var runningStt = semester.requiredCourses.length + 1;
    final electiveGroupWidgets = <Widget>[];
    for (var i = 0; i < semester.electiveGroups.length; i++) {
      final group = semester.electiveGroups[i];
      if (i > 0) {
        electiveGroupWidgets.add(const SizedBox(height: 12));
      }
      electiveGroupWidgets.add(
        StudyRoadmapElectiveGroup(
          semesterNumber: semester.semesterNumber,
          group: group,
          startStt: runningStt,
        ),
      );
      runningStt += group.courses.length;
    }

    return Card(
      key: ValueKey('study-roadmap-semester-card-${semester.semesterNumber}'),
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: ValueKey(
              'study-roadmap-semester-toggle-${semester.semesterNumber}',
            ),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
              child: Row(
                children: [
                  Container(
                    constraints: const BoxConstraints(minWidth: 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.blueSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badgeText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          semester.semesterTitle,
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            softWrap: true,
                            style: const TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (requiredRows.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Học phần bắt buộc (${requiredRows.length})',
                            softWrap: true,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    StudyRoadmapCourseTable(
                      semesterNumber: semester.semesterNumber,
                      rows: requiredRows,
                      tableKeyPrefix: 'roadmap-required',
                    ),
                  ],
                  if (requiredRows.isNotEmpty &&
                      electiveGroupWidgets.isNotEmpty)
                    const SizedBox(height: 16),
                  if (electiveGroupWidgets.isNotEmpty) ...[
                    const Row(
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Nhóm học phần tự chọn',
                            softWrap: true,
                            style: TextStyle(
                              color: AppColors.text,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...electiveGroupWidgets,
                  ],
                  if (!semester.hasAnyCourse) ...[
                    if (electiveGroupWidgets.isNotEmpty)
                      const SizedBox(height: 12),
                    Container(
                      key: ValueKey(
                        'study-roadmap-empty-semester-${semester.semesterNumber}',
                      ),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 18,
                            color: AppColors.mutedText,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Chưa có học phần được bố trí trong học kỳ này.',
                              style: TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
