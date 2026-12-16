import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/study_roadmap_models.dart';
import 'study_roadmap_course_table.dart';

class StudyRoadmapElectiveGroup extends StatelessWidget {
  const StudyRoadmapElectiveGroup({
    super.key,
    required this.semesterNumber,
    required this.group,
    required this.startStt,
  });

  final int semesterNumber;
  final StudyRoadmapElectiveGroupInfo group;
  final int startStt;

  String _buildGroupHeading() {
    final code = group.groupCode?.trim() ?? '';
    final name = group.groupName.trim();
    if (code.isNotEmpty &&
        name.isNotEmpty &&
        !name.toLowerCase().startsWith(code.toLowerCase())) {
      return '$code — $name';
    }
    return name.isNotEmpty ? name : code;
  }

  String? _buildCreditQuotaLabel() {
    final required = group.requiredCredits;
    if (required == null) return null;
    if (group.courses.isNotEmpty) {
      return 'Chọn $required/${group.listedCatalogCredits} tín chỉ';
    }
    return 'Yêu cầu $required tín chỉ';
  }

  @override
  Widget build(BuildContext context) {
    final heading = _buildGroupHeading();
    final creditQuota = _buildCreditQuotaLabel();
    final minCourses = group.minCourses;
    final note = group.selectionNote?.trim();

    final rows = <StudyRoadmapTableRowData>[
      for (var i = 0; i < group.courses.length; i++)
        StudyRoadmapTableRowData(
          stt: startStt + i,
          course: group.courses[i],
          isRequired: false,
          electiveGroupName: group.groupName,
        ),
    ];

    return Container(
      key: ValueKey(
        'study-roadmap-elective-group-$semesterNumber-${group.groupCode ?? group.groupName}',
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.16),
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.playlist_add_check_circle_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      heading,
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
              if (creditQuota != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.blueSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    creditQuota,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              if (minCourses != null && minCourses > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'Tối thiểu $minCourses học phần',
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (note != null && note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 15,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      note,
                      softWrap: true,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (rows.isNotEmpty) ...[
            const SizedBox(height: 10),
            StudyRoadmapCourseTable(
              semesterNumber: semesterNumber,
              rows: rows,
              tableKeyPrefix:
                  'roadmap-elective-${group.groupCode ?? group.groupId ?? group.groupName}',
            ),
          ],
        ],
      ),
    );
  }
}
