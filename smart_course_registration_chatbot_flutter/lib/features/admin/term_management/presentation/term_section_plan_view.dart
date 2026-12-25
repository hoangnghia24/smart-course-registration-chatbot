import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../section_management/data/section_management_repository.dart';
import '../../section_management/domain/admin_course_section.dart';
import '../../section_management/presentation/section_error_message.dart';
import '../domain/admin_term_course.dart';
import 'term_ui.dart';

/// Tính số lớp cần thêm theo quy tắc R9:
/// `max(0, ceil(expectedStudents / (capacity - reservedSeats)) - existingSections)`.
///
/// Trả về `null` nếu sức chứa chưa nhập hoặc không hợp lệ (`capacity <= 0`,
/// `reservedSeats < 0`, hoặc `capacity <= reservedSeats`) để tránh chia cho 0.
int? computeR9SectionCount({
  required int expectedStudents,
  required int? capacity,
  required int reservedSeats,
  required int existingSections,
}) {
  if (capacity == null || capacity <= 0) return null;
  if (reservedSeats < 0 || capacity <= reservedSeats) return null;
  if (expectedStudents <= 0) return 0;
  final netCapacity = capacity - reservedSeats;
  final needed = (expectedStudents + netCapacity - 1) ~/ netCapacity;
  final toAdd = needed - existingSections;
  return toAdd < 0 ? 0 : toAdd;
}

/// Tách số sinh viên dự kiến theo hai đợt giảng dạy khi Admin chọn "Tách hai đợt".
/// Khóa không ghi đợt (`teachingPhase == null`) được gộp vào đợt đề xuất (`item.teachingPhase ?? 1`).
({int phase1, int phase2}) splitExpectedStudentsByPhase(
  TermOfferingItemDto item,
) {
  var phase1 = 0;
  var phase2 = 0;
  final defaultPhase = item.teachingPhase == 2 ? 2 : 1;
  for (final option in item.phaseOptions) {
    final target = option.teachingPhase ?? defaultPhase;
    if (target == 2) {
      phase2 += option.expectedStudents;
    } else {
      phase1 += option.expectedStudents;
    }
  }
  return (phase1: phase1, phase2: phase2);
}

String termSectionPlanErrorMessage(Object error) {
  if (error is AppException) {
    return switch (error.code.toUpperCase()) {
      'PHASE_CONFLICT_UNRESOLVED' =>
        'Còn môn học bị lệch đợt giảng dạy chưa được xử lý.',
      'NO_ACTIVE_ROOM' =>
        'Chưa có phòng học đang hoạt động để tự xếp thời khóa biểu cho lớp trực tiếp.',
      'ONLINE_NOT_ALLOWED' =>
        'Có môn chỉ được học trực tiếp nhưng đang cấu hình lớp trực tuyến.',
      'TERM_PLAN_EMPTY' => 'Kế hoạch chưa có lớp nào để xem trước.',
      'PREVIOUS_GRADES_NOT_FINAL' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Học kỳ trước còn lớp chưa công bố hết điểm. Vui lòng chốt điểm trước khi tạo lớp.',
      'SECTION_NOT_OPENED' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Lớp còn là bản nháp, cần mở lớp trước khi phân lớp.',
      'PLAN_KEY_NOT_FOUND' => 'Không tìm thấy dòng lớp trong bản nháp.',
      'DRAFT_SECTION_DUPLICATE' => 'Mã lớp trong bản nháp đang bị trùng.',
      _ => sectionErrorMessage(error),
    };
  }
  return sectionErrorMessage(error);
}

class _CoursePlanRowState {
  _CoursePlanRowState({
    required this.rowKey,
    required this.courseId,
    required this.code,
    required this.name,
    required this.expectedStudents,
    required this.existingSections,
    required this.teachingPhase,
    required this.phaseConflict,
    required this.phaseConfirmed,
    required this.isSplitChild,
    required this.sessionPeriods,
    required this.canOpenOnline,
    this.suggestionItem,
  }) : capacityCtrl = TextEditingController(),
       reservedCtrl = TextEditingController(text: '0'),
       minEnrollCtrl = TextEditingController(text: '10'),
       addCountCtrl = TextEditingController(text: '0'),
       onlineCountCtrl = TextEditingController(text: '0');

  final String rowKey;
  final int courseId;
  final String code;
  final String name;
  final int expectedStudents;
  final int existingSections;
  int? teachingPhase;
  final bool phaseConflict;
  bool phaseConfirmed;
  final bool isSplitChild;
  int sessionPeriods;
  final bool canOpenOnline;
  final TermOfferingItemDto? suggestionItem;

  final TextEditingController capacityCtrl;
  final TextEditingController reservedCtrl;
  final TextEditingController minEnrollCtrl;
  final TextEditingController addCountCtrl;
  final TextEditingController onlineCountCtrl;

  bool manualAddCount = false;
  List<int> lecturerIds = const [];
  List<String> lecturerLabels = const [];

  void dispose() {
    capacityCtrl.dispose();
    reservedCtrl.dispose();
    minEnrollCtrl.dispose();
    addCountCtrl.dispose();
    onlineCountCtrl.dispose();
  }

  int? get parsedCapacity => int.tryParse(capacityCtrl.text.trim());
  int? get parsedReserved => int.tryParse(reservedCtrl.text.trim());
  int? get parsedMinEnroll => int.tryParse(minEnrollCtrl.text.trim());
  int? get parsedAddCount => int.tryParse(addCountCtrl.text.trim());
  int? get parsedOnlineCount => int.tryParse(onlineCountCtrl.text.trim());

  void recalculateSuggestedAddCount() {
    if (manualAddCount) return;
    final cap = parsedCapacity;
    final res = parsedReserved ?? 0;
    final suggested = computeR9SectionCount(
      expectedStudents: expectedStudents,
      capacity: cap,
      reservedSeats: res,
      existingSections: existingSections,
    );
    if (suggested == null) return;
    addCountCtrl.text = '$suggested';
    final online = parsedOnlineCount ?? 0;
    if (!canOpenOnline || online > suggested) {
      onlineCountCtrl.text = canOpenOnline
          ? '${online.clamp(0, suggested)}'
          : '0';
    }
  }
}

class TermSectionPlanView extends StatefulWidget {
  const TermSectionPlanView({
    super.key,
    required this.termId,
    required this.termCourses,
    required this.sectionRepository,
    required this.planningRepository,
    this.suggestion,
    this.invalidationToken = 0,
    this.onSectionsCreated,
    this.onSwitchToSectionsList,
  });

  final int termId;
  final List<AdminTermCourse> termCourses;
  final SectionManagementRepository sectionRepository;
  final TermSectionPlanningRepository planningRepository;
  final TermOfferingSuggestionDto? suggestion;
  final int invalidationToken;
  final ValueChanged<TermSectionPlanResult>? onSectionsCreated;
  final VoidCallback? onSwitchToSectionsList;

  @override
  State<TermSectionPlanView> createState() => _TermSectionPlanViewState();
}

