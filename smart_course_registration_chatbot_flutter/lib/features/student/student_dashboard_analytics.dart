import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../core/theme/app_theme.dart';
import '../../core/time/academic_time.dart';
import '../../core/widgets/dashboard_widgets.dart';
import '../academic_progress/academic_credit_presentation.dart';
import '../academic_progress/academic_progress_repository_scope.dart';
import '../academic_progress/data/academic_progress_repository.dart';
import '../academic_progress/data/academic_progress_session_repository.dart';
import '../auth/data/f01_auth_gateway.dart';
import '../curriculum_lookup/curriculum_lookup_repository_scope.dart';
import '../curriculum_lookup/data/curriculum_lookup_repository.dart';
import '../student_registration/data/student_registration_repository.dart';
import '../student_registration/domain/registration_window_policy.dart';
import '../student_registration/student_registration_repository_scope.dart';
import '../student_timetable/data/student_timetable_repository.dart';
import '../student_timetable/domain/timetable_week.dart';
import '../student_timetable/student_timetable_repository_scope.dart';
import 'student_dashboard_charts.dart';
import 'student_dashboard_grade_policy.dart';

class StudentAnalyticsDashboard extends StatefulWidget {
  const StudentAnalyticsDashboard({
    super.key,
    required this.user,
    this.onSignOut,
    this.now,
  });

  final F01User? user;
  final VoidCallback? onSignOut;
  final DateTime Function()? now;

  @override
  State<StudentAnalyticsDashboard> createState() =>
      _StudentAnalyticsDashboardState();
}

class _StudiedTerm {
  const _StudiedTerm(this.id, this.label, this.startAt);
  final int id;
  final String label;
  final DateTime startAt;
}

class _StudentAnalyticsDashboardState extends State<StudentAnalyticsDashboard> {
  AcademicProgressRepository? _progressSource;
  AcademicProgressSessionRepository? _progressSession;
  bool _ownsProgressSession = false;
  CurriculumLookupRepository? _curriculumSource;
  StudentTimetableRepository? _timetableSource;
  StudentRegistrationRepository? _registrationSource;
  int _generation = 0;
  int? _selectedTermId;

