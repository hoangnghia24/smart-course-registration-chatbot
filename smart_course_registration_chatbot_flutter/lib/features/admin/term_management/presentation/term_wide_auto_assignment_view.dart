import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../data/auto_assignment_repository.dart';
import '../domain/admin_academic_term.dart';
import 'term_auto_assignment_step_view.dart';
import 'term_ui.dart';
import 'term_unassigned_excel_exporter.dart';

String termUnassignedReasonLabel(String reasonCode) =>
    switch (reasonCode.toUpperCase()) {
      'PREREQUISITE_NOT_MET' => 'Chưa đạt tiên quyết',
      'CREDIT_LIMIT' => 'Vượt giới hạn tín chỉ',
      'SCHEDULE_CONFLICT' => 'Trùng lịch học',
      'NO_AUTO_SEAT' => 'Hết chỗ phân lớp',
      'NO_SECTION' => 'Chưa có lớp hợp lệ',
      _ => reasonCode,
    };

class TermWideAutoAssignmentView extends StatefulWidget {
  const TermWideAutoAssignmentView({
    super.key,
    required this.term,
    this.repository,
    this.nowProvider,
    this.invalidationToken = 0,
    this.onTermConfirmed,
    this.onJumpToSections,
    this.excelSaver,
  });

  final AdminAcademicTerm term;
  final AutoAssignmentRepository? repository;
  final DateTime Function()? nowProvider;

  /// Tăng khi dữ liệu học kỳ, môn mở hoặc lớp học phần thay đổi để vô hiệu hóa preview cũ.
  final int invalidationToken;

  /// Gọi sau khi xác nhận cả kỳ thành công để tải lại `getTermDetails` và cập nhật `autoAssignmentConfirmedAt`.
  final Future<void> Function()? onTermConfirmed;

  /// Điều hướng nhanh về Bước 3 (lọc theo [courseId] nếu khác null).
  final ValueChanged<int?>? onJumpToSections;

  /// Cho phép giả lập lưu file `.xlsx` trong widget test.
  final UnassignedExcelSaver? excelSaver;

  @override
  State<TermWideAutoAssignmentView> createState() =>
      _TermWideAutoAssignmentViewState();
}

