import 'dart:async';

import '../../core/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_app_header.dart';
import '../../core/widgets/dashboard_widgets.dart';
import '../curriculum_lookup/curriculum_lookup_repository_scope.dart';
import '../curriculum_lookup/data/curriculum_lookup_repository.dart';
import '../student_registration/data/student_registration_repository.dart';
import '../student_registration/presentation/registration_controller.dart';
import '../student_registration/student_registration_repository_scope.dart';
import 'data/course_lookup_repository.dart';
import 'course_registration_period.dart';
import 'course_section_catalog.dart';
import 'course_section_widgets.dart';

/// F03 — Tra cứu học phần. Bám bố cục SVG 390x844, tối ưu màn hình điện thoại.
/// Mọi dữ liệu học vụ trong bản mẫu chưa được xác minh và không phải dữ liệu API.
class CourseLookupScreen extends StatefulWidget {
  const CourseLookupScreen({
    super.key,
    this.studentName = 'Sinh viên demo',
    this.studentCode = 'SV001',
    this.program = 'Công nghệ phần mềm',
    this.repository,
    this.curriculumRepository,
    this.isLiveData = false,
    this.elapsed,
    this.requestTimeout = const Duration(seconds: 20),
  });

  final String studentName;
  final String studentCode;
  final String program;
  final CourseLookupRepository? repository;
  final CurriculumLookupRepository? curriculumRepository;

  /// True khi repository lấy dữ liệu từ Serverpod, không hiển thị mock như thật.
  final bool isLiveData;

  /// Đồng hồ monotonic có thể thay thế trong test để kiểm tra ranh giới cửa sổ đăng ký.
  final Duration Function()? elapsed;
  final Duration requestTimeout;

  @override
  State<CourseLookupScreen> createState() => _CourseLookupScreenState();
}