  CurriculumDetails? _curriculum;
  bool _curriculumLoading = false;
  bool _curriculumLoaded = false;
  bool _curriculumError = false;
  List<TimetableMeeting> _todayMeetings = const [];
  bool _timetableLoading = false;
  bool _timetableLoaded = false;
  bool _timetableError = false;
  RegistrationWindowContext? _registration;
  bool _registrationLoading = false;
  bool _registrationLoaded = false;
  bool _registrationError = false;
  int _termAnalyticsGeneration = 0;
  StudentTermAnalyticsDto? _termAnalytics;
  bool _termAnalyticsLoading = false;
  bool _termAnalyticsError = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final progress = AcademicProgressRepositoryScope.maybeOf(context);
    final curriculum = CurriculumLookupRepositoryScope.maybeOf(context);
    final timetable = StudentTimetableRepositoryScope.maybeOf(context);
    final registration = StudentRegistrationRepositoryScope.maybeOf(context);
    if (identical(progress, _progressSource) &&
        identical(curriculum, _curriculumSource) &&
        identical(timetable, _timetableSource) &&
        identical(registration, _registrationSource)) {
      return;
    }
    _progressSession?.removeListener(_onProgressChanged);
    if (_ownsProgressSession) _progressSession?.dispose();
    _progressSource = progress;
    _curriculumSource = curriculum;
    _timetableSource = timetable;
    _registrationSource = registration;
    _ownsProgressSession =
        progress != null && progress is! AcademicProgressSessionRepository;
    _progressSession = progress == null
        ? null
        : progress is AcademicProgressSessionRepository
        ? progress
        : AcademicProgressSessionRepository(progress);
    _progressSession?.addListener(_onProgressChanged);
    _generation++;
    _selectedTermId = null;
    _curriculum = null;
    _curriculumLoaded = false;
    _todayMeetings = const [];
    _timetableLoaded = false;
    _registration = null;
    _registrationLoaded = false;
    _termAnalyticsGeneration++;
    _termAnalytics = null;
    _termAnalyticsLoading = false;
    _termAnalyticsError = false;
    final generation = _generation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && generation == _generation) _refresh(initial: true);
    });
  }

  @override
  void didUpdateWidget(covariant StudentAnalyticsDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user?.accountId != widget.user?.accountId) {
      _generation++;
      _termAnalyticsGeneration++;
      _selectedTermId = null;
      _curriculum = null;
      _curriculumLoaded = false;
      _curriculumError = false;
      _todayMeetings = const [];
      _timetableLoaded = false;
      _timetableError = false;
      _registration = null;
      _registrationLoaded = false;
      _registrationError = false;
      _termAnalytics = null;
      _termAnalyticsLoading = false;
      _termAnalyticsError = false;
      if (_ownsProgressSession) {
        _progressSession?.clear();
      }
      final generation = _generation;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && generation == _generation) _refresh(initial: true);
      });
    }
  }

  void _onProgressChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _generation++;
    _termAnalyticsGeneration++;
    _progressSession?.removeListener(_onProgressChanged);
    if (_ownsProgressSession) _progressSession?.dispose();
    super.dispose();
  }

  void _refresh({bool initial = false}) {
    final generation = ++_generation;
    if (widget.user == null) return;
    final progress = _progressSession;
    if (progress != null) {
      unawaited(
        (initial ? progress.getMyProgress() : progress.refresh()).then(
          (_) {},
          onError: (Object _) {},
        ),
      );
      if (progress.supportsTermAnalytics) {
        unawaited(_loadTermAnalytics(termId: _selectedTermId));
      }
    }
    if (_curriculumSource != null) {
      setState(() {
        _curriculumLoading = true;
        _curriculumError = false;
      });
      unawaited(_loadCurriculum(generation, _curriculumSource!));
    }
    if (_timetableSource != null) {
      setState(() {
        _timetableLoading = true;
        _timetableError = false;
      });
      unawaited(_loadTimetable(generation, _timetableSource!));
    }
    if (_registrationSource != null) {
      setState(() {
        _registrationLoading = true;
        _registrationError = false;
      });
      unawaited(_loadRegistration(generation, _registrationSource!));
    }
  }

  Future<void> _loadCurriculum(
    int generation,
    CurriculumLookupRepository source,
  ) async {
    try {
      final value = await source.getMyCurriculum();
      if (!mounted || generation != _generation) return;
      setState(() {
        _curriculum = value;
        _curriculumLoaded = true;
        _curriculumLoading = false;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _curriculumError = true;
        _curriculumLoading = false;
      });
    }
  }

  Future<void> _loadTimetable(
    int generation,
    StudentTimetableRepository source,
  ) async {
    try {
      final now = widget.now?.call() ?? DateTime.now();
      final today = AcademicTime.calendarDate(now);
      final terms = await source.getTerms();
      final current = terms.where(
        (term) =>
            term.id != null &&
            !today.isBefore(AcademicTime.calendarDate(term.startAt)) &&
            !today.isAfter(AcademicTime.calendarDate(term.endAt)),
      );
      final term = current.isEmpty ? null : current.first;
      final enrollments = term == null
          ? <StudentEnrollmentDto>[]
          : await source.getMyTimetable(term.id!);
      final meetings = term == null
          ? <TimetableMeeting>[]
          : meetingsForWeek(term, enrollments, AcademicTime.mondayOf(now))
                .where((meeting) => DateUtils.isSameDay(meeting.date, today))
                .toList(growable: false);
      if (!mounted || generation != _generation) return;
      setState(() {
        _todayMeetings = meetings;
        _timetableLoaded = true;
        _timetableLoading = false;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _timetableError = true;
        _timetableLoading = false;
      });
    }
  }

  Future<void> _loadRegistration(
    int generation,
    StudentRegistrationRepository source,
  ) async {
    try {
      final context = resolveRegistrationWindowFromContext(
        await source.getRegistrationContext(),
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _registration = context;
        _registrationLoaded = true;
        _registrationLoading = false;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _registrationError = true;
        _registrationLoading = false;
      });
    }
  }

  Future<void> _loadTermAnalytics({int? termId}) async {
    final session = _progressSession;
    if (session == null ||
        !session.supportsTermAnalytics ||
        widget.user == null) {
      return;
    }
    final generation = ++_termAnalyticsGeneration;
    if (mounted) {
      setState(() {
        _termAnalyticsLoading = true;
        _termAnalyticsError = false;
      });
    }
    try {
      final dto = await session.getMyTermAnalytics(termId: termId);
      if (!mounted || generation != _termAnalyticsGeneration) return;
      setState(() {
        _termAnalytics = dto;
        _termAnalyticsLoading = false;
        _termAnalyticsError = false;
        if (termId != null) {
          _selectedTermId = termId;
        } else if (_selectedTermId == null && dto.selectedTermId != null) {
          _selectedTermId = dto.selectedTermId;
        }
      });
    } catch (_) {
      if (!mounted || generation != _termAnalyticsGeneration) return;
      setState(() {
        _termAnalyticsLoading = false;
        _termAnalyticsError = true;
      });
    }
  }

  void _onTermSelected(int? termId) {
    if (termId == _selectedTermId) return;
    setState(() {
      _selectedTermId = termId;
      _termAnalytics = null;
      _termAnalyticsError = false;
    });
    if (termId != null) {
      unawaited(_loadTermAnalytics(termId: termId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return DashboardScaffold(
      header: DashboardHeader(
        role: 'Sinh viên',
        name: user?.displayName ?? 'Chưa cập nhật họ tên',
        subtitle: user?.studentCode == null ? '' : 'MSSV: ${user!.studentCode}',
        avatarIcon: Icons.person_outline_rounded,
        onSignOut: widget.onSignOut,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tổng quan học tập',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('student-dashboard-refresh'),
                tooltip: 'Làm mới dữ liệu',
                onPressed: widget.user == null ? null : _refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _profileCard(user),
          const SizedBox(height: 16),
          _creditCard(),
          const SizedBox(height: 16),
          _resultsCard(),
          const SizedBox(height: 16),
          _scheduleCard(),
          const SizedBox(height: 16),
          _registrationCard(),
        ],
      ),
    );
  }

  Widget _panel(
    String title,
    Widget child, {
    Key? key,
    Color color = Colors.white,
  }) => SizedBox(
    width: double.infinity,
    child: Card(
      key: key,
      color: color,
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

  Widget _profileCard(F01User? user) => _panel(
    'Thông tin sinh viên',
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Chào bạn,',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          user?.displayName ?? 'Chưa cập nhật họ tên',
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          user?.studentCode?.trim().isNotEmpty == true
              ? 'MSSV: ${user!.studentCode!.trim()}'
              : 'Chưa có MSSV',
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        if (_curriculumLoading)
          const Text('Đang tải chương trình đào tạo...')
        else if (_curriculumError)
          const Text('Không tải được chương trình đào tạo.')
        else if (_curriculum != null) ...[
          Text('Chương trình: ${_curriculum!.name}'),
          Text('Mã ngành: ${_curriculum!.majorCode}'),
        ] else
          Text(
            _curriculumLoaded
                ? 'Chưa có chương trình đào tạo được gán.'
                : 'Chưa có dữ liệu chương trình đào tạo.',
          ),
        const SizedBox(height: 7),
        const Text(
          'Trạng thái học tập: Chưa có dữ liệu chính thức',
          style: TextStyle(color: AppColors.mutedText, fontSize: 11),
        ),
      ],
    ),
    key: const ValueKey('student-profile-card'),
    color: AppColors.blueSoft,
  );

  Widget _creditCard() {
    final session = _progressSession;
    final data = session?.snapshot;
    final ratio = data?.completionRatio;
    return _panel(
      'Tiến độ tích lũy tín chỉ',
      session == null
          ? const Text('Chưa kết nối dữ liệu học vụ.')
          : session.loading || !session.hasLoaded
          ? const Center(child: CircularProgressIndicator())
          : session.error != null
          ? const Text('Không tải được tiến độ tín chỉ. Hãy thử làm mới.')
          : data == null
          ? const Text('Chưa có dữ liệu tiến độ học tập.')
          : ratio == null
          ? Text(data.creditExplanation)
          : Column(
              children: [
                Center(child: CreditDonut(ratio: ratio)),
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 14,
                  runSpacing: 12,
                  children: [
                    _creditMetric(
                      'Đã tích lũy',
                      data.confirmedEarnedCredits!,
                      AppColors.primary,
                    ),
                    if (data.confirmedRemainingCredits != null)
                      _creditMetric(
                        'Còn thiếu',
                        data.confirmedRemainingCredits!,
                        AppColors.mutedText,
                      ),
                    _creditMetric(
                      'Tổng CTĐT',
                      data.confirmedTotalCredits!,
                      AppColors.text,
                    ),
                  ],
                ),
              ],
            ),
      key: const ValueKey('student-credit-card'),
    );
  }

  Widget _creditMetric(String label, double value, Color color) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        '${formatCredits(value)} TC',
        style: TextStyle(color: color, fontWeight: FontWeight.w800),
      ),
      Text(
        label,
        style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
      ),
    ],
  );

  Widget _gpaSummary(
    AcademicProgressDetails data, {
    required bool hasPublishedInTerm,
  }) {
    final available =
        data.gpaStatus == 'AVAILABLE' &&
        data.gpa != null &&
        data.gpa!.isFinite &&
        data.gpa! >= 0 &&
        data.gpa! <= 10;
    final hasGpa4 =
        available &&
        data.gpa4 != null &&
        data.gpa4!.isFinite &&
        data.gpa4! >= 0 &&
        data.gpa4! <= 4;
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        Container(
          key: const ValueKey('student-gpa-card'),
          constraints: const BoxConstraints(minWidth: 130),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.blueSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'GPA tích lũy',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                available ? data.gpa!.toStringAsFixed(2) : '—',
                key: const ValueKey('student-gpa-value'),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                available
                    ? (hasGpa4
                          ? 'Thang 10 · Thang 4: ${data.gpa4!.toStringAsFixed(2)}'
                          : 'Thang 10 · Đã công bố')
                    : data.gpaStatus == 'POLICY_PENDING'
                    ? 'Đang chờ quy tắc học vụ'
                    : 'Chưa có dữ liệu công bố',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
        Container(
          key: const ValueKey('student-term-gpa-card'),
          constraints: const BoxConstraints(minWidth: 130),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'GPA học kỳ',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _termAnalyticsLoading ? '...' : '—',
                key: const ValueKey('student-term-gpa-value'),
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                _termAnalyticsLoading
                    ? 'Đang tải dữ liệu học kỳ...'
                    : _termAnalyticsError
                    ? 'Không tải được dữ liệu học kỳ'
                    : !hasPublishedInTerm
                    ? 'Chưa có điểm công bố trong học kỳ'
                    : 'Chưa có dữ liệu GPA học kỳ từ máy chủ',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _resultsCard() {
    final session = _progressSession;
    final data = session?.snapshot;
    if (session == null ||
        session.loading ||
        !session.hasLoaded ||
        session.error != null ||
        data == null) {
      return _panel(
        'Kết quả học tập theo học kỳ',
        Text(
          session == null
              ? 'Chưa kết nối dữ liệu học vụ.'
              : session.error != null
              ? 'Không tải được kết quả học tập.'
              : data == null && session.hasLoaded
              ? 'Chưa có kết quả học tập.'
              : 'Đang tải kết quả học tập...',
        ),
        key: const ValueKey('student-results-card'),
      );
    }
    final terms = <int, _StudiedTerm>{};
    for (final course in data.courses) {
      for (final attempt in course.attempts) {
        if (!isVisibleStudentAttempt(attempt)) continue;
        terms[attempt.termId] = _StudiedTerm(
          attempt.termId,
          '${attempt.academicYear} · ${attempt.termName}',
          attempt.termStartAt,
        );
      }
    }
    final ordered = terms.values.toList()
      ..sort((a, b) => b.startAt.compareTo(a.startAt));
    final selected = terms.containsKey(_selectedTermId)
        ? _selectedTermId
        : ordered.isEmpty
        ? null
        : ordered.first.id;
    final analyticsByEnrollment = <int, StudentTermResultDto>{
      if (_termAnalytics != null && _termAnalytics!.selectedTermId == selected)
        for (final result in _termAnalytics!.results)
          result.enrollmentId: result,
    };
    final scores = <CourseScoreComparison>[
      for (final course in data.courses)
        for (final attempt in course.attempts)
          if (attempt.termId == selected && isVisibleStudentAttempt(attempt))
            CourseScoreComparison(
              enrollmentId: attempt.enrollmentId,
              courseName: course.name,
              sectionCode: attempt.sectionCode,
              gradeStatus: attempt.gradeStatus,
              statusLabel: studentAttemptStatusLabel(attempt),
              personalScore: attempt.totalScore,
              classAverageScore: analyticsByEnrollment[attempt.enrollmentId]
                  ?.classAverageScore,
              validGradedCount:
                  analyticsByEnrollment[attempt.enrollmentId]?.validGradedCount,
              comparisonStatus:
                  analyticsByEnrollment[attempt.enrollmentId]?.comparisonStatus,
              processScore: attempt.processScore,
              finalExamScore: attempt.finalExamScore,
            ),
    ];
    final hasPublishedInTerm = scores.any(
      (item) => item.gradeStatus == 'PUBLISHED',
    );
    return _panel(
      'Kết quả học tập theo học kỳ',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _gpaSummary(data, hasPublishedInTerm: hasPublishedInTerm),
          const SizedBox(height: 16),
          if (ordered.isEmpty)
            const Text('Chưa có lần học nào có điểm được phép xem.')
          else ...[
            DropdownButtonFormField<int>(
              key: const ValueKey('student-term-selector'),
              initialValue: selected,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Học kỳ',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final term in ordered)
                  DropdownMenuItem(value: term.id, child: Text(term.label)),
              ],
              onChanged: _onTermSelected,
            ),
            if (_termAnalyticsLoading) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(
                key: ValueKey('student-term-analytics-loading'),
              ),
            ] else if (_termAnalyticsError) ...[
              const SizedBox(height: 10),
              Row(
                key: const ValueKey('student-term-analytics-error'),
                children: [
                  const Expanded(
                    child: Text(
                      'Không tải được điểm trung bình lớp của học kỳ này.',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('student-term-analytics-retry'),
                    onPressed: () =>
                        unawaited(_loadTermAnalytics(termId: selected)),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            CourseComparisonChart(
              items: scores,
              onSelected: _showScoreDetails,
            ),
          ],
        ],
      ),
      key: const ValueKey('student-results-card'),
    );
  }

  void _showScoreDetails(CourseScoreComparison item) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.courseName,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text('Lớp ${item.sectionCode}'),
              Text(item.statusLabel ?? 'Chưa xác định trạng thái điểm'),
              const SizedBox(height: 8),
              Text('Quá trình: ${_scoreText(item.processScore)}'),
              Text('Cuối kỳ: ${_scoreText(item.finalExamScore)}'),
              Text('Tổng kết: ${_scoreText(item.personalScore)}'),
              Text(_classAverageText(item)),
            ],
          ),
        ),
      ),
    );
  }

  String _classAverageText(CourseScoreComparison item) {
    if (item.classAverageScore != null) {
      final count = item.validGradedCount;
      final suffix = count != null && count > 0 ? ' ($count SV)' : '';
      return 'Trung bình lớp: ${_scoreText(item.classAverageScore)}$suffix';
    }
    return switch (item.comparisonStatus) {
      'PERSONAL_NOT_PUBLISHED' => 'Trung bình lớp: Điểm cá nhân chưa công bố',
      'INSUFFICIENT_DATA' =>
        'Trung bình lớp: Chưa đủ dữ liệu lớp (cần tối thiểu 5 SV đã công bố điểm)',
      'NOT_PUBLISHED' => 'Trung bình lớp: Lớp chưa công bố điểm',
      'NO_SCORE' => 'Trung bình lớp: Chưa có điểm tổng kết',
      _ => 'Trung bình lớp: Đang chờ dữ liệu chính thức',
    };
  }

  String _scoreText(double? score) =>
      score == null ? 'Chưa có' : '${formatCredits(score)}/10';

  Widget _scheduleCard() => _panel(
    'Lịch học hôm nay',
    _timetableLoading
        ? const Center(child: CircularProgressIndicator())
        : _timetableError
        ? const Text('Không tải được lịch học hôm nay.')
        : !_timetableLoaded
        ? const Text('Chưa kết nối dữ liệu thời khóa biểu.')
        : _todayMeetings.isEmpty
        ? Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.event_available_outlined, color: AppColors.primary),
                SizedBox(width: 12),
                Expanded(child: Text('Hôm nay không có lịch học.')),
              ],
            ),
          )
        : Column(
            children: [
              for (final meeting in _todayMeetings) ...[
                _meetingTile(meeting),
                if (meeting != _todayMeetings.last)
                  const Divider(color: AppColors.border),
              ],
            ],
          ),
    key: const ValueKey('student-today-card'),
  );

  Widget _meetingTile(TimetableMeeting meeting) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 54,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.blueSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '${meeting.slot.startPeriod}–${meeting.slot.endPeriod}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              meeting.section.courseName,
              style: const TextStyle(
                color: AppColors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Tiết ${meeting.slot.startPeriod}–${meeting.slot.endPeriod} · Phòng ${meeting.slot.room}',
            ),
            Text('Lớp ${meeting.section.sectionCode}'),
            if (meeting.lecturerName != null)
              Text('Giảng viên: ${meeting.lecturerName}'),
            Text(
              _sectionStatus(meeting.section.status),
              style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
            ),
          ],
        ),
      ),
    ],
  );

  String _sectionStatus(String status) => switch (status) {
    'OPEN' => 'Đang mở',
    'CLOSED' => 'Đã đóng ĐK',
    'IN_PROGRESS' => 'Đang học',
    'COMPLETED' => 'Đã học xong',
    _ => status,
  };

  Widget _registrationCard() {
    final registration = _registration;
    return _panel(
      'Trạng thái đăng ký học phần',
      _registrationLoading
          ? const Center(child: CircularProgressIndicator())
          : _registrationError
          ? const Text('Không tải được trạng thái đăng ký.')
          : !_registrationLoaded || registration == null
          ? const Text('Chưa kết nối dữ liệu đăng ký.')
          : registration.status == RegistrationWindowStatus.multipleOpenTerms
          ? const Text(
              'Có nhiều học kỳ cùng mở đăng ký. Vui lòng liên hệ nhà trường.',
            )
          : registration.status == RegistrationWindowStatus.closed
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hiện không có đợt đăng ký đang mở.',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Theo dõi thông báo học vụ để biết thời gian đăng ký tiếp theo.',
                  style: TextStyle(color: AppColors.mutedText, fontSize: 11),
                ),
                const SizedBox(height: 8),
                Text(
                  'Theo giờ máy chủ: ${AcademicTime.dateTime(registration.serverTime)}',
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  registration.status == RegistrationWindowStatus.notYetOpen
                      ? 'Chưa đến giờ đăng ký của bạn (đợt ${registration.roundNumber})'
                      : 'Đang mở đăng ký đợt ${registration.roundNumber}',
                  key: const ValueKey('student-registration-open'),
                  style: const TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${registration.term!.academicYear} · ${registration.term!.termName}',
                  style: const TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Thời gian của bạn: ${AcademicTime.dateTime(registration.windowStartAt)} – '
                  '${AcademicTime.dateTime(registration.windowEndAt)}',
                ),
                if (registration.term!.round1SeniorStartAt != null)
                  Text(
                    'Đợt 1: ${AcademicTime.dateTime(registration.term!.round1SeniorStartAt)} – '
                    '${AcademicTime.dateTime(registration.term!.round1EndAt)}',
                  ),
                if (registration.term!.round2SeniorStartAt != null)
                  Text(
                    'Đợt 2: ${AcademicTime.dateTime(registration.term!.round2SeniorStartAt)} – '
                    '${AcademicTime.dateTime(registration.term!.round2EndAt)}',
                  ),
                Text(
                  'Theo giờ máy chủ: ${AcademicTime.dateTime(registration.serverTime)}',
                ),
              ],
            ),
      key: const ValueKey('student-registration-card'),
    );
  }
}
