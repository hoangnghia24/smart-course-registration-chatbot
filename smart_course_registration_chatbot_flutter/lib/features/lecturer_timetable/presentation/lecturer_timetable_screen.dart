import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../../core/widgets/shared_app_header.dart';
import '../../auth/f01_auth_scope.dart';
import '../data/lecturer_timetable_repository.dart';
import '../domain/lecturer_timetable_week.dart';
import 'lecturer_timetable_controller.dart';
import 'lecturer_timetable_list.dart';
import 'lecturer_timetable_week_grid.dart';

class LecturerTimetableScreen extends StatefulWidget {
  const LecturerTimetableScreen({
    super.key,
    required this.repository,
    this.now,
  });
  final LecturerTimetableRepository repository;
  final DateTime Function()? now;

  @override
  State<LecturerTimetableScreen> createState() =>
      _LecturerTimetableScreenState();
}

class _LecturerTimetableScreenState extends State<LecturerTimetableScreen> {
  late LecturerTimetableController controller;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  void _createController() {
    controller = LecturerTimetableController(widget.repository, now: widget.now)
      ..addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.load();
    });
  }

  void _update() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant LecturerTimetableScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository)) {
      controller.removeListener(_update);
      controller.dispose();
      _createController();
    }
  }

  @override
  void dispose() {
    controller.removeListener(_update);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = F01AuthScope.maybeOf(
      context,
    )?.authenticatedUser?.lecturerCode?.trim();
    return DashboardScaffold(
      header: SharedAppHeader.academic(
        sectionTitle: 'LỊCH GIẢNG DẠY',
        identityLine: code != null && code.isNotEmpty
            ? 'Giảng viên $code'
            : 'Giảng viên đang đăng nhập',
        onLeading: () => Navigator.of(context).maybePop(),
        leadingKey: const ValueKey('f18-lecturer-back'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Lịch giảng dạy',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w700,
              color: Color(0xFF173B69),
            ),
          ),
          const SizedBox(height: 4),
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: Text(
              'Thời khóa biểu các lớp được phân công',
              style: TextStyle(fontSize: 12, color: Color(0xFF748399)),
            ),
          ),
          _termSelector(),
          if (controller.loading) ...[
            const SizedBox(height: 28),
            const Center(
              child: CircularProgressIndicator(
                key: ValueKey('f18-lecturer-loading'),
              ),
            ),
          ] else if (controller.error != null) ...[
            _message(controller.error!, retry: true),
          ] else if (controller.selectedTerm == null) ...[
            _message('Chưa có học kỳ để hiển thị.'),
          ] else ...[
            const SizedBox(height: 14),
            _viewSwitch(),
            const SizedBox(height: 12),
            _weekNavigation(),
            const SizedBox(height: 14),
            _schedule(),
          ],
        ],
      ),
    );
  }

  Widget _termSelector() => Container(
    padding: const EdgeInsets.fromLTRB(14, 10, 12, 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'NĂM HỌC / HỌC KỲ',
          style: TextStyle(color: Color(0xFF8290A3), fontSize: 10),
        ),
        DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            key: const ValueKey('f18-lecturer-term-selector'),
            isExpanded: true,
            value: controller.selectedTerm?.id,
            hint: const Text('Chọn học kỳ'),
            items: [
              for (final term in controller.terms)
                DropdownMenuItem<int>(
                  value: term.id,
                  child: Text(
                    '${term.academicYear} · ${term.termName}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
            onChanged: controller.loading
                ? null
                : (id) {
                    if (id == null || id == controller.selectedTerm?.id) return;
                    controller.selectTerm(
                      controller.terms.firstWhere((term) => term.id == id),
                    );
                  },
          ),
        ),
      ],
    ),
  );

  Widget _viewSwitch() => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: const Color(0xFFE7ECF4),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        for (final mode in LecturerTimetableView.values)
          Expanded(
            child: TextButton(
              key: ValueKey('f18-lecturer-view-${mode.name}'),
              onPressed: () => controller.setView(mode),
              style: TextButton.styleFrom(
                foregroundColor: controller.view == mode
                    ? Colors.white
                    : const Color(0xFF66758A),
                backgroundColor: controller.view == mode
                    ? AppColors.primary
                    : Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                mode == LecturerTimetableView.week ? 'Theo tuần' : 'Danh sách',
              ),
            ),
          ),
      ],
    ),
  );

  Widget _weekNavigation() => Row(
    children: [
      IconButton(
        key: const ValueKey('f18-lecturer-previous-week'),
        onPressed: controller.canGoPrevious ? () => controller.shift(-1) : null,
        icon: const Icon(Icons.chevron_left),
      ),
      Expanded(
        child: Text(
          '${lecturerDate(controller.weekStart!)} – ${lecturerDate(controller.weekStart!.add(const Duration(days: 6)))}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
      IconButton(
        key: const ValueKey('f18-lecturer-next-week'),
        onPressed: controller.canGoNext ? () => controller.shift(1) : null,
        icon: const Icon(Icons.chevron_right),
      ),
      TextButton(
        key: const ValueKey('f18-lecturer-today'),
        onPressed: controller.today,
        child: const Text('Hôm nay'),
      ),
    ],
  );

  Widget _schedule() {
    if (controller.entries.isEmpty) {
      return _message('Chưa có lớp học phần được phân công.');
    }
    if (controller.termEntries.isEmpty) {
      return _message('Học kỳ này không có lớp giảng dạy.');
    }
    final meetings = controller.meetings;
    if (meetings.isEmpty) {
      final entries = controller.termEntries;
      final term = controller.selectedTerm!;
      if (entries.every(
        (entry) => lecturerPhaseRange(term, entry.phase) == null,
      )) {
        return _message(
          'Chưa có thời gian đợt giảng dạy cho các lớp trong học kỳ này.',
        );
      }
      if (entries.every((entry) => entry.slots.isEmpty)) {
        return _message('Các lớp trong học kỳ này chưa có lịch giảng dạy.');
      }
      return _message('Không có lịch giảng dạy trong tuần này.');
    }
    return controller.view == LecturerTimetableView.week
        ? LecturerTimetableWeekGrid(
            monday: controller.weekStart!,
            meetings: meetings,
          )
        : LecturerTimetableList(meetings: meetings);
  }

  Widget _message(String value, {bool retry = false}) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 12),
      child: Column(
        children: [
          const Icon(
            Icons.event_busy_outlined,
            color: Color(0xFF8290A3),
            size: 36,
          ),
          const SizedBox(height: 10),
          Text(value, textAlign: TextAlign.center),
          if (retry)
            TextButton(
              key: const ValueKey('f18-lecturer-retry'),
              onPressed: controller.retry,
              child: const Text('Thử lại'),
            ),
        ],
      ),
    ),
  );
}