class _TermWideAutoAssignmentViewState
    extends State<TermWideAutoAssignmentView> {
  bool _previewing = false;
  bool _confirming = false;
  bool _exporting = false;
  String? _error;
  String? _invalidationNotice;
  TermAutoAssignmentResult? _result;

  /// 0 = Theo môn, 1 = Chưa phân lớp
  int _resultTab = 0;
  String _reasonFilter = '';

  int _previewRequest = 0;
  int _confirmRequest = 0;

  AutoAssignmentRepository? get _repo =>
      widget.repository ?? AutoAssignmentScope.maybeOf(context);

  DateTime get _now => (widget.nowProvider ?? DateTime.now)();

  bool get _isConfirmClosed {
    final deadline = widget.term.round1SeniorStartAt;
    if (deadline == null) return false;
    return !_now.isBefore(deadline);
  }

  @override
  void didUpdateWidget(covariant TermWideAutoAssignmentView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final termChanged = oldWidget.term.id != widget.term.id;
    final dataChanged =
        oldWidget.invalidationToken != widget.invalidationToken ||
        oldWidget.term.round1SeniorStartAt != widget.term.round1SeniorStartAt;
    if (termChanged || dataChanged) {
      final hadPreview = _result != null || _previewing;
      _previewRequest++;
      _confirmRequest++;
      setState(() {
        _previewing = false;
        _confirming = false;
        _result = null;
        _error = null;
        _reasonFilter = '';
        _invalidationNotice = hadPreview && !termChanged
            ? 'Dữ liệu học kỳ hoặc lớp học phần vừa thay đổi. Vui lòng xem trước lại trước khi xác nhận.'
            : null;
      });
    }
  }

  @override
  void dispose() {
    _previewRequest++;
    _confirmRequest++;
    super.dispose();
  }

  Future<void> _runPreview() async {
    final repo = _repo;
    final termId = widget.term.id;
    if (repo == null || termId == null || _previewing || _confirming) return;

    final reqId = ++_previewRequest;
    setState(() {
      _previewing = true;
      _error = null;
      _invalidationNotice = null;
      _result = null;
      _reasonFilter = '';
    });
    try {
      final res = await repo.previewTermAutoAssignment(termId);
      if (!mounted || reqId != _previewRequest) return;
      setState(() {
        _result = res;
        _previewing = false;
      });
    } catch (error) {
      if (!mounted || reqId != _previewRequest) return;
      setState(() {
        _error = autoAssignmentErrorMessage(error);
        _previewing = false;
      });
    }
  }

  Future<void> _confirmTermAssignment() async {
    final repo = _repo;
    final termId = widget.term.id;
    final preview = _result;
    if (repo == null ||
        termId == null ||
        preview == null ||
        preview.confirmed ||
        _previewing ||
        _confirming ||
        _isConfirmClosed) {
      return;
    }

    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xác nhận phân lớp tự động cả học kỳ'),
        content: Text(
          'Hệ thống sẽ ghi nhận ${preview.assignedEnrollments} lượt đăng ký '
          'cho học kỳ ${widget.term.termName} (${widget.term.academicYear}).\n\n'
          '• Đã có lớp từ trước: ${preview.alreadyEnrolledEnrollments} lượt\n'
          '• Chưa phân được: ${preview.unassignedEnrollments} lượt '
          '(${preview.unassignedStudents} sinh viên)\n\n'
          'Thao tác này không hỗ trợ hoàn tác hàng loạt. Bạn có chắc chắn muốn xác nhận?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            key: const ValueKey('f10-aa-term-confirm-dialog-ok'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: TermUi.navy),
            child: const Text('Xác nhận phân lớp'),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;

    // Kiểm tra lại hạn xác nhận sau khi đóng dialog (tránh vượt mốc trong lúc chờ xác nhận).
    if (_isConfirmClosed) {
      setState(() {
        _error =
            'Đã quá hạn xác nhận phân lớp tự động (sau giờ mở đợt 1 năm 3+).';
      });
      return;
    }

    final reqId = ++_confirmRequest;
    setState(() {
      _confirming = true;
      _error = null;
      _invalidationNotice = null;
    });
    try {
      final confirmed = await repo.confirmTermAutoAssignment(termId);
      if (!mounted || reqId != _confirmRequest) return;
      setState(() {
        _result = confirmed;
        _confirming = false;
      });
      if (widget.onTermConfirmed != null) {
        await widget.onTermConfirmed!();
      }
    } catch (error) {
      if (!mounted || reqId != _confirmRequest) return;
      setState(() {
        _error = autoAssignmentErrorMessage(error);
        _confirming = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = _repo;
    if (repo == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Chức năng phân lớp tự động chưa được cấu hình.',
            textAlign: TextAlign.center,
            style: TextStyle(color: TermUi.secondary),
          ),
        ),
      );
    }

    final result = _result;
    final canPreview = !_previewing && !_confirming && widget.term.id != null;
    final canConfirm =
        result != null &&
        !result.confirmed &&
        !_previewing &&
        !_confirming &&
        !_isConfirmClosed;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _buildStatusBanner(),
        const SizedBox(height: 12),
        TermUi.card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Phân lớp tự động cho cả học kỳ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: TermUi.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Áp dụng cho học kỳ ${widget.term.termName} · ${widget.term.academicYear}. '
                'Hệ thống tự động gom mọi khóa và các môn bắt buộc đúng tiến độ của kỳ.',
                style: const TextStyle(fontSize: 11, color: TermUi.secondary),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final previewBtn = OutlinedButton.icon(
                    key: const ValueKey('f10-aa-term-preview'),
                    onPressed: canPreview ? _runPreview : null,
                    icon: _previewing
                        ? const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.visibility_outlined, size: 17),
                    label: const Text('Xem trước phân lớp'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: TermUi.navy,
                      side: const BorderSide(color: TermUi.navy),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  );
                  final confirmBtn = FilledButton.icon(
                    key: const ValueKey('f10-aa-term-confirm'),
                    onPressed: canConfirm ? _confirmTermAssignment : null,
                    icon: _confirming
                        ? const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 17,
                          ),
                    label: const Text('Xác nhận phân lớp'),
                    style: FilledButton.styleFrom(
                      backgroundColor: TermUi.navy,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  );
                  if (constraints.maxWidth < 330) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        previewBtn,
                        const SizedBox(height: 8),
                        confirmBtn,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: previewBtn),
                      const SizedBox(width: 10),
                      Expanded(child: confirmBtn),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        if (_invalidationNotice != null) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('f10-aa-term-invalidation-notice'),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0D8),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF3C677)),
            ),
            child: Text(
              _invalidationNotice!,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF7A4B0A),
              ),
            ),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('f10-aa-term-error'),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1F1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF3B7B7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFB3261E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: canPreview ? _runPreview : null,
                    icon: const Icon(Icons.refresh_rounded, size: 15),
                    label: const Text('Thử lại'),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (result != null) ...[
          const SizedBox(height: 12),
          if (result.confirmed) _buildConfirmedBanner(result),
          if (result.confirmed) const SizedBox(height: 10),
          _buildSummaryCard(result),
          if (result.skippedSections.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildSkippedSectionsCard(result.skippedSections),
          ],
          const SizedBox(height: 12),
          _buildResultTabSwitcher(result),
          const SizedBox(height: 10),
          if (_resultTab == 0)
            _buildCoursesList(result.courses)
          else
            _buildUnassignedList(result.unassigned),
        ],
      ],
    );
  }

  Widget _buildStatusBanner() {
    final confirmedAt = widget.term.autoAssignmentConfirmedAt;
    final deadline = widget.term.round1SeniorStartAt;
    final closed = _isConfirmClosed;

    final String statusLabel;
    final String detail;
    final Color bg;
    final Color border;
    final Color fg;
    final IconData icon;

    if (confirmedAt != null) {
      statusLabel = 'Xong';
      detail = closed
          ? 'Đã xác nhận phân lớp cả kỳ lúc ${TermTime.dateTime(confirmedAt)} (đã qua hạn — chỉ xem).'
          : 'Đã xác nhận phân lớp cả kỳ lúc ${TermTime.dateTime(confirmedAt)}. Vẫn có thể chạy lại cho sinh viên chưa có lớp trước ${TermTime.dateTime(deadline)}.';
      bg = const Color(0xFFE0F6EB);
      border = const Color(0xFF9AD9BA);
      fg = const Color(0xFF087B52);
      icon = Icons.check_circle_rounded;
    } else if (closed) {
      statusLabel = 'Đã quá hạn';
      detail =
          'Đã quá hạn xác nhận phân lớp tự động (từ ${TermTime.dateTime(deadline)}). Nút xác nhận bị khóa, bạn vẫn có thể xem trước.';
      bg = const Color(0xFFFFF1F1);
      border = const Color(0xFFF3B7B7);
      fg = const Color(0xFFB3261E);
      icon = Icons.lock_clock_outlined;
    } else {
      statusLabel = 'Chưa hoàn thành';
      detail = deadline == null
          ? 'Học kỳ chưa cấu hình giờ mở đợt đăng ký 1 năm 3+.'
          : 'Hạn xác nhận: trước ${TermTime.dateTime(deadline)} (giờ mở đợt 1 năm 3+).';
      bg = const Color(0xFFE6EFFD);
      border = const Color(0xFFC5DAF9);
      fg = TermUi.navy;
      icon = Icons.schedule_rounded;
    }

    return Container(
      key: const ValueKey('f10-aa-term-status-banner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trạng thái cả kỳ: $statusLabel',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(fontSize: 11, color: TermUi.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmedBanner(TermAutoAssignmentResult result) {
    return Container(
      key: const ValueKey('f10-aa-term-confirmed-banner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F6EB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF9AD9BA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 18,
            color: Color(0xFF087B52),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Đã xác nhận phân lớp tự động cả học kỳ: xếp ${result.assignedEnrollments} lượt; '
              'chưa phân được ${result.unassignedEnrollments} lượt (${result.unassignedStudents} sinh viên).',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF087B52),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(TermAutoAssignmentResult result) {
    return TermUi.card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  result.confirmed
                      ? 'Tổng hợp phân lớp cả kỳ (đã xác nhận)'
                      : 'Tổng hợp xem trước phân lớp cả kỳ',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: TermUi.ink,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: result.confirmed
                      ? const Color(0xFFE0F6EB)
                      : const Color(0xFFE6EFFD),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  result.confirmed ? 'Đã xác nhận' : 'Xem trước',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: result.confirmed
                        ? const Color(0xFF087B52)
                        : TermUi.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _metricTile(
                key: const ValueKey('f10-aa-term-metric-total-students'),
                label: 'Tổng sinh viên',
                value: '${result.totalStudents} SV',
                color: TermUi.ink,
              ),
              _metricTile(
                key: const ValueKey('f10-aa-term-metric-assigned-enrollments'),
                label: result.confirmed
                    ? 'Lượt đã phân lớp'
                    : 'Lượt sẽ phân lớp',
                value: '${result.assignedEnrollments} lượt',
                color: const Color(0xFF087B52),
              ),
              _metricTile(
                key: const ValueKey('f10-aa-term-metric-already-enrolled'),
                label: 'Lượt đã có lớp',
                value: '${result.alreadyEnrolledEnrollments} lượt',
                color: TermUi.navy,
              ),
              _metricTile(
                key: const ValueKey('f10-aa-term-metric-unassigned'),
                label: 'Chưa phân được',
                value:
                    '${result.unassignedEnrollments} lượt (${result.unassignedStudents} SV)',
                color: result.unassignedEnrollments > 0
                    ? const Color(0xFFB3261E)
                    : TermUi.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricTile({
    Key? key,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: TermUi.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: TermUi.secondary),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkippedSectionsCard(
    List<AutoAssignmentSkippedSection> skippedSections,
  ) {
    return Container(
      key: const ValueKey('f10-aa-term-skipped-sections'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF3C677)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Lớp bị bỏ qua (${skippedSections.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7A4B0A),
                  ),
                ),
              ),
              if (widget.onJumpToSections != null)
                TextButton(
                  key: const ValueKey('f10-aa-term-skipped-jump-step3'),
                  onPressed: () => widget.onJumpToSections!(null),
                  child: const Text(
                    'Mở bước 3',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (final skipped in skippedSections)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• ${skipped.sectionCode}: ${skipped.reason}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF7A4B0A)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultTabSwitcher(TermAutoAssignmentResult result) {
    return Row(
      children: [
        Expanded(
          child: ChoiceChip(
            key: const ValueKey('f10-aa-term-tab-courses'),
            label: Text(
              'Theo môn (${result.courses.length})',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
            selected: _resultTab == 0,
            onSelected: (_) => setState(() => _resultTab = 0),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ChoiceChip(
            key: const ValueKey('f10-aa-term-tab-unassigned'),
            label: Text(
              'Chưa phân lớp (${result.unassigned.length})',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
            selected: _resultTab == 1,
            onSelected: (_) => setState(() => _resultTab = 1),
          ),
        ),
      ],
    );
  }

  Widget _buildCoursesList(List<TermAutoAssignmentCourseRow> courses) {
    if (courses.isEmpty) {
      return TermUi.card(
        const Text(
          'Không có môn học kế hoạch nào cần phân lớp trong học kỳ này.',
          style: TextStyle(fontSize: 12, color: TermUi.secondary),
        ),
      );
    }

    return Column(
      children: [
        for (final row in courses) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: TermUi.outline),
              ),
              clipBehavior: Clip.antiAlias,
              child: Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  key: ValueKey('f10-aa-term-course-${row.courseId}'),
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  title: Text(
                    '${row.courseCode} · ${row.courseName}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: TermUi.ink,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Dự kiến: ${row.expectedStudents}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: TermUi.secondary,
                          ),
                        ),
                        Text(
                          'Phân lớp: ${row.assignedStudents}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF087B52),
                          ),
                        ),
                        Text(
                          'Đã có lớp: ${row.alreadyEnrolledStudents}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: TermUi.navy,
                          ),
                        ),
                        Text(
                          'Chưa phân: ${row.unassignedStudents}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: row.unassignedStudents > 0
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: row.unassignedStudents > 0
                                ? const Color(0xFFB3261E)
                                : TermUi.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  children: [
                    const Divider(height: 12, color: TermUi.outline),
                    if (row.sections.isEmpty)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Chưa có lớp hợp lệ cho môn này.',
                          style: TextStyle(
                            fontSize: 11,
                            color: TermUi.secondary,
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < row.sections.length; i++) ...[
                        if (i > 0)
                          const Divider(height: 10, color: TermUi.outline),
                        _sectionRow(row.sections[i]),
                      ],
                    if (widget.onJumpToSections != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          key: ValueKey(
                            'f10-aa-term-course-step3-${row.courseId}',
                          ),
                          onPressed: () =>
                              widget.onJumpToSections!(row.courseId),
                          icon: const Icon(Icons.open_in_new_rounded, size: 14),
                          label: const Text(
                            'Mở bước 3 (Lớp HP)',
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sectionRow(AutoAssignmentSectionResult sec) {
    final isFull = sec.remainingAutoCapacity <= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                sec.sectionCode,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isFull ? const Color(0xFFB3261E) : TermUi.ink,
                ),
              ),
            ),
            Text(
              '+${sec.assignedCount} SV',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF087B52),
              ),
            ),
            if (isFull) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Đầy chỗ phân lớp',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB3261E),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 2),
        Text(
          'Hiện có: ${sec.currentEnrollment} · Chỉ tiêu phân lớp: ${sec.autoAssignmentCapacity} · '
          'Còn lại: ${sec.remainingAutoCapacity} · Chỗ trống tổng: ${sec.availableSeats}',
          style: const TextStyle(fontSize: 11, color: TermUi.secondary),
        ),
      ],
    );
  }

  Future<void> _exportUnassignedExcel({
    required List<TermAutoAssignmentUnassigned> items,
    required String? reasonCodeFilter,
  }) async {
    if (_result == null || _previewing || _confirming || _exporting) return;
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không có dữ liệu sinh viên chưa phân lớp để xuất.'),
        ),
      );
      return;
    }
    setState(() => _exporting = true);
    try {
      final savedName = await TermUnassignedExcelExporter.export(
        term: widget.term,
        items: items,
        reasonCodeFilter: reasonCodeFilter,
        customSaver: widget.excelSaver,
      );
      if (!mounted) return;
      final scopeText = (reasonCodeFilter == null || reasonCodeFilter.isEmpty)
          ? 'toàn bộ danh sách (${items.length} dòng)'
          : 'danh sách đang lọc "${termUnassignedReasonLabel(reasonCodeFilter)}" (${items.length} dòng)';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã xuất Excel $scopeText: $savedName')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể xuất file Excel: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _exporting = false);
      }
    }
  }

  Widget _buildUnassignedList(List<TermAutoAssignmentUnassigned> unassigned) {
    if (unassigned.isEmpty) {
      return TermUi.card(
        const Text(
          'Không có lượt sinh viên–môn nào chưa phân lớp.',
          style: TextStyle(fontSize: 12, color: Color(0xFF087B52)),
        ),
      );
    }

    final reasonCodes = unassigned.map((e) => e.reasonCode).toSet().toList()
      ..sort();
    final safeFilter = reasonCodes.contains(_reasonFilter) ? _reasonFilter : '';
    final filtered = safeFilter.isEmpty
        ? unassigned
        : unassigned
              .where((e) => e.reasonCode == safeFilter)
              .toList(growable: false);
    final canExport =
        _result != null && !_previewing && !_confirming && !_exporting;

    return TermUi.card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            key: const ValueKey('f10-aa-term-reason-filter'),
            initialValue: safeFilter,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Lọc theo lý do',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: TermUi.outline),
              ),
            ),
            items: [
              DropdownMenuItem(
                value: '',
                child: Text(
                  'Tất cả lý do (${unassigned.length})',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              for (final code in reasonCodes)
                DropdownMenuItem(
                  value: code,
                  child: Text(
                    '${termUnassignedReasonLabel(code)} (${unassigned.where((e) => e.reasonCode == code).length})',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
            onChanged: (value) => setState(() => _reasonFilter = value ?? ''),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (safeFilter.isNotEmpty)
                OutlinedButton.icon(
                  key: const ValueKey('f10-aa-term-export-filtered'),
                  onPressed: canExport && filtered.isNotEmpty
                      ? () => _exportUnassignedExcel(
                          items: filtered,
                          reasonCodeFilter: safeFilter,
                        )
                      : null,
                  icon: const Icon(Icons.download_rounded, size: 15),
                  label: Text(
                    'Xuất Excel đang lọc (${filtered.length} dòng)',
                    style: const TextStyle(fontSize: 11),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: TermUi.navy,
                    side: const BorderSide(color: TermUi.navy),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              OutlinedButton.icon(
                key: const ValueKey('f10-aa-term-export-all'),
                onPressed: canExport
                    ? () => _exportUnassignedExcel(
                        items: unassigned,
                        reasonCodeFilter: null,
                      )
                    : null,
                icon: const Icon(Icons.table_view_outlined, size: 15),
                label: Text(
                  'Xuất Excel toàn bộ (${unassigned.length} dòng)',
                  style: const TextStyle(fontSize: 11),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: TermUi.navy,
                  side: const BorderSide(color: TermUi.outline),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < filtered.length; i++) ...[
            if (i > 0) const Divider(height: 12, color: TermUi.outline),
            _unassignedRow(filtered[i]),
          ],
        ],
      ),
    );
  }

  Widget _unassignedRow(TermAutoAssignmentUnassigned item) {
    final canOpenMoreSections =
        widget.onJumpToSections != null &&
        (item.reasonCode == 'NO_AUTO_SEAT' || item.reasonCode == 'NO_SECTION');
    final displayName = (item.studentName?.trim().isNotEmpty ?? false)
        ? item.studentName!.trim()
        : '—';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${item.studentCode} · $displayName',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: TermUi.ink,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFE6EFFD),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                item.courseCode,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: TermUi.navy,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          '${termUnassignedReasonLabel(item.reasonCode)}: ${item.reason}',
          style: const TextStyle(fontSize: 11, color: TermUi.secondary),
        ),
        if (canOpenMoreSections)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: ValueKey(
                'f10-aa-term-open-more-${item.studentId}-${item.courseId}',
              ),
              onPressed: () => widget.onJumpToSections!(item.courseId),
              icon: const Icon(Icons.add_circle_outline_rounded, size: 14),
              label: const Text('Mở thêm lớp', style: TextStyle(fontSize: 11)),
            ),
          ),
      ],
    );
  }
}
