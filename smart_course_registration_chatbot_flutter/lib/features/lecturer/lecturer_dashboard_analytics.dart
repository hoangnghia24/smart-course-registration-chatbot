import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../core/theme/app_theme.dart';
import '../../core/time/academic_time.dart';
import '../../core/widgets/dashboard_widgets.dart';
import '../auth/data/f01_auth_gateway.dart';
import '../grade_entry/data/grade_entry_repository.dart';
import '../grade_entry/data/grade_entry_repository_scope.dart';
import '../grade_entry/data/grade_entry_view_models.dart';
import '../lecturer_timetable/data/lecturer_timetable_repository.dart';
import '../lecturer_timetable/domain/lecturer_timetable_entry.dart';
import '../lecturer_timetable/domain/lecturer_timetable_filter.dart';
import '../lecturer_timetable/domain/lecturer_timetable_week.dart';
import '../lecturer_timetable/lecturer_timetable_repository_scope.dart';
import 'lecturer_dashboard.dart';

class LecturerAnalyticsDashboard extends StatefulWidget {
  const LecturerAnalyticsDashboard({
    super.key,
    required this.user,
    this.onSignOut,
    this.now,
  });

  final F01User? user;
  final VoidCallback? onSignOut;
  final DateTime Function()? now;

  @override
  State<LecturerAnalyticsDashboard> createState() =>
      _LecturerAnalyticsDashboardState();
}