class _TermSectionPlanViewState extends State<TermSectionPlanView> {
  final _bulkCapacityCtrl = TextEditingController();
  final _bulkReservedCtrl = TextEditingController(text: '0');
  final _bulkMinEnrollCtrl = TextEditingController(text: '10');

  final List<_CoursePlanRowState> _rows = [];
  bool _autoSchedule = true;
  bool _previewing = false;
  bool _validating = false;
  bool _creating = false;
  String? _loadingLecturerPlanKey;
  bool _acceptWarnings = false;
  bool _draftDirty = false;
  String? _validationError;
  String? _previewError;
  String? _actionError;
  String? _invalidationNotice;
  TermSectionPlanResult? _initialPreviewResult;
  TermSectionPlanResult? _previewResult;
  TermSectionPlanResult? _commitResult;
  List<PlannedSectionDto> _draftSections = const [];
  String _previewFilter = 'ALL'; // ALL, NO_SCHEDULE, NO_LECTURER, NO_ROOM

  int _previewRequest = 0;
  int _draftActionRequest = 0;

  @override
  void initState() {
    super.initState();
    _syncRows(resetPreview: false);
  }

  @override
  void didUpdateWidget(covariant TermSectionPlanView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final termChanged = oldWidget.termId != widget.termId;
    final coursesChanged =
        oldWidget.termCourses.length != widget.termCourses.length ||
        !oldWidget.termCourses
            .map((c) => c.courseId)
            .toSet()
            .containsAll(widget.termCourses.map((c) => c.courseId));
    final suggestionChanged = !identical(
      oldWidget.suggestion,
      widget.suggestion,
    );
    final tokenChanged =
        oldWidget.invalidationToken != widget.invalidationToken;

    // Tạo lớp xong thì học kỳ tải lại gợi ý mới: phải giữ thông báo đã tạo.
    final committed = _commitResult?.committed == true;
    if (termChanged || coursesChanged || (suggestionChanged && !committed)) {
      _syncRows(resetPreview: true);
    } else if (suggestionChanged) {
      _syncRows(resetPreview: false);
    } else if (tokenChanged) {
      if (_commitResult?.committed == true) {
        return;
      }
      _invalidatePreview(
        notice:
            'Dữ liệu học kỳ hoặc lớp học phần vừa thay đổi. Vui lòng xem trước lại kế hoạch.',
      );
    }
  }

