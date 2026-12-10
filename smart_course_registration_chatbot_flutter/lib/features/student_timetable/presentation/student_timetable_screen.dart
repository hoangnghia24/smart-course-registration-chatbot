import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../../core/widgets/shared_app_header.dart';
import '../../auth/f01_auth_scope.dart';
import '../data/student_timetable_repository.dart';
import '../student_timetable_changes.dart';
import '../domain/timetable_week.dart';
import 'timetable_controller.dart';
import 'timetable_list.dart';
import 'timetable_week_grid.dart';

class StudentTimetableScreen extends StatefulWidget {
  const StudentTimetableScreen({
    super.key,
    required this.repository,
    this.now,
  });

  final StudentTimetableRepository repository;
  final DateTime Function()? now;

  @override
  State<StudentTimetableScreen> createState() => _StudentTimetableScreenState();
}

class _StudentTimetableScreenState extends State<StudentTimetableScreen>
    with WidgetsBindingObserver {
  late TimetableController controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    studentTimetableChanges.addListener(_refreshAfterEnrollmentChange);
    _createController();
  }

  void _refreshAfterEnrollmentChange() {
    if (mounted) controller.refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) controller.refresh();
  }

  void _createController() {
    controller = TimetableController(widget.repository, now: widget.now)
      ..addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.loadTerms();
    });
  }

  void _update() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant StudentTimetableScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository)) {
      controller.removeListener(_update);
      controller.dispose();
      _createController();
    }
  }

  @override
  void dispose() {
    studentTimetableChanges.removeListener(_refreshAfterEnrollmentChange);
    WidgetsBinding.instance.removeObserver(this);
    controller.removeListener(_update);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studentCode = F01AuthScope.maybeOf(
      context,
    )?.authenticatedUser?.studentCode?.trim();
    return DashboardScaffold(
      header: SharedAppHeader.academic(
        sectionTitle: 'THỜI KHÓA BIỂU',
        identityLine: studentCode != null && studentCode.isNotEmpty
            ? 'Sinh viên $studentCode'
            : 'Sinh viên đang đăng nhập',
        onLeading: () => Navigator.of(context).maybePop(),
        leadingKey: const ValueKey('f18-back'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _termSelector()),
              IconButton(
                key: const ValueKey('f18-refresh'),
                tooltip: 'Làm mới thời khóa biểu',
                onPressed:
                    controller.termsLoading || controller.timetableLoading
                    ? null
                    : controller.refresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (controller.selectedTerm != null) ...[
            const SizedBox(height: 14),
            _viewSwitch(),
            const SizedBox(height: 16),
            _weekNavigation(),
            const SizedBox(height: 16),
            _schedule(),
          ] else if (controller.termsLoading) ...[
            const SizedBox(height: 28),
            const Center(
              child: CircularProgressIndicator(
                key: ValueKey('f18-terms-loading'),
              ),
            ),
          ] else if (controller.termsError != null) ...[
            const SizedBox(height: 28),
            _stateMessage(controller.termsError!, retry: true),
          ] else ...[
            const SizedBox(height: 28),
            _stateMessage('Không có học kỳ phù hợp.'),
          ],
        ],
      ),
    );
  }

  Widget _termSelector() {
    final term = controller.selectedTerm;
    return Container(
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
              key: const ValueKey('f18-term-selector'),
              isExpanded: true,
              value: term?.id,
              hint: const Text('Chọn học kỳ'),
              items: [
                for (final item in controller.terms)
                  DropdownMenuItem<int>(
                    value: item.id,
                    child: Text(
                      '${item.academicYear} · ${item.termName}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
              onChanged: controller.termsLoading
                  ? null
                  : (id) {
                      if (id == null || id == term?.id) return;
                      final next = controller.terms.firstWhere(
                        (item) => item.id == id,
                      );
                      controller.selectTerm(next);
                    },
            ),
          ),
        ],
      ),
    );
  }

  Widget _viewSwitch() => Container(
    decoration: BoxDecoration(
      color: const Color(0xFFE7ECF4),
      borderRadius: BorderRadius.circular(10),
    ),
    padding: const EdgeInsets.all(3),
    child: Row(
      children: [
        for (final mode in TimetableView.values)
          Expanded(
            child: TextButton(
              key: ValueKey('f18-view-${mode.name}'),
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
                mode == TimetableView.week ? 'Theo tuần' : 'Danh sách',
              ),
            ),
          ),
      ],
    ),
  );

  Widget _weekNavigation() => Row(
    children: [
      IconButton(
        key: const ValueKey('f18-previous-week'),
        onPressed: controller.canGoPrevious ? () => controller.shift(-1) : null,
        icon: const Icon(Icons.chevron_left),
      ),
      Expanded(
        child: Text(
          weekLabel(controller.weekStart!),
          key: const ValueKey('f18-week-label'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
      IconButton(
        key: const ValueKey('f18-next-week'),
        onPressed: controller.canGoNext ? () => controller.shift(1) : null,
        icon: const Icon(Icons.chevron_right),
      ),
    ],
  );

  Widget _schedule() {
    if (controller.timetableLoading) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('f18-timetable-loading'),
        ),
      );
    }
    if (controller.timetableError case final error?) {
      return _stateMessage(error, retry: true);
    }
    if (controller.enrollments.isEmpty) {
      return _stateMessage('Chưa có thời khóa biểu trong học kỳ này.');
    }
    final meetings = controller.meetings;
    if (meetings.isEmpty) {
      return _stateMessage('Không có lịch học trong tuần này.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Lịch học trong tuần',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 10),
        if (controller.view == TimetableView.week)
          TimetableWeekGrid(monday: controller.weekStart!, meetings: meetings)
        else
          TimetableList(meetings: meetings),
      ],
    );
  }

  Widget _stateMessage(String message, {bool retry = false}) => Center(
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
          Text(message, textAlign: TextAlign.center),
          if (retry) ...[
            const SizedBox(height: 10),
            TextButton(
              key: const ValueKey('f18-retry'),
              onPressed: controller.retry,
              child: const Text('Thử lại'),
            ),
          ],
        ],
      ),
    ),
  );
}
