import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../data/term_management_repository.dart';
import '../domain/admin_term_course.dart';
import 'term_course_selection_card.dart';
import 'term_error_message.dart';
import 'term_ui.dart';

class TermCoursesStepView extends StatefulWidget {
  const TermCoursesStepView({
    super.key,
    required this.repository,
    required this.termId,
    required this.onCoursesUpdated,
    this.onSuggestionLoaded,
    this.onCreateSectionForCourse,
    this.onCreateBatchForCourse,
    this.reloadToken = 0,
  });

  final TermManagementRepository repository;
  final int termId;
  final ValueChanged<List<AdminTermCourse>> onCoursesUpdated;
  final ValueChanged<TermOfferingSuggestionDto?>? onSuggestionLoaded;
  final ValueChanged<AdminTermCourse>? onCreateSectionForCourse;
  final ValueChanged<AdminTermCourse>? onCreateBatchForCourse;
  final int reloadToken;

  @override
  State<TermCoursesStepView> createState() => _TermCoursesStepViewState();
}

class _TermCoursesStepViewState extends State<TermCoursesStepView> {
  static const int _catalogPageSize = 20;

  final _searchController = TextEditingController();
  final Map<int, AdminTermCourse> _selectedCourses = {};
  Set<int> _savedCourseIds = const {};
  List<AdminTermCourse> _catalogCourses = const [];

  TermOfferingSuggestionDto? _suggestion;
  bool _suggestionLoading = false;
  String? _suggestionError;

  bool _termCoursesLoading = true;
  bool _termCoursesLoaded = false;
  bool _catalogLoading = true;
  bool _loadingMoreCatalog = false;
  bool _hasMoreCatalog = false;
  bool _saving = false;

  String? _termCoursesError;
  String? _catalogError;
  String? _courseWarning;
  String? _saveError;

  int _termCoursesRequest = 0;
  int _suggestionRequest = 0;
  int _catalogRequest = 0;
  int _catalogPage = 1;
  Timer? _searchDebounce;

