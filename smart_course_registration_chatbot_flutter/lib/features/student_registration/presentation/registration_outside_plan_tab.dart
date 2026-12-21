import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/registration_plan_models.dart';
import 'registration_controller.dart';
import 'registration_section_option_tile.dart';

class RegistrationOutsidePlanTab extends StatefulWidget {
  const RegistrationOutsidePlanTab({
    super.key,
    required this.controller,
    this.onRetryF23,
  });

  final RegistrationController controller;
  final VoidCallback? onRetryF23;

  @override
  State<RegistrationOutsidePlanTab> createState() =>
      _RegistrationOutsidePlanTabState();
}

class _RegistrationOutsidePlanTabState
    extends State<RegistrationOutsidePlanTab> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _expandedCourseIds = <int>{};
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    if (controller.planLoading && controller.plan == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Row(
          key: ValueKey('reg-outside-plan-loading'),
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Đang tải tiến độ chương trình đào tạo...',
                style: TextStyle(color: AppColors.mutedText, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    if (controller.planError case final err? when controller.plan == null) {
      return Container(
        key: const ValueKey('reg-outside-plan-error'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              err,
              style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 13),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('reg-outside-plan-retry'),
              onPressed: controller.reloadPlan,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Tải lại kế hoạch'),
            ),
          ],
        ),
      );
    }

    final snapshot = controller.plan;
    if (snapshot == null) return const SizedBox.shrink();

    final filter = controller.outsidePlanFilter;
    final retakeCount = snapshot.retakeCourses.length;
    final advancedCount = snapshot.advancedCourses.length;
    final enrolledCourseIds = controller.activeEnrolledCourseIds;

    final baseCourses = switch (filter) {
      OutsidePlanFilter.overview => snapshot.courses,
      OutsidePlanFilter.retake => snapshot.retakeCourses,
      OutsidePlanFilter.advanced => snapshot.advancedCourses,
    };

    final filteredCourses = [
      for (final course in baseCourses)
        if (course.matchesQuery(_query)) course,
    ];
    final blocks = groupCoursesByKnowledgeBlock(filteredCourses);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterPill(
                key: const ValueKey('reg-filter-overview'),
                selected: filter == OutsidePlanFilter.overview,
                icon: Icons.check_box_rounded,
                label: 'Tổng quan',
                variant: _PillVariant.primary,
                onTap: () =>
                    controller.setOutsidePlanFilter(OutsidePlanFilter.overview),
              ),
              const SizedBox(width: 8),
              _FilterPill(
                key: const ValueKey('reg-filter-retake'),
                selected: filter == OutsidePlanFilter.retake,
                icon: Icons.warning_rounded,
                label: retakeCount > 0 ? 'Học lại ($retakeCount)' : 'Học lại',
                variant: _PillVariant.danger,
                onTap: () =>
                    controller.setOutsidePlanFilter(OutsidePlanFilter.retake),
              ),
              const SizedBox(width: 8),
              _FilterPill(
                key: const ValueKey('reg-filter-advanced'),
                selected: filter == OutsidePlanFilter.advanced,
                icon: Icons.arrow_upward_rounded,
                label: advancedCount > 0
                    ? 'Học vượt ($advancedCount)'
                    : 'Học vượt',
                variant: _PillVariant.neutral,
                onTap: () =>
                    controller.setOutsidePlanFilter(OutsidePlanFilter.advanced),
              ),
            ],
          ),
        ),
        if (controller.f23Error != null) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('reg-f23-degraded-banner'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Color(0xFFB45309),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Chưa tải được điểm và khối kiến thức từ tiến độ học tập. Bạn vẫn có thể đăng ký học lại/học vượt theo kế hoạch.',
                    style: TextStyle(color: Color(0xFF92400E), fontSize: 12),
                  ),
                ),
                if (widget.onRetryF23 != null)
                  TextButton(
                    key: const ValueKey('reg-f23-retry-btn'),
                    onPressed: widget.onRetryF23,
                    child: const Text('Tải lại tiến độ'),
                  ),
              ],
            ),
          ),
        ],
        if (snapshot.courses.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFDDE5F0)),
            ),
            child: TextField(
              key: const ValueKey('reg-outside-plan-search'),
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Tìm mã môn, tên môn hoặc mã lớp...',
                hintStyle: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 19,
                  color: AppColors.mutedText,
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
              ),
              style: const TextStyle(fontSize: 13.5),
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (filteredCourses.isEmpty)
          Container(
            key: const ValueKey('reg-outside-plan-empty'),
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              switch (filter) {
                OutsidePlanFilter.retake =>
                  'Không có học phần nào thuộc diện cần học lại theo dữ liệu học vụ.',
                OutsidePlanFilter.advanced =>
                  snapshot.isPlanResolved
                      ? 'Không có học phần học vượt khả dụng khớp bộ lọc hiện tại.'
                      : (snapshot.planResolutionMessage ??
                            'Chưa đủ dữ liệu xác định học kỳ kế hoạch để phân loại học vượt.'),
                OutsidePlanFilter.overview =>
                  'Không có học phần chương trình đào tạo khớp bộ lọc hiện tại.',
              },
              style: const TextStyle(color: AppColors.mutedText, fontSize: 13),
            ),
          )
        else
          for (final block in blocks) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Text(
                '${block.title} (${block.totalCredits} TC)',
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            for (final course in block.courses)
              _OutsidePlanCourseCard(
                course: course,
                expanded:
                    _expandedCourseIds.contains(course.courseId) ||
                    controller.selectedSectionIdForCourse(course.courseId) !=
                        null,
                selectedSectionId: controller.selectedSectionIdForCourse(
                  course.courseId,
                ),
                alreadyEnrolled: enrolledCourseIds.contains(course.courseId),
                canEditPhase: controller.canEditPhase,
                onToggleExpand: () {
                  setState(() {
                    if (_expandedCourseIds.contains(course.courseId)) {
                      _expandedCourseIds.remove(course.courseId);
                    } else {
                      _expandedCourseIds.add(course.courseId);
                    }
                  });
                },
                onSelectSection: (section) {
                  final feedback = controller.toggleSectionSelection(
                    course: course,
                    section: section,
                  );
                  if (feedback != null && context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(feedback)));
                  }
                },
              ),
          ],
      ],
    );
  }
}

