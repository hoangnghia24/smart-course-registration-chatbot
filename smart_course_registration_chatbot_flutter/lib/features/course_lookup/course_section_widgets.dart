import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../core/theme/app_theme.dart';
import '../auth/f01_auth_controller.dart';
import 'course_registration_period.dart';

String sectionErrorMessage(Object error, {bool detail = false}) {
  if (error is RegistrationContextInconsistentException) {
    return 'Dữ liệu đợt đăng ký chưa nhất quán. Vui lòng thử lại.';
  }
  if (error is TimeoutException) {
    return 'Kết nối quá thời gian chờ. Vui lòng thử lại.';
  }
  if (F01AuthController.isSessionInvalidError(error)) {
    return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
  }
  if (error is AppException) {
    switch (error.code.toUpperCase()) {
      case 'STUDENT_NOT_FOUND':
        return 'Không tìm thấy hồ sơ sinh viên. Vui lòng liên hệ nhà trường.';
      case 'STUDENT_INACTIVE':
        return 'Sinh viên không ở trạng thái được đăng ký hoặc tra cứu lớp học phần.';
      case 'REGISTRATION_CLOSED':
        return 'Hiện chưa có đợt đăng ký học phần đang diễn ra.';
      case 'MULTIPLE_OPEN_TERMS':
        return 'Không xác định được đợt đăng ký hiện tại. Vui lòng liên hệ nhà trường.';
      case 'FORBIDDEN':
        return detail
            ? 'Không có quyền xem chi tiết hoặc lớp đã đóng/thay đổi trạng thái. Hãy tải lại danh sách.'
            : 'Tài khoản không có quyền tra cứu lớp học phần.';
      case 'SECTION_NOT_FOUND':
        return 'Lớp học phần không còn tồn tại. Hãy tải lại danh sách.';
    }
  }
  return 'Không thể kết nối Backend. Vui lòng thử lại.';
}

String sectionWeekday(int day) => day == 7 ? 'Chủ nhật' : 'Thứ ${day + 1}';

String sectionSchedule(TimetableSlotDto slot) =>
    '${sectionWeekday(slot.dayOfWeek)} · Tiết ${slot.startPeriod}–${slot.endPeriod} · Phòng ${slot.room}';

String sectionLecturer(CourseSectionDto section) {
  final name = section.lecturerName?.trim();
  if (name != null && name.isNotEmpty && !name.contains('@')) return name;
  if (name != null && name.contains('@')) return name;
  return section.lecturerCode.trim().isEmpty
      ? 'Chưa có thông tin giảng viên'
      : section.lecturerCode;
}

String sectionLecturerLabel(CourseSectionDto section) {
  final name = section.lecturerName?.trim();
  if (name != null && name.isNotEmpty) {
    return name.contains('@') ? 'Email giảng viên' : 'Họ và tên giảng viên';
  }
  return section.lecturerCode.trim().isEmpty
      ? 'Thông tin giảng viên'
      : 'Mã giảng viên';
}

class CourseSectionPanel extends StatelessWidget {
  const CourseSectionPanel({
    super.key,
    required this.courseId,
    this.courseCode,
    required this.currentTerm,
    required this.registrationMessage,
    required this.sections,
    required this.termsLoading,
    required this.sectionsLoading,
    required this.termsError,
    required this.sectionsError,
    required this.onRetryTerms,
    required this.onRetrySections,
    required this.onSectionTap,
  });

  final int? courseId;
  final String? courseCode;
  final AcademicTerm? currentTerm;
  final String? registrationMessage;
  final List<CourseSectionDto> sections;
  final bool termsLoading;
  final bool sectionsLoading;
  final Object? termsError;
  final Object? sectionsError;
  final VoidCallback onRetryTerms;
  final VoidCallback? onRetrySections;
  final ValueChanged<CourseSectionDto> onSectionTap;