class _LecturerAnalyticsDashboardState
    extends State<LecturerAnalyticsDashboard> {
  LecturerTimetableRepository? _timetable;
  GradeEntryRepository? _grades;
  List<AcademicTerm> _terms = const [];
  List<LecturerTimetableEntry> _sections = const [];
  List<CourseSectionDto> _rawSections = const [];
  Map<int, GradeWindowStatus> _windows = const {};
  Set<int> _windowErrors = const {};
  int? _selectedTermId;
  int _request = 0;
  int _windowRequest = 0;
  bool _loading = false;
  bool _loaded = false;
  bool _error = false;
  bool _windowLoading = false;

  DateTime get _now => widget.now?.call() ?? DateTime.now();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final timetable = LecturerTimetableRepositoryScope.maybeOf(context);
    final grades = GradeEntryRepositoryScope.maybeOf(context);
    if (identical(timetable, _timetable) && identical(grades, _grades)) return;
    _timetable = timetable;
    _grades = grades;
    _terms = const [];
    _sections = const [];
    _rawSections = const [];
    _windows = const {};
    _windowErrors = const {};
    _selectedTermId = null;
    _loaded = false;
    ++_windowRequest;
    final request = ++_request;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && request == _request) _refresh();
    });
  }

  @override
  void didUpdateWidget(covariant LecturerAnalyticsDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user?.accountId != widget.user?.accountId) {
      _selectedTermId = null;
      ++_windowRequest;
      final request = ++_request;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && request == _request) _refresh();
      });
    }
  }

  @override
  void dispose() {
    ++_request;
    ++_windowRequest;
    super.dispose();
  }

  Future<void> _refresh() async {
    final source = _timetable;
    final request = ++_request;
    ++_windowRequest;
    if (widget.user == null || source == null) {
      setState(() {
        _terms = const [];
        _sections = const [];
        _rawSections = const [];
        _windows = const {};
        _windowErrors = const {};
        _selectedTermId = null;
        _loading = false;
        _loaded = false;
        _error = false;
        _windowLoading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = false;
      _windowLoading = false;
      _windows = const {};
      _windowErrors = const {};
    });
    try {
      final terms = await source.getTerms();
      final sections = await source.getMyTeachingSections();
      if (!mounted || request != _request) return;
      final validTerms = terms.where((term) => term.id != null).toList()
        ..sort((a, b) => b.startAt.compareTo(a.startAt));
      final selected = validTerms.any((term) => term.id == _selectedTermId)
          ? _selectedTermId
          : currentOrNearestTerm(validTerms, _now)?.id;
      setState(() {
        _terms = List.unmodifiable(validTerms);
        _sections = List.unmodifiable(
          sections
              .where((section) => section.status.toUpperCase() != 'CANCELLED')
              .map(LecturerTimetableEntry.fromDto),
        );
        _rawSections = List.unmodifiable(
          sections.where(
            (section) => section.status.toUpperCase() != 'CANCELLED',
          ),
        );
        _selectedTermId = selected;
        _loading = false;
        _loaded = true;
      });
      unawaited(_loadWindows());
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  List<LecturerTimetableEntry> get _termSections => _sections
      .where((section) => section.termId == _selectedTermId)
      .toList(growable: false);

  List<CourseSectionDto> get _termRawSections => _rawSections
      .where((section) => section.termId == _selectedTermId)
      .toList(growable: false);

  AcademicTerm? get _selectedTerm {
    for (final term in _terms) {
      if (term.id == _selectedTermId) return term;
    }
    return null;
  }

  void _selectTerm(int? id) {
    setState(() {
      _selectedTermId = id;
      _windows = const {};
      _windowErrors = const {};
    });
    unawaited(_loadWindows());
  }

  Future<void> _loadWindows() async {
    final source = _grades;
    final sections = _termSections;
    final request = ++_windowRequest;
    if (source == null || sections.isEmpty) {
      if (mounted) setState(() => _windowLoading = false);
      return;
    }
    setState(() => _windowLoading = true);
    final results = await Future.wait([
      for (final section in sections)
        () async {
          try {
            return (
              id: section.sectionId,
              value: await source.status(section.sectionId),
            );
          } catch (_) {
            return (id: section.sectionId, value: null);
          }
        }(),
    ]);
    if (!mounted || request != _windowRequest) return;
    setState(() {
      _windows = {
        for (final result in results)
          if (result.value != null) result.id: result.value!,
      };
      _windowErrors = {
        for (final result in results)
          if (result.value == null) result.id,
      };
      _windowLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final code = user?.lecturerCode?.trim();
    final identity = code == null || code.isEmpty ? '' : 'MSGV: $code';
    return DashboardScaffold(
      header: DashboardHeader(
        role: 'Giảng viên',
        name: user?.displayName ?? 'Giảng viên',
        subtitle: identity,
        avatarIcon: Icons.co_present_outlined,
        onSignOut: widget.onSignOut,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tổng quan giảng dạy',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('lecturer-dashboard-refresh'),
                tooltip: 'Làm mới dữ liệu',
                onPressed: user == null || _timetable == null || _loading
                    ? null
                    : _refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _termCard(),
          const SizedBox(height: 16),
          _statistics(),
          const SizedBox(height: 16),
          _occupancyCard(),
          const SizedBox(height: 16),
          _todayCard(),
          const SizedBox(height: 16),
          _gradeCard(),
        ],
      ),
    );
  }

  Widget _panel(String title, Widget child, {Key? key}) => SizedBox(
    width: double.infinity,
    child: Card(
      key: key,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    ),
  );

  Widget _message(String text, {VoidCallback? retry}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(text, style: const TextStyle(color: AppColors.mutedText)),
      if (retry != null)
        TextButton(onPressed: retry, child: const Text('Thử lại')),
    ],
  );

  Widget _termCard() => _panel(
    'Học kỳ',
    widget.user == null
        ? _message('Chưa có phiên giảng viên được xác thực.')
        : _timetable == null
        ? _message('Chưa kết nối dữ liệu giảng dạy.')
        : _loading
        ? const LinearProgressIndicator()
        : _error
        ? _message('Không tải được học kỳ và lớp phụ trách.', retry: _refresh)
        : !_loaded || _terms.isEmpty
        ? _message('Chưa có học kỳ để hiển thị.')
        : DropdownButtonFormField<int>(
            key: const ValueKey('lecturer-term-selector'),
            initialValue: _selectedTermId,
            isExpanded: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Chọn học kỳ',
            ),
            items: [
              for (final term in _terms)
                DropdownMenuItem(
                  value: term.id!,
                  child: Text(
                    '${term.academicYear} · ${term.termName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: _selectTerm,
          ),
    key: const ValueKey('lecturer-term-card'),
  );

  Widget _statistics() {
    final sections = _termRawSections;
    final missingEnrollment = sections.any(
      (section) => section.currentEnrollment < 0,
    );
    final visits = sections.fold<int>(
      0,
      (sum, section) => sum + math.max(0, section.currentEnrollment),
    );
    final available = _loaded && !_loading && !_error && _selectedTerm != null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final width = constraints.maxWidth >= 340 && scale < 1.7
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _statCard(
              'Lớp phụ trách',
              available ? '${sections.length}' : '—',
              'Trong học kỳ đã chọn',
              Icons.class_outlined,
              width,
            ),
            _statCard(
              'Lượt sinh viên',
              available && !missingEnrollment ? '$visits' : '—',
              'Tổng lượt đăng ký lớp',
              Icons.groups_outlined,
              width,
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(
    String label,
    String value,
    String caption,
    IconData icon,
    double width,
  ) => SizedBox(
    width: width,
    child: Card(
      margin: EdgeInsets.zero,
      color: AppColors.blueSoft,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 25,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              caption,
              style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _occupancyCard() {
    final sections = [..._termRawSections]
      ..sort((a, b) => b.currentEnrollment.compareTo(a.currentEnrollment));
    return _panel(
      'Sĩ số lớp học phần',
      _loading
          ? _message('Đang tải sĩ số lớp học phần...')
          : _error
          ? _message('Không tải được sĩ số lớp học phần.', retry: _refresh)
          : !_loaded || _selectedTerm == null
          ? _message('Chọn học kỳ để xem sĩ số lớp.')
          : sections.isEmpty
          ? _message('Học kỳ này chưa có lớp được phân công.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var index = 0; index < sections.length; index++) ...[
                  _occupancyRow(sections[index]),
                  if (index != sections.length - 1) const SizedBox(height: 18),
                ],
              ],
            ),
      key: const ValueKey('lecturer-occupancy-card'),
    );
  }

  Widget _occupancyRow(CourseSectionDto section) {
    final enrollment = section.currentEnrollment;
    final capacity = section.capacity;
    final valid = enrollment >= 0 && capacity > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tooltip(
          message: section.courseName,
          child: Text(
            section.courseName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '${section.sectionCode} · ${valid ? '$enrollment/$capacity' : 'Chưa đủ dữ liệu sĩ số'}',
          style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
        ),
        if (valid) ...[
          const SizedBox(height: 8),
          Semantics(
            label:
                '${section.courseName}: $enrollment trên $capacity lượt sinh viên',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                minHeight: 10,
                value: (enrollment / capacity).clamp(0.0, 1.0),
                backgroundColor: AppColors.blueSoft,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _todayCard() {
    final term = _selectedTerm;
    final today = AcademicTime.calendarDate(_now);
    final meetings = term == null
        ? <LecturerMeeting>[]
        : lecturerMeetingsForWeek(
                term,
                _termSections,
                AcademicTime.mondayOf(_now),
                _now,
              )
              .where((meeting) => DateUtils.isSameDay(meeting.date, today))
              .toList();
    return _panel(
      'Lịch giảng dạy hôm nay',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_loading)
            _message('Đang tải lịch giảng dạy...')
          else if (_error)
            _message('Không tải được lịch giảng dạy.', retry: _refresh)
          else if (!_loaded)
            _message('Chưa kết nối lịch giảng dạy.')
          else if (meetings.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.event_available_outlined,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Hôm nay không có lịch giảng dạy trong học kỳ đã chọn.',
                    ),
                  ),
                ],
              ),
            )
          else
            for (final meeting in meetings)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meeting.entry.courseName,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${meeting.entry.sectionCode} · Tiết ${meeting.slot.startPeriod}–${meeting.slot.endPeriod} · ${meeting.slot.room.isEmpty ? 'Chưa có phòng' : meeting.slot.room}',
                      style: const TextStyle(color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              key: const ValueKey('f18-lecturer-open'),
              onPressed: () => LecturerDashboard.openTimetable(context),
              child: const Text('Xem lịch đầy đủ'),
            ),
          ),
        ],
      ),
      key: const ValueKey('lecturer-today-card'),
    );
  }

  Widget _gradeCard() {
    final sections = _termSections;
    return _panel(
      'Cửa sổ nhập điểm',
      _grades == null
          ? _message('Chưa kết nối trạng thái nhập điểm.')
          : _loading
          ? _message('Đang tải lớp học phần...')
          : _error
          ? _message('Không tải được lớp học phần.', retry: _refresh)
          : !_loaded || _selectedTerm == null
          ? _message('Chọn học kỳ để xem thời hạn nhập điểm.')
          : sections.isEmpty
          ? _message('Học kỳ này chưa có lớp để theo dõi thời hạn nhập điểm.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_windowLoading) const LinearProgressIndicator(),
                for (final section in sections) ...[
                  const SizedBox(height: 10),
                  Text(
                    '${section.courseName} · ${section.sectionCode}',
                    style: const TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (_windows[section.sectionId] case final window?) ...[
                    Text(
                      _windowLabel(window),
                      style: TextStyle(
                        color: window.canEdit
                            ? AppColors.green
                            : AppColors.mutedText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (window.startAt != null)
                      Text('Bắt đầu: ${AcademicTime.dateTime(window.startAt)}'),
                    if (window.endAt != null)
                      Text(
                        'Hạn ban đầu: ${AcademicTime.dateTime(window.endAt)}',
                      ),
                    if (window.state == 'extension' &&
                        window.extensionEndAt != null)
                      Text(
                        'Gia hạn đến: ${AcademicTime.dateTime(window.extensionEndAt)}',
                      ),
                    if ((window.state == 'reopened' ||
                            window.state == 'reopenScheduled') &&
                        window.reopenStartAt != null)
                      Text(
                        'Mở lại từ: ${AcademicTime.dateTime(window.reopenStartAt)}',
                      ),
                    if ((window.state == 'reopened' ||
                            window.state == 'reopenScheduled') &&
                        window.reopenEndAt != null)
                      Text(
                        'Mở lại đến: ${AcademicTime.dateTime(window.reopenEndAt)}',
                      ),
                  ] else if (_windowErrors.contains(section.sectionId))
                    _message(
                      'Không tải được thời hạn của lớp này.',
                      retry: () => unawaited(_loadWindows()),
                    )
                  else
                    const Text(
                      'Đang tải thời hạn...',
                      style: TextStyle(color: AppColors.mutedText),
                    ),
                ],
              ],
            ),
      key: const ValueKey('lecturer-grade-window-card'),
    );
  }

  String _windowLabel(GradeWindowStatus window) => switch (window.state) {
    'open' => 'Đang trong hạn',
    'extension' => 'Đang gia hạn',
    'reopened' => 'Được mở lại',
    'reopenScheduled' => 'Đã lên lịch mở lại',
    'upcoming' => 'Chưa đến hạn',
    'expired' => 'Đã quá hạn',
    'awaitingAdmin' => 'Chờ Admin xử lý',
    'unconfigured' => 'Chưa thiết lập thời hạn',
    'locked' => 'Đã khóa điểm',
    'cancelled' => 'Đã hủy',
    _ => 'Cửa sổ nhập điểm chưa mở',
  };
}
