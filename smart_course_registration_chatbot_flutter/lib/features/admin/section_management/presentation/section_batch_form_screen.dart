import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../data/section_management_repository.dart';
import '../domain/admin_course_section.dart';
import 'section_error_message.dart';
import 'section_form_screen.dart';
import 'section_form_validator.dart';
import 'section_ui.dart';

class SectionBatchFormScreen extends StatefulWidget {
  const SectionBatchFormScreen({
    super.key,
    required this.repository,
    this.initialTermId,
    this.initialCourseId,
  });

  final SectionManagementRepository repository;
  final int? initialTermId;
  final int? initialCourseId;

  @override
  State<SectionBatchFormScreen> createState() => _SectionBatchFormScreenState();
}

class _SectionBatchFormScreenState extends State<SectionBatchFormScreen> {
  final _count = TextEditingController(text: '3');
  final _capacity = TextEditingController(text: '40');
  final _minEnrollment = TextEditingController(text: '0');
  final _reserved = TextEditingController(text: '0');
  final _prefix = TextEditingController();

  List<AdminSectionTermOption> _terms = const [];
  List<AdminSectionCourseOption> _courses = const [];
  List<AdminSectionLecturerOption> _lecturers = const [];
  final List<int> _selectedLecturerIds = [];
  List<AdminCourseSection> _createdSections = const [];

  AdminSectionCourseOption? _selectedCourse;
  int? _termId;
  int _teachingPhase = 1;
  String _deliveryMode = 'ONSITE';
  bool _autoAssign = true;

  bool _loading = true;
  bool _saving = false;
  bool _loadedOnce = false;
  bool _termCoursesLoading = false;
  bool _lecturersLoading = false;
  bool _lecturersLoaded = false;

  String? _error;
  String? _termCoursesError;
  String? _lecturersError;

  int _request = 0;
  int _saveRequest = 0;
  int _termCoursesRequest = 0;
  int _lecturersRequest = 0;

  List<Object?>? _initialForm;

  List<Object?> get _formValues => [
    _termId,
    _selectedCourse?.id,
    _teachingPhase,
    _deliveryMode,
    _count.text,
    _capacity.text,
    _minEnrollment.text,
    _reserved.text,
    _prefix.text,
    _autoAssign,
    ..._selectedLecturerIds,
  ];

  bool get _isOnline => _deliveryMode == 'ONLINE';

  bool get _selectedCourseCanOpenOnline =>
      _selectedCourse?.canOpenOnline == true;

  bool get _blockedByApi =>
      !widget.repository.supportsBatchCreation ||
      !widget.repository.supportsLecturerCatalog;

