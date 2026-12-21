import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../../core/navigation/app_screen.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/data/f01_auth_gateway.dart';
import '../../../auth/f01_auth_scope.dart';
import '../../section_management/data/section_management_repository.dart';
import '../../section_management/data/section_management_repository_scope.dart';
import '../../section_management/domain/admin_course_section.dart';
import '../../section_management/presentation/section_batch_form_screen.dart';
import '../../section_management/presentation/section_form_screen.dart';
import '../../section_management/presentation/section_management_screen.dart';
import '../data/auto_assignment_repository.dart';
import '../data/term_management_repository.dart';
import '../domain/admin_academic_term.dart';
import '../domain/admin_term_course.dart';
import 'term_auto_assignment_step_view.dart';
import 'term_courses_step_view.dart';
import 'term_error_message.dart';
import 'term_form_screen.dart';
import 'term_section_plan_view.dart';
import 'term_ui.dart';
import 'term_wide_auto_assignment_view.dart';

class TermDetailScreen extends StatefulWidget {
  const TermDetailScreen({
    super.key,
    required this.repository,
    required this.termId,
    this.sectionRepository,
    this.autoAssignmentRepository,
    this.initialStep = 0,
    this.nowProvider,
  });

  final TermManagementRepository repository;
  final int termId;
  final SectionManagementRepository? sectionRepository;
  final AutoAssignmentRepository? autoAssignmentRepository;
  final int initialStep;
  final DateTime Function()? nowProvider;

  @override
  State<TermDetailScreen> createState() => _TermDetailScreenState();
}

class _TermDetailScreenState extends State<TermDetailScreen> {
  AdminAcademicTerm? _term;
  String? _error;
  bool _loading = true;
  bool _changed = false;
  int _request = 0;

  late int _step;
  late final Set<int> _mountedSteps;

