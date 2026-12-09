import 'package:flutter/material.dart';

import '../domain/admin_term_course.dart';
import 'term_ui.dart';

class TermCourseSelectionCard extends StatelessWidget {
  const TermCourseSelectionCard({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.selectedCourses,
    required this.catalogCourses,
    required this.catalogLoading,
    required this.loadingMore,
    required this.hasMore,
    required this.catalogError,
    required this.courseWarning,
    required this.onRetryCatalog,
    required this.onLoadMore,
    required this.onToggleCourse,
    this.supportsPersistence = true,
    this.disabled = false,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final List<AdminTermCourse> selectedCourses;
  final List<AdminTermCourse> catalogCourses;
  final bool catalogLoading;
  final bool loadingMore;
  final bool hasMore;
  final String? catalogError;
  final String? courseWarning;
  final VoidCallback onRetryCatalog;
  final VoidCallback onLoadMore;
  final ValueChanged<AdminTermCourse> onToggleCourse;
  final bool supportsPersistence;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final selectedById = {
      for (final course in selectedCourses) course.courseId: course,
    };

    return TermUi.card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Danh sách môn học dự kiến mở trong học kỳ',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: TermUi.ink,
                  ),
                ),
              ),
              Container(
                key: const ValueKey('f10-selected-course-count'),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6EFFD),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Đã chọn: ${selectedCourses.length}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: TermUi.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Chỉ chọn mới các môn đang hoạt động. Nhấn Lưu để ghi nhận thay đổi.',
            style: TextStyle(fontSize: 10, color: TermUi.secondary),
          ),
          if (!supportsPersistence) ...[
            const SizedBox(height: 8),
            Container(
              key: const ValueKey('f10-course-preview-notice'),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE6EFFD),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFC5DAF9)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: TermUi.navy,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Chưa có API lưu danh sách môn theo học kỳ: các lựa chọn bên dưới chỉ lưu tạm trên giao diện.',
                      style: TextStyle(
                        fontSize: 11,
                        color: TermUi.navy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (selectedCourses.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Môn học đang chọn',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: TermUi.ink,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: selectedCourses
                  .map(
                    (course) => _SelectedCourseChip(
                      course: course,
                      disabled: disabled,
                      onTapRemove: () => onToggleCourse(course),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
          if (courseWarning != null) ...[
            const SizedBox(height: 8),
            Container(
              key: const ValueKey('f10-course-warning'),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0D8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFF3C677)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: Color(0xFFA46711),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      courseWarning!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF7A4B0A),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: TextField(
              key: const ValueKey('f10-course-search'),
              controller: searchController,
              enabled: !disabled,
              onChanged: onSearchChanged,
              style: const TextStyle(fontSize: 12),
              decoration: InputDecoration(
                hintText: 'Tìm theo mã môn hoặc tên môn...',
                hintStyle: const TextStyle(fontSize: 11),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 17,
                  color: TermUi.secondary,
                ),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        key: const ValueKey('f10-course-search-clear'),
                        onPressed: disabled ? null : onClearSearch,
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: TermUi.secondary,
                        ),
                        tooltip: 'Xóa tìm kiếm',
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: const BorderSide(color: TermUi.outline),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (catalogLoading && catalogCourses.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (catalogError != null && catalogCourses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                children: [
                  Text(
                    catalogError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    key: const ValueKey('f10-catalog-retry'),
                    onPressed: disabled ? null : onRetryCatalog,
                    icon: const Icon(Icons.refresh_rounded, size: 15),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
            )
          else if (catalogCourses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  searchController.text.trim().isEmpty
                      ? 'Chưa có môn học đang hoạt động.'
                      : 'Không tìm thấy môn học phù hợp.',
                  style: const TextStyle(fontSize: 12, color: TermUi.secondary),
                ),
              ),
            )
          else ...[
            Column(
              children: [
                for (var i = 0; i < catalogCourses.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: TermUi.outline),
                  Builder(
                    builder: (context) {
                      final course = catalogCourses[i];
                      final selected = selectedById[course.courseId];
                      final isChecked = selected != null;
                      final locked = selected?.hasSections ?? false;
                      return InkWell(
                        key: ValueKey('f10-course-row-${course.courseId}'),
                        onTap: disabled
                            ? null
                            : () => onToggleCourse(selected ?? course),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 2,
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                key: ValueKey(
                                  'f10-course-check-${course.courseId}',
                                ),
                                value: isChecked,
                                activeColor: TermUi.navy,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                onChanged: disabled
                                    ? null
                                    : (_) => onToggleCourse(selected ?? course),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          course.code,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: TermUi.ink,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${course.credits} tín chỉ',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: TermUi.secondary,
                                          ),
                                        ),
                                        if (locked) ...[
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.lock_outline_rounded,
                                            size: 13,
                                            color: Color(0xFFA46711),
                                          ),
                                          const SizedBox(width: 2),
                                          const Text(
                                            'Đã có lớp',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFFA46711),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(
                                      course.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: TermUi.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
            if (catalogError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        catalogError!,
                        style: const TextStyle(fontSize: 11, color: Colors.red),
                      ),
                    ),
                    TextButton(
                      onPressed: disabled ? null : onRetryCatalog,
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            if (hasMore)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    key: const ValueKey('f10-catalog-load-more'),
                    onPressed: (disabled || loadingMore) ? null : onLoadMore,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: TermUi.outline),
                      foregroundColor: TermUi.navy,
                    ),
                    child: loadingMore
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Tải thêm môn học'),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SelectedCourseChip extends StatelessWidget {
  const _SelectedCourseChip({
    required this.course,
    required this.disabled,
    required this.onTapRemove,
  });

  final AdminTermCourse course;
  final bool disabled;
  final VoidCallback onTapRemove;

  @override
  Widget build(BuildContext context) {
    final locked = course.hasSections;
    return InkWell(
      key: ValueKey('f10-selected-chip-${course.courseId}'),
      onTap: disabled ? null : onTapRemove,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: locked ? const Color(0xFFFFF4E0) : const Color(0xFFE6EFFD),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: locked ? const Color(0xFFF3C677) : const Color(0xFFC5DAF9),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (locked)
              const Padding(
                padding: EdgeInsets.only(right: 4),
                child: Icon(
                  Icons.lock_outline_rounded,
                  size: 12,
                  color: Color(0xFFA46711),
                ),
              ),
            Flexible(
              child: Text(
                '${course.code} · ${course.name} (${course.credits} TC)'
                '${course.isActive ? '' : ' · Ngừng mở'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: locked ? const Color(0xFF7A4B0A) : TermUi.navy,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              locked ? Icons.info_outline_rounded : Icons.close_rounded,
              size: 13,
              color: locked ? const Color(0xFFA46711) : TermUi.navy,
            ),
          ],
        ),
      ),
    );
  }
}