  List<AdminSectionCourseOption> get _activeCourses =>
      _courses.where((c) => c.isActive).toList(growable: false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(covariant SectionBatchFormScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository) ||
        oldWidget.initialTermId != widget.initialTermId) {
      _request++;
      _saveRequest++;
      _termCoursesRequest++;
      _lecturersRequest++;
      _saving = false;
      _loadedOnce = false;
      _initialForm = null;
      _selectedCourse = null;
      _deliveryMode = 'ONSITE';
      _selectedLecturerIds.clear();
      _createdSections = const [];
      _courses = const [];
      _terms = const [];
      _lecturers = const [];
      _lecturersLoading = false;
      _lecturersLoaded = false;
      _error = null;
      _termCoursesError = null;
      _lecturersError = null;
      _load();
    }
  }

  @override
  void dispose() {
    _request++;
    _saveRequest++;
    _termCoursesRequest++;
    _lecturersRequest++;
    _count.dispose();
    _capacity.dispose();
    _minEnrollment.dispose();
    _reserved.dispose();
    _prefix.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    final courseReq = ++_termCoursesRequest;
    ++_lecturersRequest;
    setState(() {
      _loading = true;
      _error = null;
      _termCoursesError = null;
      _termCoursesLoading = false;
      _lecturersError = null;
      _lecturersLoading = false;
      _lecturersLoaded = false;
    });
    try {
      final terms = await widget.repository.getTerms();
      if (!mounted || request != _request) return;

      final preferredTerm =
          widget.initialTermId != null &&
              terms.any((t) => t.id == widget.initialTermId)
          ? widget.initialTermId
          : (terms.isNotEmpty ? terms.first.id : null);

      List<AdminSectionCourseOption> loadedCourses = const [];
      String? termCoursesError;
      if (preferredTerm != null) {
        try {
          loadedCourses = await widget.repository.getTermCourses(preferredTerm);
        } catch (courseError) {
          termCoursesError = sectionErrorMessage(courseError);
        }
      }

      if (!mounted || request != _request || courseReq != _termCoursesRequest) {
        return;
      }

      final initialCourse = widget.initialCourseId == null
          ? null
          : loadedCourses
                .where((c) => c.id == widget.initialCourseId && c.isActive)
                .cast<AdminSectionCourseOption?>()
                .firstOrNull;
      setState(() {
        _terms = terms;
        _termId = preferredTerm;
        _courses = loadedCourses;
        _termCoursesError = termCoursesError;
        _termCoursesLoading = false;
        _selectedCourse = initialCourse;
        if (initialCourse == null || !initialCourse.canOpenOnline) {
          _deliveryMode = 'ONSITE';
        }
        _lecturers = const [];
        _selectedLecturerIds.clear();
        _initialForm = _formValues;
        _loadedOnce = true;
        _loading = false;
      });
      if (initialCourse != null &&
          preferredTerm != null &&
          widget.repository.supportsLecturerCatalog) {
        await _loadEligibleLecturers(
          courseId: initialCourse.id,
          termId: preferredTerm,
        );
      }
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = sectionErrorMessage(error);
        _loading = false;
      });
    }
  }

  Future<void> _onTermChanged(int? nextTermId) async {
    if (nextTermId == _termId) return;
    final courseReq = ++_termCoursesRequest;
    ++_lecturersRequest;
    final previousCourse = _selectedCourse;
    final previousSelectedLecturers = List<int>.from(_selectedLecturerIds);

    setState(() {
      _termId = nextTermId;
      _courses = const [];
      _termCoursesError = null;
      _termCoursesLoading = nextTermId != null;
      _selectedCourse = null;
      _deliveryMode = 'ONSITE';
      _lecturers = const [];
      _lecturersError = null;
      _lecturersLoading = false;
      _lecturersLoaded = false;
      _selectedLecturerIds.clear();
      _error = null;
    });
    if (nextTermId == null) return;
    await _fetchTermCourses(
      nextTermId,
      courseReq,
      previousCourse: previousCourse,
      previousSelectedLecturers: previousSelectedLecturers,
    );
  }

  Future<void> _retryTermCourses() async {
    final currentTermId = _termId;
    if (currentTermId == null || _termCoursesLoading) return;
    final courseReq = ++_termCoursesRequest;
    setState(() {
      _termCoursesLoading = true;
      _termCoursesError = null;
      _error = null;
    });
    await _fetchTermCourses(currentTermId, courseReq);
  }

  Future<void> _fetchTermCourses(
    int targetTermId,
    int courseReq, {
    AdminSectionCourseOption? previousCourse,
    List<int>? previousSelectedLecturers,
  }) async {
    try {
      final loaded = await widget.repository.getTermCourses(targetTermId);
      if (!mounted || courseReq != _termCoursesRequest) return;
      final nextSelected = previousCourse == null
          ? null
          : loaded
                .where((c) => c.id == previousCourse.id && c.isActive)
                .cast<AdminSectionCourseOption?>()
                .firstOrNull;
      setState(() {
        _courses = loaded;
        _selectedCourse = nextSelected;
        if (nextSelected == null || !nextSelected.canOpenOnline) {
          _deliveryMode = 'ONSITE';
        }
        _termCoursesLoading = false;
        _termCoursesError = null;
      });
      if (nextSelected != null && widget.repository.supportsLecturerCatalog) {
        await _loadEligibleLecturers(
          courseId: nextSelected.id,
          termId: targetTermId,
          preferredLecturerIds: previousSelectedLecturers,
        );
      }
    } catch (error) {
      if (!mounted || courseReq != _termCoursesRequest) return;
      setState(() {
        _courses = const [];
        _selectedCourse = null;
        _termCoursesLoading = false;
        _termCoursesError = sectionErrorMessage(error);
      });
    }
  }

  Future<void> _loadEligibleLecturers({
    required int courseId,
    required int termId,
    List<int>? preferredLecturerIds,
  }) async {
    final lectReq = ++_lecturersRequest;
    if (!widget.repository.supportsLecturerCatalog) {
      setState(() {
        _lecturers = const [];
        _lecturersLoading = false;
        _lecturersError = null;
        _lecturersLoaded = false;
        _selectedLecturerIds.clear();
      });
      return;
    }
    setState(() {
      _lecturersLoading = true;
      _lecturersError = null;
    });
    try {
      final loaded = await widget.repository.getEligibleLecturers(
        courseId: courseId,
        termId: termId,
      );
      if (!mounted || lectReq != _lecturersRequest) return;
      final validIds = loaded.map((l) => l.id).toSet();
      final sourceOrder = _selectedLecturerIds.isNotEmpty
          ? List<int>.from(_selectedLecturerIds)
          : (preferredLecturerIds ?? const <int>[]);
      setState(() {
        _lecturers = loaded;
        _lecturersLoading = false;
        _lecturersError = null;
        _lecturersLoaded = true;
        _selectedLecturerIds
          ..clear()
          ..addAll(sourceOrder.where(validIds.contains));
      });
    } catch (error) {
      if (!mounted || lectReq != _lecturersRequest) return;
      setState(() {
        _lecturers = const [];
        _lecturersLoading = false;
        _lecturersLoaded = false;
        _lecturersError = sectionErrorMessage(error);
        _selectedLecturerIds.clear();
      });
    }
  }

  Future<void> _retryEligibleLecturers() async {
    final course = _selectedCourse;
    final termId = _termId;
    if (course == null || termId == null || _lecturersLoading) return;
    setState(() => _error = null);
    await _loadEligibleLecturers(courseId: course.id, termId: termId);
  }

  Future<void> _pickCourse() async {
    if (_termId == null || _termCoursesLoading) return;
    final chosen = await showModalBottomSheet<AdminSectionCourseOption>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SectionCoursePickerSheet(courses: _activeCourses),
    );
    if (chosen != null && mounted) {
      final changed = chosen.id != _selectedCourse?.id;
      final previousSelected = List<int>.from(_selectedLecturerIds);
      setState(() {
        _selectedCourse = chosen;
        if (!chosen.canOpenOnline && _deliveryMode == 'ONLINE') {
          _deliveryMode = 'ONSITE';
        }
        _error = null;
        if (changed) {
          _selectedLecturerIds.clear();
        }
      });
      if (_termId != null &&
          (changed || (!_lecturersLoaded && !_lecturersLoading))) {
        await _loadEligibleLecturers(
          courseId: chosen.id,
          termId: _termId!,
          preferredLecturerIds: previousSelected,
        );
      }
    }
  }

  void _toggleLecturer(int lecturerId) {
    if (_saving) return;
    setState(() {
      if (_selectedLecturerIds.contains(lecturerId)) {
        _selectedLecturerIds.remove(lecturerId);
      } else {
        _selectedLecturerIds.add(lecturerId);
      }
      _error = null;
    });
  }

  AdminSectionBatchInput? _buildCandidate() {
    final count = int.tryParse(_count.text.trim());
    if (count == null) {
      _error = 'Số lớp cần tạo phải là số nguyên từ 1 đến 50.';
      return null;
    }
    final cap = int.tryParse(_capacity.text.trim());
    final minEnroll = int.tryParse(_minEnrollment.text.trim());
    final res = int.tryParse(
      _reserved.text.trim().isEmpty ? '0' : _reserved.text.trim(),
    );
    if (cap == null || minEnroll == null || res == null) {
      _error = 'Sĩ số tối đa, tối thiểu và chỗ dự phòng phải là số nguyên.';
      return null;
    }
    final prefixText = _prefix.text.trim();
    return AdminSectionBatchInput(
      termId: _termId ?? 0,
      courseId: _selectedCourse?.id ?? 0,
      teachingPhase: _teachingPhase,
      count: count,
      lecturerIds: _autoAssign
          ? const <int>[]
          : List<int>.unmodifiable(_selectedLecturerIds),
      capacity: cap,
      minimumEnrollment: minEnroll,
      reservedSeats: res,
      sectionCodePrefix: prefixText.isEmpty ? null : prefixText,
      deliveryMode: _deliveryMode,
    );
  }

  Future<void> _submit() async {
    if (_saving || _loading || _blockedByApi) return;
    if (_termCoursesLoading) {
      setState(() {
        _error = 'Đang tải danh sách môn mở của học kỳ. Vui lòng chờ.';
      });
      return;
    }
    if (_termCoursesError != null) {
      setState(() => _error = _termCoursesError);
      return;
    }
    if (!_autoAssign) {
      if (_lecturersLoading) {
        setState(() {
          _error = 'Đang tải danh sách giảng viên phù hợp. Vui lòng chờ.';
        });
        return;
      }
      if (_lecturersError != null) {
        setState(() => _error = _lecturersError);
        return;
      }
    }

    final candidate = _buildCandidate();
    if (candidate == null) {
      setState(() {});
      return;
    }
    final validation = SectionFormValidator.validateBatch(
      candidate,
      manualLecturerSelection: !_autoAssign,
    );
    if (validation != null) {
      setState(() => _error = validation);
      return;
    }

    final offered = _courses
        .where((c) => c.id == candidate.courseId)
        .cast<AdminSectionCourseOption?>()
        .firstOrNull;
    if (offered == null) {
      setState(() {
        _error =
            'Môn học chưa được cấu hình mở trong học kỳ này. Vui lòng cập nhật học kỳ tại Quản lý học kỳ (F10).';
      });
      return;
    }
    if (!offered.isActive) {
      setState(() {
        _error =
            'Môn học đã ngừng hoạt động, không thể tạo lớp mới hoặc đổi sang môn này.';
      });
      return;
    }
    if (candidate.isOnline && !offered.canOpenOnline) {
      setState(() {
        _deliveryMode = 'ONSITE';
        _error =
            'Môn học này chỉ được học trực tiếp, không được mở lớp trực tuyến.';
      });
      return;
    }

    final saveReq = ++_saveRequest;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final created = await widget.repository.createSectionsBatch(candidate);
      if (!mounted || saveReq != _saveRequest) return;
      final codesSummary = created.map((s) => s.sectionCode).join(', ');
      final message = created.isEmpty
          ? 'Đã xử lý tạo lớp hàng loạt.'
          : 'Đã tạo ${created.length} lớp học phần (Nháp): $codesSummary';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));

      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(created);
      } else {
        setState(() {
          _createdSections = created;
          _initialForm = _formValues;
        });
      }
    } catch (error) {
      if (!mounted || saveReq != _saveRequest) return;
      final message = sectionErrorMessage(error);
      setState(() {
        _error = message;
        _createdSections = const [];
      });
    } finally {
      if (mounted && saveReq == _saveRequest) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final submitDisabled =
        _saving ||
        _blockedByApi ||
        _termCoursesLoading ||
        _termCoursesError != null ||
        (!_autoAssign && (_lecturersLoading || _lecturersError != null));

    return AppScaffold(
      blockLeaving: _saving,
      draftChanges: Listenable.merge([
        _count,
        _capacity,
        _minEnrollment,
        _reserved,
        _prefix,
      ]),
      hasUnsavedChanges: () =>
          _initialForm != null && !listEquals(_initialForm, _formValues),
      backgroundColor: SectionUi.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            SectionUi.header(context, 'Tạo nhiều lớp học phần'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  const Text(
                    'Tạo nhiều lớp học phần',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: SectionUi.ink,
                    ),
                  ),
                  const Text(
                    'Tạo hàng loạt lớp Nháp (chưa có lịch học) cùng môn và học kỳ',
                    style: TextStyle(fontSize: 11, color: SectionUi.secondary),
                  ),
                  const SizedBox(height: 12),
                  if (_loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_error != null && !_loadedOnce)
                    Center(
                      child: Column(
                        children: [
                          Text(_error!, textAlign: TextAlign.center),
                          TextButton(
                            onPressed: _load,
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    if (_createdSections.isNotEmpty) ...[
                      BatchCreatedSummaryCard(
                        sections: _createdSections,
                        onDismiss: () =>
                            setState(() => _createdSections = const []),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_blockedByApi) ...[
                      Container(
                        key: const ValueKey('f11-batch-api-blocked'),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: SectionUi.amberSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: SectionUi.amber.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Text(
                          'Chức năng tạo nhiều lớp học phần chưa được cấu hình RPC.',
                          style: TextStyle(fontSize: 11, color: SectionUi.ink),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    _generalBatchCard(),
                    const SizedBox(height: 12),
                    _lecturerAssignmentCard(),
                    const SizedBox(height: 12),
                    _draftNoticeCard(),
                  ],
                ],
              ),
            ),
            if (!_loading && _loadedOnce)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: SectionUi.outline)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 110),
                          child: SingleChildScrollView(
                            child: Container(
                              key: const ValueKey('f11-batch-error'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: SectionUi.redSoft,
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
                                      color: SectionUi.red,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: const TextStyle(
                                        color: SectionUi.red,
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
                            key: const ValueKey('f11-batch-cancel'),
                            onPressed: _saving
                                ? null
                                : () => Navigator.of(context).maybePop(),
                            style: FilledButton.styleFrom(
                              backgroundColor: SectionUi.blueSoft,
                              foregroundColor: SectionUi.navy,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: const Text('Hủy'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            key: const ValueKey('f11-batch-save'),
                            onPressed: submitDisabled ? null : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: SectionUi.navy,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: Text(
                              _saving ? 'Đang tạo...' : 'Tạo nhiều lớp',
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

  Widget _generalBatchCard() {
    final termIds = _terms.map((t) => t.id).toSet();
    final safeTermId = termIds.contains(_termId) ? _termId : null;

    return SectionUi.card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin học phần và số lượng lớp',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: SectionUi.ink,
            ),
          ),
          const SizedBox(height: 8),
          _pair(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Học kỳ *'),
                InputDecorator(
                  decoration: _decoration(''),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      key: const ValueKey('f11-batch-term-dropdown'),
                      value: safeTermId,
                      hint: const Text(
                        'Chọn học kỳ',
                        style: TextStyle(
                          fontSize: 11,
                          color: SectionUi.secondary,
                        ),
                      ),
                      isExpanded: true,
                      isDense: true,
                      items: _terms
                          .map(
                            (t) => DropdownMenuItem<int>(
                              value: t.id,
                              child: Text(
                                t.label,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _saving ? null : _onTermChanged,
                    ),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Đợt học *'),
                InputDecorator(
                  decoration: _decoration(''),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      key: const ValueKey('f11-batch-phase-dropdown'),
                      value: _teachingPhase,
                      isExpanded: true,
                      isDense: true,
                      items: const [
                        DropdownMenuItem(
                          value: 1,
                          child: Text('Đợt 1', style: TextStyle(fontSize: 12)),
                        ),
                        DropdownMenuItem(
                          value: 2,
                          child: Text('Đợt 2', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                      onChanged: _saving
                          ? null
                          : (v) => setState(() => _teachingPhase = v ?? 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _label('Môn học mở trong học kỳ *'),
          OutlinedButton(
            key: const ValueKey('f11-batch-pick-course'),
            onPressed:
                (_saving ||
                    _termId == null ||
                    _termCoursesLoading ||
                    _termCoursesError != null)
                ? null
                : _pickCourse,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              alignment: Alignment.centerLeft,
              side: const BorderSide(color: SectionUi.outline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedCourse?.name ?? 'Chọn môn học',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: _selectedCourse == null
                              ? FontWeight.w400
                              : FontWeight.w600,
                          color: _selectedCourse == null
                              ? SectionUi.secondary
                              : SectionUi.ink,
                        ),
                      ),
                      if (_selectedCourse != null)
                        Text(
                          '${_selectedCourse!.code} · ${_selectedCourse!.credits} tín chỉ',
                          style: const TextStyle(
                            fontSize: 10,
                            color: SectionUi.secondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: SectionUi.secondary,
                ),
              ],
            ),
          ),
          if (_termCoursesLoading)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                key: const ValueKey('f11-batch-term-courses-loading'),
                children: const [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Đang tải danh sách môn mở của học kỳ...',
                      style: TextStyle(
                        fontSize: 11,
                        color: SectionUi.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (_termCoursesError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                key: const ValueKey('f11-batch-term-courses-error'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF3B7B7)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _termCoursesError!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: SectionUi.red,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      key: const ValueKey('f11-batch-term-courses-retry'),
                      onPressed: _saving ? null : _retryTermCourses,
                      icon: const Icon(Icons.refresh_rounded, size: 15),
                      label: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            )
          else if (_termId != null && _activeCourses.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                key: const ValueKey('f11-batch-term-courses-empty'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: SectionUi.amberSoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: SectionUi.amber.withValues(alpha: 0.35),
                  ),
                ),
                child: const Text(
                  'Học kỳ này chưa có môn học đang hoạt động được cấu hình mở. Vui lòng cập nhật danh sách môn học tại Quản lý học kỳ (F10).',
                  style: TextStyle(fontSize: 11, color: SectionUi.ink),
                ),
              ),
            ),
          const SizedBox(height: 10),
          _label('Hình thức giảng dạy *'),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                key: const ValueKey('f11-batch-delivery-onsite'),
                label: const Text('Trực tiếp', style: TextStyle(fontSize: 11)),
                selected: !_isOnline,
                onSelected: _saving
                    ? null
                    : (_) => setState(() {
                        _deliveryMode = 'ONSITE';
                        _error = null;
                      }),
              ),
              ChoiceChip(
                key: const ValueKey('f11-batch-delivery-online'),
                label: const Text('Trực tuyến', style: TextStyle(fontSize: 11)),
                selected: _isOnline,
                onSelected: (_saving || !_selectedCourseCanOpenOnline)
                    ? null
                    : (_) => setState(() {
                        _deliveryMode = 'ONLINE';
                        _error = null;
                      }),
              ),
            ],
          ),
          if (_selectedCourse != null && !_selectedCourseCanOpenOnline)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'Môn học này chỉ được mở hình thức Trực tiếp theo quy tắc từ Backend.',
                key: ValueKey('f11-batch-delivery-online-locked'),
                style: TextStyle(fontSize: 10, color: SectionUi.secondary),
              ),
            ),
          if (_isOnline)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'Toàn bộ lớp trong đợt tạo sẽ ở hình thức Trực tuyến (Nháp); không cần phòng học khi bổ sung lịch và mở lớp.',
                key: ValueKey('f11-batch-delivery-online-note'),
                style: TextStyle(fontSize: 10, color: SectionUi.green),
              ),
            ),
          const SizedBox(height: 10),
          _pair(
            _textField(
              'Số lớp cần tạo (1–50) *',
              _count,
              'Từ 1 đến 50',
              numeric: true,
              fieldKey: const ValueKey('f11-batch-count-field'),
            ),
            _textField(
              'Tiền tố mã lớp (tùy chọn)',
              _prefix,
              'Để trống = mã môn (tối đa 40 ký tự)',
              fieldKey: const ValueKey('f11-batch-prefix-field'),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Backend tự sinh mã lớp theo dạng <tiền tố>-NN nối tiếp số lớn nhất đã có trong học kỳ.',
              style: TextStyle(fontSize: 10, color: SectionUi.secondary),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _textField(
                  'Sức chứa tối đa *',
                  _capacity,
                  '40',
                  numeric: true,
                  fieldKey: const ValueKey('f11-batch-capacity-field'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _textField(
                  'Sĩ số tối thiểu *',
                  _minEnrollment,
                  '0',
                  numeric: true,
                  fieldKey: const ValueKey('f11-batch-min-field'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _textField(
                  'Chỗ dự phòng',
                  _reserved,
                  '0',
                  numeric: true,
                  fieldKey: const ValueKey('f11-batch-reserved-field'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _lecturerAssignmentCard() {
    final byId = {for (final l in _lecturers) l.id: l};

    return SectionUi.card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Phân công giảng viên theo bộ môn',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: SectionUi.ink,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                key: const ValueKey('f11-batch-mode-auto'),
                label: const Text(
                  'Phân công tự động',
                  style: TextStyle(fontSize: 11),
                ),
                selected: _autoAssign,
                onSelected: _saving
                    ? null
                    : (_) => setState(() {
                        _autoAssign = true;
                        _error = null;
                      }),
              ),
              ChoiceChip(
                key: const ValueKey('f11-batch-mode-manual'),
                label: const Text(
                  'Chọn giảng viên thủ công',
                  style: TextStyle(fontSize: 11),
                ),
                selected: !_autoAssign,
                onSelected: _saving
                    ? null
                    : (_) => setState(() {
                        _autoAssign = false;
                        _error = null;
                      }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_selectedCourse == null || _termId == null)
            Container(
              key: const ValueKey('f11-batch-lecturer-awaiting-course'),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6FA),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: SectionUi.outline),
              ),
              child: const Text(
                'Chọn học kỳ và môn học để tải danh sách giảng viên đủ điều kiện.',
                style: TextStyle(fontSize: 11, color: SectionUi.secondary),
              ),
            )
          else if (_lecturersLoading)
            Container(
              key: const ValueKey('f11-batch-lecturers-loading'),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6FA),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: SectionUi.outline),
              ),
              child: const Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Đang tải danh sách giảng viên phù hợp...',
                      style: TextStyle(
                        fontSize: 11,
                        color: SectionUi.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (_lecturersError != null)
            Container(
              key: const ValueKey('f11-batch-lecturers-error'),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFF3B7B7)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _lecturersError!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: SectionUi.red,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    key: const ValueKey('f11-batch-lecturers-retry'),
                    onPressed: _saving ? null : _retryEligibleLecturers,
                    icon: const Icon(Icons.refresh_rounded, size: 15),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
            )
          else if (_lecturers.isEmpty)
            Container(
              key: const ValueKey('f11-batch-lecturers-empty'),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: SectionUi.amberSoft,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: SectionUi.amber.withValues(alpha: 0.35),
                ),
              ),
              child: const Text(
                'Không có giảng viên đang hoạt động thuộc bộ môn phụ trách môn học này.',
                style: TextStyle(fontSize: 11, color: SectionUi.ink),
              ),
            )
          else if (_autoAssign)
            Container(
              key: const ValueKey('f11-batch-auto-summary'),
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: SectionUi.blueSoft.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: SectionUi.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hệ thống tự động phân công từ ${_lecturers.length} giảng viên đủ điều kiện (ưu tiên đúng bộ môn và ít lớp nhất trong học kỳ).',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: SectionUi.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ứng dụng truyền danh sách rỗng để Backend trực tiếp thực hiện phân công.',
                    style: TextStyle(fontSize: 10, color: SectionUi.secondary),
                  ),
                ],
              ),
            )
          else ...[
            if (_selectedLecturerIds.isNotEmpty) ...[
              Container(
                key: const ValueKey('f11-batch-selected-order'),
                width: double.infinity,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: SectionUi.blueSoft.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: SectionUi.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Thứ tự xoay vòng (${_selectedLecturerIds.length} giảng viên):',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: SectionUi.navy,
                            ),
                          ),
                        ),
                        TextButton(
                          key: const ValueKey('f11-batch-clear-lecturers'),
                          onPressed: _saving
                              ? null
                              : () => setState(_selectedLecturerIds.clear),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: const Size(0, 26),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Bỏ chọn tất cả',
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (
                          var i = 0;
                          i < _selectedLecturerIds.length;
                          i++
                        ) ...[
                          InputChip(
                            key: ValueKey(
                              'f11-batch-order-chip-${_selectedLecturerIds[i]}',
                            ),
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              '${i + 1}. ${byId[_selectedLecturerIds[i]]?.label ?? '#${_selectedLecturerIds[i]}'}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            onDeleted: _saving
                                ? null
                                : () =>
                                      _toggleLecturer(_selectedLecturerIds[i]),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Thứ tự lựa chọn được giữ nguyên để Backend phân công xoay vòng cho từng lớp.',
                      style: TextStyle(
                        fontSize: 10,
                        color: SectionUi.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ] else
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'Chọn một hoặc nhiều giảng viên theo thứ tự ưu tiên từ Backend bên dưới:',
                  style: TextStyle(fontSize: 11, color: SectionUi.secondary),
                ),
              ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: SectionUi.outline),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < _lecturers.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, color: SectionUi.outline),
                    _lecturerOptionTile(_lecturers[i]),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _lecturerOptionTile(AdminSectionLecturerOption lecturer) {
    final orderIndex = _selectedLecturerIds.indexOf(lecturer.id);
    final selected = orderIndex >= 0;
    return InkWell(
      key: ValueKey('f11-batch-lecturer-${lecturer.id}'),
      onTap: _saving ? null : () => _toggleLecturer(lecturer.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? SectionUi.navy : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: selected ? SectionUi.navy : SectionUi.outline,
                ),
              ),
              child: selected
                  ? Text(
                      '${orderIndex + 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.add_rounded,
                      size: 15,
                      color: SectionUi.secondary,
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lecturer.label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: SectionUi.ink,
                    ),
                  ),
                  Text(
                    'Mã: ${lecturer.code} · Bộ môn: ${lecturer.departmentLabel} · Đang phụ trách: ${lecturer.workloadLabel}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: SectionUi.secondary,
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

  Widget _draftNoticeCard() => SectionUi.card(
    const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 18, color: SectionUi.navy),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Tất cả lớp vừa tạo đều ở trạng thái Nháp (DRAFT) và chưa có lịch học. Sau khi tạo xong, mở chi tiết hoặc chỉnh sửa từng lớp để thêm lịch học rồi thực hiện Mở lớp.',
            style: TextStyle(fontSize: 11, color: SectionUi.ink),
          ),
        ),
      ],
    ),
  );

  Widget _pair(Widget left, Widget right) => LayoutBuilder(
    builder: (context, constraints) => constraints.maxWidth < 300
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [left, const SizedBox(height: 8), right],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: left),
              const SizedBox(width: 10),
              Expanded(child: right),
            ],
          ),
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Container(
          width: 2.5,
          height: 11,
          decoration: BoxDecoration(
            color: SectionUi.navy,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: SectionUi.ink,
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
    Key? fieldKey,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label),
      SizedBox(
        height: 40,
        child: TextField(
          key: fieldKey,
          controller: controller,
          enabled: !_saving,
          keyboardType: numeric ? TextInputType.number : TextInputType.text,
          style: const TextStyle(fontSize: 12),
          decoration: _decoration(hint),
        ),
      ),
    ],
  );

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 11),
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: SectionUi.outline),
    ),
  );
}