  TermOfferingSuggestionRepository? get _suggestionRepo {
    final Object repo = widget.repository;
    if (repo is TermOfferingSuggestionRepository &&
        repo.supportsTermOfferingSuggestion) {
      return repo;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTermCourses();
      _loadSuggestion();
      _loadCatalog(reset: true);
    });
  }

  @override
  void didUpdateWidget(covariant TermCoursesStepView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.termId != widget.termId ||
        !identical(oldWidget.repository, widget.repository)) {
      _selectedCourses.clear();
      _savedCourseIds = const {};
      _suggestion = null;
      _suggestionError = null;
      _courseWarning = null;
      _saveError = null;
      _loadTermCourses();
      _loadSuggestion();
      _loadCatalog(reset: true);
    } else if (oldWidget.reloadToken != widget.reloadToken) {
      _loadTermCourses(preserveDirty: _isDirty);
      _loadSuggestion();
    }
  }

  @override
  void dispose() {
    _termCoursesRequest++;
    _suggestionRequest++;
    _catalogRequest++;
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  bool get _isDirty {
    if (!_termCoursesLoaded) return false;
    final current = _selectedCourses.keys.toSet();
    return current.length != _savedCourseIds.length ||
        !current.containsAll(_savedCourseIds);
  }

  List<AdminTermCourse> get _sortedSelectedCourses {
    final list = _selectedCourses.values.toList(growable: false);
    list.sort((a, b) => a.code.compareTo(b.code));
    return list;
  }

  Future<void> _loadSuggestion() async {
    final repo = _suggestionRepo;
    if (repo == null) return;
    final request = ++_suggestionRequest;
    setState(() {
      _suggestionLoading = true;
      _suggestionError = null;
    });
    try {
      final result = await repo.suggestTermOffering(widget.termId);
      if (!mounted || request != _suggestionRequest) return;
      setState(() {
        _suggestion = result;
        _suggestionLoading = false;
        _suggestionError = null;
      });
      widget.onSuggestionLoaded?.call(result);
    } catch (error) {
      if (!mounted || request != _suggestionRequest) return;
      setState(() {
        _suggestionLoading = false;
        _suggestionError = termErrorMessage(error);
      });
    }
  }

  Future<void> _loadTermCourses({bool preserveDirty = false}) async {
    final request = ++_termCoursesRequest;
    setState(() {
      _termCoursesLoading = true;
      _termCoursesError = null;
    });
    try {
      final loaded = await widget.repository.getTermCourses(widget.termId);
      if (!mounted || request != _termCoursesRequest) return;
      final loadedById = {for (final c in loaded) c.courseId: c};
      setState(() {
        if (!preserveDirty) {
          _selectedCourses
            ..clear()
            ..addAll(loadedById);
        } else {
          for (final entry in loadedById.entries) {
            if (_selectedCourses.containsKey(entry.key)) {
              _selectedCourses[entry.key] = entry.value;
            }
          }
        }
        _savedCourseIds = loadedById.keys.toSet();
        _termCoursesLoaded = true;
        _termCoursesLoading = false;
        _termCoursesError = null;
      });
      widget.onCoursesUpdated(loaded);
    } catch (error) {
      if (!mounted || request != _termCoursesRequest) return;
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
        _loadingMoreCatalog = false;
        _catalogError = null;
      } else {
        _loadingMoreCatalog = true;
        _catalogError = null;
      }
    });
    try {
      final fetched = await widget.repository.searchTermCourseCatalog(
        query: _searchController.text.trim(),
        page: nextPage,
        pageSize: _catalogPageSize,
      );
      if (!mounted || request != _catalogRequest) return;
      setState(() {
        if (reset) {
          _catalogCourses = fetched;
        } else {
          final existingIds = _catalogCourses.map((c) => c.courseId).toSet();
          _catalogCourses = [
            ..._catalogCourses,
            ...fetched.where((c) => !existingIds.contains(c.courseId)),
          ];
        }
        _catalogPage = nextPage;
        _hasMoreCatalog = fetched.length >= _catalogPageSize;
        _catalogLoading = false;
        _loadingMoreCatalog = false;
        _catalogError = null;
      });
    } catch (error) {
      if (!mounted || request != _catalogRequest) return;
      setState(() {
        _catalogLoading = false;
        _loadingMoreCatalog = false;
        _catalogError = termErrorMessage(error);
      });
    }
  }

  void _onSearchChanged(String _) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: 250),
      () => _loadCatalog(reset: true),
    );
  }

  void _onClearSearch() {
    _searchController.clear();
    _searchDebounce?.cancel();
    setState(() {});
    _loadCatalog(reset: true);
  }

  bool _isLockedBySections(int courseId) {
    if (_selectedCourses[courseId]?.hasSections ?? false) return true;
    final suggestion = _suggestion;
    if (suggestion != null) {
      for (final item in suggestion.items) {
        if (item.courseId == courseId && item.existingSectionCount > 0) {
          return true;
        }
      }
    }
    return false;
  }

  void _onToggleCourse(AdminTermCourse course) {
    if (_saving || _termCoursesLoading || _termCoursesError != null) return;
    final existing = _selectedCourses[course.courseId];
    if (existing != null) {
      if (_isLockedBySections(course.courseId)) {
        setState(() {
          _courseWarning =
              'Không thể bỏ chọn môn ${existing.code} vì đã có lớp học phần trong học kỳ.';
        });
        return;
      }
      setState(() {
        _selectedCourses.remove(course.courseId);
        _courseWarning = null;
        _saveError = null;
      });
      return;
    }
    if (!course.isActive) {
      setState(() {
        _courseWarning =
            'Môn ${course.code} đã ngừng hoạt động. Chỉ được chọn mới môn đang hoạt động.';
      });
      return;
    }
    setState(() {
      _selectedCourses[course.courseId] = course;
      _courseWarning = null;
      _saveError = null;
    });
  }

  void _onToggleSuggestedItem(TermOfferingItemDto item) {
    final existing = _selectedCourses[item.courseId];
    _onToggleCourse(
      existing ??
          AdminTermCourse(
            courseId: item.courseId,
            code: item.code,
            name: item.name,
            credits: item.credits,
            isActive: true,
            hasSections: item.existingSectionCount > 0,
            canOpenOnline: item.canOpenOnline,
          ),
    );
  }

  void _selectAllSuggested() {
    final suggestion = _suggestion;
    if (suggestion == null ||
        _saving ||
        _termCoursesLoading ||
        _termCoursesError != null) {
      return;
    }
    setState(() {
      for (final item in suggestion.items) {
        if (item.cohorts.isEmpty && item.expectedStudents <= 0) continue;
        _selectedCourses.putIfAbsent(
          item.courseId,
          () => AdminTermCourse(
            courseId: item.courseId,
            code: item.code,
            name: item.name,
            credits: item.credits,
            isActive: true,
            hasSections: item.existingSectionCount > 0,
            canOpenOnline: item.canOpenOnline,
          ),
        );
      }
      _courseWarning = null;
      _saveError = null;
    });
  }

  Future<void> _showPhaseConflictDetail(TermOfferingItemDto item) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Chi tiết lệch đợt · ${item.code}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              for (final option in item.phaseOptions) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F7FA),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: TermUi.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${option.teachingPhase == null ? 'Không ghi đợt' : 'Đợt ${option.teachingPhase}'} · ${option.expectedStudents} SV dự kiến',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: TermUi.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      for (final cohort in option.cohorts)
                        Text(
                          '• ${cohort.programCode} – K${cohort.admissionYear}'
                          '${cohort.plannedSemester == null ? '' : ' – HK ${cohort.plannedSemester}'}'
                          ': ${cohort.expectedStudents} SV',
                          style: const TextStyle(
                            fontSize: 11,
                            color: TermUi.ink,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const Text(
                'Bạn vẫn có thể lưu môn học tại Bước 2. Việc gộp đợt hoặc tách hai đợt sẽ được chọn ở Bước 3.',
                style: TextStyle(fontSize: 11, color: TermUi.secondary),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveCourses() async {
    if (_saving || !_termCoursesLoaded || _termCoursesError != null) return;
    setState(() {
      _saving = true;
      _saveError = null;
      _courseWarning = null;
    });
    try {
      final courseIds = _selectedCourses.keys.toList(growable: false);
      final saved = await widget.repository.saveTermCourses(
        widget.termId,
        courseIds,
      );
      if (!mounted) return;
      setState(() {
        _selectedCourses
          ..clear()
          ..addEntries(saved.map((c) => MapEntry(c.courseId, c)));
        _savedCourseIds = _selectedCourses.keys.toSet();
        _saving = false;
        _saveError = null;
      });
      widget.onCoursesUpdated(saved);
      await _loadSuggestion();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã lưu ${saved.length} môn mở cho học kỳ.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = termErrorMessage(error);
      });
    }
  }

  List<_SuggestedCohortGroup> _buildCohortGroups(
    TermOfferingSuggestionDto suggestion,
  ) {
    final grouped = <String, _SuggestedCohortGroup>{};
    for (final item in suggestion.items) {
      if (item.cohorts.isEmpty) continue;
      for (final cohort in item.cohorts) {
        final key =
            '${cohort.programCode}|${cohort.admissionYear}|${cohort.plannedSemester ?? 0}';
        final group = grouped.putIfAbsent(
          key,
          () => _SuggestedCohortGroup(
            key: key,
            programCode: cohort.programCode,
            admissionYear: cohort.admissionYear,
            plannedSemester: cohort.plannedSemester,
            items: [],
          ),
        );
        if (!group.items.any((e) => e.courseId == item.courseId)) {
          group.items.add(item);
        }
      }
    }
    final groups = grouped.values.toList(growable: false)
      ..sort((a, b) {
        final byProg = a.programCode.compareTo(b.programCode);
        if (byProg != 0) return byProg;
        final byYear = a.admissionYear.compareTo(b.admissionYear);
        if (byYear != 0) return byYear;
        return (a.plannedSemester ?? 0).compareTo(b.plannedSemester ?? 0);
      });
    for (final g in groups) {
      g.items.sort((a, b) => a.code.compareTo(b.code));
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final selected = _sortedSelectedCourses;
    final savedSelected = selected
        .where((c) => _savedCourseIds.contains(c.courseId))
        .toList(growable: false);
    final hasSuggestionSupport = _suggestionRepo != null;

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await _loadTermCourses(preserveDirty: false);
              await _loadSuggestion();
              await _loadCatalog(reset: true);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              children: [
                if (_saveError != null) ...[
                  Container(
                    key: const ValueKey('f10-step2-save-error'),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFF3B7B7)),
                    ),
                    child: Text(
                      _saveError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                if (hasSuggestionSupport) ...[
                  _buildSuggestionSection(),
                  const SizedBox(height: 14),
                ],
                TermCourseSelectionCard(
                  searchController: _searchController,
                  onSearchChanged: _onSearchChanged,
                  onClearSearch: _onClearSearch,
                  selectedCourses: selected,
                  catalogCourses: _catalogCourses,
                  catalogLoading: _catalogLoading,
                  loadingMore: _loadingMoreCatalog,
                  hasMore: _hasMoreCatalog,
                  catalogError: _catalogError,
                  courseWarning: _courseWarning,
                  onRetryCatalog: () => _loadCatalog(reset: true),
                  onLoadMore: () => _loadCatalog(reset: false),
                  onToggleCourse: _onToggleCourse,
                  termCoursesLoading: _termCoursesLoading,
                  termCoursesError: _termCoursesError,
                  onRetryTermCourses: () => _loadTermCourses(),
                  supportsPersistence:
                      widget.repository.supportsTermCoursePersistence,
                  disabled: _saving,
                ),
                if (savedSelected.isNotEmpty &&
                    (widget.onCreateSectionForCourse != null ||
                        widget.onCreateBatchForCourse != null)) ...[
                  const SizedBox(height: 14),
                  TermUi.card(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tạo nhanh lớp học phần từ môn đã mở',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: TermUi.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Tự động điền sẵn học kỳ và môn học đang quản lý.',
                          style: TextStyle(
                            fontSize: 11,
                            color: TermUi.secondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (var i = 0; i < savedSelected.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 12, color: TermUi.outline),
                          _QuickCreateCourseRow(
                            course: savedSelected[i],
                            onCreateSingle:
                                widget.onCreateSectionForCourse == null
                                ? null
                                : () => widget.onCreateSectionForCourse!(
                                    savedSelected[i],
                                  ),
                            onCreateBatch: widget.onCreateBatchForCourse == null
                                ? null
                                : () => widget.onCreateBatchForCourse!(
                                    savedSelected[i],
                                  ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: TermUi.outline)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _isDirty
                      ? 'Có thay đổi chưa lưu (${selected.length} môn)'
                      : 'Đang mở ${selected.length} môn trong học kỳ',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: _isDirty ? FontWeight.w700 : FontWeight.w500,
                    color: _isDirty
                        ? const Color(0xFFA46711)
                        : TermUi.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(
                key: const ValueKey('f10-step2-save'),
                onPressed:
                    (_saving ||
                        !_termCoursesLoaded ||
                        _termCoursesError != null ||
                        !_isDirty)
                    ? null
                    : _saveCourses,
                style: FilledButton.styleFrom(backgroundColor: TermUi.navy),
                child: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Lưu môn mở'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSuggestionSection() {
    final suggestion = _suggestion;
    final selectionBlocked =
        _saving || _termCoursesLoading || _termCoursesError != null;

    if (_suggestionLoading && suggestion == null) {
      return TermUi.card(
        const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Đang tải gợi ý môn mở theo CTĐT các khóa...',
                style: TextStyle(fontSize: 12, color: TermUi.secondary),
              ),
            ),
          ],
        ),
      );
    }

    if (_suggestionError != null && suggestion == null) {
      return TermUi.card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Không tải được gợi ý môn mở: $_suggestionError',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFB3261E),
                fontWeight: FontWeight.w600,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: const ValueKey('f10-step2-suggestion-retry'),
                onPressed: _loadSuggestion,
                icon: const Icon(Icons.refresh_rounded, size: 15),
                label: const Text('Thử lại'),
              ),
            ),
          ],
        ),
      );
    }

    if (suggestion == null) return const SizedBox.shrink();

    final groups = _buildCohortGroups(suggestion);
    final suggestedCount = suggestion.items
        .where((i) => i.cohorts.isNotEmpty || i.expectedStudents > 0)
        .length;

    return TermUi.card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gợi ý môn mở theo CTĐT ($suggestedCount môn)',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: TermUi.ink,
                    ),
                  ),
                  const Text(
                    'Môn xuất hiện ở nhiều khóa dùng chung trạng thái chọn.',
                    style: TextStyle(fontSize: 10, color: TermUi.secondary),
                  ),
                ],
              ),
              if (suggestedCount > 0)
                OutlinedButton.icon(
                  key: const ValueKey('f10-step2-select-all-suggested'),
                  onPressed: selectionBlocked ? null : _selectAllSuggested,
                  icon: const Icon(Icons.done_all_rounded, size: 15),
                  label: const Text(
                    'Chọn tất cả môn gợi ý',
                    style: TextStyle(fontSize: 11),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: TermUi.navy,
                    side: const BorderSide(color: TermUi.navy),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          if (suggestion.unresolvedCohorts.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              key: const ValueKey('f10-step2-unresolved-cohorts'),
              width: double.infinity,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0D8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFF3C677)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cảnh báo: Khóa chưa xác định được học kỳ kế hoạch',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7A4B0A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  for (final cohort in suggestion.unresolvedCohorts)
                    Text(
                      '• ${cohort.programCode} – Khóa ${cohort.admissionYear} (${cohort.expectedStudents} SV)',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF7A4B0A),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          if (groups.isEmpty)
            const Text(
              'Chưa có môn gợi ý từ kế hoạch đào tạo cho học kỳ này.',
              style: TextStyle(fontSize: 12, color: TermUi.secondary),
            )
          else
            for (var gIdx = 0; gIdx < groups.length; gIdx++) ...[
              if (gIdx > 0) const SizedBox(height: 10),
              _buildCohortGroupCard(groups[gIdx], selectionBlocked),
            ],
        ],
      ),
    );
  }

  Widget _buildCohortGroupCard(
    _SuggestedCohortGroup group,
    bool selectionBlocked,
  ) {
    return Container(
      key: ValueKey('f10-step2-group-${group.key}'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFD),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: TermUi.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: TermUi.navy,
            ),
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < group.items.length; i++) ...[
            if (i > 0) const Divider(height: 10, color: TermUi.outline),
            _buildSuggestedItemRow(group.key, group.items[i], selectionBlocked),
          ],
        ],
      ),
    );
  }

  Widget _buildSuggestedItemRow(
    String groupKey,
    TermOfferingItemDto item,
    bool selectionBlocked,
  ) {
    final isChecked = _selectedCourses.containsKey(item.courseId);
    final locked = _isLockedBySections(item.courseId);
    final phaseLabel = item.teachingPhase == null
        ? 'Chưa ghi đợt'
        : 'Đợt ${item.teachingPhase}';

    return InkWell(
      key: ValueKey('f10-step2-suggested-row-$groupKey-${item.courseId}'),
      onTap: selectionBlocked ? null : () => _onToggleSuggestedItem(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              key: ValueKey(
                'f10-step2-suggested-check-$groupKey-${item.courseId}',
              ),
              value: isChecked,
              activeColor: TermUi.navy,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              onChanged: (selectionBlocked || locked)
                  ? null
                  : (_) => _onToggleSuggestedItem(item),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        item.code,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: TermUi.ink,
                        ),
                      ),
                      Text(
                        '${item.credits} TC',
                        style: const TextStyle(
                          fontSize: 11,
                          color: TermUi.secondary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6EFFD),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          phaseLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: TermUi.navy,
                          ),
                        ),
                      ),
                      if (item.phaseConflict)
                        InkWell(
                          key: ValueKey(
                            'f10-step2-phase-conflict-$groupKey-${item.courseId}',
                          ),
                          onTap: () => _showPhaseConflictDetail(item),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF0D8),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFF3C677),
                              ),
                            ),
                            child: const Text(
                              'Lệch đợt ⓘ',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF7A4B0A),
                              ),
                            ),
                          ),
                        ),
                      if (locked)
                        const Text(
                          'Đã có lớp',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFA46711),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: TermUi.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'SV dự kiến: ${item.expectedStudents} · Lớp đã có: ${item.existingSectionCount}'
                    '${item.existingSectionCount > 0 ? ' (Đ1: ${item.existingSectionCountPhase1}, Đ2: ${item.existingSectionCountPhase2})' : ''}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: TermUi.secondary,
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
}