  List<AdminTermCourse> _termCourses = const [];
  TermOfferingSuggestionDto? _offeringSuggestion;
  bool _termCoursesLoaded = false;
  int? _sectionTotal;
  int? _focusedCourseId;
  int _coursesReloadToken = 0;
  int _sectionsReloadToken = 0;
  int _step3Mode = 0; // 0 = Danh sách lớp HP, 1 = Lập kế hoạch mở lớp
  bool _step3PlanMounted = false;
  int _autoAssignMode = 0; // 0 = Cả học kỳ (mặc định), 1 = Từng môn
  bool _singleCourseModeMounted = false;
  int _assignmentRevision = 0;

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(0, 3);
    _mountedSteps = {0, 1, _step};
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _request++;
    super.dispose();
  }

  DateTime get _now => (widget.nowProvider ?? DateTime.now)();

  SectionManagementRepository? get _sectionRepo =>
      widget.sectionRepository ??
      SectionManagementRepositoryScope.maybeOf(context);

  AutoAssignmentRepository? get _autoAssignmentRepo =>
      widget.autoAssignmentRepository ?? AutoAssignmentScope.maybeOf(context);

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final term = await widget.repository.getTermDetails(widget.termId);
      if (!mounted || request != _request) return;
      setState(() {
        _term = term;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = termErrorMessage(error);
        _loading = false;
      });
    }
  }

  Future<void> _reloadTermSilently() async {
    final request = ++_request;
    try {
      final term = await widget.repository.getTermDetails(widget.termId);
      if (!mounted || request != _request) return;
      setState(() {
        _term = term;
        _changed = true;
      });
    } catch (_) {
      // Giữ nguyên dữ liệu hiện tại nếu không tải lại được chi tiết học kỳ.
    }
  }

  Future<void> _edit() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings: AppScreen.termEdit.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: TermFormScreen(
            repository: widget.repository,
            termId: widget.termId,
          ),
        ),
      ),
    );
    if (changed == true && mounted) {
      _changed = true;
      setState(() {
        _coursesReloadToken++;
        _assignmentRevision++;
      });
      await _load();
    }
  }

  void _selectStep(int index) {
    if (_step == index) return;
    setState(() {
      _step = index;
      _mountedSteps.add(index);
    });
  }

  Future<void> _createSectionForCourse(AdminTermCourse course) async {
    final sectionRepo = _sectionRepo;
    if (sectionRepo == null) return;
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings: AppScreen.sectionCreate.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: SectionFormScreen(
            repository: sectionRepo,
            initialTermId: widget.termId,
            initialCourseId: course.courseId,
          ),
        ),
      ),
    );
    if (changed == true && mounted) {
      setState(() {
        _focusedCourseId = course.courseId;
        _coursesReloadToken++;
        _sectionsReloadToken++;
        _assignmentRevision++;
        _step = 2;
        _mountedSteps.add(2);
      });
    }
  }

  Future<void> _createBatchForCourse(AdminTermCourse course) async {
    final sectionRepo = _sectionRepo;
    if (sectionRepo == null) return;
    final created = await Navigator.of(context).push<List<AdminCourseSection>>(
      MaterialPageRoute(
        settings: AppScreen.sectionBatchCreate.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: SectionBatchFormScreen(
            repository: sectionRepo,
            initialTermId: widget.termId,
            initialCourseId: course.courseId,
          ),
        ),
      ),
    );
    if (created != null && created.isNotEmpty && mounted) {
      setState(() {
        _focusedCourseId = course.courseId;
        _coursesReloadToken++;
        _sectionsReloadToken++;
        _assignmentRevision++;
        _step = 2;
        _mountedSteps.add(2);
      });
    }
  }

  bool _hasCompleteSchedule(AdminAcademicTerm term) =>
      term.phase1StartAt != null &&
      term.phase1EndAt != null &&
      term.phase2StartAt != null &&
      term.phase2EndAt != null &&
      term.round1SeniorStartAt != null &&
      term.round1JuniorStartAt != null &&
      term.round1EndAt != null &&
      term.round2SeniorStartAt != null &&
      term.round2JuniorStartAt != null &&
      term.round2EndAt != null;

  String _step4Badge(AdminAcademicTerm term) {
    if (term.autoAssignmentConfirmedAt != null) return 'Xong';
    final deadline = term.round1SeniorStartAt;
    if (deadline != null && !_now.isBefore(deadline)) return 'Đã quá hạn';
    return 'Chưa hoàn thành';
  }

  List<AdminSectionCourseOption> get _sectionCourseOptions => _termCourses
      .map(
        (c) => AdminSectionCourseOption(
          id: c.courseId,
          code: c.code,
          name: c.name,
          credits: c.credits,
          isActive: c.isActive,
          canOpenOnline: c.canOpenOnline,
        ),
      )
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final term = _term;
    return AppScaffold(
      leaveResult: () => _changed,
      backgroundColor: TermUi.background,
      body: SafeArea(
        child: Column(
          children: [
            TermUi.header(context, 'Chi tiết học kỳ'),
            if (_loading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _changed
                              ? 'Đã lưu thay đổi nhưng không tải lại được chi tiết. $_error'
                              : _error!,
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: _load,
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (term != null) ...[
              _buildStepBar(term),
              Expanded(
                child: IndexedStack(
                  index: _step,
                  children: [
                    _buildStep1Info(term),
                    _buildStep2Courses(),
                    _buildStep3Sections(),
                    _buildStep4AutoAssignment(term),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStepBar(AdminAcademicTerm term) {
    final step1Done = _hasCompleteSchedule(term);
    final step2Badge = _termCoursesLoaded
        ? (_termCourses.isEmpty ? 'Chưa chọn' : '${_termCourses.length} môn')
        : 'Môn mở';
    final step3Badge = _sectionTotal == null ? 'Lớp HP' : '$_sectionTotal lớp';
    final step4Badge = _step4Badge(term);

    final steps = [
      (0, '1. Thông tin', step1Done ? 'Đủ mốc' : 'Chưa đủ', step1Done),
      (
        1,
        '2. Môn mở',
        step2Badge,
        _termCoursesLoaded && _termCourses.isNotEmpty,
      ),
      (2, '3. Lớp HP', step3Badge, (_sectionTotal ?? 0) > 0),
      (3, '4. Phân lớp', step4Badge, term.autoAssignmentConfirmedAt != null),
    ];

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: TermUi.outline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${term.termName} · ${term.academicYear}',
                    key: const ValueKey('f10-workspace-term-banner'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: TermUi.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TermUi.statusPill(term.status),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Row(
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  _stepTabChip(
                    index: steps[i].$1,
                    title: steps[i].$2,
                    subtitle: steps[i].$3,
                    done: steps[i].$4,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepTabChip({
    required int index,
    required String title,
    required String subtitle,
    required bool done,
  }) {
    final active = _step == index;
    final bg = active
        ? TermUi.navy
        : (done ? const Color(0xFFE0F6EB) : const Color(0xFFF3F6FA));
    final fg = active
        ? Colors.white
        : (done ? const Color(0xFF087B52) : TermUi.ink);
    final subFg = active
        ? Colors.white.withValues(alpha: 0.85)
        : (done ? const Color(0xFF087B52) : TermUi.secondary);

    return InkWell(
      key: ValueKey('f10-step-tab-$index'),
      onTap: () => _selectStep(index),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active
                ? TermUi.navy
                : (done ? const Color(0xFF9AD9BA) : TermUi.outline),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: subFg,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1Info(AdminAcademicTerm term) {
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TermUi.accentCard(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              term.termName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TermUi.statusPill(term.status),
                        ],
                      ),
                      Text(
                        'Năm học ${term.academicYear}',
                        style: const TextStyle(
                          color: TermUi.secondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _row('Ngày bắt đầu', TermTime.date(term.startAt)),
                      _row('Ngày kết thúc', TermTime.date(term.endAt)),
                      _row(
                        'Tín chỉ tối đa',
                        '${TermUi.credits(term.maxCreditsPerTerm)} tín chỉ',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                _heading(
                  'Kế hoạch giảng dạy',
                  'Hai đợt trong cùng một học kỳ',
                ),
                const SizedBox(height: 12),
                _phase('Đợt 1', term.phase1StartAt, term.phase1EndAt),
                const SizedBox(height: 9),
                _phase('Đợt 2', term.phase2StartAt, term.phase2EndAt),
                const SizedBox(height: 22),
                _heading('Mốc đăng ký học phần', null),
                const SizedBox(height: 12),
                TermUi.card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Đợt đăng ký 1'),
                      _window(
                        'Năm 3 trở lên',
                        term.round1SeniorStartAt,
                        term.round1EndAt,
                      ),
                      _window(
                        'Năm 1–2',
                        term.round1JuniorStartAt,
                        term.round1EndAt,
                      ),
                      const Divider(height: 22),
                      const Text('Đợt đăng ký 2'),
                      _window(
                        'Năm 3 trở lên',
                        term.round2SeniorStartAt,
                        term.round2EndAt,
                      ),
                      _window(
                        'Năm 1–2',
                        term.round2JuniorStartAt,
                        term.round2EndAt,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6EFFD),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Lưu ý\nLớp học phần được phân theo đợt 1 hoặc đợt 2.',
                    style: TextStyle(fontSize: 11, color: TermUi.navy),
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          color: Colors.white,
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _edit,
              style: FilledButton.styleFrom(backgroundColor: TermUi.navy),
              child: const Text('Chỉnh sửa học kỳ'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2Courses() {
    final hasSectionRepo = _sectionRepo != null;
    return TermCoursesStepView(
      repository: widget.repository,
      termId: widget.termId,
      reloadToken: _coursesReloadToken,
      onCoursesUpdated: (courses) {
        if (!mounted) return;
        final prevIds = _termCourses.map((c) => c.courseId).toSet();
        final nextIds = courses.map((c) => c.courseId).toSet();
        final changed =
            _termCoursesLoaded &&
            (prevIds.length != nextIds.length || !prevIds.containsAll(nextIds));
        setState(() {
          _termCourses = courses;
          _termCoursesLoaded = true;
          if (changed) {
            _assignmentRevision++;
          }
          if (_focusedCourseId != null &&
              !courses.any((c) => c.courseId == _focusedCourseId)) {
            _focusedCourseId = null;
          }
        });
      },
      onSuggestionLoaded: (suggestion) {
        if (!mounted) return;
        setState(() => _offeringSuggestion = suggestion);
      },
      onCreateSectionForCourse: hasSectionRepo ? _createSectionForCourse : null,
      onCreateBatchForCourse: hasSectionRepo ? _createBatchForCourse : null,
    );
  }

  Widget _buildStep3Sections() {
    if (!_mountedSteps.contains(2)) {
      return const SizedBox.shrink();
    }
    final sectionRepo = _sectionRepo;
    if (sectionRepo == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Chức năng quản lý lớp học phần chưa được cấu hình.',
            textAlign: TextAlign.center,
            style: TextStyle(color: TermUi.secondary),
          ),
        ),
      );
    }
    final sectionsList = SectionManagementScreen(
      repository: sectionRepo,
      termId: widget.termId,
      courseId: _focusedCourseId,
      embedded: true,
      availableCourses: _sectionCourseOptions,
      reloadToken: _sectionsReloadToken,
      onTotalChanged: (total) {
        if (!mounted || _sectionTotal == total) return;
        setState(() => _sectionTotal = total);
      },
      onSectionsChanged: () {
        if (!mounted) return;
        setState(() {
          _changed = true;
          _assignmentRevision++;
          _coursesReloadToken++;
        });
      },
    );

    final Object repoObj = sectionRepo;
    final planningRepo =
        repoObj is TermSectionPlanningRepository &&
            repoObj.supportsTermSectionPlanning
        ? repoObj
        : null;
    if (planningRepo == null) {
      return sectionsList;
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: TermUi.outline)),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                key: const ValueKey('f10-step3-mode-list'),
                label: const Text(
                  'Danh sách lớp học phần',
                  style: TextStyle(fontSize: 12),
                ),
                selected: _step3Mode == 0,
                onSelected: (_) => setState(() => _step3Mode = 0),
              ),
              ChoiceChip(
                key: const ValueKey('f10-step3-mode-plan'),
                label: const Text(
                  'Lập kế hoạch mở lớp',
                  style: TextStyle(fontSize: 12),
                ),
                selected: _step3Mode == 1,
                onSelected: (_) => setState(() {
                  _step3Mode = 1;
                  _step3PlanMounted = true;
                }),
              ),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _step3Mode,
            children: [
              sectionsList,
              if (_step3PlanMounted)
                TermSectionPlanView(
                  termId: widget.termId,
                  termCourses: _termCourses,
                  sectionRepository: sectionRepo,
                  planningRepository: planningRepo,
                  suggestion: _offeringSuggestion,
                  invalidationToken: _assignmentRevision,
                  onSectionsCreated: (_) {
                    if (!mounted) return;
                    setState(() {
                      _changed = true;
                      _sectionsReloadToken++;
                      _assignmentRevision++;
                      _coursesReloadToken++;
                    });
                  },
                  onSwitchToSectionsList: () {
                    if (!mounted) return;
                    setState(() => _step3Mode = 0);
                  },
                )
              else
                const SizedBox.shrink(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep4AutoAssignment(AdminAcademicTerm term) {
    if (!_mountedSteps.contains(3)) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: TermUi.outline)),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                key: const ValueKey('f10-aa-mode-term'),
                label: const Text(
                  'Phân lớp cả học kỳ',
                  style: TextStyle(fontSize: 12),
                ),
                selected: _autoAssignMode == 0,
                onSelected: (_) => setState(() => _autoAssignMode = 0),
              ),
              ChoiceChip(
                key: const ValueKey('f10-aa-mode-course'),
                label: const Text(
                  'Phân lớp từng môn',
                  style: TextStyle(fontSize: 12),
                ),
                selected: _autoAssignMode == 1,
                onSelected: (_) => setState(() {
                  _autoAssignMode = 1;
                  _singleCourseModeMounted = true;
                }),
              ),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _autoAssignMode,
            children: [
              TermWideAutoAssignmentView(
                term: term,
                repository: _autoAssignmentRepo,
                nowProvider: widget.nowProvider,
                invalidationToken: _assignmentRevision,
                onTermConfirmed: _reloadTermSilently,
                onJumpToSections: _sectionRepo == null
                    ? null
                    : (courseId) {
                        setState(() {
                          _focusedCourseId = courseId;
                          _step = 2;
                          _mountedSteps.add(2);
                        });
                      },
              ),
              if (_singleCourseModeMounted)
                TermAutoAssignmentStepView(
                  term: term,
                  termCourses: _termCourses,
                  revision: _assignmentRevision,
                  repository: _autoAssignmentRepo,
                  nowProvider: widget.nowProvider,
                  onJumpToSections: _sectionRepo == null
                      ? null
                      : (courseId) {
                          setState(() {
                            _focusedCourseId = courseId;
                            _step = 2;
                            _mountedSteps.add(2);
                          });
                        },
                )
              else
                const SizedBox.shrink(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String label, String value) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: TermUi.secondary, fontSize: 11),
              ),
            ),
            Text(
              value,
              style: const TextStyle(color: TermUi.ink, fontSize: 12),
            ),
          ],
        ),
      ),
      const Divider(height: 13, color: TermUi.outline),
    ],
  );

  Widget _window(String title, DateTime? start, DateTime? end) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFE6EFFD),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.calendar_month_outlined,
          size: 17,
          color: TermUi.navy,
        ),
      ),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: TermUi.ink,
                fontSize: 12,
              ),
            ),
            Text(
              '${TermTime.dateTime(start)} – ${TermTime.dateTime(end)}',
              style: const TextStyle(color: TermUi.secondary, fontSize: 12),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _heading(String title, String? subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: TermUi.ink,
        ),
      ),
      if (subtitle != null)
        Text(
          subtitle,
          style: const TextStyle(fontSize: 11, color: TermUi.secondary),
        ),
    ],
  );

  Widget _phase(String name, DateTime? start, DateTime? end) => TermUi.card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE6EFFD),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            name,
            style: const TextStyle(
              fontSize: 10,
              color: TermUi.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          start == null || end == null
              ? 'Chưa cấu hình'
              : '${TermTime.date(start)} – ${TermTime.date(end)}',
          style: const TextStyle(fontSize: 13, color: TermUi.ink),
        ),
      ],
    ),
  );
}
