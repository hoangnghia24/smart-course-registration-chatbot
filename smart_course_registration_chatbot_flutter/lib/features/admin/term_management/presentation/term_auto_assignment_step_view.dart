import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../data/auto_assignment_repository.dart';
import '../domain/admin_academic_term.dart';
import '../domain/admin_term_course.dart';
import 'term_ui.dart';

/// Môn bắt buộc hợp lệ từ giao giữa phiên bản CTĐT và danh sách môn mở của kỳ.
class AutoAssignmentCourseChoice {
  const AutoAssignmentCourseChoice({
    required this.courseId,
    required this.code,
    required this.name,
    required this.credits,
    required this.semester,
  });

  final int courseId;
  final String code;
  final String name;
  final int credits;
  final int semester;
}

/// Sinh 4 năm tuyển sinh gần nhất từ năm học (vd: `2026-2027` -> `[2023, 2024, 2025, 2026]`).
List<int> deriveAdmissionYears(String academicYear, {DateTime? fallbackNow}) {
  final match = RegExp(r'(19|20)\d{2}').firstMatch(academicYear);
  final startYear = match != null
      ? int.parse(match.group(0)!)
      : (fallbackNow ?? DateTime.now()).year;
  return [startYear - 3, startYear - 2, startYear - 1, startYear];
}

/// Lấy giao giữa môn bắt buộc trong phiên bản CTĐT và danh sách môn mở trong học kỳ.
List<AutoAssignmentCourseChoice> intersectRequiredOfferedCourses({
  required List<AdminCurriculumItemDto> curriculumItems,
  required List<AdminTermCourse> termCourses,
}) {
  final offeredById = {for (final c in termCourses) c.courseId: c};
  final byCourseId = <int, AutoAssignmentCourseChoice>{};
  for (final item in curriculumItems) {
    if (!item.isRequired) continue;
    final offered = offeredById[item.courseId];
    if (offered == null) continue;
    final existing = byCourseId[item.courseId];
    if (existing == null || item.semester < existing.semester) {
      byCourseId[item.courseId] = AutoAssignmentCourseChoice(
        courseId: offered.courseId,
        code: offered.code,
        name: offered.name,
        credits: offered.credits,
        semester: item.semester,
      );
    }
  }
  final result = byCourseId.values.toList(growable: false)
    ..sort((a, b) {
      final bySem = a.semester.compareTo(b.semester);
      if (bySem != 0) return bySem;
      return a.code.compareTo(b.code);
    });
  return result;
}

String autoAssignmentErrorMessage(Object error) {
  if (error is AppException) {
    return switch (error.code.toUpperCase()) {
      'AUTO_ASSIGNMENT_CLOSED' =>
        'Đã quá hạn xác nhận phân lớp tự động (sau giờ mở đợt 1 năm 3+).',
      'PLANNED_SEMESTER_UNRESOLVED' =>
        'Không xác định được học kỳ kế hoạch cho khóa tuyển sinh và phiên bản CTĐT đã chọn.',
      'INVALID_AUTO_ASSIGNMENT_REQUEST' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Tham số phân lớp tự động không hợp lệ.',
      'NO_ELIGIBLE_SECTIONS' =>
        'Không có lớp học phần hợp lệ (đã có lịch học) để phân lớp cho môn này.',
      'SECTION_NOT_OPENED' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Lớp còn là bản nháp, cần mở lớp trước khi phân lớp.',
      'PREVIOUS_GRADES_NOT_FINAL' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Học kỳ trước còn lớp chưa công bố hết điểm nên chưa thể phân lớp tự động.',
      'COURSE_NOT_OFFERED_IN_TERM' =>
        'Môn học chưa được cấu hình mở trong học kỳ này.',
      'TERM_NOT_FOUND' => 'Không tìm thấy học kỳ.',
      'COURSE_NOT_FOUND' => 'Không tìm thấy môn học.',
      'CURRICULUM_VERSION_NOT_FOUND' => 'Không tìm thấy phiên bản CTĐT.',
      'FORBIDDEN' ||
      'ADMIN_NOT_FOUND' ||
      'ACCOUNT_INACTIVE' ||
      'ACCOUNT_NOT_PROVISIONED' =>
        'Tài khoản không có quyền thực hiện phân lớp tự động.',
      'AUTH_REQUIRED' => 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      _ =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Không thể thực hiện phân lớp tự động. Vui lòng thử lại.',
    };
  }
  return 'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng và thử lại.';
}

