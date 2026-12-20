import 'dart:async';

import 'package:flutter/material.dart';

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
    this.onCreateSectionForCourse,
    this.onCreateBatchForCourse,
    this.reloadToken = 0,
  });

  final TermManagementRepository repository;
  final int termId;
  final ValueChanged<List<AdminTermCourse>> onCoursesUpdated;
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
  int _catalogRequest = 0;
  int _catalogPage = 1;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTermCourses();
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
      _courseWarning = null;
      _saveError = null;
      _loadTermCourses();
      _loadCatalog(reset: true);
    } else if (oldWidget.reloadToken != widget.reloadToken) {
      _loadTermCourses(preserveDirty: _isDirty);
    }
  }

  @override
  void dispose() {
    _termCoursesRequest++;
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
          // Cập nhật cờ hasSections từ server cho các môn đang chọn.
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

  void _onToggleCourse(AdminTermCourse course) {
    if (_saving || _termCoursesLoading || _termCoursesError != null) return;
    final existing = _selectedCourses[course.courseId];
    if (existing != null) {
      if (existing.hasSections) {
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã lưu ${saved.length} môn mở cho học kỳ.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = termErrorMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _sortedSelectedCourses;
    final savedSelected = selected
        .where((c) => _savedCourseIds.contains(c.courseId))
        .toList(growable: false);

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await _loadTermCourses(preserveDirty: false);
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
