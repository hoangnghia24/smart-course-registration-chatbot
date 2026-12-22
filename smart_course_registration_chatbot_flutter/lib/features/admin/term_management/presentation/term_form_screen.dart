import 'dart:async';

import '../../../../core/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import '../data/term_management_repository.dart';
import '../domain/admin_academic_term.dart';
import '../domain/admin_term_course.dart';
import 'term_course_selection_card.dart';
import 'term_error_message.dart';
import 'term_form_validator.dart';
import 'term_ui.dart';

class TermFormScreen extends StatefulWidget {
  const TermFormScreen({
    super.key,
    required this.repository,
    this.termId,
    this.saveTimeout = const Duration(seconds: 20),
  });
  final TermManagementRepository repository;
  final int? termId;
  final Duration saveTimeout;
  @override
  State<TermFormScreen> createState() => _TermFormScreenState();
}

class _TermFormScreenState extends State<TermFormScreen> {
  static const int _catalogPageSize = 20;

  final _scrollController = ScrollController();
  final _generalSectionKey = GlobalKey();
  final _phasesSectionKey = GlobalKey();
  final _roundsSectionKey = GlobalKey();
  final _year = TextEditingController(), _name = TextEditingController();
  final _credits = TextEditingController(text: '28');
  final _courseSearch = TextEditingController();
  late final _draftChanges = Listenable.merge([_year, _name, _credits]);
  final Map<String, DateTime?> _dates = {};
  final Set<String> _invalidFields = {};
  final Map<int, AdminTermCourse> _selectedCourses = {};
  Set<int> _initialCourseIds = const {};

  List<AdminTermCourse> _catalogCourses = const [];
  String _status = 'PLANNED';
  bool _loading = false, _saving = false, _scheduleChanged = false;
  bool _verifyingUncertainSave = false;
  bool _termCoursesLoading = false;
  bool _termCoursesLoaded = false;
  bool _saveUncertain = false;
  AdminAcademicTerm? _uncertainCandidate;
  bool _catalogLoading = true,
      _loadingMoreCatalog = false,
      _hasMoreCatalog = false;
  bool _dirty = false;
  String? _error, _catalogError, _termCoursesError, _courseWarning;
  int _request = 0;
  int _saveRequest = 0;
  int _termCoursesRequest = 0;
  int _catalogRequest = 0;
  int _catalogPage = 1;
  Timer? _searchDebounce;

  static const _dateLabels = <String, String>{
    'startAt': 'Bắt đầu học kỳ *',
    'endAt': 'Kết thúc học kỳ *',
    'phase1StartAt': 'Bắt đầu đợt 1',
    'phase1EndAt': 'Kết thúc đợt 1',
    'phase2StartAt': 'Bắt đầu đợt 2',
    'phase2EndAt': 'Kết thúc đợt 2',
    'round1SeniorStartAt': 'Năm 3 trở lên mở lúc',
    'round1JuniorStartAt': 'Năm 1–2 mở lúc',
    'round1EndAt': 'Kết thúc chung',
    'round2SeniorStartAt': 'Năm 3 trở lên mở lúc',
    'round2JuniorStartAt': 'Năm 1–2 mở lúc',
    'round2EndAt': 'Kết thúc chung',
  };