class BatchCreatedSummaryCard extends StatelessWidget {
  const BatchCreatedSummaryCard({
    super.key,
    required this.sections,
    this.onOpenSection,
    this.onDismiss,
  });

  final List<AdminCourseSection> sections;
  final ValueChanged<AdminCourseSection>? onOpenSection;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('f11-batch-result-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: SectionUi.greenSoft.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SectionUi.green.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 18,
                color: SectionUi.green,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Đã tạo ${sections.length} lớp học phần (Nháp · Chưa có lịch học)',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: SectionUi.ink,
                  ),
                ),
              ),
              if (onDismiss != null)
                IconButton(
                  key: const ValueKey('f11-batch-result-dismiss'),
                  tooltip: 'Ẩn thông báo',
                  visualDensity: VisualDensity.compact,
                  onPressed: onDismiss,
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Mã lớp thực tế từ Backend. Chọn từng lớp để thêm lịch học trước khi mở lớp:',
            style: TextStyle(fontSize: 11, color: SectionUi.secondary),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) const Divider(height: 12, color: SectionUi.outline),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              sections[i].sectionCode,
                              key: ValueKey(
                                'f11-batch-created-code-${sections[i].sectionCode}',
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: SectionUi.ink,
                              ),
                            ),
                          ),
                          if (sections[i].isOnline) ...[
                            const SizedBox(width: 6),
                            SectionUi.deliveryPill(sections[i].deliveryMode),
                          ],
                          const SizedBox(width: 8),
                          SectionUi.statusPill(sections[i].status),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${sections[i].lecturerDisplay} · ${SectionUi.primarySchedule(sections[i].timetable, isOnline: sections[i].isOnline)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: SectionUi.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onOpenSection != null && sections[i].id != null)
                  TextButton(
                    key: ValueKey(
                      'f11-batch-open-section-${sections[i].sectionCode}',
                    ),
                    onPressed: () => onOpenSection!(sections[i]),
                    child: const Text(
                      'Hoàn thiện ›',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
