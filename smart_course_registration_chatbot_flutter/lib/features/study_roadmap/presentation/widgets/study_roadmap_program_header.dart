import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/study_roadmap_models.dart';

class StudyRoadmapProgramHeader extends StatelessWidget {
  const StudyRoadmapProgramHeader({
    super.key,
    required this.program,
    required this.semesters,
    required this.activeSemesterNumber,
    required this.allExpanded,
    required this.onSelectSemester,
    required this.onExpandAll,
    required this.onCollapseAll,
  });

  final StudyRoadmapProgramInfo program;
  final List<StudyRoadmapSemesterInfo> semesters;
  final int? activeSemesterNumber;
  final bool allExpanded;
  final ValueChanged<int> onSelectSemester;
  final VoidCallback onExpandAll;
  final VoidCallback onCollapseAll;

  @override
  Widget build(BuildContext context) {
    final code = program.curriculumCode.trim();
    final name = program.curriculumName.trim();
    final majorCode = program.majorCode?.trim();
    final majorName = program.majorName?.trim();
    final versionCode = program.curriculumVersionCode?.trim();
    final effectiveYear = program.effectiveYear;
    final facultyName = program.facultyName?.trim();
    final totalCredits = program.totalCredits;
    final specializationName = program.specializationName?.trim();

    final majorDisplay = [
      if (majorCode != null && majorCode.isNotEmpty) majorCode,
      if (majorName != null && majorName.isNotEmpty) majorName,
    ].join(' — ');

    final metadataItems =
        <({IconData icon, String label, String value, bool fullWidth})>[
          if (code.isNotEmpty)
            (
              icon: Icons.badge_outlined,
              label: 'Mã chương trình',
              value: code,
              fullWidth: false,
            ),
          if (versionCode != null && versionCode.isNotEmpty)
            (
              icon: Icons.layers_outlined,
              label: 'Phiên bản',
              value: versionCode,
              fullWidth: false,
            ),
          if (effectiveYear != null)
            (
              icon: Icons.event_available_outlined,
              label: 'Năm áp dụng',
              value: '$effectiveYear',
              fullWidth: false,
            ),
          if (totalCredits != null)
            (
              icon: Icons.workspace_premium_outlined,
              label: 'Tổng tín chỉ',
              value: '$totalCredits tín chỉ',
              fullWidth: false,
            ),
          if (majorDisplay.isNotEmpty)
            (
              icon: Icons.account_tree_outlined,
              label: 'Ngành đào tạo',
              value: majorDisplay,
              fullWidth: true,
            ),
          if (facultyName != null && facultyName.isNotEmpty)
            (
              icon: Icons.apartment_rounded,
              label: 'Khoa quản lý',
              value: facultyName,
              fullWidth: true,
            ),
          if (specializationName != null && specializationName.isNotEmpty)
            (
              icon: Icons.hub_outlined,
              label: 'Chuyên ngành',
              value: specializationName,
              fullWidth: true,
            ),
        ];

    return Card(
      key: const ValueKey('study-roadmap-program-header'),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.blueSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.menu_book_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'CHƯƠNG TRÌNH ĐÀO TẠO • CHỈ XEM',
                          softWrap: true,
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (name.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                name,
                key: const ValueKey('study-roadmap-program-name'),
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
            ],
            if (metadataItems.isNotEmpty) ...[
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth >= 680;
                  final canTwoCol = constraints.maxWidth >= 320;
                  final halfWidth = (constraints.maxWidth - 8) / 2;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in metadataItems)
                        SizedBox(
                          width: isDesktop
                              ? halfWidth
                              : (!item.fullWidth && canTwoCol)
                              ? halfWidth
                              : constraints.maxWidth,
                          child: _MetadataTile(
                            icon: item.icon,
                            label: item.label,
                            value: item.value,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
            if (semesters.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  const Text(
                    'CHỌN NHANH HỌC KỲ',
                    style: TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      TextButton.icon(
                        key: const ValueKey('study-roadmap-expand-all'),
                        onPressed: allExpanded ? null : onExpandAll,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                        ),
                        icon: const Icon(Icons.unfold_more_rounded, size: 16),
                        label: const Text(
                          'Mở rộng tất cả',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        key: const ValueKey('study-roadmap-collapse-all'),
                        onPressed: onCollapseAll,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                        ),
                        icon: const Icon(Icons.unfold_less_rounded, size: 16),
                        label: const Text(
                          'Thu gọn tất cả',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < semesters.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      _SemesterJumpChip(
                        semester: semesters[i],
                        selected:
                            activeSemesterNumber == semesters[i].semesterNumber,
                        onTap: () =>
                            onSelectSemester(semesters[i].semesterNumber),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetadataTile extends StatelessWidget {
  const _MetadataTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  softWrap: true,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SemesterJumpChip extends StatelessWidget {
  const _SemesterJumpChip({
    required this.semester,
    required this.selected,
    required this.onTap,
  });

  final StudyRoadmapSemesterInfo semester;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.blueSoft,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        key: ValueKey('study-roadmap-jump-semester-${semester.semesterNumber}'),
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Text(
            semester.semesterTitle,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.primary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