  @override
  void initState() {
    super.initState();
    _year.addListener(_markTextDirty);
    _name.addListener(_markTextDirty);
    if (widget.termId != null) {
      _loading = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _load();
        _loadCatalog(reset: true);
      });
    } else {
      _termCoursesLoaded = true;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _loadCatalog(reset: true),
      );
    }
  }

  void _markTextDirty() {
    if (!_loading) {
      var changed = false;
      if (!_dirty) {
        _dirty = true;
      }
      if (_invalidFields.remove('academicYear')) changed = true;
      if (_invalidFields.remove('termName')) changed = true;
      if (changed && mounted) setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant TermFormScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository) ||
        oldWidget.termId != widget.termId) {
      _request++;
      _saveRequest++;
      _termCoursesRequest++;
      _catalogRequest++;
      _searchDebounce?.cancel();
      _saving = false;
      _verifyingUncertainSave = false;
      _saveUncertain = false;
      _uncertainCandidate = null;
      _dates.clear();
      _invalidFields.clear();
      _selectedCourses.clear();
      _initialCourseIds = const {};
      _catalogCourses = const [];
      _error = null;
      _termCoursesError = null;
      _catalogError = null;
      _courseWarning = null;
      _dirty = false;
      if (widget.termId != null) {
        _load();
      } else {
        _year.clear();
        _name.clear();
        _credits.text = '28';
        _status = 'PLANNED';
        _termCoursesLoaded = true;
        _termCoursesLoading = false;
        _loading = false;
      }
      _loadCatalog(reset: true);
    }
  }

  @override
  void dispose() {
    _request++;
    _saveRequest++;
    _termCoursesRequest++;
    _catalogRequest++;
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _year.dispose();
    _name.dispose();
    _credits.dispose();
    _courseSearch.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    final courseReq = ++_termCoursesRequest;
    final verifyingSave = _saveUncertain;
    setState(() {
      _loading = true;
      _error = null;
      _termCoursesLoading = true;
      _termCoursesError = null;
      _termCoursesLoaded = false;
    });
    try {
      final termFuture = widget.repository.getTermDetails(widget.termId!);
      List<AdminTermCourse>? loadedCourses;
      Object? coursesError;
      final coursesFuture = widget.repository
          .getTermCourses(widget.termId!)
          .then<void>(
            (value) => loadedCourses = value,
            onError: (Object error, StackTrace _) => coursesError = error,
          );
      final term = await termFuture;
      await coursesFuture;
      if (!mounted || request != _request) return;
      if (verifyingSave) {
        final expected = _uncertainCandidate;
        if (loadedCourses == null ||
            expected == null ||
            !_matchesUncertainSave(term, loadedCourses!, expected)) {
          setState(() {
            _loading = false;
            _termCoursesLoading = false;
            _termCoursesLoaded = loadedCourses != null;
            _error = loadedCourses == null
                ? 'Không thể xác minh danh sách môn đã lưu. Vui lòng thử tải lại.'
                : 'Dữ liệu đã lưu chưa khớp với giao dịch vừa gửi. Chưa thể xác định giao dịch đã hoàn tất; vui lòng kiểm tra lại sau.';
          });
          return;
        }
      }
      _year.text = term.academicYear;
      _name.text = term.termName;
      _credits.text = TermUi.credits(term.maxCreditsPerTerm);
      _dates.addAll({
        'startAt': term.startAt,
        'endAt': term.endAt,
        'phase1StartAt': term.phase1StartAt,
        'phase1EndAt': term.phase1EndAt,
        'phase2StartAt': term.phase2StartAt,
        'phase2EndAt': term.phase2EndAt,
        'round1SeniorStartAt': term.round1SeniorStartAt,
        'round1JuniorStartAt': term.round1JuniorStartAt,
        'round1EndAt': term.round1EndAt,
        'round2SeniorStartAt': term.round2SeniorStartAt,
        'round2JuniorStartAt': term.round2JuniorStartAt,
        'round2EndAt': term.round2EndAt,
      });
      if (courseReq == _termCoursesRequest) {
        if (loadedCourses != null) {
          _selectedCourses.clear();
          _selectedCourses.addEntries(
            loadedCourses!.map((course) => MapEntry(course.courseId, course)),
          );
          _initialCourseIds = _selectedCourses.keys.toSet();
          _termCoursesLoaded = true;
          _termCoursesError = null;
        } else {
          _termCoursesLoaded = false;
          _termCoursesError = termErrorMessage(coursesError!);
        }
        _termCoursesLoading = false;
      }
      setState(() {
        _status = term.status;
        _loading = false;
        _dirty = false;
        _courseWarning = null;
        _saveUncertain = false;
        _uncertainCandidate = null;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = termErrorMessage(error);
        _loading = false;
        _termCoursesLoading = false;
      });
    }
  }

  bool _matchesUncertainSave(
    AdminAcademicTerm saved,
    List<AdminTermCourse> savedCourses,
    AdminAcademicTerm expected,
  ) {
    bool sameInstant(DateTime? a, DateTime? b) =>
        a == null ? b == null : b != null && a.isAtSameMomentAs(b);
    final courseIds = expected.courseIds;
    return saved.academicYear.trim() == expected.academicYear.trim() &&
        saved.termName.trim() == expected.termName.trim() &&
        saved.status == expected.status &&
        saved.maxCreditsPerTerm == expected.maxCreditsPerTerm &&
        sameInstant(saved.startAt, expected.startAt) &&
        sameInstant(saved.endAt, expected.endAt) &&
        sameInstant(saved.phase1StartAt, expected.phase1StartAt) &&
        sameInstant(saved.phase1EndAt, expected.phase1EndAt) &&
        sameInstant(saved.phase2StartAt, expected.phase2StartAt) &&
        sameInstant(saved.phase2EndAt, expected.phase2EndAt) &&
        sameInstant(saved.round1SeniorStartAt, expected.round1SeniorStartAt) &&
        sameInstant(saved.round1JuniorStartAt, expected.round1JuniorStartAt) &&
        sameInstant(saved.round1EndAt, expected.round1EndAt) &&
        sameInstant(saved.round2SeniorStartAt, expected.round2SeniorStartAt) &&
        sameInstant(saved.round2JuniorStartAt, expected.round2JuniorStartAt) &&
        sameInstant(saved.round2EndAt, expected.round2EndAt) &&
        (courseIds == null ||
            (savedCourses.map((course) => course.courseId).toSet().length ==
                    courseIds.toSet().length &&
                savedCourses
                    .map((course) => course.courseId)
                    .toSet()
                    .containsAll(courseIds)));
  }

  Future<void> _retryTermCourses() async {
    if (widget.termId == null || _termCoursesLoading) return;
    final courseReq = ++_termCoursesRequest;
    setState(() {
      _termCoursesLoading = true;
      _termCoursesError = null;
    });
    try {
      final loaded = await widget.repository.getTermCourses(widget.termId!);
      if (!mounted || courseReq != _termCoursesRequest) return;
      setState(() {
        _selectedCourses
          ..clear()
          ..addEntries(
            loaded.map((course) => MapEntry(course.courseId, course)),
          );
        _initialCourseIds = _selectedCourses.keys.toSet();
        _termCoursesLoaded = true;
        _termCoursesLoading = false;
        _termCoursesError = null;
        _courseWarning = null;
      });
    } catch (error) {
      if (!mounted || courseReq != _termCoursesRequest) return;
      setState(() {
        _termCoursesLoaded = false;
        _termCoursesLoading = false;
        _termCoursesError = termErrorMessage(error);
      });
    }
  }

  Future<void> _loadCatalog({required bool reset}) async {
    final request = ++_catalogRequest;
    final nextPage = reset ? 1 : _catalogPage + 1;
    setState(() {
      if (reset) {
        _catalogLoading = true;
        _catalogError = null;
      } else {
        _loadingMoreCatalog = true;
        _catalogError = null;
      }
    });
    try {
      final items = await widget.repository.searchTermCourseCatalog(
        query: _courseSearch.text.trim(),
        page: nextPage,
        pageSize: _catalogPageSize,
      );
      if (!mounted || request != _catalogRequest) return;
      setState(() {
        _catalogPage = nextPage;
        if (reset) {
          _catalogCourses = items;
        } else {
          final existingIds = _catalogCourses.map((e) => e.courseId).toSet();
          _catalogCourses = [
            ..._catalogCourses,
            ...items.where((e) => !existingIds.contains(e.courseId)),
          ];
        }
        _hasMoreCatalog = items.length >= _catalogPageSize;
        _catalogLoading = false;
        _loadingMoreCatalog = false;
      });
    } catch (error) {
      if (!mounted || request != _catalogRequest) return;
      setState(() {
        _catalogError = termErrorMessage(error);
        _catalogLoading = false;
        _loadingMoreCatalog = false;
      });
    }
  }

  void _onCourseSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) _loadCatalog(reset: true);
    });
    setState(() {});
  }

  void _clearCourseSearch() {
    _searchDebounce?.cancel();
    _courseSearch.clear();
    _loadCatalog(reset: true);
  }

  void _toggleCourse(AdminTermCourse course) {
    final existing = _selectedCourses[course.courseId];
    if (existing != null) {
      if (existing.hasSections) {
        final msg =
            'Không thể bỏ chọn môn ${existing.code} vì đã có lớp học phần trong học kỳ.';
        setState(() => _courseWarning = msg);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg)));
        return;
      }
      setState(() {
        _selectedCourses.remove(course.courseId);
        _courseWarning = null;
        _dirty = true;
      });
      return;
    }
    if (!course.isActive) {
      final msg = 'Chỉ được chọn mới môn học đang hoạt động (${course.code}).';
      setState(() => _courseWarning = msg);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
      return;
    }
    setState(() {
      _selectedCourses[course.courseId] = course;
      _courseWarning = null;
      _dirty = true;
    });
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty || _saving) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thay đổi chưa được lưu'),
        content: const Text(
          'Bạn có thay đổi chưa lưu. Bạn có chắc muốn rời khỏi màn hình này?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Ở lại'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: TermUi.navy),
            child: const Text('Rời khỏi'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _pick(String key) async {
    final existing = _dates[key];
    final civil = existing == null
        ? DateTime.now()
        : TermTime.inVietnam(existing);
    final isVi = Localizations.localeOf(context).languageCode == 'vi';
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: civil,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      cancelText: isVi ? 'Hủy' : null,
      confirmText: isVi ? 'Xác nhận' : null,
    );
    if (pickedDate == null || !mounted) return;
    final hasTime = key.startsWith('round');
    DateTime instant;
    if (hasTime) {
      final time = await showTimePicker(
        context: context,
        initialTime: TermTime.initialTime(key, existing),
        cancelText: isVi ? 'Hủy' : null,
        confirmText: isVi ? 'Xác nhận' : null,
      );
      if (time == null || !mounted) return;
      instant = TermTime.fromVietnam(
        DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          time.hour,
          time.minute,
        ),
      );
    } else {
      instant = TermTime.dateBoundary(
        pickedDate,
        end: key.endsWith('EndAt') || key == 'endAt',
      );
    }
    setState(() {
      _dates[key] = instant;
      _invalidFields.remove(key);
      _dirty = true;
      if (widget.termId != null &&
          (key == 'startAt' || key == 'endAt' || key.startsWith('phase'))) {
        _scheduleChanged = true;
      }
      _error = null;
    });
  }

  void _scrollToSection(GlobalKey? key) {
    if (key == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = key.currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        alignment: 0.08,
      );
    });
  }

  GlobalKey? _identifyInvalidFieldsAndSection(AdminAcademicTerm? candidate) {
    _invalidFields.clear();
    if (_year.text.trim().isEmpty) _invalidFields.add('academicYear');
    if (_name.text.trim().isEmpty) _invalidFields.add('termName');
    if (_dates['startAt'] == null) _invalidFields.add('startAt');
    if (_dates['endAt'] == null) _invalidFields.add('endAt');

    const phaseKeys = [
      'phase1StartAt',
      'phase1EndAt',
      'phase2StartAt',
      'phase2EndAt',
    ];
    const roundKeys = [
      'round1SeniorStartAt',
      'round1JuniorStartAt',
      'round1EndAt',
      'round2SeniorStartAt',
      'round2JuniorStartAt',
      'round2EndAt',
    ];
    for (final k in phaseKeys) {
      if (_dates[k] == null) _invalidFields.add(k);
    }
    for (final k in roundKeys) {
      if (_dates[k] == null) _invalidFields.add(k);
    }

    if (candidate != null) {
      if (!candidate.startAt.isBefore(candidate.endAt)) {
        _invalidFields.addAll(const ['startAt', 'endAt']);
      }
      if (candidate.phase1StartAt != null &&
          candidate.phase1EndAt != null &&
          !candidate.phase1StartAt!.isBefore(candidate.phase1EndAt!)) {
        _invalidFields.addAll(const ['phase1StartAt', 'phase1EndAt']);
      }
      if (candidate.phase2StartAt != null &&
          candidate.phase2EndAt != null &&
          !candidate.phase2StartAt!.isBefore(candidate.phase2EndAt!)) {
        _invalidFields.addAll(const ['phase2StartAt', 'phase2EndAt']);
      }
      if (candidate.phase1EndAt != null &&
          candidate.phase2StartAt != null &&
          !candidate.phase1EndAt!.isBefore(candidate.phase2StartAt!)) {
        _invalidFields.addAll(const ['phase1EndAt', 'phase2StartAt']);
      }
      for (final entry in {
        'phase1StartAt': candidate.phase1StartAt,
        'phase1EndAt': candidate.phase1EndAt,
        'phase2StartAt': candidate.phase2StartAt,
        'phase2EndAt': candidate.phase2EndAt,
      }.entries) {
        final d = entry.value;
        if (d != null &&
            (d.isBefore(candidate.startAt) || d.isAfter(candidate.endAt))) {
          _invalidFields.add(entry.key);
        }
      }
      if (candidate.round1SeniorStartAt != null &&
          candidate.round1JuniorStartAt != null &&
          candidate.round1JuniorStartAt!.isBefore(
            candidate.round1SeniorStartAt!,
          )) {
        _invalidFields.addAll(const [
          'round1SeniorStartAt',
          'round1JuniorStartAt',
        ]);
      }
      if (candidate.round1JuniorStartAt != null &&
          candidate.round1EndAt != null &&
          !candidate.round1JuniorStartAt!.isBefore(candidate.round1EndAt!)) {
        _invalidFields.addAll(const ['round1JuniorStartAt', 'round1EndAt']);
      }
      if (candidate.round2SeniorStartAt != null &&
          candidate.round2JuniorStartAt != null &&
          candidate.round2JuniorStartAt!.isBefore(
            candidate.round2SeniorStartAt!,
          )) {
        _invalidFields.addAll(const [
          'round2SeniorStartAt',
          'round2JuniorStartAt',
        ]);
      }
      if (candidate.round2JuniorStartAt != null &&
          candidate.round2EndAt != null &&
          !candidate.round2JuniorStartAt!.isBefore(candidate.round2EndAt!)) {
        _invalidFields.addAll(const ['round2JuniorStartAt', 'round2EndAt']);
      }
      if (candidate.round1EndAt != null &&
          candidate.round2SeniorStartAt != null &&
          !candidate.round1EndAt!.isBefore(candidate.round2SeniorStartAt!)) {
        _invalidFields.addAll(const ['round1EndAt', 'round2SeniorStartAt']);
      }
    }

    if (_invalidFields.any(
      (k) => const {'academicYear', 'termName', 'startAt', 'endAt'}.contains(k),
    )) {
      return _generalSectionKey;
    }
    if (_invalidFields.any(phaseKeys.contains)) {
      return _phasesSectionKey;
    }
    if (_invalidFields.any(roundKeys.contains)) {
      return _roundsSectionKey;
    }
    return _generalSectionKey;
  }

  GlobalKey? _sectionForBackendError(Object error) {
    if (error is! AppException) return null;
    return switch (error.code.toUpperCase()) {
      'INVALID_TERM' ||
      'TERM_EXISTS' ||
      'INVALID_TERM_STATUS' ||
      'INVALID_MAX_CREDITS' => _generalSectionKey,
      'TEACHING_PHASES_OVERLAP' || 'PHASE_OUTSIDE_TERM' => _phasesSectionKey,
      'INVALID_REGISTRATION_ROUND' ||
      'REGISTRATION_ROUNDS_OVERLAP' => _roundsSectionKey,
      'INVALID_TIME_RANGE' => _generalSectionKey,
      _ => null,
    };
  }

  List<int>? _resolveCourseIdsForSave() {
    if (widget.termId == null) {
      return _selectedCourses.keys.toList(growable: false);
    }
    if (!_termCoursesLoaded) return null;
    final currentIds = _selectedCourses.keys.toSet();
    final unchanged =
        currentIds.length == _initialCourseIds.length &&
        currentIds.containsAll(_initialCourseIds);
    if (unchanged) return null;
    return currentIds.toList(growable: false);
  }

  AdminAcademicTerm? _candidate() {
    if (_dates['startAt'] == null || _dates['endAt'] == null) {
      _error = 'Vui lòng chọn ngày bắt đầu và kết thúc học kỳ.';
      return null;
    }
    return AdminAcademicTerm(
      id: widget.termId,
      academicYear: _year.text,
      termName: _name.text,
      status: _status,
      maxCreditsPerTerm:
          double.tryParse(_credits.text.trim().replaceAll(',', '.')) ?? 28,
      startAt: _dates['startAt']!,
      endAt: _dates['endAt']!,
      phase1StartAt: _dates['phase1StartAt'],
      phase1EndAt: _dates['phase1EndAt'],
      phase2StartAt: _dates['phase2StartAt'],
      phase2EndAt: _dates['phase2EndAt'],
      round1SeniorStartAt: _dates['round1SeniorStartAt'],
      round1JuniorStartAt: _dates['round1JuniorStartAt'],
      round1EndAt: _dates['round1EndAt'],
      round2SeniorStartAt: _dates['round2SeniorStartAt'],
      round2JuniorStartAt: _dates['round2JuniorStartAt'],
      round2EndAt: _dates['round2EndAt'],
      courseIds: _resolveCourseIdsForSave(),
    );
  }

  Future<void> _save() async {
    if (_saving ||
        _loading ||
        _termCoursesLoading ||
        _saveUncertain ||
        _verifyingUncertainSave) {
      return;
    }
    final candidate = _candidate();
    if (candidate == null) {
      final targetSection = _identifyInvalidFieldsAndSection(null);
      setState(() {});
      _scrollToSection(targetSection);
      return;
    }
    final validation = TermFormValidator.validate(candidate);
    if (validation != null) {
      final targetSection = _identifyInvalidFieldsAndSection(candidate);
      setState(() => _error = validation);
      _scrollToSection(targetSection);
      return;
    }
    final saveReq = ++_saveRequest;
    setState(() {
      _saving = true;
      _error = null;
      _invalidFields.clear();
      _saveUncertain = false;
      _uncertainCandidate = null;
    });
    try {
      if (widget.termId == null) {
        await widget.repository
            .createTerm(candidate)
            .timeout(widget.saveTimeout);
      } else {
        await widget.repository
            .updateTerm(candidate)
            .timeout(widget.saveTimeout);
      }
      if (!mounted || saveReq != _saveRequest) return;
      _dirty = false;
      final notice = widget.termId == null
          ? 'Đã thêm học kỳ.'
          : 'Đã lưu thay đổi.';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(notice)));
      Navigator.of(context).pop(true);
    } on TimeoutException {
      if (!mounted || saveReq != _saveRequest) return;
      final message = widget.termId == null
          ? 'Máy chủ phản hồi quá thời gian chờ, chưa xác định học kỳ đã được tạo hay chưa. Vui lòng kiểm tra danh sách học kỳ đã lưu trước khi gửi lại.'
          : 'Máy chủ phản hồi quá thời gian chờ, chưa xác định giao dịch đã lưu thành công hay chưa. Vui lòng tải lại dữ liệu học kỳ trước khi lưu lại.';
      setState(() {
        _saveUncertain = true;
        _uncertainCandidate = candidate;
        _error = message;
      });
    } catch (error) {
      if (!mounted || saveReq != _saveRequest) return;
      final base = termErrorMessage(error);
      final isUncertainTransport =
          error is! ArgumentError &&
          error.runtimeType.toString() != 'AppException' &&
          error.runtimeType.toString() != '_AppExceptionImpl';
      final message = isUncertainTransport
          ? (widget.termId == null
                ? '$base Giao dịch có thể đã được ghi nhận trên máy chủ; vui lòng kiểm tra danh sách học kỳ đã lưu trước khi gửi lại.'
                : '$base Giao dịch có thể đã được ghi nhận trên máy chủ; vui lòng tải lại dữ liệu đã lưu trước khi gửi lại.')
          : base;
      setState(() {
        _saveUncertain = isUncertainTransport;
        _uncertainCandidate = isUncertainTransport ? candidate : null;
        _error = message;
      });
      _scrollToSection(_sectionForBackendError(error));
    } finally {
      if (mounted && saveReq == _saveRequest) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _verifyCreatedTermInList() async {
    if (_verifyingUncertainSave || _saving || widget.termId != null) return;
    final saveReq = ++_saveRequest;
    setState(() => _verifyingUncertainSave = true);
    try {
      final terms = await widget.repository.getTerms();
      if (!mounted || saveReq != _saveRequest) return;
      final targetYear = _year.text.trim();
      final targetName = _name.text.trim();
      final matches = terms
          .where(
            (t) =>
                t.academicYear.trim() == targetYear &&
                t.termName.trim() == targetName,
          )
          .toList();
      var committed = false;
      if (matches.length == 1 && matches.single.id != null) {
        final termId = matches.single.id!;
        final details = await widget.repository.getTermDetails(termId);
        final courses = await widget.repository.getTermCourses(termId);
        if (!mounted || saveReq != _saveRequest) return;
        final expected = _uncertainCandidate;
        committed =
            expected != null &&
            _matchesUncertainSave(details, courses, expected);
      }
      if (committed) {
        _dirty = false;
        _saveUncertain = false;
        _uncertainCandidate = null;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Học kỳ đã được ghi nhận trong danh sách đã lưu.'),
            ),
          );
        Navigator.of(context).pop(true);
        return;
      }
      setState(() {
        _verifyingUncertainSave = false;
        _error =
            'Chưa ghi nhận học kỳ trong danh sách đã lưu. Giao dịch vẫn chưa xác định; vui lòng kiểm tra lại sau.';
      });
    } catch (error) {
      if (!mounted || saveReq != _saveRequest) return;
      setState(() {
        _verifyingUncertainSave = false;
        _error =
            '${termErrorMessage(error)} Chưa thể xác minh danh sách học kỳ đã lưu; chưa mở khóa gửi lại.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.termId != null;
    return AppScaffold(
      blockLeaving: _saving || _verifyingUncertainSave,
      confirmDiscard: _confirmDiscard,
      hasUnsavedChanges: () => _dirty,
      draftChanges: _draftChanges,
      backgroundColor: TermUi.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            TermUi.header(
              context,
              editing ? 'Chỉnh sửa học kỳ' : 'Thêm học kỳ mới',
            ),
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  Text(
                    editing ? 'Chỉnh sửa học kỳ' : 'Thêm học kỳ',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: TermUi.ink,
                    ),
                  ),
                  const Text(
                    'Thiết lập thông tin và các mốc thời gian đào tạo',
                    style: TextStyle(fontSize: 11, color: TermUi.secondary),
                  ),
                  const SizedBox(height: 10),
                  if (_loading)
                    const Center(child: CircularProgressIndicator())
                  else if (_error != null && editing && _dates.isEmpty)
                    Center(
                      child: Column(
                        children: [
                          Text(_error!),
                          TextButton(
                            onPressed: _load,
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    KeyedSubtree(
                      key: _generalSectionKey,
                      child: TermUi.card(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _title('Thông tin chung'),
                            _pair(
                              _textField(
                                'Năm học *',
                                _year,
                                'Ví dụ: 2027–2028',
                                invalid: _invalidFields.contains(
                                  'academicYear',
                                ),
                              ),
                              _textField(
                                'Tên học kỳ *',
                                _name,
                                'Ví dụ: Học kỳ 1',
                                invalid: _invalidFields.contains('termName'),
                              ),
                            ),
                            _pair(
                              _statusField(),
                              _textField(
                                'Tín chỉ tối đa (cố định)',
                                _credits,
                                '28',
                                numeric: true,
                                readOnly: true,
                              ),
                            ),
                            _pair(_dateField('startAt'), _dateField('endAt')),
                            const Padding(
                              padding: EdgeInsets.only(top: 7),
                              child: Text(
                                'Giới hạn tín chỉ tối đa cố định 28 tín chỉ theo quy chế. Khi chọn ngày: bắt đầu 00:00, kết thúc 23:59:59.999 (giờ Việt Nam).',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: TermUi.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 11),
                    TermCourseSelectionCard(
                      searchController: _courseSearch,
                      onSearchChanged: _onCourseSearchChanged,
                      onClearSearch: _clearCourseSearch,
                      selectedCourses: _selectedCourses.values.toList(
                        growable: false,
                      )..sort((a, b) => a.code.compareTo(b.code)),
                      catalogCourses: _catalogCourses,
                      catalogLoading: _catalogLoading,
                      loadingMore: _loadingMoreCatalog,
                      hasMore: _hasMoreCatalog,
                      catalogError: _catalogError,
                      courseWarning: _courseWarning,
                      onRetryCatalog: () => _loadCatalog(reset: true),
                      onLoadMore: () => _loadCatalog(reset: false),
                      onToggleCourse: _toggleCourse,
                      termCoursesLoading: _termCoursesLoading,
                      termCoursesError: _termCoursesError,
                      onRetryTermCourses: editing ? _retryTermCourses : null,
                      supportsPersistence:
                          widget.repository.supportsTermCoursePersistence,
                      disabled: _saving,
                    ),
                    const SizedBox(height: 11),
                    KeyedSubtree(
                      key: _phasesSectionKey,
                      child: TermUi.card(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _title('Hai đợt giảng dạy'),
                            _pair(
                              _dateField('phase1StartAt'),
                              _dateField('phase1EndAt'),
                            ),
                            _pair(
                              _dateField('phase2StartAt'),
                              _dateField('phase2EndAt'),
                            ),
                            const Text(
                              'Ngày của từng đợt nằm trong khoảng học kỳ.',
                              style: TextStyle(
                                fontSize: 10,
                                color: TermUi.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 11),
                    KeyedSubtree(
                      key: _roundsSectionKey,
                      child: TermUi.card(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _title('ĐỢT ĐĂNG KÝ 1'),
                            _pair(
                              _dateField('round1SeniorStartAt'),
                              _dateField('round1JuniorStartAt'),
                            ),
                            _dateField('round1EndAt'),
                            const SizedBox(height: 12),
                            _title('ĐỢT ĐĂNG KÝ 2'),
                            _pair(
                              _dateField('round2SeniorStartAt'),
                              _dateField('round2JuniorStartAt'),
                            ),
                            _dateField('round2EndAt'),
                            const Text(
                              'Các mốc này cần cả ngày và giờ.',
                              style: TextStyle(
                                fontSize: 10,
                                color: TermUi.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      '* Thông tin bắt buộc. Tất cả mốc thời gian cần được cấu hình trước khi lưu.',
                      style: TextStyle(fontSize: 10, color: TermUi.secondary),
                    ),
                    if (_scheduleChanged)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Thay đổi thời gian học kỳ hoặc đợt giảng dạy có thể ảnh hưởng lịch các lớp học phần đã tạo.',
                          style: TextStyle(
                            color: Color(0xFFA46711),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    if (TermFormValidator.windowsOverlapDates(
                      _dates['round1SeniorStartAt'],
                      _dates['round1EndAt'],
                      _dates['round2SeniorStartAt'],
                      _dates['round2EndAt'],
                    ))
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Hai đợt đăng ký đang chồng lấn. Vui lòng kiểm tra.',
                          style: TextStyle(
                            color: Color(0xFFA46711),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    if (_saveUncertain)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Container(
                          key: const ValueKey('f10-save-uncertain'),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0D8),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFFF3C677),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _error ??
                                    'Chưa xác định giao dịch đã lưu thành công hay chưa.',
                                style: const TextStyle(
                                  color: Color(0xFF7A4B0A),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (editing)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    key: const ValueKey('f10-verify-saved'),
                                    onPressed: _saving ? null : _load,
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 15,
                                    ),
                                    label: const Text(
                                      'Tải lại dữ liệu đã lưu',
                                    ),
                                  ),
                                )
                              else
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    key: const ValueKey(
                                      'f10-check-term-list',
                                    ),
                                    onPressed:
                                        (_saving || _verifyingUncertainSave)
                                        ? null
                                        : _verifyCreatedTermInList,
                                    icon: const Icon(
                                      Icons.fact_check_outlined,
                                      size: 15,
                                    ),
                                    label: Text(
                                      _verifyingUncertainSave
                                          ? 'Đang kiểm tra...'
                                          : 'Kiểm tra danh sách học kỳ',
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            if (!_loading && (!editing || _dates.isNotEmpty))
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: TermUi.outline)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!_saveUncertain && _error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 110),
                          child: SingleChildScrollView(
                            child: Container(
                              key: const ValueKey('f10-form-error'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF1F1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFF3B7B7),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 1),
                                    child: Icon(
                                      Icons.error_outline_rounded,
                                      size: 16,
                                      color: Colors.red,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: const TextStyle(
                                        color: Colors.red,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: _saving
                                ? null
                                : () => Navigator.of(context).maybePop(),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFE6EFFD),
                              foregroundColor: TermUi.navy,
                            ),
                            child: const Text('Hủy'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            key: const ValueKey('f10-save'),
                            onPressed:
                                (_saving ||
                                    _termCoursesLoading ||
                                    _saveUncertain ||
                                    _verifyingUncertainSave)
                                ? null
                                : _save,
                            style: FilledButton.styleFrom(
                              backgroundColor: TermUi.navy,
                            ),
                            child: Text(
                              _saving
                                  ? 'Đang lưu...'
                                  : editing
                                  ? 'Lưu thay đổi'
                                  : 'Lưu học kỳ',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _title(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: TermUi.ink,
      ),
    ),
  );
  Widget _pair(Widget left, Widget right) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < 300
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [left, const SizedBox(height: 7), right],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: left),
                const SizedBox(width: 10),
                Expanded(child: right),
              ],
            ),
    ),
  );
  Widget _label(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Container(
          width: 2.5,
          height: 11,
          decoration: BoxDecoration(
            color: TermUi.navy,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: TermUi.ink,
            ),
          ),
        ),
      ],
    ),
  );
  Widget _textField(
    String label,
    TextEditingController controller,
    String hint, {
    bool numeric = false,
    bool readOnly = false,
    bool invalid = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label),
      SizedBox(
        height: 36,
        child: TextField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: numeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          style: TextStyle(
            fontSize: 12,
            color: readOnly ? TermUi.secondary : TermUi.ink,
          ),
          decoration: _decoration(hint, invalid: invalid).copyWith(
            filled: readOnly,
            fillColor: readOnly ? const Color(0xFFF3F6FA) : null,
          ),
        ),
      ),
      if (invalid)
        const Padding(
          padding: EdgeInsets.only(top: 3),
          child: Text(
            'Thông tin bắt buộc',
            style: TextStyle(fontSize: 10, color: Colors.red),
          ),
        ),
    ],
  );
  Widget _statusField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label('Trạng thái'),
      SizedBox(
        height: 36,
        child: DropdownButtonFormField<String>(
          initialValue: _status,
          isExpanded: true,
          decoration: _decoration(''),
          items: const ['PLANNED', 'ACTIVE', 'CLOSED', 'COMPLETED']
              .map(
                (v) => DropdownMenuItem(
                  value: v,
                  child: Text(
                    TermUi.status(v),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() {
            _status = v ?? 'PLANNED';
            _dirty = true;
          }),
        ),
      ),
    ],
  );
  Widget _dateField(String key) {
    final value = _dates[key];
    final hasTime = key.startsWith('round');
    final invalid = _invalidFields.contains(key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(_dateLabels[key]!),
        SizedBox(
          height: 36,
          child: OutlinedButton(
            key: ValueKey('f10-date-$key'),
            onPressed: _saving ? null : () => _pick(key),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.centerLeft,
              side: BorderSide(
                color: invalid ? Colors.red : TermUi.outline,
                width: invalid ? 1.3 : 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value == null
                        ? (hasTime ? 'dd/mm/yyyy hh:mm' : 'dd/mm/yyyy')
                        : hasTime
                        ? TermTime.dateTime(value)
                        : TermTime.date(value),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: value == null
                          ? const Color(0xFF91A0B1)
                          : TermUi.ink,
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: invalid ? Colors.red : TermUi.secondary,
                ),
              ],
            ),
          ),
        ),
        if (invalid)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              value == null
                  ? 'Cần cấu hình mốc này'
                  : 'Mốc thời gian chưa hợp lệ',
              style: const TextStyle(fontSize: 10, color: Colors.red),
            ),
          ),
      ],
    );
  }

  InputDecoration _decoration(String hint, {bool invalid = false}) =>
      InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 11),
        contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: BorderSide(
            color: invalid ? Colors.red : TermUi.outline,
            width: invalid ? 1.3 : 1,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: BorderSide(
            color: invalid ? Colors.red : TermUi.outline,
          ),
        ),
      );
}