class _SuggestedCohortGroup {
  _SuggestedCohortGroup({
    required this.key,
    required this.programCode,
    required this.admissionYear,
    required this.plannedSemester,
    required this.items,
  });

  final String key;
  final String programCode;
  final int admissionYear;
  final int? plannedSemester;
  final List<TermOfferingItemDto> items;

  String get title =>
      '$programCode – K$admissionYear${plannedSemester == null ? '' : ' – Học kỳ $plannedSemester'}';
}

class _QuickCreateCourseRow extends StatelessWidget {
  const _QuickCreateCourseRow({
    required this.course,
    required this.onCreateSingle,
    required this.onCreateBatch,
  });

  final AdminTermCourse course;
  final VoidCallback? onCreateSingle;
  final VoidCallback? onCreateBatch;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${course.code} · ${course.name}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: TermUi.ink,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            if (onCreateSingle != null)
              OutlinedButton.icon(
                key: ValueKey('f10-step2-create-section-${course.courseId}'),
                onPressed: onCreateSingle,
                icon: const Icon(Icons.add, size: 15),
                label: const Text('Tạo lớp', style: TextStyle(fontSize: 11)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: TermUi.navy,
                  side: const BorderSide(color: TermUi.outline),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            if (onCreateBatch != null)
              OutlinedButton.icon(
                key: ValueKey('f10-step2-create-batch-${course.courseId}'),
                onPressed: onCreateBatch,
                icon: const Icon(Icons.playlist_add_rounded, size: 15),
                label: const Text(
                  'Tạo nhiều lớp',
                  style: TextStyle(fontSize: 11),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: TermUi.navy,
                  side: const BorderSide(color: TermUi.outline),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