class TermAutoAssignmentStepView extends StatefulWidget {
  const TermAutoAssignmentStepView({
    super.key,
    required this.term,
    required this.termCourses,
    this.repository,
    this.nowProvider,
    this.onJumpToSections,
    this.revision = 0,
  });

  final AdminAcademicTerm term;
  final List<AdminTermCourse> termCourses;
  final AutoAssignmentRepository? repository;
  final DateTime Function()? nowProvider;
  final ValueChanged<int>? onJumpToSections;
  final int revision;

  @override
  State<TermAutoAssignmentStepView> createState() =>
      _TermAutoAssignmentStepViewState();
}

class _TermAutoAssignmentStepViewState
    extends State<TermAutoAssignmentStepView> {
  static const int _customYearSentinel = -1;

  final _customYearController = TextEditingController();

  List<AdminCurriculumDto> _curriculums = const [];
  List<int> _presetYears = const [];
  AdminCurriculumDto? _selectedCurriculum;
  int? _selectedYear;
  bool _usingCustomYear = false;
  String? _customYearError;

  int? _selectedVersionId;
  bool _versionResolving = false;
  String? _versionResolveWarning;
  String? _versionResolveError;

  AdminCurriculumVersionDetailDto? _versionDetail;
  bool _versionDetailLoading = false;
  String? _versionDetailError;

  int? _selectedCourseId;

  bool _loadingCurriculums = true;
  String? _curriculumsError;

  bool _previewing = false;
  bool _confirming = false;
  bool _confirmationDialogOpen = false;
  String? _actionError;
  AutoAssignmentResult? _previewResult;
  AutoAssignmentResult? _confirmedResult;
  String? _lastConfirmedCourseLabel;

  int _curriculumsRequest = 0;
  int _resolveRequest = 0;
  int _versionDetailRequest = 0;
  int _previewRequest = 0;
  int _confirmRequest = 0;

  AutoAssignmentRepository? _resolvedRepo;

  AutoAssignmentRepository? get _repo =>
      widget.repository ??
      _resolvedRepo ??
      AutoAssignmentScope.maybeOf(context);

  DateTime get _now => (widget.nowProvider ?? DateTime.now)();

  bool get _isConfirmClosed {
    final deadline = widget.term.round1SeniorStartAt;
    if (deadline == null) return false;
    return !_now.isBefore(deadline);
  }

  List<AdminCurriculumVersionSummaryDto> get _publishedVersions {
    final curriculum = _selectedCurriculum;
    if (curriculum == null) return const [];
    return curriculum.versions
        .where((v) => v.status.toUpperCase() == 'PUBLISHED')
        .toList(growable: false);
  }

  List<AutoAssignmentCourseChoice> get _courseChoices {
    final detail = _versionDetail;
    if (detail == null) return const [];
    return intersectRequiredOfferedCourses(
      curriculumItems: detail.items,
      termCourses: widget.termCourses,
    );
  }

  AutoAssignmentCourseChoice? get _selectedCourse {
    final id = _selectedCourseId;
    if (id == null) return null;
    for (final choice in _courseChoices) {
      if (choice.courseId == id) return choice;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _presetYears = deriveAdmissionYears(
      widget.term.academicYear,
      fallbackNow: _now,
    );
    _selectedYear = _presetYears.isNotEmpty ? _presetYears.last : null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repo = widget.repository ?? AutoAssignmentScope.maybeOf(context);
    if (!identical(repo, _resolvedRepo)) {
      _resolvedRepo = repo;
      if (repo != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _loadCurriculums();
        });
      } else {
        setState(() {
          _loadingCurriculums = false;
        });
      }
    }
  }

  @override
  void didUpdateWidget(covariant TermAutoAssignmentStepView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revision != widget.revision ||
        oldWidget.term.id != widget.term.id ||
        oldWidget.term.round1SeniorStartAt != widget.term.round1SeniorStartAt) {
      _invalidateResultsLocked();
    }
    if (oldWidget.term.academicYear != widget.term.academicYear) {
      _presetYears = deriveAdmissionYears(
        widget.term.academicYear,
        fallbackNow: _now,
      );
      if (!_usingCustomYear &&
          (_selectedYear == null || !_presetYears.contains(_selectedYear))) {
        _selectedYear = _presetYears.isNotEmpty ? _presetYears.last : null;
        _invalidateResults();
        _resolveVersionForSelection();
      }
    }
    if (!identical(oldWidget.termCourses, widget.termCourses)) {
      _invalidateResultsLocked();
      final choices = _courseChoices;
      if (_selectedCourseId != null &&
          !choices.any((c) => c.courseId == _selectedCourseId)) {
        setState(() {
          _selectedCourseId = choices.isNotEmpty
              ? choices.first.courseId
              : null;
          _invalidateResultsLocked();
        });
      } else if (_selectedCourseId == null && choices.isNotEmpty) {
        setState(() {
          _selectedCourseId = choices.first.courseId;
        });
      }
    }
  }

  @override
  void dispose() {
    _curriculumsRequest++;
    _resolveRequest++;
    _versionDetailRequest++;
    _previewRequest++;
    _confirmRequest++;
    _customYearController.dispose();
    super.dispose();
  }

  void _invalidateResultsLocked() {
    _previewRequest++;
    _confirmRequest++;
    _previewing = false;
    _previewResult = null;
    _confirmedResult = null;
    _actionError = null;
  }

  void _invalidateResults() {
    setState(_invalidateResultsLocked);
  }

  Future<void> _loadCurriculums() async {
    final repo = _repo;
    if (repo == null) return;
    final request = ++_curriculumsRequest;
    setState(() {
      _loadingCurriculums = true;
      _curriculumsError = null;
      _invalidateResultsLocked();
    });
    try {
      final all = await repo.listCurriculums();
      if (!mounted || request != _curriculumsRequest) return;
      final published = all
          .where(
            (c) => c.versions.any((v) => v.status.toUpperCase() == 'PUBLISHED'),
          )
          .toList(growable: false);
      setState(() {
        _curriculums = published;
        _selectedCurriculum = published.isNotEmpty ? published.first : null;
        _loadingCurriculums = false;
      });
      if (_selectedCurriculum != null && _selectedYear != null) {
        await _resolveVersionForSelection();
      }
    } catch (error) {
      if (!mounted || request != _curriculumsRequest) return;
      setState(() {
        _curriculumsError = autoAssignmentErrorMessage(error);
        _loadingCurriculums = false;
      });
    }
  }

  Future<void> _resolveVersionForSelection() async {
    _versionDetailRequest++;
    _versionDetailLoading = false;
    final repo = _repo;
    final curriculum = _selectedCurriculum;
    final year = _selectedYear;
    if (repo == null || curriculum == null || year == null) {
      setState(() {
        _selectedVersionId = null;
        _versionDetail = null;
        _selectedCourseId = null;
        _versionResolving = false;
        _versionResolveWarning = null;
        _versionResolveError = null;
        _invalidateResultsLocked();
      });
      return;
    }
    final request = ++_resolveRequest;
    setState(() {
      _versionResolving = true;
      _versionResolveWarning = null;
      _versionResolveError = null;
      _selectedVersionId = null;
      _versionDetail = null;
      _selectedCourseId = null;
      _invalidateResultsLocked();
    });
    try {
      final resolved = await repo.previewVersionForAdmission(
        curriculum.code,
        year,
      );
      if (!mounted || request != _resolveRequest) return;
      final published = _publishedVersions;
      final validResolved =
          resolved != null && published.any((v) => v.id == resolved.id)
          ? resolved
          : null;
      setState(() {
        _versionResolving = false;
        if (validResolved != null) {
          _selectedVersionId = validResolved.id;
          _versionResolveWarning = null;
        } else {
          _selectedVersionId = null;
          _versionResolveWarning = 'Khóa này chưa có CTĐT áp dụng.';
        }
      });
      if (validResolved != null) {
        await _loadVersionDetail(validResolved.id);
      }
    } catch (error) {
      if (!mounted || request != _resolveRequest) return;
      setState(() {
        _versionResolving = false;
        _versionResolveError = autoAssignmentErrorMessage(error);
      });
    }
  }

  Future<void> _loadVersionDetail(int versionId) async {
    final repo = _repo;
    if (repo == null) return;
    final request = ++_versionDetailRequest;
    setState(() {
      _versionDetailLoading = true;
      _versionDetailError = null;
      _versionDetail = null;
      _selectedCourseId = null;
      _invalidateResultsLocked();
    });
    try {
      final detail = await repo.getVersion(versionId);
      if (!mounted || request != _versionDetailRequest) return;
      final choices = intersectRequiredOfferedCourses(
        curriculumItems: detail.items,
        termCourses: widget.termCourses,
      );
      setState(() {
        _versionDetail = detail;
        _selectedCourseId = choices.isNotEmpty ? choices.first.courseId : null;
        _versionDetailLoading = false;
        _versionDetailError = null;
      });
    } catch (error) {
      if (!mounted || request != _versionDetailRequest) return;
      setState(() {
        _versionDetailLoading = false;
        _versionDetailError = autoAssignmentErrorMessage(error);
      });
    }
  }

  void _onCurriculumChanged(int? curriculumId) {
    final next = _curriculums
        .where((c) => c.id == curriculumId)
        .cast<AdminCurriculumDto?>()
        .firstOrNull;
    if (next == null || next.id == _selectedCurriculum?.id) return;
    setState(() {
      _selectedCurriculum = next;
      _invalidateResultsLocked();
    });
    _resolveVersionForSelection();
  }

  void _onYearDropdownChanged(int? value) {
    if (value == null) return;
    if (value == _customYearSentinel) {
      _resolveRequest++;
      _versionDetailRequest++;
      setState(() {
        _usingCustomYear = true;
        _customYearError = null;
        _selectedYear = int.tryParse(_customYearController.text.trim());
        _invalidateResultsLocked();
      });
      if (_selectedYear != null) {
        _resolveVersionForSelection();
      } else {
        setState(() {
          _selectedVersionId = null;
          _versionDetail = null;
          _selectedCourseId = null;
        });
      }
      return;
    }
    setState(() {
      _usingCustomYear = false;
      _customYearError = null;
      _selectedYear = value;
      _invalidateResultsLocked();
    });
    _resolveVersionForSelection();
  }

  void _onApplyCustomYear() {
    _resolveRequest++;
    _versionDetailRequest++;
    final parsed = int.tryParse(_customYearController.text.trim());
    if (parsed == null || parsed < 1990 || parsed > 2100) {
      setState(() {
        _customYearError = 'Nhập năm tuyển sinh hợp lệ (vd: 2022).';
        _selectedYear = null;
        _selectedVersionId = null;
        _versionDetail = null;
        _selectedCourseId = null;
        _invalidateResultsLocked();
      });
      return;
    }
    setState(() {
      _customYearError = null;
      _selectedYear = parsed;
      _invalidateResultsLocked();
    });
    _resolveVersionForSelection();
  }

  void _onVersionChanged(int? versionId) {
    _resolveRequest++;
    _versionResolving = false;
    if (versionId == null || versionId == _selectedVersionId) return;
    setState(() {
      _selectedVersionId = versionId;
      _versionResolveWarning = null;
      _versionResolveError = null;
      _invalidateResultsLocked();
    });
    _loadVersionDetail(versionId);
  }

  void _onCourseChanged(int? courseId) {
    if (courseId == _selectedCourseId) return;
    setState(() {
      _selectedCourseId = courseId;
      _invalidateResultsLocked();
    });
  }

  AutoAssignmentRequest? _buildRequest() {
    final termId = widget.term.id;
    final courseId = _selectedCourseId;
    final versionId = _selectedVersionId;
    final year = _selectedYear;
    if (termId == null ||
        courseId == null ||
        versionId == null ||
        year == null) {
      return null;
    }
    return AutoAssignmentRequest(
      termId: termId,
      courseId: courseId,
      curriculumVersionId: versionId,
      admissionYear: year,
      plannedSemester: null,
      sectionIds: const [],
    );
  }

  Future<void> _runPreview() async {
    final repo = _repo;
    final requestDto = _buildRequest();
    if (repo == null || requestDto == null || _previewing || _confirming) {
      return;
    }
    final reqId = ++_previewRequest;
    setState(() {
      _previewing = true;
      _actionError = null;
      _previewResult = null;
      _confirmedResult = null;
    });
    try {
      final result = await repo.previewAutoAssignment(requestDto);
      if (!mounted || reqId != _previewRequest) return;
      setState(() {
        _previewResult = result;
        _previewing = false;
      });
    } catch (error) {
      if (!mounted || reqId != _previewRequest) return;
      setState(() {
        _actionError = autoAssignmentErrorMessage(error);
        _previewing = false;
      });
    }
  }

  Future<void> _confirmAssignment() async {
    final repo = _repo;
    final requestDto = _buildRequest();
    final preview = _previewResult;
    final course = _selectedCourse;
    if (repo == null ||
        requestDto == null ||
        preview == null ||
        _confirmationDialogOpen ||
        course == null ||
        _confirming ||
        _previewing ||
        _isConfirmClosed) {
      return;
    }

    final selectionRevision = _previewRequest;
    _confirmationDialogOpen = true;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xác nhận phân lớp tự động'),
        content: Text(
          'Xác nhận xếp ${preview.assignedStudents} sinh viên khóa $_selectedYear '
          'vào lớp học phần của môn ${course.code} - ${course.name}?\n\n'
          'Thao tác này chỉ áp dụng cho môn đã chọn (không hoàn tác hàng loạt và '
          'không đánh dấu hoàn thành phân lớp toàn học kỳ).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            key: const ValueKey('f10-aa-confirm-dialog-ok'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: TermUi.navy),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    _confirmationDialogOpen = false;
    if (accepted != true ||
        _isConfirmClosed ||
        selectionRevision != _previewRequest ||
        !identical(preview, _previewResult)) {
      return;
    }

    final reqId = ++_confirmRequest;
    setState(() {
      _confirming = true;
      _actionError = null;
    });
    try {
      final result = await repo.confirmAutoAssignment(requestDto);
      if (!mounted || reqId != _confirmRequest) return;
      setState(() {
        _confirmedResult = result;
        _previewResult = result;
        _lastConfirmedCourseLabel = '${course.code} - ${course.name}';
        _confirming = false;
      });
    } catch (error) {
      if (!mounted || reqId != _confirmRequest) return;
      setState(() {
        _actionError = autoAssignmentErrorMessage(error);
        _confirming = false;
      });
    } finally {
      if (mounted) setState(() => _confirming = false);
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

    final canPreview =
        !_loadingCurriculums &&
        !_versionResolving &&
        !_versionDetailLoading &&
        !_previewing &&
        !_confirming &&
        _buildRequest() != null;

    final canConfirm =
        _previewResult != null &&
        _confirmedResult == null &&
        !_previewing &&
        !_confirming &&
        !_isConfirmClosed;

    return RefreshIndicator(
      onRefresh: _loadCurriculums,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          _buildDeadlineBanner(),
          const SizedBox(height: 12),
          if (_loadingCurriculums)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_curriculumsError != null)
            _errorBox(
              key: const ValueKey('f10-aa-curriculums-error'),
              message: _curriculumsError!,
              onRetry: _loadCurriculums,
            )
          else if (_curriculums.isEmpty)
            TermUi.card(
              const Text(
                'Chưa có chương trình đào tạo nào có phiên bản đã công bố (PUBLISHED).',
                style: TextStyle(fontSize: 12, color: TermUi.secondary),
              ),
            )
          else ...[
            _buildSelectorCard(canPreview: canPreview, canConfirm: canConfirm),
            if (_actionError != null) ...[
              const SizedBox(height: 12),
              _errorBox(
                key: const ValueKey('f10-aa-action-error'),
                message: _actionError!,
                onRetry: canPreview ? _runPreview : null,
              ),
            ],
            if (_confirmedResult != null) ...[
              const SizedBox(height: 12),
              _buildConfirmedBanner(),
            ],
            if (_previewResult != null) ...[
              const SizedBox(height: 12),
              _buildResultSection(_previewResult!),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildDeadlineBanner() {
    final deadline = widget.term.round1SeniorStartAt;
    final closed = _isConfirmClosed;
    final bg = closed ? const Color(0xFFFFF1F1) : const Color(0xFFE6EFFD);
    final border = closed ? const Color(0xFFF3B7B7) : const Color(0xFFC5DAF9);
    final fg = closed ? const Color(0xFFB3261E) : TermUi.navy;

    final text = deadline == null
        ? 'Học kỳ chưa cấu hình giờ mở đợt đăng ký 1 năm 3+.'
        : closed
        ? 'Đã quá hạn xác nhận phân lớp tự động (từ ${TermTime.dateTime(deadline)}). Bạn vẫn có thể xem trước kết quả.'
        : 'Hạn xác nhận: trước ${TermTime.dateTime(deadline)} (giờ mở đợt 1 năm 3+).';

    return Container(
      key: const ValueKey('f10-aa-deadline-banner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            closed ? Icons.lock_clock_outlined : Icons.schedule_rounded,
            size: 18,
            color: fg,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Phân lớp từng môn: hệ thống tự xác định học kỳ kế hoạch và các lớp hợp lệ của môn.',
                  style: TextStyle(fontSize: 11, color: TermUi.secondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectorCard({
    required bool canPreview,
    required bool canConfirm,
  }) {
    final versions = _publishedVersions;
    final choices = _courseChoices;
    final dropdownYearValue = _usingCustomYear
        ? _customYearSentinel
        : (_presetYears.contains(_selectedYear) ? _selectedYear : null);

    return TermUi.card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thiết lập phân lớp tự động theo môn',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: TermUi.ink,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Chương trình đào tạo',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          DropdownButtonFormField<int>(
            key: const ValueKey('f10-aa-curriculum'),
            initialValue: _selectedCurriculum?.id,
            isExpanded: true,
            decoration: _inputDecoration(),
            items: [
              for (final c in _curriculums)
                DropdownMenuItem(
                  value: c.id,
                  child: Text(
                    '${c.code} · ${c.name}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
            onChanged: (_previewing || _confirming)
                ? null
                : _onCurriculumChanged,
          ),
          const SizedBox(height: 10),
          const Text(
            'Khóa tuyển sinh',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          DropdownButtonFormField<int>(
            key: const ValueKey('f10-aa-admission-year'),
            initialValue: dropdownYearValue,
            isExpanded: true,
            decoration: _inputDecoration(),
            items: [
              for (final y in _presetYears)
                DropdownMenuItem(
                  value: y,
                  child: Text(
                    'Khóa $y',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              const DropdownMenuItem(
                value: _customYearSentinel,
                child: Text(
                  'Nhập năm khác...',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
            onChanged: (_previewing || _confirming)
                ? null
                : _onYearDropdownChanged,
          ),
          if (_usingCustomYear) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('f10-aa-custom-year'),
                    controller: _customYearController,
                    enabled: !_previewing && !_confirming,
                    onChanged: (_) {
                      _resolveRequest++;
                      _versionDetailRequest++;
                      setState(() {
                        _selectedYear = null;
                        _selectedVersionId = null;
                        _versionDetail = null;
                        _selectedCourseId = null;
                        _invalidateResultsLocked();
                      });
                    },
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration().copyWith(
                      hintText: 'Nhập năm tuyển sinh (vd: 2022)',
                      errorText: _customYearError,
                    ),
                    onSubmitted: (_) => _onApplyCustomYear(),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  key: const ValueKey('f10-aa-custom-year-apply'),
                  onPressed: (_previewing || _confirming)
                      ? null
                      : _onApplyCustomYear,
                  child: const Text('Áp dụng'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          const Text(
            'Phiên bản CTĐT (PUBLISHED)',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          if (_versionResolving)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Đang xác định phiên bản CTĐT theo khóa...',
                    style: TextStyle(fontSize: 11, color: TermUi.secondary),
                  ),
                ],
              ),
            )
          else ...[
            DropdownButtonFormField<int>(
              key: const ValueKey('f10-aa-version'),
              initialValue: versions.any((v) => v.id == _selectedVersionId)
                  ? _selectedVersionId
                  : null,
              isExpanded: true,
              hint: const Text(
                'Chọn phiên bản CTĐT',
                style: TextStyle(fontSize: 12),
              ),
              decoration: _inputDecoration(),
              items: [
                for (final v in versions)
                  DropdownMenuItem(
                    value: v.id,
                    child: Text(
                      '${v.versionCode} (áp dụng ${v.effectiveYear} · ${v.studentCount} SV)',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
              onChanged: (_previewing || _confirming)
                  ? null
                  : _onVersionChanged,
            ),
            if (_versionResolveWarning != null) ...[
              const SizedBox(height: 6),
              Container(
                key: const ValueKey('f10-aa-version-warning'),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0D8),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF3C677)),
                ),
                child: Text(
                  _versionResolveWarning!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF7A4B0A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            if (_versionResolveError != null) ...[
              const SizedBox(height: 6),
              _errorBox(
                message: _versionResolveError!,
                onRetry: _resolveVersionForSelection,
              ),
            ],
          ],
          const SizedBox(height: 10),
          const Text(
            'Môn bắt buộc đang mở trong học kỳ',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          if (_versionDetailLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Đang tải danh sách môn thuộc phiên bản CTĐT...',
                    style: TextStyle(fontSize: 11, color: TermUi.secondary),
                  ),
                ],
              ),
            )
          else if (_versionDetailError != null)
            _errorBox(
              message: _versionDetailError!,
              onRetry: _selectedVersionId == null
                  ? null
                  : () => _loadVersionDetail(_selectedVersionId!),
            )
          else if (_selectedVersionId == null)
            const Text(
              'Chọn phiên bản CTĐT để lọc môn bắt buộc đang mở.',
              style: TextStyle(fontSize: 11, color: TermUi.secondary),
            )
          else if (choices.isEmpty)
            Container(
              key: const ValueKey('f10-aa-no-courses'),
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6FA),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: TermUi.outline),
              ),
              child: const Text(
                'Không có môn bắt buộc nào giao giữa phiên bản CTĐT này và danh sách môn mở của học kỳ.',
                style: TextStyle(fontSize: 11, color: TermUi.secondary),
              ),
            )
          else
            DropdownButtonFormField<int>(
              key: const ValueKey('f10-aa-course'),
              initialValue: choices.any((c) => c.courseId == _selectedCourseId)
                  ? _selectedCourseId
                  : null,
              isExpanded: true,
              decoration: _inputDecoration(),
              items: [
                for (final c in choices)
                  DropdownMenuItem(
                    value: c.courseId,
                    child: Text(
                      'HK ${c.semester} · ${c.code} - ${c.name} (${c.credits} TC)',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
              onChanged: (_previewing || _confirming) ? null : _onCourseChanged,
            ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final previewBtn = OutlinedButton.icon(
                key: const ValueKey('f10-aa-preview'),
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
                key: const ValueKey('f10-aa-confirm'),
                onPressed: canConfirm ? _confirmAssignment : null,
                icon: _confirming
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline_rounded, size: 17),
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
    );
  }

  Widget _buildConfirmedBanner() {
    final result = _confirmedResult!;
    return Container(
      key: const ValueKey('f10-aa-confirmed-banner'),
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
            color: Color(0xFF087B52),
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Đã xác nhận phân lớp cho môn ${_lastConfirmedCourseLabel ?? ''}: '
              'xếp ${result.assignedStudents} sinh viên. '
              'Trạng thái hoàn thành phân lớp toàn học kỳ chưa thay đổi.',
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

  Widget _buildResultSection(AutoAssignmentResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TermUi.card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      result.confirmed
                          ? 'Kết quả phân lớp đã xác nhận'
                          : 'Kết quả xem trước phân lớp',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: TermUi.ink,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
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
                  _statChip('Tổng SV', '${result.totalStudents}', TermUi.ink),
                  _statChip(
                    'Đủ điều kiện',
                    '${result.eligibleStudents}',
                    TermUi.navy,
                  ),
                  _statChip(
                    'Được xếp lớp',
                    '${result.assignedStudents}',
                    const Color(0xFF087B52),
                  ),
                  _statChip(
                    'Chưa xếp được',
                    '${result.unassignedStudents}',
                    result.unassignedStudents > 0
                        ? const Color(0xFFB3261E)
                        : TermUi.secondary,
                  ),
                ],
              ),
              if (result.totalStudents == 0) ...[
                const SizedBox(height: 10),
                Container(
                  key: const ValueKey('f10-aa-zero-students'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0D8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFF3C677)),
                  ),
                  child: const Text(
                    'Không có sinh viên khóa này thuộc phiên bản đã chọn. Hãy thử đổi sang phiên bản CTĐT khác.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7A4B0A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (result.skippedSections.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('f10-aa-skipped-sections'),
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
                Text(
                  'Lớp bị bỏ qua (${result.skippedSections.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7A4B0A),
                  ),
                ),
                const SizedBox(height: 6),
                for (final skipped in result.skippedSections)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• ${skipped.sectionCode}: ${skipped.reason}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF7A4B0A),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        TermUi.card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Danh sách lớp tham gia phân lớp (${result.sections.length})',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: TermUi.ink,
                      ),
                    ),
                  ),
                  if (widget.onJumpToSections != null &&
                      _selectedCourseId != null)
                    TextButton(
                      onPressed: () =>
                          widget.onJumpToSections!(_selectedCourseId!),
                      child: const Text(
                        'Mở bước 3',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              if (result.sections.isEmpty)
                const Text(
                  'Không có lớp nào được dùng để phân lớp.',
                  style: TextStyle(fontSize: 12, color: TermUi.secondary),
                )
              else
                for (var i = 0; i < result.sections.length; i++) ...[
                  if (i > 0) const Divider(height: 12, color: TermUi.outline),
                  _sectionResultRow(result.sections[i]),
                ],
            ],
          ),
        ),
        if (result.unassigned.isNotEmpty) ...[
          const SizedBox(height: 10),
          TermUi.card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sinh viên chưa xếp được (${result.unassigned.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB3261E),
                  ),
                ),
                const SizedBox(height: 6),
                for (var i = 0; i < result.unassigned.length; i++) ...[
                  if (i > 0) const Divider(height: 10, color: TermUi.outline),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result.unassigned[i].studentCode,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: TermUi.ink,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          result.unassigned[i].reason ?? 'Không rõ lý do',
                          style: const TextStyle(
                            fontSize: 12,
                            color: TermUi.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        if (result.assignments.isNotEmpty) ...[
          const SizedBox(height: 10),
          TermUi.card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sinh viên được xếp lớp (${result.assignments.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF087B52),
                  ),
                ),
                const SizedBox(height: 6),
                for (var i = 0; i < result.assignments.length; i++) ...[
                  if (i > 0) const Divider(height: 10, color: TermUi.outline),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          result.assignments[i].studentCode,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: TermUi.ink,
                          ),
                        ),
                      ),
                      Text(
                        result.assignments[i].sectionCode ?? '—',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: TermUi.navy,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _sectionResultRow(AutoAssignmentSectionResult sec) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                sec.sectionCode,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: TermUi.ink,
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
          ],
        ),
        const SizedBox(height: 3),
        Text(
          'Hiện có: ${sec.currentEnrollment} · Chỉ tiêu phân lớp: ${sec.autoAssignmentCapacity} · '
          'Còn lại phân lớp: ${sec.remainingAutoCapacity} · Chỗ trống tổng: ${sec.availableSeats}',
          style: const TextStyle(fontSize: 11, color: TermUi.secondary),
        ),
      ],
    );
  }

  Widget _statChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorBox({
    Key? key,
    required String message,
    VoidCallback? onRetry,
  }) {
    return Container(
      key: key,
      width: double.infinity,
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
            message,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFFB3261E),
              fontWeight: FontWeight.w600,
            ),
          ),
          if (onRetry != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 15),
                label: const Text('Thử lại'),
              ),
            ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration() => InputDecoration(
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: TermUi.outline),
    ),
  );
}