class _CourseLookupScreenState extends State<CourseLookupScreen>
    with WidgetsBindingObserver {
  late final TextEditingController _searchController;
  late CourseLookupRepository _repository;
  CurriculumLookupRepository? _curriculumRepository;
  StudentRegistrationRepository? _registrationRepository;
  RegistrationController? _registrationController;
  CurriculumDetails? _curriculum;
  bool _curriculumLoading = false;
  Object? _curriculumError;
  int _curriculumRequestId = 0;
  int _reloadTicket = 0;
  bool _dependenciesReady = false;
  late bool _studentSectionsMode;
  late final Duration Function() _defaultElapsed;
  final ValueNotifier<int> _windowStateNotifier = ValueNotifier<int>(0);
  Timer? _debounce;
  Timer? _registrationExpiry;
  CourseLookupFilter _filter = CourseLookupFilter.all;
  String? _groupCode;
  List<CourseInfo> _courses = const [];
  String? _expandedCode;
  String? _error;
  bool _loading = true;
  int _requestId = 0;
  Future<CourseInfo>? _detailFuture;
  RegistrationWindowContext _window = const RegistrationWindowContext(
    status: RegistrationWindowStatus.closed,
  );
  Duration? _windowDeadlineElapsed;
  (int, DateTime)? _zeroRemainingGuardKey;
  AcademicTerm? get _currentTerm => _window.term;
  String? _registrationMessage;
  List<CourseSectionDto> _sections = const [];
  bool _termsLoading = false;
  bool _sectionsLoading = false;
  Object? _termsError;
  Object? _sectionsError;
  int _termRequestId = 0;
  int _sectionRequestId = 0;
  Duration Function() get _elapsed => widget.elapsed ?? _defaultElapsed;
  bool get _usesCurriculum =>
      _studentSectionsMode && _curriculumRepository != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _defaultElapsed = RegistrationWindowTiming.createMonotonicElapsed();
    _repository = widget.repository ?? const DemoCourseLookupRepository();
    _curriculumRepository = widget.curriculumRepository;
    _studentSectionsMode =
        widget.isLiveData && _repository is CourseSectionLookupRepository;
    _searchController = TextEditingController(
      text: _studentSectionsMode ? '' : 'Lập trình',
    );
    _termsLoading = _studentSectionsMode;
    _scheduleLoad();
  }

  void _scheduleLoad() {
    final ticket = ++_reloadTicket;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ticket != _reloadTicket) return;
      if (_studentSectionsMode) {
        _loadRegistrationContext();
      } else {
        _loadCourses();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next =
        widget.curriculumRepository ??
        CurriculumLookupRepositoryScope.maybeOf(context);
    if (_dependenciesReady && !identical(next, _curriculumRepository)) {
      _curriculumRepository = next;
      _invalidateStudentData();
      if (_studentSectionsMode) _scheduleLoad();
    } else {
      _curriculumRepository = next;
    }
    _syncRegistrationController();
    _dependenciesReady = true;
  }

  void _syncRegistrationController() {
    final next = widget.isLiveData
        ? StudentRegistrationRepositoryScope.maybeOf(context)
        : null;
    if (identical(next, _registrationRepository)) return;
    _registrationController?.dispose();
    _registrationRepository = next;
    _registrationController = next == null
        ? null
        : RegistrationController(
            next,
            requestTimeout: widget.requestTimeout,
            elapsed: _elapsed,
          );
  }

  void _invalidateStudentData() {
    ++_requestId;
    ++_termRequestId;
    ++_sectionRequestId;
    ++_curriculumRequestId;
    _registrationExpiry?.cancel();
    _debounce?.cancel();
    _sections = const [];
    _courses = const [];
    _window = const RegistrationWindowContext(
      status: RegistrationWindowStatus.closed,
    );
    _windowDeadlineElapsed = null;
    _registrationMessage = null;
    _termsLoading = _studentSectionsMode;
    _termsError = null;
    _sectionsLoading = false;
    _sectionsError = null;
    _curriculum = null;
    _curriculumError = null;
    _curriculumLoading = false;
    _filter = CourseLookupFilter.all;
    _groupCode = null;
    _searchController.clear();
    _expandedCode = null;
    _detailFuture = null;
  }

  @override
  void didUpdateWidget(covariant CourseLookupScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.repository, oldWidget.repository) ||
        !identical(
          widget.curriculumRepository,
          oldWidget.curriculumRepository,
        ) ||
        widget.studentCode != oldWidget.studentCode ||
        widget.studentName != oldWidget.studentName ||
        widget.isLiveData != oldWidget.isLiveData) {
      _invalidateStudentData();
      _repository = widget.repository ?? const DemoCourseLookupRepository();
      _curriculumRepository =
          widget.curriculumRepository ??
          CurriculumLookupRepositoryScope.maybeOf(context);
      _syncRegistrationController();
      _studentSectionsMode =
          widget.isLiveData && _repository is CourseSectionLookupRepository;
      _zeroRemainingGuardKey = null;
      _scheduleLoad();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _studentSectionsMode && mounted) {
      if (_isMonotonicWindowExpired()) {
        _lockExpiredWindow();
      }
      _loadRegistrationContext();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _registrationExpiry?.cancel();
    _windowStateNotifier.dispose();
    _requestId++;
    _termRequestId++;
    _sectionRequestId++;
    _curriculumRequestId++;
    _registrationController?.dispose();
    _registrationController = null;
    _registrationRepository = null;
    _searchController.dispose();
    super.dispose();
  }

  bool _isMonotonicWindowExpired() {
    final deadline = _windowDeadlineElapsed;
    if (deadline == null || _window.status != RegistrationWindowStatus.open) {
      return false;
    }
    return _elapsed() > deadline;
  }

  bool _isStudentWindowActiveForTerm(int termId) =>
      _window.status == RegistrationWindowStatus.open &&
      _currentTerm?.id == termId &&
      !_isMonotonicWindowExpired();

  void _lockExpiredWindow({
    RegistrationWindowStatus status = RegistrationWindowStatus.closed,
  }) {
    _registrationExpiry?.cancel();
    _debounce?.cancel();
    _sectionRequestId++;
    _curriculumRequestId++;
    _windowDeadlineElapsed = null;
    setState(() {
      _window = RegistrationWindowContext(status: status);
      _courses = const [];
      _expandedCode = null;
      _detailFuture = null;
      _sections = const [];
      _curriculum = null;
      _groupCode = null;
      _curriculumLoading = false;
      _curriculumError = null;
      _sectionsLoading = false;
      _sectionsError = null;
      _registrationMessage =
          status == RegistrationWindowStatus.multipleOpenTerms
          ? 'Không xác định được đợt đăng ký hiện tại. Vui lòng liên hệ nhà trường.'
          : 'Hiện chưa có đợt đăng ký đang diễn ra.';
    });
    _windowStateNotifier.value++;
  }

  Future<void> _loadRegistrationContext({
    bool triggeredByBoundary = false,
    bool reverifyOnWindowError = true,
  }) async {
    _registrationExpiry?.cancel();
    _debounce?.cancel();
    ++_requestId;
    final request = ++_termRequestId;
    ++_sectionRequestId;
    ++_curriculumRequestId;
    _windowDeadlineElapsed = null;
    setState(() {
      _courses = const [];
      _expandedCode = null;
      _detailFuture = null;
      _loading = false;
      _error = null;
      _termsLoading = true;
      _termsError = null;
      _window = const RegistrationWindowContext(
        status: RegistrationWindowStatus.closed,
      );
      _registrationMessage = null;
      _sections = const [];
      _curriculum = null;
      _curriculumLoading = _curriculumRepository != null;
      _curriculumError = null;
      _sectionsError = null;
      _sectionsLoading = false;
    });
    _windowStateNotifier.value++;
    final requestStartedElapsed = _elapsed();
    try {
      final dto = await (_repository as CourseSectionLookupRepository)
          .getRegistrationContext()
          .timeout(widget.requestTimeout);
      if (!mounted || request != _termRequestId) return;
      final responseReceivedElapsed = _elapsed();
      final resolved = resolveRegistrationWindowFromContext(dto);

      if (resolved.status != RegistrationWindowStatus.open) {
        _zeroRemainingGuardKey = null;
        setState(() {
          _termsLoading = false;
          _curriculumLoading = false;
          _window = resolved;
          _registrationMessage =
              resolved.status == RegistrationWindowStatus.multipleOpenTerms
              ? 'Không xác định được đợt đăng ký hiện tại. Vui lòng liên hệ nhà trường.'
              : resolved.status == RegistrationWindowStatus.notYetOpen
              ? 'Đợt ${resolved.roundNumber} mở cho bạn lúc ${resolved.windowStartAt?.toLocal()}. Hãy quay lại sau thời điểm này.'
              : 'Hiện chưa có đợt đăng ký đang diễn ra.';
        });
        _windowStateNotifier.value++;
        if (resolved.status == RegistrationWindowStatus.notYetOpen) {
          final remaining = resolved.windowStartAt!.difference(
            resolved.serverTime!,
          );
          _registrationExpiry = Timer(
            remaining.isNegative ? Duration.zero : remaining,
            () {
              if (mounted) _loadRegistrationContext(triggeredByBoundary: true);
            },
          );
        }
        return;
      }

      final timing = RegistrationWindowTiming.fromOpenContext(
        context: resolved,
        requestStartedElapsed: requestStartedElapsed,
        responseReceivedElapsed: responseReceivedElapsed,
      );

      if (timing.adjustedRemaining.isNegative) {
        if (!triggeredByBoundary &&
            _zeroRemainingGuardKey != timing.boundaryKey) {
          _zeroRemainingGuardKey = timing.boundaryKey;
          await _loadRegistrationContext(
            triggeredByBoundary: true,
            reverifyOnWindowError: reverifyOnWindowError,
          );
          return;
        }
        _zeroRemainingGuardKey = timing.boundaryKey;
        setState(() {
          _termsLoading = false;
          _curriculumLoading = false;
          _window = const RegistrationWindowContext(
            status: RegistrationWindowStatus.closed,
          );
          _termsError = AppException(
            code: 'REGISTRATION_CLOSED',
            message: 'Đợt đăng ký đã đóng trong lúc tải dữ liệu.',
          );
        });
        _windowStateNotifier.value++;
        return;
      }

      _windowDeadlineElapsed = timing.deadlineElapsed;
      setState(() {
        _termsLoading = false;
        _window = resolved;
        _registrationMessage = null;
      });
      _windowStateNotifier.value++;
      _scheduleBoundaryTimer(
        timing,
        triggeredByBoundary: triggeredByBoundary,
      );
      _loadSections(
        resolved.term!,
        reverifyOnWindowError: reverifyOnWindowError,
      );
      if (_curriculumRepository != null) _loadCurriculum();
    } catch (error) {
      if (!mounted || request != _termRequestId) return;
      _windowDeadlineElapsed = null;
      setState(() {
        _termsLoading = false;
        _curriculumLoading = false;
        _window = const RegistrationWindowContext(
          status: RegistrationWindowStatus.closed,
        );
        _termsError = error;
      });
      _windowStateNotifier.value++;
    }
  }

  Future<void> _loadCurriculum() async {
    final request = ++_curriculumRequestId;
    try {
      final details = await _curriculumRepository!.getMyCurriculum().timeout(
        widget.requestTimeout,
      );
      if (!mounted || request != _curriculumRequestId) return;
      setState(() {
        _curriculum = details;
        _curriculumLoading = false;
        if (_groupCode != null &&
            !curriculumGroups(details?.items ?? const []).any(
              (group) => group.code == _groupCode,
            )) {
          _groupCode = null;
        }
      });
      _applySectionFilters();
    } catch (error) {
      if (!mounted || request != _curriculumRequestId) return;
      setState(() {
        _curriculumLoading = false;
        _curriculumError = error;
      });
    }
  }

  void _scheduleBoundaryTimer(
    RegistrationWindowTiming timing, {
    required bool triggeredByBoundary,
  }) {
    _registrationExpiry?.cancel();
    if (!mounted) return;
    final delay = timing.nextTimerDelay(
      triggeredByBoundary: triggeredByBoundary,
      zeroRemainingGuardKey: _zeroRemainingGuardKey,
    );
    if (delay == null) return;
    if (timing.adjustedRemaining == Duration.zero) {
      _zeroRemainingGuardKey = timing.boundaryKey;
    } else {
      _zeroRemainingGuardKey = null;
    }
    _registrationExpiry = Timer(delay, () {
      if (mounted) _loadRegistrationContext(triggeredByBoundary: true);
    });
  }

  void _loadSections(
    AcademicTerm term, {
    bool reverifyOnWindowError = true,
  }) {
    _debounce?.cancel();
    final request = ++_sectionRequestId;
    final termId = term.id!;
    setState(() {
      _courses = const [];
      _expandedCode = null;
      _detailFuture = null;
      _sections = const [];
      _sectionsLoading = true;
      _sectionsError = null;
    });
    () async {
      try {
        final sections = await (_repository as CourseSectionLookupRepository)
            .getAvailableSections(termId)
            .timeout(widget.requestTimeout);
        if (!mounted || request != _sectionRequestId) return;
        if (!_isStudentWindowActiveForTerm(termId)) {
          _loadRegistrationContext(triggeredByBoundary: true);
          return;
        }
        setState(() {
          _sections = sections
              .where(
                (row) =>
                    row.termId == termId &&
                    row.status == 'OPEN' &&
                    _window.editablePhases.contains(row.teachingPhase),
              )
              .toList(growable: false);
          _sectionsLoading = false;
        });
        _applySectionFilters();
      } catch (error) {
        if (!mounted || request != _sectionRequestId) return;
        if (error is AppException) {
          final code = error.code.toUpperCase();
          if (code == 'REGISTRATION_CLOSED' || code == 'MULTIPLE_OPEN_TERMS') {
            if (reverifyOnWindowError) {
              _lockExpiredWindow(
                status: code == 'MULTIPLE_OPEN_TERMS'
                    ? RegistrationWindowStatus.multipleOpenTerms
                    : RegistrationWindowStatus.closed,
              );
              await _loadRegistrationContext(
                triggeredByBoundary: true,
                reverifyOnWindowError: false,
              );
            } else {
              _lockExpiredWindow(
                status: code == 'MULTIPLE_OPEN_TERMS'
                    ? RegistrationWindowStatus.multipleOpenTerms
                    : RegistrationWindowStatus.closed,
              );
            }
            return;
          }
        }
        if (!_isStudentWindowActiveForTerm(termId)) {
          _loadRegistrationContext(triggeredByBoundary: true);
          return;
        }
        setState(() {
          _sectionsLoading = false;
          _sectionsError = error;
        });
      }
    }();
  }

  Future<void> _loadCourses() async {
    if (_studentSectionsMode) return;
    final currentRequest = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _repository.lookup(
        query: _searchController.text,
        filter: _filter,
      );
      if (!mounted || currentRequest != _requestId) return;
      setState(() {
        _courses = result;
        _loading = false;
        _expandedCode = result.any((c) => c.code == _expandedCode)
            ? _expandedCode
            : (result.isEmpty ? null : result.first.code);
        if (widget.isLiveData && _expandedCode != null) {
          final course = result.firstWhere((c) => c.code == _expandedCode);
          _detailFuture = course.id == null
              ? Future<CourseInfo>.error(StateError('Thiếu ID học phần.'))
              : (_repository as CourseDetailsRepository).getCourseById(
                  course.id!,
                );
        } else {
          _detailFuture = null;
        }
      });
    } catch (_) {
      if (!mounted || currentRequest != _requestId) return;
      setState(() {
        _loading = false;
        _error = 'Chưa thể tải danh sách học phần. Vui lòng thử lại.';
        _courses = const [];
      });
    }
  }

  bool get _studentCanSearch {
    final term = _currentTerm;
    return _studentSectionsMode &&
        term != null &&
        term.id != null &&
        !_termsLoading &&
        !_sectionsLoading &&
        _sectionsError == null &&
        !_curriculumLoading &&
        _curriculumError == null &&
        (_curriculumRepository == null ||
            (_curriculum != null && _curriculum!.items.isNotEmpty)) &&
        _isStudentWindowActiveForTerm(term.id!);
  }

  void _applySectionFilters() {
    if (!_studentCanSearch) {
      final term = _currentTerm;
      if (term != null && _isMonotonicWindowExpired()) {
        _loadRegistrationContext(triggeredByBoundary: true);
      }
      return;
    }
    final result = coursesWithOpenSections(
      _sections,
      termId: _currentTerm!.id!,
      query: _searchController.text,
      filter: _filter,
      curriculumItems: _curriculumRepository == null
          ? null
          : _curriculum!.items,
      groupCode: _groupCode,
    );
    final nextExpanded = result.any((course) => course.code == _expandedCode)
        ? _expandedCode
        : (result.isEmpty ? null : result.first.code);
    setState(() {
      _courses = result;
      if (nextExpanded != _expandedCode) {
        _expandedCode = nextExpanded;
        final course = result
            .where((item) => item.code == nextExpanded)
            .firstOrNull;
        _detailFuture =
            course == null ||
                _curriculumRepository != null ||
                _repository is! CourseDetailsRepository
            ? null
            : (_repository as CourseDetailsRepository).getCourseById(
                course.id!,
              );
      }
    });
  }

  void _onQueryChanged(String _) {
    setState(() {}); // Cập nhật biểu tượng xóa trong ô tìm kiếm.
    _debounce?.cancel();
    if (_studentSectionsMode && !_studentCanSearch) return;
    _debounce = Timer(
      const Duration(milliseconds: 250),
      _studentSectionsMode ? _applySectionFilters : _loadCourses,
    );
  }

  void _onClearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    if (_studentSectionsMode) {
      _applySectionFilters();
    } else {
      _loadCourses();
    }
  }

  void _setFilter(CourseLookupFilter filter) {
    if (_filter == filter) return;
    _debounce?.cancel();
    if (_studentSectionsMode) {
      if (!_studentCanSearch ||
          (_curriculumRepository == null &&
              (filter == CourseLookupFilter.majorOnly ||
                  filter == CourseLookupFilter.mandatory ||
                  filter == CourseLookupFilter.elective))) {
        return;
      }
      _filter = filter;
      _applySectionFilters();
      return;
    }
    if (widget.isLiveData && filter == CourseLookupFilter.majorOnly) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('API F03 chưa hỗ trợ lọc học phần theo ngành/CTĐT.'),
          ),
        );
      return;
    }
    _filter = filter;
    _loadCourses();
  }

  void _resetLocalFilters() {
    _debounce?.cancel();
    _searchController.clear();
    _filter = CourseLookupFilter.all;
    _groupCode = null;
    _applySectionFilters();
  }

  void _showSampleWarning() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Đây là dữ liệu minh họa. Chưa có API lớp học phần/đăng ký thật.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showPrerequisiteInformation() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tiên quyết và tương đương',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              const Text(
                'Chưa có dữ liệu hoặc quy định học vụ được xác minh từ hệ thống. '
                'Khi API và nguồn chính thức sẵn sàng, thông tin sẽ được cập nhật tại đây.',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Đã hiểu'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          SharedAppHeader.academic(
            sectionTitle: 'TRA CỨU HỌC PHẦN',
            identityLine: widget.studentCode.isEmpty
                ? widget.studentName
                : '${widget.studentName} - ${widget.studentCode}',
            detail: widget.program,
            leadingIcon: Icons.menu_rounded,
            leadingKey: const ValueKey('course-back'),
            leadingTooltip: 'Quay về Dashboard',
            onLeading: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                showPreviewMessage(
                  context,
                  'Đây là màn hình tra cứu học phần.',
                );
              }
            },
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                key: const ValueKey('course-scroll'),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tìm kiếm học phần',
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSearchField(),
                    const SizedBox(height: 12),
                    if (_studentSectionsMode && !_studentCanSearch)
                      _buildResults()
                    else ...[
                      _buildFilters(),
                      const SizedBox(height: 12),
                      if (_studentSectionsMode)
                        const Text(
                          'LỚP HỌC PHẦN ĐANG MỞ TRONG ĐỢT ĐĂNG KÝ',
                          key: ValueKey('course-live-label'),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedText,
                          ),
                        )
                      else if (widget.isLiveData)
                        const Text(
                          'DỮ LIỆU F03 TỪ SERVERPOD • TỐI ĐA 50 KẾT QUẢ',
                          key: ValueKey('course-live-label'),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedText,
                          ),
                        )
                      else
                        const Text(
                          'BẢN MẪU • DỮ LIỆU MINH HỌA • CHƯA KẾT NỐI F03',
                          key: ValueKey('course-demo-label'),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedText,
                          ),
                        ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Kết quả tra cứu',
                              style: TextStyle(
                                color: AppColors.text,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (!_loading && _error == null)
                            Text(
                              '${_courses.length} học phần',
                              key: const ValueKey('course-result-count'),
                              style: const TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildResults(),
                      const SizedBox(height: 14),
                      _buildPrerequisiteShortcut(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8E2F0)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Icon(Icons.search_rounded, color: Color(0xFF8394AB), size: 23),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: const ValueKey('course-search'),
              controller: _searchController,
              enabled: !_studentSectionsMode || _studentCanSearch,
              textInputAction: TextInputAction.search,
              onChanged: _onQueryChanged,
              onSubmitted: (_) {
                _debounce?.cancel();
                if (_studentSectionsMode) {
                  _applySectionFilters();
                } else {
                  _loadCourses();
                }
              },
              decoration: InputDecoration(
                hintText: _studentSectionsMode
                    ? 'Nhập tên, mã học phần hoặc mã lớp'
                    : 'Nhập tên hoặc mã học phần',
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            key: const ValueKey('course-clear'),
            tooltip: 'Xóa từ khóa',
            onPressed:
                (_studentSectionsMode && !_studentCanSearch) ||
                    _searchController.text.isEmpty
                ? null
                : _onClearSearch,
            icon: const Icon(Icons.close_rounded, color: Color(0xFF98A7BA)),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    if (_studentSectionsMode && _curriculumRepository != null) {
      final groups = curriculumGroups(_curriculum?.items ?? const []);
      final validCodes = groups.map((group) => group.code).toSet();
      final incompleteGroups =
          _curriculum?.items.any(
            (item) => !validCodes.contains(item.groupCode?.trim() ?? ''),
          ) ??
          false;
      return Column(
        key: const ValueKey('f37-filter-bar'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _curriculumFilter(CourseLookupFilter.all, 'Tất cả'),
              const SizedBox(width: 8),
              _curriculumFilter(CourseLookupFilter.mandatory, 'Bắt buộc'),
              const SizedBox(width: 8),
              _curriculumFilter(CourseLookupFilter.elective, 'Tự chọn'),
            ],
          ),
          const SizedBox(height: 8),
          if (groups.isNotEmpty)
            DropdownButtonFormField<String>(
              key: const ValueKey('f37-group-filter'),
              initialValue: _groupCode ?? '',
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Nhóm kiến thức',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                const DropdownMenuItem(
                  value: '',
                  child: Text('Tất cả nhóm kiến thức'),
                ),
                for (final group in groups)
                  DropdownMenuItem(
                    value: group.code,
                    child: Text(group.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) {
                _groupCode = value == null || value.isEmpty ? null : value;
                _applySectionFilters();
              },
            )
          else
            const Text(
              'CTĐT chưa có metadata nhóm kiến thức đầy đủ để lọc.',
              key: ValueKey('f37-groups-unavailable'),
              style: TextStyle(color: AppColors.mutedText, fontSize: 12),
            ),
          if (groups.isNotEmpty && incompleteGroups)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Một số học phần thiếu hoặc xung đột metadata nhóm; vẫn có thể dùng các bộ lọc khác.',
                key: ValueKey('f37-groups-incomplete'),
                style: TextStyle(color: AppColors.mutedText, fontSize: 12),
              ),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              key: const ValueKey('f37-reset-filters'),
              onPressed: _resetLocalFilters,
              child: const Text('Đặt lại bộ lọc'),
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        _filterChip(CourseLookupFilter.all, 'Tất cả'),
        const SizedBox(width: 8),
        if (!_studentSectionsMode) ...[
          _filterChip(CourseLookupFilter.majorOnly, 'Đúng ngành'),
          const SizedBox(width: 8),
        ],
        _filterChip(CourseLookupFilter.threeCredits, '3 tín chỉ'),
      ],
    );
  }

  Widget _curriculumFilter(CourseLookupFilter value, String label) {
    final selected = _filter == value;
    return Expanded(
      child: InkWell(
        key: ValueKey('f37-filter-${value.name}'),
        onTap: () => _setFilter(value),
        borderRadius: BorderRadius.circular(24),
        child: Container(
          alignment: Alignment.center,
          constraints: const BoxConstraints(minHeight: 42),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? AppColors.primary : const Color(0xFFD8E2F0),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: selected ? Colors.white : AppColors.mutedText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterChip(CourseLookupFilter value, String label) {
    final selected = _filter == value;
    return Expanded(
      child: SizedBox(
        height: 35,
        child: OutlinedButton(
          key: ValueKey('course-filter-${value.name}'),
          onPressed: () => _setFilter(value),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            backgroundColor: selected ? AppColors.primary : Colors.white,
            foregroundColor: selected ? Colors.white : AppColors.mutedText,
            side: BorderSide(
              color: selected ? AppColors.primary : const Color(0xFFD8E2F0),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_studentSectionsMode) {
      if (_termsLoading || _sectionsLoading || _curriculumLoading) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  key: ValueKey('course-eligibility-loading'),
                ),
                SizedBox(height: 12),
                Text('Đang kiểm tra đợt đăng ký và lớp học phần...'),
              ],
            ),
          ),
        );
      }
      if (_termsError != null ||
          _sectionsError != null ||
          _curriculumError != null) {
        return _StatusCard(
          key: const ValueKey('course-eligibility-error'),
          icon: Icons.wifi_off_rounded,
          message: sectionErrorMessage(
            _termsError ?? _sectionsError ?? _curriculumError!,
          ),
          actionLabel: 'Tải lại',
          onAction: _loadRegistrationContext,
        );
      }
      final activeTerm = _currentTerm;
      if (activeTerm == null ||
          activeTerm.id == null ||
          !_isStudentWindowActiveForTerm(activeTerm.id!)) {
        return _StatusCard(
          key: const ValueKey('course-registration-closed'),
          icon: Icons.event_busy_rounded,
          title:
              _window.status == RegistrationWindowStatus.multipleOpenTerms ||
                  _registrationMessage?.startsWith('Không xác định') == true
              ? 'Không xác định được đợt đăng ký hiện tại'
              : 'Chưa có đợt đăng ký học phần đang diễn ra',
          message:
              _window.status == RegistrationWindowStatus.multipleOpenTerms ||
                  _registrationMessage?.startsWith('Không xác định') == true
              ? 'Vui lòng liên hệ nhà trường để kiểm tra lịch đăng ký.'
              : 'Danh sách học phần sẽ được cập nhật khi nhà trường mở đợt đăng ký.',
          actionLabel: 'Tải lại',
          onAction: _loadRegistrationContext,
        );
      }
      if (_curriculumRepository != null && _curriculum == null) {
        return _StatusCard(
          key: const ValueKey('f37-unassigned'),
          icon: Icons.assignment_late_outlined,
          message:
              'Sinh viên chưa được gán chương trình đào tạo hoặc dữ liệu CTĐT chưa đầy đủ.',
          actionLabel: 'Tải lại',
          onAction: _loadRegistrationContext,
        );
      }
      if (_curriculumRepository != null && _curriculum!.items.isEmpty) {
        return _StatusCard(
          key: const ValueKey('f37-empty-curriculum'),
          icon: Icons.menu_book_outlined,
          message: 'Chương trình này chưa có danh sách học phần.',
          actionLabel: 'Tải lại',
          onAction: _loadRegistrationContext,
        );
      }
      if (_courses.isEmpty) {
        return _StatusCard(
          key: const ValueKey('course-empty'),
          icon: Icons.search_off_rounded,
          message:
              _sections.isEmpty ||
                  (_curriculumRepository != null &&
                      _filter == CourseLookupFilter.all &&
                      _groupCode == null &&
                      _searchController.text.trim().isEmpty)
              ? 'Hiện chưa có lớp học phần đang mở phù hợp để tra cứu.'
              : 'Không có học phần phù hợp với từ khóa hoặc bộ lọc.',
          actionLabel: _sections.isEmpty ? 'Tải lại' : 'Đặt lại bộ lọc',
          onAction: _sections.isEmpty
              ? _loadRegistrationContext
              : _resetLocalFilters,
        );
      }
    }
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(key: ValueKey('course-loading')),
              SizedBox(height: 12),
              Text('Đang tải danh sách học phần...'),
            ],
          ),
        ),
      );
    }
    if (_error != null) {
      return _StatusCard(
        key: const ValueKey('course-error'),
        icon: Icons.wifi_off_rounded,
        message: _error!,
        actionLabel: 'Thử lại',
        onAction: _loadCourses,
      );
    }
    if (_courses.isEmpty) {
      return _StatusCard(
        key: const ValueKey('course-empty'),
        icon: Icons.search_off_rounded,
        message: widget.isLiveData && _searchController.text.trim().isEmpty
            ? 'Nhập tên hoặc mã học phần để tra cứu.'
            : 'Không có học phần phù hợp với từ khóa hoặc bộ lọc.',
        actionLabel: 'Xóa tìm kiếm',
        onAction: _onClearSearch,
      );
    }
    return Column(
      children: [
        for (var i = 0; i < _courses.length; i++) ...[
          if (widget.isLiveData)
            _LiveCourseCard(
              key: ValueKey('course-card-${_courses[i].code}'),
              course: _courses[i],
              expanded: _expandedCode == _courses[i].code,
              detailFuture: _expandedCode == _courses[i].code
                  ? _detailFuture
                  : null,
              showCourseDetails: !_usesCurriculum,
              onToggle: () => _toggleLiveCourse(_courses[i]),
              onRetry: () => _fetchLiveDetails(_courses[i]),
              openSectionCount: _studentSectionsMode
                  ? _sections
                        .where(
                          (row) => _usesCurriculum
                              ? row.courseCode == _courses[i].code
                              : row.courseId == _courses[i].id,
                        )
                        .length
                  : null,
              sectionContent: _repository is CourseSectionLookupRepository
                  ? _buildSectionsForCourse(_courses[i])
                  : null,
            )
          else
            _CourseCard(
              key: ValueKey('course-card-${_courses[i].code}'),
              course: _courses[i],
              expanded: _expandedCode == _courses[i].code,
              onToggle: () {
                setState(() {
                  _expandedCode = _expandedCode == _courses[i].code
                      ? null
                      : _courses[i].code;
                });
              },
              onShowRules: _showPrerequisiteInformation,
              onRegister: _showSampleWarning,
            ),
          if (i != _courses.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildSectionsForCourse(CourseInfo course) {
    return CourseSectionPanel(
      courseId: course.id,
      courseCode: _curriculumRepository == null ? null : course.code,
      currentTerm: _currentTerm,
      registrationMessage: _registrationMessage,
      sections: _sections,
      termsLoading: _termsLoading,
      sectionsLoading: _sectionsLoading,
      termsError: _termsError,
      sectionsError: _sectionsError,
      onRetryTerms: _loadRegistrationContext,
      onRetrySections: _currentTerm == null
          ? null
          : () => _loadSections(_currentTerm!),
      onSectionTap: _showSectionDetails,
    );
  }

  void _showSectionDetails(CourseSectionDto section) {
    final term = _currentTerm;
    final termId = term?.id;
    if (term == null ||
        termId == null ||
        !_window.editablePhases.contains(section.teachingPhase) ||
        !_isStudentWindowActiveForTerm(termId)) {
      _loadRegistrationContext(triggeredByBoundary: true);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => CourseSectionDetailSheet(
        sectionId: section.id,
        term: term,
        isWindowActive: () =>
            mounted &&
            _isStudentWindowActiveForTerm(termId) &&
            _window.editablePhases.contains(section.teachingPhase),
        windowListenable: _windowStateNotifier,
        onWindowInvalidated: () {
          if (mounted) _loadRegistrationContext(triggeredByBoundary: true);
        },
        load: (id) => (_repository as CourseSectionLookupRepository)
            .getSectionDetails(id)
            .timeout(widget.requestTimeout),
        onRefreshList: () {
          if (_currentTerm != null && _isStudentWindowActiveForTerm(termId)) {
            _loadSections(_currentTerm!);
          } else if (mounted) {
            _loadRegistrationContext(triggeredByBoundary: true);
          }
        },
        registrationController: _registrationController,
      ),
    );
  }

  void _toggleLiveCourse(CourseInfo course) {
    if (_studentSectionsMode && !_studentCanSearch) {
      _loadRegistrationContext(triggeredByBoundary: true);
      return;
    }
    if (_expandedCode == course.code) {
      setState(() {
        _expandedCode = null;
        _detailFuture = null;
      });
    } else {
      setState(() {
        _expandedCode = course.code;
        _detailFuture = _curriculumRepository != null
            ? null
            : course.id == null
            ? Future<CourseInfo>.error(StateError('Thiếu ID học phần.'))
            : (_repository as CourseDetailsRepository).getCourseById(
                course.id!,
              );
      });
    }
  }

  void _fetchLiveDetails(CourseInfo course) {
    setState(() {
      _detailFuture = course.id == null
          ? Future<CourseInfo>.error(StateError('Thiếu ID học phần.'))
          : (_repository as CourseDetailsRepository).getCourseById(course.id!);
    });
  }

  Widget _buildPrerequisiteShortcut() {
    return Material(
      color: const Color(0xFFECF3FF),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: const ValueKey('course-prerequisite-shortcut'),
        borderRadius: BorderRadius.circular(14),
        onTap: _showPrerequisiteInformation,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFFD8E8FF),
                child: Icon(Icons.check_rounded, color: AppColors.primary),
              ),
              SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tra cứu tiên quyết và tương đương',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Kiểm tra quan hệ giữa các môn học',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thẻ dữ liệu F03 thật; F05 được chèn vào phần mở rộng khi có repository.
class _LiveCourseCard extends StatelessWidget {
  const _LiveCourseCard({
    super.key,
    required this.course,
    required this.expanded,
    required this.detailFuture,
    required this.onToggle,
    required this.onRetry,
    this.showCourseDetails = true,
    this.sectionContent,
    this.openSectionCount,
  });

  final CourseInfo course;
  final bool expanded;
  final Future<CourseInfo>? detailFuture;
  final VoidCallback onToggle;
  final VoidCallback onRetry;
  final bool showCourseDetails;
  final Widget? sectionContent;
  final int? openSectionCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: const Color(0xFFF6F9FF),
            child: InkWell(
              key: ValueKey('course-live-toggle-${course.code}'),
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15, 12, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Mã môn: ${course.code}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.mutedText,
                            ),
                          ),
                          if (openSectionCount != null)
                            Text(
                              '$openSectionCount lớp đang mở',
                              key: ValueKey('course-open-count-${course.code}'),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.mutedText,
                              ),
                            ),
                          if (!showCourseDetails) ...[
                            const SizedBox(height: 5),
                            Text(
                              course.isRequired == null
                                  ? 'Chưa xác định loại môn'
                                  : course.isRequired!
                                  ? 'Bắt buộc'
                                  : 'Tự chọn',
                              key: ValueKey('f37-type-${course.code}'),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.mutedText,
                              ),
                            ),
                            Text(
                              'Nhóm môn: ${_groupLabel(course)}',
                              key: ValueKey('f37-group-${course.code}'),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.mutedText,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        _Tag(
                          '${course.credits} TC',
                          color: AppColors.primary,
                          background: const Color(0xFFE2EEFF),
                        ),
                        Icon(
                          expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded) ...[
            if (showCourseDetails)
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 12, 15, 14),
                child: detailFuture == null
                    ? const Text('Chưa có thông tin chi tiết học phần.')
                    : FutureBuilder<CourseInfo>(
                        future: detailFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const Center(
                              child: CircularProgressIndicator(
                                key: ValueKey('course-detail-loading'),
                              ),
                            );
                          }
                          if (snapshot.hasError || !snapshot.hasData) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Không tải được chi tiết học phần.'),
                                TextButton(
                                  onPressed: onRetry,
                                  child: const Text('Thử lại chi tiết'),
                                ),
                              ],
                            );
                          }
                          final details = snapshot.data!;
                          return Column(
                            key: const ValueKey('course-live-details'),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Tag(
                                details.isActive == true
                                    ? 'Môn đang hoạt động'
                                    : 'Môn ngừng hoạt động',
                                color: AppColors.primary,
                                background: const Color(0xFFE9F1FF),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Mô tả học phần',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                details.description?.trim().isNotEmpty == true
                                    ? details.description!
                                    : 'Chưa có mô tả trong cơ sở dữ liệu.',
                                style: const TextStyle(
                                  color: AppColors.mutedText,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ?sectionContent,
          ],
        ],
      ),
    );
  }

  String _groupLabel(CourseInfo course) {
    if (course.groupConflict) return 'Chưa xác định nhóm';
    final code = course.groupCode?.trim() ?? '';
    final name = course.groupName?.trim() ?? '';
    if (code.isEmpty && name.isEmpty) return 'Chưa phân nhóm';
    if (code.isEmpty) return name;
    if (name.isEmpty) return code;
    return '$code · $name';
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({
    super.key,
    required this.course,
    required this.expanded,
    required this.onToggle,
    required this.onShowRules,
    required this.onRegister,
  });

  final CourseInfo course;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onShowRules;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    if (course.isCompleted) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
        ),
        padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 15,
              backgroundColor: Color(0xFFDCF7E9),
              child: Icon(
                Icons.check_rounded,
                color: Color(0xFF119B70),
                size: 21,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${course.code} · ${course.credits} tín chỉ',
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    course.sampleGrade == null
                        ? 'Trạng thái mẫu: Đã đạt'
                        : 'Điểm đã đạt (mẫu): ${course.sampleGrade!.toStringAsFixed(1)}',
                    style: const TextStyle(
                      color: Color(0xFF138F66),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            _Tag(
              'Đã đạt',
              color: const Color(0xFF138F66),
              background: const Color(0xFFE3F8EC),
            ),
          ],
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Material(
            color: const Color(0xFFF6F9FF),
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15, 12, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Mã môn: ${course.code}',
                            style: const TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        _Tag(
                          '${course.credits} TC',
                          color: AppColors.primary,
                          background: const Color(0xFFE2EEFF),
                        ),
                        Icon(
                          expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 7,
                    runSpacing: 6,
                    children: [
                      _Tag(
                        course.inMajor ? 'Chuyên ngành' : 'Ngoài ngành',
                        color: const Color(0xFF2862AF),
                        background: const Color(0xFFE9F1FF),
                      ),
                      const _Tag(
                        'Chưa học',
                        color: Color(0xFF68788D),
                        background: Color(0xFFF0F2F6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    key: const ValueKey('course-rules-link'),
                    onTap: onShowRules,
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Điều kiện học phần',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: AppColors.text,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Xem tiên quyết và môn tương đương',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 20, color: Color(0xFFE6EBF3)),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Lớp học phần đang mở',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      _Tag(
                        '${course.classes.length} lớp',
                        color: AppColors.primary,
                        background: const Color(0xFFE8F1FF),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final section in course.classes) ...[
                    _ClassSampleTile(section: section),
                    const SizedBox(height: 9),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 36,
                    child: FilledButton(
                      key: const ValueKey('course-register-preview'),
                      onPressed: onRegister,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      child: const Text(
                        'Xem lớp và đăng ký',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ClassSampleTile extends StatelessWidget {
  const _ClassSampleTile({required this.section});
  final CourseClassInfo section;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF6F9FF),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFE4EBF5)),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.classCode,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            section.schedule,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${section.registered}/${section.capacity} sinh viên đã đăng ký',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 10,
                  ),
                ),
              ),
              _Tag(
                'Còn ${section.remaining}',
                color: const Color(0xFF138F66),
                background: const Color(0xFFE3F8EC),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {required this.color, required this.background});
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    super.key,
    required this.icon,
    this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });
  final IconData icon;
  final String? title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: AppColors.mutedText),
          const SizedBox(height: 10),
          if (title != null) ...[
            Text(
              title!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.text),
          ),
          const SizedBox(height: 9),
          TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