  @override
  void dispose() {
    _previewRequest++;
    _draftActionRequest++;
    _bulkCapacityCtrl.dispose();
    _bulkReservedCtrl.dispose();
    _bulkMinEnrollCtrl.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _syncRows({required bool resetPreview}) {
    final suggestionById = <int, TermOfferingItemDto>{
      for (final item in widget.suggestion?.items ?? const [])
        item.courseId: item,
    };
    final existingByCourseId = <int, List<_CoursePlanRowState>>{};
    for (final row in _rows) {
      existingByCourseId.putIfAbsent(row.courseId, () => []).add(row);
    }

    final nextRows = <_CoursePlanRowState>[];
    final keptKeys = <String>{};

    final sortedCourses = List<AdminTermCourse>.from(widget.termCourses)
      ..sort((a, b) => a.code.compareTo(b.code));

    for (final course in sortedCourses) {
      final existing = existingByCourseId[course.courseId];
      if (existing != null && existing.isNotEmpty) {
        for (final row in existing) {
          nextRows.add(row);
          keptKeys.add(row.rowKey);
        }
        continue;
      }
      final sug = suggestionById[course.courseId];
      final row = _CoursePlanRowState(
        rowKey: '${course.courseId}-single',
        courseId: course.courseId,
        code: course.code,
        name: course.name,
        expectedStudents: sug?.expectedStudents ?? 0,
        existingSections: sug?.existingSectionCount ?? 0,
        teachingPhase: sug?.teachingPhase,
        phaseConflict: sug?.phaseConflict ?? false,
        phaseConfirmed: !(sug?.phaseConflict ?? false),
        isSplitChild: false,
        sessionPeriods: sug?.suggestedSessionPeriods == 5 ? 5 : 3,
        canOpenOnline: sug?.canOpenOnline ?? course.canOpenOnline,
        suggestionItem: sug,
      );
      nextRows.add(row);
      keptKeys.add(row.rowKey);
    }

    for (final oldRow in _rows) {
      if (!keptKeys.contains(oldRow.rowKey)) {
        oldRow.dispose();
      }
    }

    _rows
      ..clear()
      ..addAll(nextRows);

    if (resetPreview) {
      _invalidatePreview(
        notice: _previewResult != null
            ? 'Danh sách môn mở vừa thay đổi. Vui lòng xem trước lại kế hoạch.'
            : null,
      );
    }
  }

  void _invalidatePreview({String? notice}) {
    _previewRequest++;
    _draftActionRequest++;
    if (!mounted) return;
    setState(() {
      _previewing = false;
      _validating = false;
      _creating = false;
      _loadingLecturerPlanKey = null;
      _acceptWarnings = false;
      _draftDirty = false;
      _initialPreviewResult = null;
      _previewResult = null;
      _commitResult = null;
      _draftSections = const [];
      _previewError = null;
      _actionError = null;
      _invalidationNotice = notice;
    });
  }

  void _onPlanMutated() {
    _previewRequest++;
    _draftActionRequest++;
    setState(() {
      _previewing = false;
      _validating = false;
      _creating = false;
      _loadingLecturerPlanKey = null;
      _acceptWarnings = false;
      _draftDirty = false;
      _initialPreviewResult = null;
      _previewResult = null;
      _commitResult = null;
      _draftSections = const [];
      _previewError = null;
      _actionError = null;
      _validationError = null;
      _invalidationNotice = null;
    });
  }

  void _applyBulkDefaults() {
    final cap = int.tryParse(_bulkCapacityCtrl.text.trim());
    final res = int.tryParse(_bulkReservedCtrl.text.trim());
    final minE = int.tryParse(_bulkMinEnrollCtrl.text.trim());

    if (cap == null || cap <= 0) {
      setState(() {
        _validationError =
            'Sức chứa áp dụng chung phải là số nguyên lớn hơn 0.';
      });
      return;
    }
    if (res == null || res < 0 || cap <= res) {
      setState(() {
        _validationError =
            'Chỗ giữ lại phải >= 0 và nhỏ hơn sức chứa (không thể để sức chứa bằng chỗ giữ lại).';
      });
      return;
    }
    if (minE == null || minE < 1 || minE > cap) {
      setState(() {
        _validationError =
            'Số đăng ký tối thiểu phải từ 1 đến nhỏ hơn hoặc bằng sức chứa.';
      });
      return;
    }

    setState(() {
      _validationError = null;
      for (final row in _rows) {
        row.capacityCtrl.text = '$cap';
        row.reservedCtrl.text = '$res';
        row.minEnrollCtrl.text = '$minE';
        row.manualAddCount = false;
        row.recalculateSuggestedAddCount();
      }
    });
    _onPlanMutated();
  }

  void _mergeConflictRow(_CoursePlanRowState row, int chosenPhase) {
    setState(() {
      row.teachingPhase = chosenPhase;
      row.phaseConfirmed = true;
    });
    _onPlanMutated();
  }

  void _splitConflictRow(_CoursePlanRowState row) {
    final sug = row.suggestionItem;
    if (sug == null) return;
    final split = splitExpectedStudentsByPhase(sug);
    final idx = _rows.indexWhere((r) => r.rowKey == row.rowKey);
    if (idx < 0) return;

    final capText = row.capacityCtrl.text;
    final resText = row.reservedCtrl.text;
    final minText = row.minEnrollCtrl.text;
    final periods = row.sessionPeriods;

    final row1 =
        _CoursePlanRowState(
            rowKey: '${row.courseId}-phase1',
            courseId: row.courseId,
            code: row.code,
            name: row.name,
            expectedStudents: split.phase1,
            existingSections: sug.existingSectionCountPhase1,
            teachingPhase: 1,
            phaseConflict: true,
            phaseConfirmed: true,
            isSplitChild: true,
            sessionPeriods: periods,
            canOpenOnline: row.canOpenOnline,
            suggestionItem: sug,
          )
          ..capacityCtrl.text = capText
          ..reservedCtrl.text = resText
          ..minEnrollCtrl.text = minText;
    row1.recalculateSuggestedAddCount();

    final row2 =
        _CoursePlanRowState(
            rowKey: '${row.courseId}-phase2',
            courseId: row.courseId,
            code: row.code,
            name: row.name,
            expectedStudents: split.phase2,
            existingSections: sug.existingSectionCountPhase2,
            teachingPhase: 2,
            phaseConflict: true,
            phaseConfirmed: true,
            isSplitChild: true,
            sessionPeriods: periods,
            canOpenOnline: row.canOpenOnline,
            suggestionItem: sug,
          )
          ..capacityCtrl.text = capText
          ..reservedCtrl.text = resText
          ..minEnrollCtrl.text = minText;
    row2.recalculateSuggestedAddCount();

    setState(() {
      row.dispose();
      _rows.removeAt(idx);
      _rows.insertAll(idx, [row1, row2]);
    });
    _onPlanMutated();
  }

  void _unsplitCourse(int courseId) {
    final indices = <int>[];
    TermOfferingItemDto? sug;
    _CoursePlanRowState? first;
    for (var i = 0; i < _rows.length; i++) {
      if (_rows[i].courseId == courseId) {
        indices.add(i);
        first ??= _rows[i];
        sug ??= _rows[i].suggestionItem;
      }
    }
    if (indices.isEmpty || first == null) return;
    final merged =
        _CoursePlanRowState(
            rowKey: '$courseId-single',
            courseId: courseId,
            code: first.code,
            name: first.name,
            expectedStudents: sug?.expectedStudents ?? first.expectedStudents,
            existingSections: sug?.existingSectionCount ?? 0,
            teachingPhase: sug?.teachingPhase,
            phaseConflict: sug?.phaseConflict ?? false,
            phaseConfirmed: !(sug?.phaseConflict ?? false),
            isSplitChild: false,
            sessionPeriods: first.sessionPeriods,
            canOpenOnline: first.canOpenOnline,
            suggestionItem: sug,
          )
          ..capacityCtrl.text = first.capacityCtrl.text
          ..reservedCtrl.text = first.reservedCtrl.text
          ..minEnrollCtrl.text = first.minEnrollCtrl.text;
    merged.recalculateSuggestedAddCount();

    final insertAt = indices.first;
    setState(() {
      for (final i in indices.reversed) {
        _rows[i].dispose();
        _rows.removeAt(i);
      }
      _rows.insert(insertAt, merged);
    });
    _onPlanMutated();
  }

  Future<void> _pickLecturers(_CoursePlanRowState row) async {
    List<AdminSectionLecturerOption> lecturers = const [];
    String? loadError;
    try {
      lecturers = await widget.sectionRepository.getEligibleLecturers(
        courseId: row.courseId,
        termId: widget.termId,
      );
    } catch (error) {
      loadError = sectionErrorMessage(error);
    }
    if (!mounted) return;

    final chosen = Set<int>.from(row.lecturerIds);
    final applied = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Chọn giảng viên · ${row.code}'),
          content: SizedBox(
            width: double.maxFinite,
            child: loadError != null
                ? Text(
                    loadError,
                    style: const TextStyle(color: Color(0xFFB3261E)),
                  )
                : lecturers.isEmpty
                ? const Text(
                    'Không có giảng viên đang hoạt động thuộc bộ môn của môn này.',
                  )
                : ListView(
                    shrinkWrap: true,
                    children: [
                      const Text(
                        'Chọn nhiều người thì các lớp của môn được chia lần lượt cho từng người.',
                        style: TextStyle(fontSize: 11, color: TermUi.secondary),
                      ),
                      const SizedBox(height: 8),
                      for (final lect in lecturers)
                        CheckboxListTile(
                          key: ValueKey('f10-step3-lect-${lect.id}'),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          value: chosen.contains(lect.id),
                          title: Text(
                            lect.label,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${lect.departmentLabel} · Đ1: ${lect.weeklyPeriodsPhase1} tiết/tuần · Đ2: ${lect.weeklyPeriodsPhase2} tiết/tuần',
                            style: const TextStyle(fontSize: 11),
                          ),
                          onChanged: (checked) {
                            setDialogState(() {
                              if (checked == true) {
                                chosen.add(lect.id);
                              } else {
                                chosen.remove(lect.id);
                              }
                            });
                          },
                        ),
                    ],
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Hủy'),
            ),
            if (loadError == null)
              FilledButton(
                key: const ValueKey('f10-step3-lect-apply'),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: FilledButton.styleFrom(backgroundColor: TermUi.navy),
                child: const Text('Áp dụng'),
              ),
          ],
        ),
      ),
    );
    if (applied != true || !mounted) return;

    final selectedList = lecturers
        .where((l) => chosen.contains(l.id))
        .toList(growable: false);
    setState(() {
      row.lecturerIds = selectedList.map((l) => l.id).toList(growable: false);
      row.lecturerLabels = selectedList
          .map((l) => l.label)
          .toList(growable: false);
    });
    _onPlanMutated();
  }

  int get _unresolvedConflictCount =>
      _rows.where((r) => r.phaseConflict && !r.phaseConfirmed).length;

  ({TermSectionPlanInput? input, String? error}) _validateAndBuildInput() {
    if (_rows.isEmpty) {
      return (
        input: null,
        error: 'Chưa có môn mở nào ở Bước 2 để lập kế hoạch tạo lớp.',
      );
    }
    if (_unresolvedConflictCount > 0) {
      return (
        input: null,
        error:
            'Còn $_unresolvedConflictCount môn chưa xử lý lệch đợt giảng dạy.',
      );
    }

    final items = <TermSectionPlanItem>[];
    for (final row in _rows) {
      final addCount = row.parsedAddCount;
      if (addCount == null || addCount < 0) {
        return (
          input: null,
          error: 'Môn ${row.code}: số lớp cần thêm không hợp lệ.',
        );
      }
      if (addCount == 0) continue;

      final phase = row.teachingPhase;
      if (phase != 1 && phase != 2) {
        return (
          input: null,
          error: 'Môn ${row.code}: vui lòng chọn đợt giảng dạy (Đợt 1 hoặc 2).',
        );
      }
      final cap = row.parsedCapacity;
      final res = row.parsedReserved;
      final minE = row.parsedMinEnroll;
      final online = row.canOpenOnline ? (row.parsedOnlineCount ?? 0) : 0;

      if (cap == null || cap <= 0) {
        return (
          input: null,
          error: 'Môn ${row.code}: vui lòng nhập sức chứa (> 0).',
        );
      }
      if (res == null || res < 0 || cap <= res) {
        return (
          input: null,
          error:
              'Môn ${row.code}: chỗ giữ lại phải >= 0 và nhỏ hơn sức chứa (tránh sức chứa bằng chỗ giữ lại).',
        );
      }
      if (minE == null || minE < 1 || minE > cap) {
        return (
          input: null,
          error:
              'Môn ${row.code}: đăng ký tối thiểu phải từ 1 đến <= sức chứa.',
        );
      }
      if (online < 0 || online > addCount) {
        return (
          input: null,
          error:
              'Môn ${row.code}: số lớp trực tuyến phải từ 0 đến <= số lớp cần thêm ($addCount).',
        );
      }
      items.add(
        TermSectionPlanItem(
          courseId: row.courseId,
          sectionCount: addCount,
          teachingPhase: phase!,
          phaseConfirmed: row.phaseConfirmed,
          sessionPeriods: row.sessionPeriods,
          capacity: cap,
          reservedSeats: res,
          minimumEnrollment: minE,
          onlineSectionCount: online,
          lecturerIds: row.lecturerIds,
        ),
      );
    }

    if (items.isEmpty) {
      return (
        input: null,
        error:
            'Nhập sức chứa và có ít nhất một môn cần thêm lớp (> 0) trước khi xem trước.',
      );
    }

    return (
      input: TermSectionPlanInput(
        termId: widget.termId,
        autoSchedule: _autoSchedule,
        items: items,
      ),
      error: null,
    );
  }

  Future<void> _runPreview() async {
    if (_previewing || _validating || _creating) return;
    final (:input, :error) = _validateAndBuildInput();
    if (error != null || input == null) {
      setState(() => _validationError = error);
      return;
    }

    final reqId = ++_previewRequest;
    _draftActionRequest++;
    setState(() {
      _previewing = true;
      _validating = false;
      _creating = false;
      _loadingLecturerPlanKey = null;
      _acceptWarnings = false;
      _draftDirty = false;
      _validationError = null;
      _previewError = null;
      _actionError = null;
      _invalidationNotice = null;
      _initialPreviewResult = null;
      _previewResult = null;
      _commitResult = null;
      _draftSections = const [];
      _previewFilter = 'ALL';
    });
    try {
      final result = await widget.planningRepository.previewTermSections(input);
      if (!mounted || reqId != _previewRequest) return;
      setState(() {
        _initialPreviewResult = result;
        _previewResult = result;
        _draftSections = result.sections.map((s) => s.copyWith()).toList();
        _previewing = false;
      });
    } catch (err) {
      if (!mounted || reqId != _previewRequest) return;
      setState(() {
        _previewError = termSectionPlanErrorMessage(err);
        _previewing = false;
      });
    }
  }

  bool get _hasDraftChanges {
    final initial = _initialPreviewResult?.sections;
    if (initial == null || initial.length != _draftSections.length) {
      return false;
    }
    for (var i = 0; i < initial.length; i++) {
      if (initial[i].lecturerId != _draftSections[i].lecturerId ||
          initial[i].deliveryMode != _draftSections[i].deliveryMode) {
        return true;
      }
    }
    return false;
  }

  TermSectionDraftInput _buildDraftInput({bool acceptWarnings = false}) =>
      TermSectionDraftInput(
        termId: widget.termId,
        sections: _draftSections.map((s) => s.copyWith()).toList(),
        acceptWarnings: acceptWarnings,
      );

  Future<void> _openDraftLecturerPicker(PlannedSectionDto sec) async {
    if (_validating || _creating || _loadingLecturerPlanKey != null) return;
    final reqId = ++_draftActionRequest;
    setState(() {
      _loadingLecturerPlanKey = sec.planKey;
      _actionError = null;
    });
    try {
      final optionsDto = await widget.planningRepository
          .getDraftLecturerOptions(_buildDraftInput(), sec.planKey);
      if (!mounted || reqId != _draftActionRequest) return;
      setState(() => _loadingLecturerPlanKey = null);

      final picked = await showDialog<DraftLecturerOptionDto>(
        context: context,
        builder: (dialogCtx) => AlertDialog(
          title: Text(
            'Chọn giảng viên · ${sec.sectionCode}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!optionsDto.scheduleKnown)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0D8),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFF3C677)),
                      ),
                      child: const Text(
                        'Lớp chưa có lịch học nên chưa thể kiểm tra trùng giờ giảng dạy.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF7A4B0A),
                        ),
                      ),
                    ),
                  if (optionsDto.options.isEmpty)
                    const Text(
                      'Không có giảng viên phù hợp đang rảnh cho lớp này.',
                      style: TextStyle(fontSize: 12, color: TermUi.secondary),
                    )
                  else ...[
                    const Text(
                      'Giảng viên có thể phân công',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: TermUi.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final opt in optionsDto.options)
                      ListTile(
                        key: ValueKey(
                          'f10-step3-draft-lec-opt-${opt.lecturerId}',
                        ),
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 6,
                        ),
                        title: Text(
                          '${opt.fullName} (${opt.lecturerCode})${opt.isCurrent ? ' · Hiện tại' : ''}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: opt.isCurrent
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          '${opt.departmentCode == null ? '' : '${opt.departmentCode} · '}Tải đợt ${sec.teachingPhase}: ${opt.weeklyPeriodsBefore} → ${opt.weeklyPeriodsAfter} tiết/tuần',
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: opt.isCurrent
                            ? const Icon(
                                Icons.check_circle,
                                size: 18,
                                color: TermUi.navy,
                              )
                            : const Icon(Icons.chevron_right, size: 18),
                        onTap: () => Navigator.of(dialogCtx).pop(opt),
                      ),
                  ],
                  if (optionsDto.busyLecturers.isNotEmpty) ...[
                    const Divider(height: 16),
                    Text(
                      'Giảng viên đang bận (${optionsDto.busyLecturers.length})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: TermUi.secondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    for (final busy in optionsDto.busyLecturers)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          '• ${busy.fullName} (${busy.lecturerCode}) — trùng lịch lớp ${busy.conflictSectionCode}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: TermUi.secondary,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Đóng'),
            ),
          ],
        ),
      );
      if (!mounted || picked == null || picked.lecturerId == sec.lecturerId) {
        return;
      }
      setState(() {
        _draftSections = _draftSections
            .map(
              (item) => item.planKey == sec.planKey
                  ? item.copyWith(
                      lecturerId: picked.lecturerId,
                      lecturerCode: picked.lecturerCode,
                      lecturerName: picked.fullName,
                    )
                  : item,
            )
            .toList();
        _draftDirty = true;
        _acceptWarnings = false;
        _actionError = null;
      });
    } catch (err) {
      if (!mounted || reqId != _draftActionRequest) return;
      setState(() {
        _loadingLecturerPlanKey = null;
        _actionError = termSectionPlanErrorMessage(err);
      });
    }
  }

  bool _canOpenOnlineForCourse(int courseId) {
    for (final item in widget.suggestion?.items ?? const []) {
      if (item.courseId == courseId) return item.canOpenOnline;
    }
    for (final course in widget.termCourses) {
      if (course.courseId == courseId) return course.canOpenOnline;
    }
    return false;
  }

  bool _isNoRoom(PlannedSectionDto sec) =>
      sec.scheduleReasonCode == 'NO_FREE_ROOM' ||
      (sec.deliveryMode.toUpperCase() == 'ONSITE' &&
          sec.timetable.any((slot) => slot.room.trim().isEmpty));

  bool _canSwitchToOnline(PlannedSectionDto sec) =>
      sec.deliveryMode.toUpperCase() != 'ONLINE' &&
      _isNoRoom(sec) &&
      _canOpenOnlineForCourse(sec.courseId);

  void _switchSectionToOnline(String planKey) {
    if (_validating || _creating) return;
    _draftActionRequest++;
    setState(() {
      _draftSections = _draftSections
          .map(
            (item) => item.planKey == planKey
                ? item.copyWith(
                    deliveryMode: 'ONLINE',
                    timetable: item.timetable
                        .map((slot) => slot.copyWith(room: ''))
                        .toList(),
                  )
                : item,
          )
          .toList();
      _draftDirty = true;
      _acceptWarnings = false;
      _actionError = null;
    });
  }

  void _switchAllNoRoomToOnline() {
    if (_validating || _creating) return;
    final eligibleKeys = _draftSections
        .where(_canSwitchToOnline)
        .map((s) => s.planKey)
        .toSet();
    if (eligibleKeys.isEmpty) return;
    _draftActionRequest++;
    setState(() {
      _draftSections = _draftSections
          .map(
            (item) => eligibleKeys.contains(item.planKey)
                ? item.copyWith(
                    deliveryMode: 'ONLINE',
                    timetable: item.timetable
                        .map((slot) => slot.copyWith(room: ''))
                        .toList(),
                  )
                : item,
          )
          .toList();
      _draftDirty = true;
      _acceptWarnings = false;
      _actionError = null;
    });
  }

  void _undoDraftChanges() {
    final initial = _initialPreviewResult;
    if (initial == null || _validating || _creating) return;
    _draftActionRequest++;
    setState(() {
      _previewResult = initial;
      _draftSections = initial.sections.map((s) => s.copyWith()).toList();
      _draftDirty = false;
      _acceptWarnings = false;
      _actionError = null;
    });
  }

  Future<void> _validateDraft() async {
    if (_validating || _creating || _previewResult == null) return;
    final reqId = ++_draftActionRequest;
    setState(() {
      _validating = true;
      _actionError = null;
    });
    try {
      final result = await widget.planningRepository.validateTermSections(
        _buildDraftInput(),
      );
      if (!mounted || reqId != _draftActionRequest) return;
      setState(() {
        _previewResult = result;
        _draftSections = result.sections.map((s) => s.copyWith()).toList();
        _draftDirty = false;
        _acceptWarnings = false;
        _validating = false;
      });
    } catch (err) {
      if (!mounted || reqId != _draftActionRequest) return;
      setState(() {
        _validating = false;
        _actionError = termSectionPlanErrorMessage(err);
      });
    }
  }

  Future<void> _confirmCreateSections() async {
    if (_creating || _validating || _previewResult == null) return;
    final reqId = ++_draftActionRequest;
    setState(() {
      _creating = true;
      _actionError = null;
    });
    try {
      final result = await widget.planningRepository.createTermSections(
        _buildDraftInput(acceptWarnings: _acceptWarnings),
      );
      if (!mounted || reqId != _draftActionRequest) return;
      if (!result.committed) {
        final hasBlocking = result.issues.any(
          (i) => i.severity.toUpperCase() == 'BLOCKING',
        );
        final hasWarnings = result.issues.any(
          (i) => i.severity.toUpperCase() != 'BLOCKING',
        );
        setState(() {
          _previewResult = result;
          _draftSections = result.sections.map((s) => s.copyWith()).toList();
          _draftDirty = false;
          _creating = false;
          _actionError = hasBlocking
              ? 'Chưa thể tạo lớp vì còn lỗi chặn trong kế hoạch.'
              : hasWarnings
              ? 'Kế hoạch có cảnh báo. Vui lòng tích chấp nhận cảnh báo rồi xác nhận lại.'
              : 'Máy chủ chưa xác nhận tạo lớp (committed = false).';
        });
        return;
      }
      setState(() {
        _previewResult = result;
        _commitResult = result;
        _draftSections = result.sections.map((s) => s.copyWith()).toList();
        _draftDirty = false;
        _creating = false;
        _actionError = null;
      });
      widget.onSectionsCreated?.call(result);
    } catch (err) {
      if (!mounted || reqId != _draftActionRequest) return;
      setState(() {
        _creating = false;
        _actionError = termSectionPlanErrorMessage(err);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final unresolvedCount = _unresolvedConflictCount;
    final canPreview = !_previewing && _rows.isNotEmpty && unresolvedCount == 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _buildBulkDefaultsCard(),
        const SizedBox(height: 12),
        if (unresolvedCount > 0) ...[
          Container(
            key: const ValueKey('f10-step3-plan-conflict-banner'),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0D8),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF3C677)),
            ),
            child: Text(
              'Còn $unresolvedCount môn chưa xử lý lệch đợt. Chọn "Gộp đợt" hoặc "Tách hai đợt" trước khi xem trước.',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF7A4B0A),
              ),
            ),
          ),
        ],
        if (_rows.isEmpty)
          TermUi.card(
            const Text(
              'Chưa có môn mở nào được lưu ở Bước 2. Hãy chọn và lưu môn mở trước khi lập kế hoạch tạo lớp.',
              style: TextStyle(fontSize: 12, color: TermUi.secondary),
            ),
          )
        else
          for (final row in _rows) ...[
            _buildPlanRowCard(row),
            const SizedBox(height: 10),
          ],
        if (_validationError != null) ...[
          Container(
            key: const ValueKey('f10-step3-plan-validation-error'),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1F1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF3B7B7)),
            ),
            child: Text(
              _validationError!,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFB3261E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        if (_invalidationNotice != null) ...[
          Container(
            key: const ValueKey('f10-step3-plan-invalidation-notice'),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0D8),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF3C677)),
            ),
            child: Text(
              _invalidationNotice!,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF7A4B0A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const ValueKey('f10-step3-plan-preview-btn'),
            onPressed: canPreview ? _runPreview : null,
            style: FilledButton.styleFrom(
              backgroundColor: TermUi.navy,
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
            icon: _previewing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.visibility_outlined, size: 18),
            label: const Text('Xem trước kế hoạch tạo lớp'),
          ),
        ),
        if (_previewError != null) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('f10-step3-plan-preview-error'),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1F1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF3B7B7)),
            ),
            child: Text(
              _previewError!,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFB3261E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        if (_previewResult != null) ...[
          const SizedBox(height: 14),
          _buildPreviewResultSection(_previewResult!),
        ],
      ],
    );
  }

  Widget _buildBulkDefaultsCard() {
    return TermUi.card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thiết lập chung cho bảng kế hoạch',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: TermUi.ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Nhập sức chứa một lần để áp dụng cho tất cả môn và tự tính số lớp gợi ý theo R9.',
            style: TextStyle(fontSize: 11, color: TermUi.secondary),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 110,
                child: TextField(
                  key: const ValueKey('f10-step3-bulk-capacity'),
                  controller: _bulkCapacityCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _compactInput('Sức chứa'),
                ),
              ),
              SizedBox(
                width: 105,
                child: TextField(
                  key: const ValueKey('f10-step3-bulk-reserved'),
                  controller: _bulkReservedCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _compactInput('Giữ lại'),
                ),
              ),
              SizedBox(
                width: 110,
                child: TextField(
                  key: const ValueKey('f10-step3-bulk-min'),
                  controller: _bulkMinEnrollCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _compactInput('Tối thiểu'),
                ),
              ),
              OutlinedButton.icon(
                key: const ValueKey('f10-step3-plan-apply-all'),
                onPressed: _rows.isEmpty ? null : _applyBulkDefaults,
                icon: const Icon(Icons.done_all_rounded, size: 15),
                label: const Text(
                  'Áp dụng cho tất cả',
                  style: TextStyle(fontSize: 11),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: TermUi.navy,
                  side: const BorderSide(color: TermUi.navy),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tự xếp thời khóa biểu',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: TermUi.ink,
                      ),
                    ),
                    Text(
                      'Tắt nếu chỉ muốn tạo lớp DRAFT chưa xếp lịch.',
                      style: TextStyle(fontSize: 11, color: TermUi.secondary),
                    ),
                  ],
                ),
              ),
              Switch(
                key: const ValueKey('f10-step3-plan-auto-schedule'),
                value: _autoSchedule,
                activeThumbColor: TermUi.navy,
                onChanged: (value) {
                  setState(() => _autoSchedule = value);
                  _onPlanMutated();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlanRowCard(_CoursePlanRowState row) {
    final needsConflictAction = row.phaseConflict && !row.phaseConfirmed;
    final cap = row.parsedCapacity;
    final res = row.parsedReserved ?? 0;
    final invalidCapRes = cap != null && (cap <= 0 || res < 0 || cap <= res);

    return Container(
      key: ValueKey('f10-step3-plan-row-${row.rowKey}'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: needsConflictAction ? const Color(0xFFFFFBF2) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: needsConflictAction ? const Color(0xFFF3C677) : TermUi.outline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${row.code} · ${row.name}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: TermUi.ink,
                  ),
                ),
              ),
              if (row.isSplitChild)
                TextButton(
                  key: ValueKey('f10-step3-unsplit-${row.rowKey}'),
                  onPressed: () => _unsplitCourse(row.courseId),
                  child: const Text('Gộp lại', style: TextStyle(fontSize: 11)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              Text(
                'SV dự kiến: ${row.expectedStudents}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: TermUi.navy,
                ),
              ),
              Text(
                'Lớp đã có: ${row.existingSections}',
                style: const TextStyle(fontSize: 11, color: TermUi.secondary),
              ),
              if (!row.canOpenOnline)
                const Text(
                  'Chỉ học trực tiếp',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFA46711),
                  ),
                ),
            ],
          ),
          if (needsConflictAction) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0D8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lệch đợt giữa các khóa — vui lòng chọn cách xử lý:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7A4B0A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      OutlinedButton(
                        key: ValueKey('f10-step3-merge-${row.rowKey}'),
                        onPressed: () =>
                            _mergeConflictRow(row, row.teachingPhase ?? 1),
                        child: Text(
                          'Gộp vào đợt ${row.teachingPhase ?? 1}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                      FilledButton(
                        key: ValueKey('f10-step3-split-${row.rowKey}'),
                        onPressed: () => _splitConflictRow(row),
                        style: FilledButton.styleFrom(
                          backgroundColor: TermUi.navy,
                        ),
                        child: const Text(
                          'Tách hai đợt',
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 96,
                child: TextField(
                  key: ValueKey('f10-step3-cap-${row.rowKey}'),
                  controller: row.capacityCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _compactInput('Sức chứa *'),
                  onChanged: (_) {
                    row.manualAddCount = false;
                    row.recalculateSuggestedAddCount();
                    _onPlanMutated();
                  },
                ),
              ),
              SizedBox(
                width: 88,
                child: TextField(
                  key: ValueKey('f10-step3-res-${row.rowKey}'),
                  controller: row.reservedCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _compactInput('Giữ lại'),
                  onChanged: (_) {
                    row.manualAddCount = false;
                    row.recalculateSuggestedAddCount();
                    _onPlanMutated();
                  },
                ),
              ),
              SizedBox(
                width: 88,
                child: TextField(
                  key: ValueKey('f10-step3-min-${row.rowKey}'),
                  controller: row.minEnrollCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _compactInput('Tối thiểu'),
                  onChanged: (_) => _onPlanMutated(),
                ),
              ),
              SizedBox(
                width: 96,
                child: TextField(
                  key: ValueKey('f10-step3-add-${row.rowKey}'),
                  controller: row.addCountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _compactInput('Thêm lớp'),
                  onChanged: (_) {
                    row.manualAddCount = true;
                    _onPlanMutated();
                  },
                ),
              ),
              SizedBox(
                width: 115,
                child: DropdownButtonFormField<int?>(
                  key: ValueKey('f10-step3-phase-${row.rowKey}'),
                  initialValue: row.teachingPhase,
                  isExpanded: true,
                  decoration: _compactInput('Đợt'),
                  items: const [
                    DropdownMenuItem(
                      value: null,
                      child: Text('Chọn đợt', style: TextStyle(fontSize: 11)),
                    ),
                    DropdownMenuItem(
                      value: 1,
                      child: Text('Đợt 1', style: TextStyle(fontSize: 11)),
                    ),
                    DropdownMenuItem(
                      value: 2,
                      child: Text('Đợt 2', style: TextStyle(fontSize: 11)),
                    ),
                  ],
                  onChanged: row.isSplitChild
                      ? null
                      : (value) {
                          setState(() => row.teachingPhase = value);
                          _onPlanMutated();
                        },
                ),
              ),
              SizedBox(
                width: 110,
                child: DropdownButtonFormField<int>(
                  key: ValueKey('f10-step3-periods-${row.rowKey}'),
                  initialValue: row.sessionPeriods,
                  isExpanded: true,
                  decoration: _compactInput('Tiết/buổi'),
                  items: const [
                    DropdownMenuItem(
                      value: 3,
                      child: Text('3 tiết', style: TextStyle(fontSize: 11)),
                    ),
                    DropdownMenuItem(
                      value: 5,
                      child: Text('5 tiết', style: TextStyle(fontSize: 11)),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => row.sessionPeriods = value);
                    _onPlanMutated();
                  },
                ),
              ),
              SizedBox(
                width: 112,
                child: TextField(
                  key: ValueKey('f10-step3-online-${row.rowKey}'),
                  controller: row.onlineCountCtrl,
                  enabled: row.canOpenOnline,
                  keyboardType: TextInputType.number,
                  decoration: _compactInput('Lớp trực tuyến'),
                  onChanged: (_) => _onPlanMutated(),
                ),
              ),
            ],
          ),
          if (invalidCapRes) ...[
            const SizedBox(height: 6),
            const Text(
              'Sức chứa phải lớn hơn chỗ giữ lại để tính số lớp gợi ý.',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFFB3261E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  row.lecturerLabels.isEmpty
                      ? 'Giảng viên: Chưa chọn'
                      : 'Giảng viên: ${row.lecturerLabels.join(', ')}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: TermUi.ink),
                ),
              ),
              TextButton(
                key: ValueKey('f10-step3-pick-lect-${row.rowKey}'),
                onPressed: () => _pickLecturers(row),
                child: const Text('Chọn GV', style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewResultSection(TermSectionPlanResult result) {
    final sections = _draftSections.isNotEmpty
        ? _draftSections
        : result.sections;
    final blockingIssues = result.issues
        .where((i) => i.severity.toUpperCase() == 'BLOCKING')
        .toList(growable: false);
    final warningIssues = result.issues
        .where((i) => i.severity.toUpperCase() != 'BLOCKING')
        .toList(growable: false);
    final committed = _commitResult?.committed == true;

    final filteredSections = sections
        .where((s) {
          return switch (_previewFilter) {
            'NO_SCHEDULE' => s.timetable.isEmpty,
            'NO_LECTURER' => s.lecturerId == null,
            'NO_ROOM' =>
              s.scheduleReasonCode == 'NO_FREE_ROOM' ||
                  (s.deliveryMode == 'ONSITE' &&
                      s.timetable.any((slot) => slot.room.trim().isEmpty)),
            _ => true,
          };
        })
        .toList(growable: false);

    final noRoomCount = sections.where(_isNoRoom).length;
    final switchableOnlineCount = sections.where(_canSwitchToOnline).length;

    final canCreate =
        !committed &&
        !_creating &&
        !_validating &&
        !_previewing &&
        !_draftDirty &&
        blockingIssues.isEmpty &&
        (warningIssues.isEmpty || _acceptWarnings);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_commitResult != null && _commitResult!.committed) ...[
          Container(
            key: const ValueKey('f10-step3-create-success'),
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF7F0),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF8BD3AE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đã tạo ${_commitResult!.createdSectionIds.length} lớp học phần nháp (DRAFT).',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0A6640),
                  ),
                ),
                if (_commitResult!.skippedPlanKeys.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Bỏ qua ${_commitResult!.skippedPlanKeys.length} lớp (chưa có giảng viên): ${_commitResult!.skippedPlanKeys.join(', ')}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7A4B0A),
                    ),
                  ),
                ],
                if (_commitResult!.incompleteSections.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Có ${_commitResult!.incompleteSections.length} lớp chưa đầy đủ lịch/phòng — cần bổ sung trước khi mở lớp.',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7A4B0A),
                    ),
                  ),
                ],
                if (widget.onSwitchToSectionsList != null) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('f10-step3-go-sections-list'),
                    onPressed: widget.onSwitchToSectionsList,
                    icon: const Icon(Icons.list_alt_rounded, size: 16),
                    label: const Text(
                      'Chuyển sang Danh sách lớp học phần',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        TermUi.card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                committed
                    ? 'Kết quả kế hoạch đã tạo lớp'
                    : 'Bản xem trước kế hoạch tạo lớp (chưa ghi vào hệ thống)',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: TermUi.ink,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _summaryPill(
                    'Tổng lớp dự kiến: ${sections.length}',
                    TermUi.navy,
                  ),
                  _summaryPill(
                    'Chưa đầy đủ: ${result.incompleteSections.length}',
                    const Color(0xFFA46711),
                  ),
                  _summaryPill(
                    'Sẽ không tạo: ${sections.where((s) => s.lecturerId == null).length}',
                    const Color(0xFFB3261E),
                  ),
                  if (noRoomCount > 0)
                    _summaryPill(
                      '$noRoomCount lớp hết phòng',
                      const Color(0xFFA46711),
                    ),
                  if (_draftDirty)
                    _summaryPill(
                      'Đã sửa bản nháp — cần kiểm tra lại',
                      const Color(0xFF7A4B0A),
                    ),
                ],
              ),
              if (!committed && switchableOnlineCount > 0) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const ValueKey('f10-step3-switch-all-online'),
                  onPressed: (_validating || _creating)
                      ? null
                      : _switchAllNoRoomToOnline,
                  icon: const Icon(Icons.wifi_rounded, size: 16),
                  label: Text(
                    'Chuyển $switchableOnlineCount lớp hết phòng sang trực tuyến',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
              if (!committed) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('f10-step3-validate-draft'),
                      onPressed: (_validating || _creating)
                          ? null
                          : _validateDraft,
                      icon: _validating
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.fact_check_outlined, size: 16),
                      label: Text(
                        _validating
                            ? 'Đang kiểm tra...'
                            : 'Kiểm tra lại kế hoạch',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('f10-step3-undo-draft'),
                      onPressed:
                          (_hasDraftChanges || _draftDirty) &&
                              !_validating &&
                              !_creating
                          ? _undoDraftChanges
                          : null,
                      icon: const Icon(Icons.undo_rounded, size: 16),
                      label: const Text(
                        'Hoàn tác',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                    FilledButton.icon(
                      key: const ValueKey('f10-step3-create-sections'),
                      onPressed: canCreate ? _confirmCreateSections : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: TermUi.navy,
                      ),
                      icon: _creating
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_circle_outline, size: 16),
                      label: Text(
                        _creating ? 'Đang tạo lớp...' : 'Xác nhận tạo lớp',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                if (warningIssues.isNotEmpty && blockingIssues.isEmpty) ...[
                  const SizedBox(height: 6),
                  Material(
                    color: Colors.transparent,
                    child: CheckboxListTile(
                      key: const ValueKey('f10-step3-accept-warnings'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _acceptWarnings,
                      onChanged: (_validating || _creating || _draftDirty)
                          ? null
                          : (val) =>
                                setState(() => _acceptWarnings = val ?? false),
                      title: const Text(
                        'Tôi đã xem và chấp nhận các cảnh báo để tạo lớp',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF7A4B0A),
                        ),
                      ),
                    ),
                  ),
                ],
                if (_actionError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _actionError!,
                    key: const ValueKey('f10-step3-draft-action-error'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFB3261E),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
        if (blockingIssues.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('f10-step3-preview-blocking-issues'),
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
                  'Lỗi chặn (${blockingIssues.length})',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB3261E),
                  ),
                ),
                const SizedBox(height: 4),
                for (final issue in blockingIssues)
                  Text(
                    '• ${issue.message}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFB3261E),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (warningIssues.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('f10-step3-preview-warning-issues'),
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0D8),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF3C677)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cảnh báo (${warningIssues.length})',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7A4B0A),
                  ),
                ),
                const SizedBox(height: 4),
                for (final issue in warningIssues)
                  Text(
                    '• ${issue.message}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7A4B0A),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (result.incompleteSections.isNotEmpty) ...[
          const SizedBox(height: 10),
          TermUi.card(
            Column(
              key: const ValueKey('f10-step3-preview-incomplete'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lớp chưa đầy đủ thông tin (${result.incompleteSections.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7A4B0A),
                  ),
                ),
                const SizedBox(height: 6),
                for (final inc in result.incompleteSections)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• ${inc.sectionCode} (${inc.reasonCodes.join(', ')}): ${inc.message}',
                      style: const TextStyle(fontSize: 11, color: TermUi.ink),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _filterChip('ALL', 'Tất cả (${result.sections.length})'),
            _filterChip('NO_SCHEDULE', 'Chưa có lịch'),
            _filterChip('NO_LECTURER', 'Chưa có GV'),
            _filterChip('NO_ROOM', 'Hết phòng'),
          ],
        ),
        const SizedBox(height: 8),
        for (final sec in filteredSections) ...[
          _buildPlannedSectionCard(sec),
          const SizedBox(height: 8),
        ],
        if (result.lecturerWorkloads.isNotEmpty) ...[
          const SizedBox(height: 10),
          TermUi.card(
            Column(
              key: const ValueKey('f10-step3-preview-workloads'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Khối lượng giảng viên theo hai đợt (${result.lecturerWorkloads.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: TermUi.ink,
                  ),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < result.lecturerWorkloads.length; i++) ...[
                  if (i > 0) const Divider(height: 10, color: TermUi.outline),
                  _workloadRow(result.lecturerWorkloads[i]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPlannedSectionCard(PlannedSectionDto sec) {
    final missingLecturer = sec.lecturerId == null;
    final noRoom =
        sec.scheduleReasonCode == 'NO_FREE_ROOM' ||
        (sec.deliveryMode == 'ONSITE' &&
            sec.timetable.any((slot) => slot.room.trim().isEmpty));
    final missingSchedule = sec.timetable.isEmpty;

    final bg = missingLecturer
        ? const Color(0xFFFFF5F5)
        : (missingSchedule || noRoom ? const Color(0xFFFFFBF2) : Colors.white);
    final border = missingLecturer
        ? const Color(0xFFF3B7B7)
        : (missingSchedule || noRoom
              ? const Color(0xFFF3C677)
              : TermUi.outline);

    final scheduleText = sec.timetable.isEmpty
        ? 'Chưa có lịch học'
        : sec.timetable
              .map((slot) {
                final room = sec.deliveryMode == 'ONLINE'
                    ? 'Trực tuyến'
                    : (slot.room.trim().isEmpty
                          ? 'Chưa có phòng'
                          : slot.room.trim());
                return 'Thứ ${slot.dayOfWeek + 1} (tiết ${slot.startPeriod}–${slot.endPeriod}) · $room';
              })
              .join('; ');

    return Container(
      key: ValueKey('f10-step3-planned-${sec.planKey}'),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${sec.sectionCode} · ${sec.courseCode}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: TermUi.ink,
                ),
              ),
              _summaryPill('Đợt ${sec.teachingPhase}', TermUi.navy),
              _summaryPill(
                sec.deliveryMode == 'ONLINE' ? 'Trực tuyến' : 'Trực tiếp',
                sec.deliveryMode == 'ONLINE'
                    ? const Color(0xFF087B52)
                    : TermUi.secondary,
              ),
              if (missingLecturer)
                _summaryPill('Sẽ không tạo', const Color(0xFFB3261E)),
              if (noRoom)
                _summaryPill(
                  'Hết phòng – chưa mở được',
                  const Color(0xFFA46711),
                ),
              if (missingSchedule)
                _summaryPill('Chưa có lịch', const Color(0xFFA46711)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            missingLecturer
                ? 'Giảng viên: Chưa chọn'
                : 'Giảng viên: ${sec.lecturerName ?? sec.lecturerCode ?? ''} (${sec.lecturerCode ?? ''})',
            style: TextStyle(
              fontSize: 11,
              color: missingLecturer ? const Color(0xFFB3261E) : TermUi.ink,
              fontWeight: missingLecturer ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Lịch: $scheduleText',
            style: const TextStyle(fontSize: 11, color: TermUi.secondary),
          ),
          if (_commitResult?.committed != true) ...[
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: [
                if (_canSwitchToOnline(sec))
                  OutlinedButton.icon(
                    key: ValueKey('f10-step3-switch-online-${sec.planKey}'),
                    onPressed: (_validating || _creating)
                        ? null
                        : () => _switchSectionToOnline(sec.planKey),
                    icon: const Icon(Icons.wifi_rounded, size: 15),
                    label: const Text(
                      'Chuyển sang trực tuyến',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                TextButton.icon(
                  key: ValueKey('f10-step3-change-lecturer-${sec.planKey}'),
                  onPressed:
                      (_validating ||
                          _creating ||
                          _loadingLecturerPlanKey != null)
                      ? null
                      : () => _openDraftLecturerPicker(sec),
                  icon: _loadingLecturerPlanKey == sec.planKey
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.swap_horiz_rounded, size: 16),
                  label: Text(
                    _loadingLecturerPlanKey == sec.planKey
                        ? 'Đang tải GV...'
                        : missingLecturer
                        ? 'Chọn giảng viên'
                        : 'Đổi giảng viên',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _workloadRow(LecturerWorkloadDto w) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${w.fullName} (${w.lecturerCode})${w.departmentCode == null ? '' : ' · ${w.departmentCode}'}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: TermUi.ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Đợt 1: ${w.phase1.totalPeriods} tiết/tuần (${w.phase1.existingPeriods} cũ + ${w.phase1.plannedPeriods} mới, ${w.phase1.sectionCount} lớp)',
          style: const TextStyle(fontSize: 11, color: TermUi.secondary),
        ),
        Text(
          'Đợt 2: ${w.phase2.totalPeriods} tiết/tuần (${w.phase2.existingPeriods} cũ + ${w.phase2.plannedPeriods} mới, ${w.phase2.sectionCount} lớp)',
          style: const TextStyle(fontSize: 11, color: TermUi.secondary),
        ),
      ],
    );
  }

  Widget _filterChip(String code, String label) => ChoiceChip(
    label: Text(label, style: const TextStyle(fontSize: 11)),
    selected: _previewFilter == code,
    onSelected: (_) => setState(() => _previewFilter = code),
  );

  Widget _summaryPill(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color),
    ),
  );

  InputDecoration _compactInput(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(fontSize: 11),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: TermUi.outline),
    ),
  );
}
