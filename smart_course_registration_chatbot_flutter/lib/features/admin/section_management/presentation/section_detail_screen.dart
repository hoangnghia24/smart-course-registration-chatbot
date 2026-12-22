import 'package:flutter/material.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/navigation/app_screen.dart';
import '../../../auth/data/f01_auth_gateway.dart';
import '../../../auth/f01_auth_scope.dart';
import '../data/section_management_repository.dart';
import '../domain/admin_course_section.dart';
import 'section_confirm_dialogs.dart';
import 'section_error_message.dart';
import 'section_form_screen.dart';
import 'section_students_screen.dart';
import 'section_ui.dart';

class SectionDetailScreen extends StatefulWidget {
  const SectionDetailScreen({
    super.key,
    required this.repository,
    required this.sectionId,
  });

  final SectionManagementRepository repository;
  final int sectionId;

  @override
  State<SectionDetailScreen> createState() => _SectionDetailScreenState();
}

class _SectionDetailScreenState extends State<SectionDetailScreen> {
  AdminCourseSection? _section;
  String? _error;
  bool _loading = true;
  bool _mutating = false;
  bool _changed = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _request++;
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final section = await widget.repository.getSectionDetails(
        widget.sectionId,
      );
      if (!mounted || request != _request) return;
      setState(() {
        _section = section;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = sectionErrorMessage(error);
        _loading = false;
      });
    }
  }

  Future<void> _edit() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings: AppScreen.sectionEdit.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: SectionFormScreen(
            repository: widget.repository,
            sectionId: widget.sectionId,
          ),
        ),
      ),
    );
    if (changed == true && mounted) {
      _changed = true;
      await _load();
    }
  }

  void _openStudents(AdminCourseSection section) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.sectionStudents.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: SectionStudentsScreen(
            section: section,
            repository: widget.repository,
          ),
        ),
      ),
    );
  }

  Future<void> _changeStatus(SectionStatusAction action) async {
    final current = _section;
    if (current == null || _mutating || _loading) return;
    String? cancelReason;
    if (action == SectionStatusAction.cancel) {
      final result = await showSectionCancelConfirmDialog(
        context,
        sectionCode: current.sectionCode,
        currentEnrollment: current.currentEnrollment,
      );
      if (!result.confirmed || !mounted) return;
      cancelReason = result.reason;
    } else {
      final confirmed = await showSectionStatusConfirmDialog(
        context,
        action: action,
        sectionCode: current.sectionCode,
        currentEnrollment: current.currentEnrollment,
      );
      if (!confirmed || !mounted) return;
    }

    setState(() => _mutating = true);
    try {
      final updated = switch (action) {
        SectionStatusAction.open => await widget.repository.openSection(
          widget.sectionId,
        ),
        SectionStatusAction.close => await widget.repository.closeSection(
          widget.sectionId,
        ),
        SectionStatusAction.cancel => await widget.repository.cancelSection(
          widget.sectionId,
          reason: cancelReason,
        ),
      };
      if (!mounted) return;
      final successText = switch (action) {
        SectionStatusAction.open => 'Đã mở lớp học phần.',
        SectionStatusAction.close => 'Đã đóng lớp học phần.',
        SectionStatusAction.cancel => 'Đã hủy lớp học phần.',
      };
      setState(() {
        _section = updated;
        _changed = true;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successText)));
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(sectionErrorMessage(error))));
    } finally {
      if (mounted) setState(() => _mutating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final section = _section;
    return AppScaffold(
      leaveResult: () => _changed,
      backgroundColor: SectionUi.background,
      body: SafeArea(
        child: Column(
          children: [
            SectionUi.header(context, 'Chi tiết lớp học phần'),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Chi tiết lớp học phần',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: SectionUi.ink,
                                ),
                              ),
                              Text(
                                'Thông tin và trạng thái lớp',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: SectionUi.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (section != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: SectionUi.blueSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              section.termDisplay,
                              style: const TextStyle(
                                fontSize: 10,
                                color: SectionUi.navy,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_loading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_error != null)
                      Center(
                        child: Column(
                          children: [
                            Text(
                              _changed
                                  ? 'Đã cập nhật nhưng không tải lại được chi tiết. $_error'
                                  : _error!,
                              textAlign: TextAlign.center,
                            ),
                            TextButton(
                              onPressed: _load,
                              child: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      )
                    else if (section != null) ...[
                      _summaryCard(section),
                      const SizedBox(height: 14),
                      _infoCard(section),
                      const SizedBox(height: 14),
                      _scheduleCard(section),
                      const SizedBox(height: 14),
                      _studentsCard(section),
                      const SizedBox(height: 14),
                      _statusActionsCard(section),
                    ],
                  ],
                ),
              ),
            ),
            if (section != null && !_loading && _error == null)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: SectionUi.outline)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _mutating
                            ? null
                            : () => Navigator.of(context).maybePop(),
                        style: FilledButton.styleFrom(
                          backgroundColor: SectionUi.blueSoft,
                          foregroundColor: SectionUi.navy,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        child: const Text('‹ Quay lại'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        key: const ValueKey('f11-detail-edit'),
                        onPressed: _mutating ? null : _edit,
                        style: FilledButton.styleFrom(
                          backgroundColor: SectionUi.navy,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        child: const Text('Chỉnh sửa lớp'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(AdminCourseSection section) => SectionUi.accentCard(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                section.courseName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: SectionUi.ink,
                ),
              ),
            ),
            if (section.isOnline) ...[
              SectionUi.deliveryPill(section.deliveryMode),
              const SizedBox(width: 6),
            ],
            SectionUi.statusPill(section.status, isFull: section.isFull),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          '${section.sectionCode} · ${section.credits} TC',
          style: const TextStyle(fontSize: 11, color: SectionUi.secondary),
        ),
        const SizedBox(height: 5),
        Text(
          SectionUi.primarySchedule(
            section.timetable,
            isOnline: section.isOnline,
          ),
          style: const TextStyle(fontSize: 12, color: SectionUi.ink),
        ),
        const SizedBox(height: 12),
        SectionUi.occupancyBar(section),
        const SizedBox(height: 8),
        Text(
          'Sĩ số tối thiểu: ${section.minimumEnrollment} · Dự phòng: ${section.reservedSeats} · Còn trống: ${section.availableSeats}',
          style: const TextStyle(fontSize: 11, color: SectionUi.secondary),
        ),
      ],
    ),
    accent: SectionUi.statusAccent(section.status, isFull: section.isFull),
  );

  Widget _infoCard(AdminCourseSection section) => SectionUi.card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thông tin lớp học phần',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: SectionUi.ink,
          ),
        ),
        const SizedBox(height: 6),
        _row('Mã lớp', section.sectionCode),
        _row('Mã môn học', '${section.courseCode} (${section.credits} TC)'),
        _row('Học kỳ', section.termDisplay),
        _row('Đợt giảng dạy', 'Đợt ${section.teachingPhase}'),
        _row('Giảng viên', section.lecturerDisplay),
        _row('Sĩ số tối đa', '${section.capacity} SV'),
        _row('Sĩ số tối thiểu', '${section.minimumEnrollment} SV'),
        _row('Chỗ dự phòng', '${section.reservedSeats} chỗ'),
        _row(
          'Đã đăng ký / Còn trống',
          '${section.currentEnrollment} / ${section.availableSeats} SV',
          divider:
              section.status.toUpperCase() == 'CANCELLED' &&
              (section.cancelReason?.trim().isNotEmpty ?? false),
        ),
        if (section.status.toUpperCase() == 'CANCELLED' &&
            (section.cancelReason?.trim().isNotEmpty ?? false))
          _row('Lý do hủy', section.cancelReason!.trim(), divider: false),
      ],
    ),
  );

  Widget _scheduleCard(AdminCourseSection section) => SectionUi.card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lịch học',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: SectionUi.ink,
          ),
        ),
        const SizedBox(height: 8),
        if (section.timetable.isEmpty)
          const Text(
            'Chưa có lịch học được cấu hình.',
            style: TextStyle(fontSize: 12, color: SectionUi.secondary),
          )
        else
          for (var i = 0; i < section.timetable.length; i++) ...[
            if (i > 0) const Divider(height: 16, color: SectionUi.outline),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${SectionUi.dayLabel(section.timetable[i].dayOfWeek)} · Tiết ${section.timetable[i].startPeriod}–${section.timetable[i].endPeriod}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: SectionUi.ink,
                        ),
                      ),
                      Text(
                        section.isOnline
                            ? 'Trực tuyến'
                            : (section.timetable[i].room.trim().isEmpty
                                  ? 'Chưa xếp phòng'
                                  : 'Phòng ${section.timetable[i].room.trim()}'),
                        style: const TextStyle(
                          fontSize: 11,
                          color: SectionUi.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
      ],
    ),
  );

  Widget _studentsCard(AdminCourseSection section) => SectionUi.card(
    Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sinh viên đăng ký',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: SectionUi.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${section.currentEnrollment} sinh viên',
                style: const TextStyle(
                  fontSize: 11,
                  color: SectionUi.secondary,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          key: const ValueKey('f11-detail-students'),
          onPressed: () => _openStudents(section),
          child: const Text('Xem danh sách SV ›'),
        ),
      ],
    ),
  );

  Widget _statusActionsCard(AdminCourseSection section) {
    final status = section.status.toUpperCase();
    final canOpen = status == 'DRAFT' || status == 'CLOSED';
    final canClose = status == 'OPEN' || status == 'IN_PROGRESS';
    final canCancel = status != 'CANCELLED' && status != 'COMPLETED';

    return SectionUi.card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Quản lý trạng thái',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: SectionUi.ink,
                  ),
                ),
              ),
              if (_mutating)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (!canOpen && !canClose && !canCancel)
            Text(
              'Lớp đang ở trạng thái ${SectionUi.statusLabel(status)}, không có thao tác chuyển trạng thái nhanh.',
              style: const TextStyle(fontSize: 12, color: SectionUi.secondary),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (canOpen)
                  FilledButton(
                    key: const ValueKey('f11-action-open'),
                    onPressed: _mutating
                        ? null
                        : () => _changeStatus(SectionStatusAction.open),
                    style: FilledButton.styleFrom(
                      backgroundColor: SectionUi.green,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Mở lớp'),
                  ),
                if (canClose)
                  FilledButton(
                    key: const ValueKey('f11-action-close'),
                    onPressed: _mutating
                        ? null
                        : () => _changeStatus(SectionStatusAction.close),
                    style: FilledButton.styleFrom(
                      backgroundColor: SectionUi.navy,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Đóng lớp'),
                  ),
                if (canCancel)
                  OutlinedButton(
                    key: const ValueKey('f11-action-cancel'),
                    onPressed: _mutating
                        ? null
                        : () => _changeStatus(SectionStatusAction.cancel),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: SectionUi.red,
                      side: const BorderSide(color: SectionUi.red),
                    ),
                    child: const Text('Hủy lớp học phần ›'),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool divider = true}) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: SectionUi.secondary,
                  fontSize: 11,
                ),
              ),
            ),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  color: SectionUi.ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
      if (divider) const Divider(height: 1, color: SectionUi.outline),
    ],
  );
}