  @override
  Widget build(BuildContext context) {
    final matches = sections
        .where(
          (section) =>
              (courseCode == null
                  ? section.courseId == courseId
                  : section.courseCode == courseCode) &&
              section.status == 'OPEN',
        )
        .toList(growable: false);
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 0, 15, 16),
      child: Column(
        key: const ValueKey('course-sections-panel'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 24),
          const Text(
            'LỚP HỌC PHẦN ĐANG MỞ',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (termsLoading)
            const _SectionLoading(
              key: ValueKey('section-terms-loading'),
              label: 'Đang tải học kỳ...',
            )
          else if (termsError != null)
            _SectionStatus(
              message: sectionErrorMessage(termsError!),
              onRetry: onRetryTerms,
            )
          else if (currentTerm == null)
            _SectionStatus(
              message:
                  registrationMessage ??
                  'Hiện chưa có đợt đăng ký đang diễn ra.',
              onRetry: onRetryTerms,
            )
          else ...[
            Text(
              '${currentTerm!.termName} · ${currentTerm!.academicYear}',
              key: const ValueKey('section-current-term'),
              style: const TextStyle(color: AppColors.mutedText),
            ),
            const SizedBox(height: 12),
            if (sectionsLoading)
              const _SectionLoading(
                key: ValueKey('section-list-loading'),
                label: 'Đang tải lớp học phần...',
              )
            else if (sectionsError != null)
              _SectionStatus(
                message: sectionErrorMessage(sectionsError!),
                onRetry: onRetrySections,
              )
            else if (sections.isEmpty)
              _SectionStatus(
                message:
                    'Hiện chưa có lớp học phần đang mở phù hợp để tra cứu.',
                onRetry: onRetrySections,
              )
            else if (matches.isEmpty)
              const Text(
                'Hiện chưa có lớp học phần đang mở phù hợp để tra cứu.',
                style: TextStyle(color: AppColors.mutedText),
              )
            else ...[
              for (final section in matches) ...[
                _SectionCard(
                  section: section,
                  term: currentTerm!,
                  onTap: () => onSectionTap(section),
                ),
                const SizedBox(height: 8),
              ],
              TextButton.icon(
                onPressed: onRetrySections,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Tải lại lớp học phần'),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.section,
    required this.term,
    required this.onTap,
  });
  final CourseSectionDto section;
  final AcademicTerm term;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFF6F9FF),
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      key: ValueKey('section-card-${section.id}'),
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              section.sectionCode,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            Text(
              '${section.courseName} · ${section.courseCode} · ${section.credits} tín chỉ',
            ),
            Text(
              '${sectionLecturerLabel(section)}: ${sectionLecturer(section)}',
            ),
            Text('Đợt giảng dạy: ${section.teachingPhase}'),
            Text(
              'Thời gian giảng dạy: ${sectionTeachingDates(term, section.teachingPhase)}',
            ),
            Text(
              'Sĩ số: ${section.currentEnrollment}/${section.capacity} · Còn ${section.availableSeats} chỗ',
            ),
            Text(
              section.timetable.isEmpty
                  ? 'Chưa có lịch học'
                  : section.timetable.map(sectionSchedule).join('; '),
            ),
            const Align(
              alignment: Alignment.centerRight,
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class CourseSectionDetailSheet extends StatefulWidget {
  const CourseSectionDetailSheet({
    super.key,
    required this.sectionId,
    required this.term,
    required this.load,
    required this.onRefreshList,
    this.isWindowActive,
    this.windowListenable,
    this.onWindowInvalidated,
  });
  final int sectionId;
  final AcademicTerm term;
  final Future<CourseSectionDto> Function(int) load;
  final VoidCallback onRefreshList;
  final bool Function()? isWindowActive;
  final Listenable? windowListenable;
  final VoidCallback? onWindowInvalidated;

  @override
  State<CourseSectionDetailSheet> createState() =>
      _CourseSectionDetailSheetState();
}

class _CourseSectionDetailSheetState extends State<CourseSectionDetailSheet> {
  late Future<CourseSectionDto> _future;
  bool _notifiedInvalidation = false;

  bool get _windowActive => widget.isWindowActive?.call() ?? true;

  @override
  void initState() {
    super.initState();
    widget.windowListenable?.addListener(_onWindowStateChanged);
    _future = widget.load(widget.sectionId);
  }

  @override
  void didUpdateWidget(covariant CourseSectionDetailSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.windowListenable, widget.windowListenable)) {
      oldWidget.windowListenable?.removeListener(_onWindowStateChanged);
      widget.windowListenable?.addListener(_onWindowStateChanged);
    }
  }

  @override
  void dispose() {
    widget.windowListenable?.removeListener(_onWindowStateChanged);
    super.dispose();
  }

  void _onWindowStateChanged() {
    if (mounted) setState(() {});
  }

  void _retry() {
    if (!_windowActive) {
      widget.onWindowInvalidated?.call();
      Navigator.of(context).maybePop();
      return;
    }
    _notifiedInvalidation = false;
    setState(() => _future = widget.load(widget.sectionId));
    widget.onRefreshList();
  }

  void _notifyInvalidationOnce() {
    if (_notifiedInvalidation || widget.onWindowInvalidated == null) return;
    _notifiedInvalidation = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onWindowInvalidated?.call();
    });
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: !_windowActive
          ? _SectionStatus(
              key: const ValueKey('section-detail-window-closed'),
              message: 'Hiện chưa có đợt đăng ký học phần đang diễn ra.',
              onRetry: _retry,
            )
          : FutureBuilder<CourseSectionDto>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const _SectionLoading(
                    key: ValueKey('section-detail-loading'),
                    label: 'Đang tải chi tiết lớp...',
                  );
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  final error = snapshot.error ?? StateError('No data');
                  if (error is AppException) {
                    final code = error.code.toUpperCase();
                    if (code == 'REGISTRATION_CLOSED' ||
                        code == 'MULTIPLE_OPEN_TERMS') {
                      _notifyInvalidationOnce();
                    }
                  }
                  return _SectionStatus(
                    message: sectionErrorMessage(error, detail: true),
                    onRetry: _retry,
                  );
                }
                final section = snapshot.data!;
                if (!_windowActive) {
                  _notifyInvalidationOnce();
                  return _SectionStatus(
                    key: const ValueKey('section-detail-window-closed'),
                    message: 'Hiện chưa có đợt đăng ký học phần đang diễn ra.',
                    onRetry: _retry,
                  );
                }
                if (section.status != 'OPEN' ||
                    section.termId != widget.term.id) {
                  return _SectionStatus(
                    message:
                        'Lớp đã đóng hoặc thay đổi trạng thái. Hãy tải lại danh sách.',
                    onRetry: _retry,
                  );
                }
                final teachingPeriod = sectionTeachingPeriod(
                  widget.term,
                  section.teachingPhase,
                );
                return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * .8,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      key: const ValueKey('section-detail-content'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          section.sectionCode,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _detailLine(
                          'Học phần',
                          '${section.courseName} (${section.courseCode})',
                        ),
                        _detailLine('Số tín chỉ', '${section.credits}'),
                        _detailLine(
                          'Học kỳ',
                          '${section.termName} · ${section.academicYear}',
                        ),
                        _detailLine(
                          'Đợt giảng dạy',
                          '${section.teachingPhase}',
                        ),
                        if (teachingPeriod == null)
                          _detailLine(
                            'Thời gian giảng dạy',
                            'Chưa có thời gian giảng dạy cho đợt này',
                          )
                        else ...[
                          _detailLine(
                            'Ngày bắt đầu giảng dạy',
                            sectionVietnamDate(teachingPeriod.start),
                          ),
                          _detailLine(
                            'Ngày kết thúc giảng dạy',
                            sectionVietnamDate(teachingPeriod.end),
                          ),
                        ],
                        _detailLine(
                          sectionLecturerLabel(section),
                          sectionLecturer(section),
                        ),
                        _detailLine(
                          'Sĩ số hiện tại',
                          '${section.currentEnrollment}',
                        ),
                        _detailLine('Sức chứa tối đa', '${section.capacity}'),
                        _detailLine(
                          'Số chỗ còn lại',
                          '${section.availableSeats}',
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Lịch học',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        if (section.timetable.isEmpty)
                          const Text('Chưa có lịch học')
                        else
                          for (final slot in section.timetable)
                            Text(sectionSchedule(slot)),
                      ],
                    ),
                  ),
                );
              },
            ),
    ),
  );

  Widget _detailLine(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text('$label: $value'),
  );
}

class _SectionLoading extends StatelessWidget {
  const _SectionLoading({super.key, required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 18),
    child: Row(
      children: [
        const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 10),
        Text(label),
      ],
    ),
  );
}

class _SectionStatus extends StatelessWidget {
  const _SectionStatus({
    super.key,
    required this.message,
    required this.onRetry,
  });
  final String message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(message, style: const TextStyle(color: AppColors.mutedText)),
      if (onRetry != null)
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Tải lại'),
        ),
    ],
  );
}
