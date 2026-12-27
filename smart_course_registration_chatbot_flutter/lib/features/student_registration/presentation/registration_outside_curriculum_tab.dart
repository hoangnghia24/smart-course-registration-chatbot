import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/registration_lecturer_formatter.dart';
import '../domain/registration_plan_models.dart';
import 'registration_controller.dart';

class RegistrationOutsideCurriculumTab extends StatefulWidget {
  const RegistrationOutsideCurriculumTab({super.key, required this.controller});

  final RegistrationController controller;

  @override
  State<RegistrationOutsideCurriculumTab> createState() =>
      _RegistrationOutsideCurriculumTabState();
}

class _RegistrationOutsideCurriculumTabState
    extends State<RegistrationOutsideCurriculumTab> {
  late final TextEditingController _searchController;
  int? _eligibilitySectionId;
  int _eligibilityRequest = 0;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.outsideSearchQuery,
    );
  }

  @override
  void didUpdateWidget(RegistrationOutsideCurriculumTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      ++_eligibilityRequest;
      _eligibilitySectionId = null;
      _searchController.text = widget.controller.outsideSearchQuery;
    }
  }

  @override
  void dispose() {
    ++_eligibilityRequest;
    _searchController.dispose();
    super.dispose();
  }

  void _search({int page = 1}) {
    ++_eligibilityRequest;
    setState(() => _eligibilitySectionId = null);
    widget.controller.searchOutsideCurriculum(
      _searchController.text,
      page: page,
    );
  }

  Future<void> _check(OutsideCurriculumSearchItem item) async {
    final request = ++_eligibilityRequest;
    setState(() => _eligibilitySectionId = item.section.id);
    try {
      await widget.controller.checkRegistrationEligibility(
        item.section.id,
        enrollmentType: 'REGULAR',
      );
    } catch (_) {
      // Controller exposes the authoritative error for this section below.
    }
    if (mounted && request == _eligibilityRequest) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('reg-outside-curriculum-input'),
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                decoration: const InputDecoration(
                  hintText: 'Tên/mã học phần hoặc mã lớp',
                  prefixIcon: Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton(
              key: const ValueKey('reg-outside-curriculum-search-btn'),
              onPressed: controller.outsideSearchLoading ? null : _search,
              child: const Text('Tìm'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Kết quả tìm kiếm',
          style: TextStyle(
            color: AppColors.text,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        if (controller.outsideSearchLoading)
          const Padding(
            padding: EdgeInsets.all(18),
            child: Row(
              key: ValueKey('reg-outside-curriculum-loading'),
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 10),
                Expanded(child: Text('Đang tìm lớp học phần mở...')),
              ],
            ),
          )
        else if (controller.outsideSearchError case final error?)
          _InfoCard(
            key: const ValueKey('reg-outside-curriculum-error'),
            message: error,
            action: OutlinedButton.icon(
              key: const ValueKey('reg-outside-search-retry'),
              onPressed: () => _search(page: controller.outsideSearchPage),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Thử tìm lại'),
            ),
          )
        else if (!controller.outsideSearchExecuted)
          const _InfoCard(
            key: ValueKey('reg-outside-curriculum-idle'),
            message:
                'Tìm lớp học phần mở ngoài chương trình đào tạo. Để trống để xem tất cả.',
          )
        else if (controller.outsideSearchResults.isEmpty)
          _InfoCard(
            key: const ValueKey('reg-outside-curriculum-empty'),
            message: 'Không tìm thấy lớp học phần phù hợp.',
          )
        else ...[
          for (final item in controller.outsideSearchResults)
            _SectionCard(
              item: item,
              selected: controller.isSectionSelected(item.section.id),
              alreadyEnrolled: controller.activeEnrolledCourseIds.contains(
                item.section.courseId,
              ),
              canEditPhase: controller.canEditPhase(item.section.teachingPhase),
              onSelect: () {
                final feedback = controller.toggleOutsideSectionSelection(item);
                if (feedback != null && context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(feedback)));
                }
              },
              onCheck: () => _check(item),
              checking:
                  _eligibilitySectionId == item.section.id &&
                  controller.eligibilityLoading,
              eligibility: _eligibilitySectionId == item.section.id
                  ? controller.eligibility
                  : null,
              eligibilityError:
                  _eligibilitySectionId == item.section.id &&
                      controller.eligibilityError != null
                  ? registrationErrorMessage(controller.eligibilityError!)
                  : null,
            ),
        ],
        if (controller.outsideSearchExecuted &&
            !controller.outsideSearchLoading &&
            controller.outsideSearchError == null &&
            controller.outsideSearchTotalItems > 0)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Trang ${controller.outsideSearchPage} · ${controller.outsideSearchTotalItems} lớp',
                style: const TextStyle(color: AppColors.mutedText),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    key: const ValueKey('reg-outside-prev-page'),
                    tooltip: 'Trang trước',
                    onPressed: controller.outsideSearchPage > 1
                        ? () => _search(page: controller.outsideSearchPage - 1)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    key: const ValueKey('reg-outside-next-page'),
                    tooltip: 'Trang sau',
                    onPressed: controller.outsideSearchHasMore
                        ? () => _search(page: controller.outsideSearchPage + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.item,
    required this.selected,
    required this.alreadyEnrolled,
    required this.canEditPhase,
    required this.onSelect,
    required this.onCheck,
    required this.checking,
    this.eligibility,
    this.eligibilityError,
  });

  final OutsideCurriculumSearchItem item;
  final bool selected;
  final bool alreadyEnrolled;
  final bool canEditPhase;
  final VoidCallback onSelect;
  final VoidCallback onCheck;
  final bool checking;
  final RegistrationEligibilityDto? eligibility;
  final String? eligibilityError;

  @override
  Widget build(BuildContext context) {
    final section = item.section;
    final canSelect =
        !item.isInStudentCurriculum &&
        item.canAttemptRegistration &&
        canEditPhase &&
        !alreadyEnrolled;
    return Card(
      key: ValueKey('reg-outside-result-${section.id}'),
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    section.courseName,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${section.credits} TC',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Text('Mã học phần: ${section.courseCode}'),
            Text('Mã lớp: ${section.sectionCode}'),
            if (section.lecturerName?.trim().isNotEmpty == true ||
                section.lecturerCode.trim().isNotEmpty)
              Text(formatRegistrationLecturerLine(section)),
            Text('Đợt giảng dạy: ${section.teachingPhase}'),
            Text(
              'Sĩ số: ${section.currentEnrollment}/${section.capacity} · Còn ${section.availableSeats} chỗ',
            ),
            for (final slot in section.timetable)
              Text(
                formatRegistrationSchedule(
                  slot,
                  isOnline: section.deliveryMode.toUpperCase() == 'ONLINE',
                ),
              ),
            const SizedBox(height: 6),
            Text(
              item.isInStudentCurriculum ? 'Thuộc CTĐT của bạn' : 'Ngoài CTĐT',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (!canEditPhase)
              Text(
                'Đợt ${section.teachingPhase} đang bị khóa',
                style: const TextStyle(color: Color(0xFFB45309)),
              ),
            if (alreadyEnrolled) const Text('Đã đăng ký học phần này'),
            if (item.reason?.trim().isNotEmpty == true)
              Text(
                item.reason!,
                style: const TextStyle(color: Color(0xFFB91C1C)),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  key: ValueKey('reg-outside-eligibility-${section.id}'),
                  onPressed: checking ? null : onCheck,
                  child: const Text('Kiểm tra điều kiện'),
                ),
                FilledButton(
                  key: ValueKey('reg-outside-action-${section.id}'),
                  onPressed: canSelect || selected ? onSelect : null,
                  child: Text(selected ? 'Bỏ chọn' : 'Chọn lớp'),
                ),
              ],
            ),
            if (checking) const LinearProgressIndicator(),
            if (eligibilityError != null)
              Text(
                eligibilityError!,
                style: const TextStyle(color: Color(0xFFB91C1C)),
              ),
            if (eligibility != null) ...[
              Text(
                eligibility!.eligible
                    ? 'Đủ điều kiện đăng ký'
                    : 'Chưa đủ điều kiện đăng ký',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              for (final check in eligibility!.checks)
                Text(
                  _formatEligibilityCheckLine(
                    check,
                    isInStudentCurriculum: item.isInStudentCurriculum,
                  ),
                  style: TextStyle(
                    color: check.status == 'FAILED' && check.isBlocking
                        ? const Color(0xFFB91C1C)
                        : AppColors.mutedText,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatEligibilityCheckLine(
  RegistrationConditionDto check, {
  required bool isInStudentCurriculum,
}) {
  final code = check.code.trim().toUpperCase();
  if (code == 'CURRICULUM_MEMBERSHIP' && !isInStudentCurriculum) {
    final status = check.status.trim().toUpperCase();
    final msg = check.message.trim();
    if (status == 'PASSED') {
      return 'Quan hệ CTĐT: Ngoài CTĐT · Được phép đăng ký';
    }
    return msg.isEmpty
        ? 'Quan hệ CTĐT: Ngoài CTĐT'
        : 'Quan hệ CTĐT: Ngoài CTĐT ($msg)';
  }
  return '${check.title}: ${check.message}';
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({super.key, required this.message, this.action});
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          ?action,
        ],
      ),
    ),
  );
}
