import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/registration_plan_models.dart';
import 'registration_controller.dart';

class RegistrationOutsideCurriculumTab extends StatefulWidget {
  const RegistrationOutsideCurriculumTab({
    super.key,
    required this.controller,
  });

  final RegistrationController controller;

  @override
  State<RegistrationOutsideCurriculumTab> createState() =>
      _RegistrationOutsideCurriculumTabState();
}

class _RegistrationOutsideCurriculumTabState
    extends State<RegistrationOutsideCurriculumTab> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.outsideSearchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch() {
    widget.controller.searchOutsideCurriculum(_searchController.text);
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
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD1D5DB)),
                ),
                child: TextField(
                  key: const ValueKey('reg-outside-curriculum-input'),
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _submitSearch(),
                  decoration: const InputDecoration(
                    hintText: 'Nhập tên hoặc mã học phần...',
                    hintStyle: TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 13.5,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: AppColors.mutedText,
                      size: 20,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 13,
                    ),
                  ),
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton(
              key: const ValueKey('reg-outside-curriculum-search-btn'),
              onPressed: controller.outsideSearchLoading ? null : _submitSearch,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Tìm',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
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
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Row(
              key: ValueKey('reg-outside-curriculum-loading'),
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Đang tra cứu danh mục học phần...',
                    style: TextStyle(color: AppColors.mutedText, fontSize: 13),
                  ),
                ),
              ],
            ),
          )
        else if (controller.outsideSearchError case final err?)
          Container(
            key: const ValueKey('reg-outside-curriculum-error'),
            width: double.infinity,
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
                  style: const TextStyle(
                    color: Color(0xFFB91C1C),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const ValueKey('reg-outside-search-retry'),
                  onPressed: _submitSearch,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Thử tìm lại'),
                ),
              ],
            ),
          )
        else if (!controller.outsideSearchExecuted)
          Container(
            key: const ValueKey('reg-outside-curriculum-idle'),
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nhập tên hoặc mã học phần và bấm Tìm để tra cứu danh mục học phần ngoài chương trình đào tạo.',
                  style: TextStyle(color: AppColors.mutedText, fontSize: 13),
                ),
                SizedBox(height: 6),
                Text(
                  'Lưu ý chính sách Backend: Hiện tại hệ thống chỉ hỗ trợ xem danh mục môn ngoài CTĐT ở chế độ chỉ đọc; API lấy lớp mở và giao dịch đăng ký vẫn yêu cầu môn thuộc CTĐT chính thức.',
                  style: TextStyle(
                    color: Color(0xFF92400E),
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          )
        else if (controller.outsideSearchResults.isEmpty)
          Container(
            key: const ValueKey('reg-outside-curriculum-empty'),
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Không tìm thấy học phần nào khớp "${controller.outsideSearchQuery}".',
              style: const TextStyle(color: AppColors.mutedText, fontSize: 13),
            ),
          )
        else
          for (final entry in controller.outsideSearchResults)
            _CatalogCourseResultCard(
              entry: entry,
              onOpenInCurriculumTab: entry.isInStudentCurriculum
                  ? () {
                      final inPlan =
                          entry.matchingCurriculumCourse?.isPlannedCourse ??
                          false;
                      controller.setActiveTab(
                        inPlan
                            ? RegistrationWorkflowTab.planned
                            : RegistrationWorkflowTab.outsidePlan,
                      );
                    }
                  : null,
            ),
      ],
    );
  }
}

class _CatalogCourseResultCard extends StatelessWidget {
  const _CatalogCourseResultCard({
    required this.entry,
    this.onOpenInCurriculumTab,
  });

  final OutsideCurriculumSearchItem entry;
  final VoidCallback? onOpenInCurriculumTab;

  @override
  Widget build(BuildContext context) {
    final course = entry.course;
    final inCurriculum = entry.isInStudentCurriculum;

    return Container(
      key: ValueKey('reg-outside-result-${course.code}'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  course.name,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEBFF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${course.credits} TC',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Mã học phần: ${course.code}',
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (course.description?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 4),
            Text(
              course.description!.trim(),
              style: const TextStyle(
                color: AppColors.mutedText,
                fontSize: 12.5,
              ),
            ),
          ],
          const Divider(height: 20, color: Color(0xFFEDF0F4)),
          if (inCurriculum) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCEBFF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Thuộc CTĐT của bạn',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                OutlinedButton(
                  key: ValueKey('reg-jump-curriculum-${course.code}'),
                  onPressed: onOpenInCurriculumTab,
                  child: const Text('Chọn lớp trong CTĐT'),
                ),
              ],
            ),
          ] else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Ngoài CTĐT · Chỉ xem danh mục',
                    style: TextStyle(
                      color: Color(0xFFB45309),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                FilledButton(
                  key: ValueKey('reg-outside-disabled-btn-${course.code}'),
                  onPressed: null,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Chưa hỗ trợ ĐK'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 15, color: Color(0xFFB45309)),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Backend hiện chưa cung cấp API lớp học phần mở ngoài CTĐT và chặn đăng ký mã lỗi COURSE_NOT_IN_CURRICULUM.',
                    style: TextStyle(color: AppColors.mutedText, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
