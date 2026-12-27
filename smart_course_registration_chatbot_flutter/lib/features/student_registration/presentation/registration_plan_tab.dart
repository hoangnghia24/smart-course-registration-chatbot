import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/registration_plan_models.dart';
import 'registration_controller.dart';
import 'registration_section_option_tile.dart';

class RegistrationPlanTab extends StatefulWidget {
  const RegistrationPlanTab({
    super.key,
    required this.controller,
    required this.term,
  });

  final RegistrationController controller;
  final AcademicTerm term;

  @override
  State<RegistrationPlanTab> createState() => _RegistrationPlanTabState();
}

class _RegistrationPlanTabState extends State<RegistrationPlanTab> {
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
          key: ValueKey('reg-plan-loading'),
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Đang tải danh sách môn học theo kế hoạch...',
                style: TextStyle(color: AppColors.mutedText, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    if (controller.planError case final err? when controller.plan == null) {
      return Container(
        key: const ValueKey('reg-plan-error'),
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
              key: const ValueKey('reg-plan-retry'),
              onPressed: controller.reloadPlan,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Tải lại kế hoạch'),
            ),
          ],
        ),
      );
    }

    final snapshot = controller.plan;
    if (snapshot == null) {
      return const SizedBox.shrink();
    }

    final plannedCourses = snapshot.plannedCourses;
    if (plannedCourses.isEmpty) {
      return Container(
        key: const ValueKey('reg-plan-empty'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          snapshot.isPlanResolved
              ? 'Không có học phần mở theo kế hoạch HK${snapshot.plannedSemester}. Xem thêm tại tab Ngoài KH.'
              : (snapshot.planResolutionMessage ??
                    'Chưa có danh sách môn theo kế hoạch học kỳ.'),
          style: const TextStyle(color: AppColors.mutedText, fontSize: 12.5),
        ),
      );
    }

    final filtered = [
      for (final course in plannedCourses)
        if (course.matchesQuery(_query)) course,
    ];
    final enrolledCourseIds = controller.activeEnrolledCourseIds;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          key: const ValueKey('reg-plan-banner'),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: const Color(0xFFDCEBFF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            snapshot.isPlanResolved
                ? 'Môn học theo tiến độ ${widget.term.termName} (${widget.term.academicYear}) · Học kỳ ${snapshot.plannedSemester}'
                : (snapshot.planResolutionMessage ??
                      'Chưa xác định được học kỳ kế hoạch cho ${widget.term.termName} (${widget.term.academicYear}).'),
            style: const TextStyle(
              color: Color(0xFF1E40AF),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 10),
        _PlanSearchBox(
          controller: _searchController,
          query: _query,
          onChanged: (value) => setState(() => _query = value),
          onClear: () {
            _searchController.clear();
            setState(() => _query = '');
          },
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          Container(
            key: const ValueKey('reg-plan-search-empty'),
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Không tìm thấy học phần theo kế hoạch khớp từ khóa.',
              style: TextStyle(color: AppColors.mutedText, fontSize: 13),
            ),
          )
        else ...[
          for (final course in filtered)
            _PlannedCourseAccordionCard(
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
          const SizedBox(height: 6),
          const Row(
            children: [
              Icon(Icons.info_outline, size: 15, color: AppColors.primary),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Điều kiện sẽ được kiểm tra khi đăng ký.',
                  style: TextStyle(color: AppColors.mutedText, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PlanSearchBox extends StatelessWidget {
  const _PlanSearchBox({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFDDE5F0)),
      ),
      child: TextField(
        key: const ValueKey('reg-plan-search-input'),
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Lọc theo tên, mã môn hoặc mã lớp...',
          hintStyle: const TextStyle(color: AppColors.mutedText, fontSize: 13),
          prefixIcon: const Icon(
            Icons.search,
            size: 19,
            color: AppColors.mutedText,
          ),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  key: const ValueKey('reg-plan-search-clear'),
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: onClear,
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
        ),
        style: const TextStyle(fontSize: 13.5),
      ),
    );
  }
}

class _PlannedCourseAccordionCard extends StatelessWidget {
  const _PlannedCourseAccordionCard({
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
    final blocking = course.blockingExplanation(
      alreadyEnrolledInTerm: alreadyEnrolled,
      canEditPhase: canEditPhase,
    );

    return Container(
      key: ValueKey('reg-plan-course-${course.courseId}'),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selectedSectionId != null
              ? const Color(0xFFC6DBFA)
              : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: ValueKey('reg-plan-course-header-${course.courseId}'),
            onTap: onToggleExpand,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${course.courseName} (${course.courseCode})',
                          style: TextStyle(
                            color: expanded || selectedSectionId != null
                                ? AppColors.primary
                                : AppColors.text,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (alreadyEnrolled)
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Text(
                              'Đã đăng ký trong học kỳ này',
                              style: TextStyle(
                                color: Color(0xFF08694E),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: expanded || selectedSectionId != null
                          ? const Color(0xFFDCEBFF)
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${course.credits} TC',
                      style: TextStyle(
                        color: expanded || selectedSectionId != null
                            ? AppColors.primary
                            : AppColors.mutedText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: expanded ? AppColors.primary : AppColors.mutedText,
                  ),
                ],
              ),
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
                        if (blocking != null && course.sections.isNotEmpty)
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