enum _PillVariant { primary, danger, neutral }

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    super.key,
    required this.selected,
    required this.icon,
    required this.label,
    required this.variant,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final _PillVariant variant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch ((variant, selected)) {
      (_PillVariant.primary, true) => (
        AppColors.primary,
        AppColors.primary,
        Colors.white,
      ),
      (_PillVariant.primary, false) => (
        Colors.white,
        const Color(0xFFD1D5DB),
        AppColors.text,
      ),
      (_PillVariant.danger, true) => (
        const Color(0xFFDC2626),
        const Color(0xFFDC2626),
        Colors.white,
      ),
      (_PillVariant.danger, false) => (
        const Color(0xFFFEF2F2),
        const Color(0xFFFECACA),
        const Color(0xFFDC2626),
      ),
      (_PillVariant.neutral, true) => (
        AppColors.primary,
        AppColors.primary,
        Colors.white,
      ),
      (_PillVariant.neutral, false) => (
        Colors.white,
        const Color(0xFFD1D5DB),
        const Color(0xFF374151),
      ),
    };

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutsidePlanCourseCard extends StatelessWidget {
  const _OutsidePlanCourseCard({
    required this.course,
    required this.expanded,
    required this.selectedSectionId,
    required this.alreadyEnrolled,
    required this.canEditPhase,
    required this.onToggleExpand,
    required this.onSelectSection,
  });

  final RegistrationPlanCourseItem course;
  final bool expanded;
  final int? selectedSectionId;
  final bool alreadyEnrolled;
  final bool Function(int phase) canEditPhase;
  final VoidCallback onToggleExpand;
  final ValueChanged<CourseSectionDto> onSelectSection;

  @override
  Widget build(BuildContext context) {
    final isFailed = course.state == CourseAcademicState.failed;
    final effectiveState = alreadyEnrolled
        ? CourseAcademicState.inProgress
        : course.state;
    final openEditable = course.editableOpenSections(canEditPhase);
    final canOpenAction =
        !alreadyEnrolled &&
        course.isBackendCategoryEligible &&
        (course.isRetakeEligible ||
            course.isAdvancedEligible ||
            course.isMakeUpEligible);

    final blocking = course.blockingExplanation(
      alreadyEnrolledInTerm: alreadyEnrolled,
      canEditPhase: canEditPhase,
    );

    return Container(
      key: ValueKey('reg-outside-course-${course.courseId}'),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isFailed && !alreadyEnrolled
            ? const Color(0xFFFFF5F5)
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selectedSectionId != null
              ? const Color(0xFFC6DBFA)
              : isFailed && !alreadyEnrolled
              ? const Color(0xFFFECACA)
              : const Color(0xFFEDF0F4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _StateCircleIcon(state: effectiveState),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.courseName,
                        style: TextStyle(
                          color: isFailed && !alreadyEnrolled
                              ? const Color(0xFFB91C1C)
                              : AppColors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${course.courseCode} · ${course.credits} tín chỉ · HK${course.curriculumSemester}',
                        style: TextStyle(
                          color: isFailed && !alreadyEnrolled
                              ? const Color(0xFFB91C1C)
                              : AppColors.mutedText,
                          fontSize: 12.5,
                        ),
                      ),
                      if (course.isAdvancedEligible && !alreadyEnrolled)
                        const Padding(
                          padding: EdgeInsets.only(top: 3),
                          child: Text(
                            'Đủ phân loại học vượt theo kế hoạch',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _TrailingStatusOrAction(
                  course: course,
                  effectiveState: effectiveState,
                  canOpenAction: canOpenAction,
                  hasOpenEditable: openEditable.isNotEmpty,
                  selectedSectionId: selectedSectionId,
                  expanded: expanded,
                  onAction: onToggleExpand,
                ),
              ],
            ),
          ),
          if (expanded) ...[
            const Divider(height: 1, color: Color(0xFFEDF0F4)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: course.sections.isEmpty
                  ? Text(
                      blocking ?? 'Chưa có lớp học phần đang mở trong đợt này.',
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12.5,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (blocking != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              blocking,
                              style: const TextStyle(
                                color: Color(0xFFB45309),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        for (var i = 0; i < course.sections.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 8, color: Color(0xFFEDF0F4)),
                          RegistrationSectionOptionTile(
                            section: course.sections[i],
                            selected:
                                selectedSectionId == course.sections[i].id,
                            phaseEditable: canEditPhase(
                              course.sections[i].teachingPhase,
                            ),
                            selectable:
                                !alreadyEnrolled &&
                                course.isBackendCategoryEligible &&
                                canSelectSectionForRegistration(
                                  course.sections[i],
                                  canEditPhase: canEditPhase,
                                ),
                            onTap: () => onSelectSection(course.sections[i]),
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

class _StateCircleIcon extends StatelessWidget {
  const _StateCircleIcon({required this.state});

  final CourseAcademicState state;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (state) {
      CourseAcademicState.passed => (
        const Color(0xFFD9F5E7),
        const Color(0xFF08694E),
        Icons.check_rounded,
      ),
      CourseAcademicState.inProgress => (
        const Color(0xFFDCEBFF),
        const Color(0xFF1D4ED8),
        Icons.schedule_rounded,
      ),
      CourseAcademicState.failed => (
        const Color(0xFFFEE2E2),
        const Color(0xFFDC2626),
        Icons.close_rounded,
      ),
      CourseAcademicState.notStarted || CourseAcademicState.unknown => (
        const Color(0xFFF3F4F6),
        const Color(0xFF9CA3AF),
        Icons.remove_rounded,
      ),
    };
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(shape: BoxShape.circle, color: bg),
      alignment: Alignment.center,
      child: Icon(icon, size: 20, color: fg),
    );
  }
}

class _TrailingStatusOrAction extends StatelessWidget {
  const _TrailingStatusOrAction({
    required this.course,
    required this.effectiveState,
    required this.canOpenAction,
    required this.hasOpenEditable,
    required this.selectedSectionId,
    required this.expanded,
    required this.onAction,
  });

  final RegistrationPlanCourseItem course;
  final CourseAcademicState effectiveState;
  final bool canOpenAction;
  final bool hasOpenEditable;
  final int? selectedSectionId;
  final bool expanded;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final scoreText = course.displayScore != null
        ? course.displayScore!.toStringAsFixed(1)
        : (effectiveState == CourseAcademicState.inProgress ? '--' : null);

    if (effectiveState == CourseAcademicState.failed && canOpenAction) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (scoreText != null)
            Text(
              scoreText,
              style: const TextStyle(
                color: Color(0xFFDC2626),
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          const SizedBox(height: 4),
          InkWell(
            key: ValueKey('reg-outside-action-${course.courseId}'),
            onTap: onAction,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: selectedSectionId != null
                    ? AppColors.primary
                    : const Color(0xFFDC2626),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                selectedSectionId != null
                    ? 'ĐÃ CHỌN'
                    : hasOpenEditable
                    ? 'ĐĂNG KÝ'
                    : 'XEM LÝ DO',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (canOpenAction) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            effectiveState.label,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          InkWell(
            key: ValueKey('reg-outside-action-${course.courseId}'),
            onTap: onAction,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: selectedSectionId != null
                    ? AppColors.primary
                    : hasOpenEditable
                    ? const Color(0xFFDCEBFF)
                    : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: selectedSectionId != null
                      ? AppColors.primary
                      : hasOpenEditable
                      ? const Color(0xFF93C5FD)
                      : const Color(0xFFD1D5DB),
                ),
              ),
              child: Text(
                selectedSectionId != null
                    ? 'ĐÃ CHỌN'
                    : expanded
                    ? 'THU GỌN'
                    : hasOpenEditable
                    ? 'CHỌN LỚP'
                    : 'CHI TIẾT',
                style: TextStyle(
                  color: selectedSectionId != null
                      ? Colors.white
                      : hasOpenEditable
                      ? AppColors.primary
                      : const Color(0xFF4B5563),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      );
    }

    final statusColor = switch (effectiveState) {
      CourseAcademicState.passed => const Color(0xFF08694E),
      CourseAcademicState.inProgress => const Color(0xFF1D4ED8),
      CourseAcademicState.failed => const Color(0xFFDC2626),
      CourseAcademicState.notStarted ||
      CourseAcademicState.unknown => const Color(0xFF4B5563),
    };

    if (effectiveState == CourseAcademicState.notStarted ||
        effectiveState == CourseAcademicState.unknown) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFD1D5DB)),
        ),
        child: Text(
          effectiveState.label,
          style: TextStyle(
            color: statusColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (scoreText != null)
          Text(
            scoreText,
            style: TextStyle(
              color: statusColor,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        const SizedBox(height: 2),
        Text(
          effectiveState.label,
          style: TextStyle(
            color: statusColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
