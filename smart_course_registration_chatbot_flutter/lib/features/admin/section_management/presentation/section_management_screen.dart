import 'package:flutter/material.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/navigation/app_screen.dart';
import '../../../auth/data/f01_auth_gateway.dart';
import '../../../auth/f01_auth_scope.dart';
import '../data/section_management_repository.dart';
import '../domain/admin_course_section.dart';
import 'lecturer_department_screen.dart';
import 'section_batch_form_screen.dart';
import 'section_detail_screen.dart';
import 'section_error_message.dart';
import 'section_form_screen.dart';
import 'section_students_screen.dart';
import 'section_ui.dart';

class SectionManagementScreen extends StatefulWidget {
  const SectionManagementScreen({
    super.key,
    required this.repository,
    this.pageSize = 20,
    this.termId,
    this.courseId,
    this.embedded = false,
    this.availableCourses,
    this.reloadToken = 0,
    this.onSectionsChanged,
    this.onTotalChanged,
  });

  final SectionManagementRepository repository;
  final int pageSize;
  final int? termId;
  final int? courseId;
  final bool embedded;
  final List<AdminSectionCourseOption>? availableCourses;
  final int reloadToken;
  final VoidCallback? onSectionsChanged;
  final ValueChanged<int>? onTotalChanged;

  @override
  State<SectionManagementScreen> createState() =>
      _SectionManagementScreenState();
}

class _SectionManagementScreenState extends State<SectionManagementScreen> {
  final _search = TextEditingController();

  List<AdminSectionTermOption> _terms = const [];
  List<AdminCourseSection> _recentBatchCreated = const [];
  AdminSectionPage _pageData = const AdminSectionPage(
    items: [],
    total: 0,
    page: 1,
    pageSize: 20,
  );

  int? _termId;
  int? _courseId;
  int? _teachingPhase;
  String _status = '';
  String _query = '';
  int _page = 1;
  bool _loading = true;
  String? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _termId = widget.termId;
    _courseId = widget.courseId;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitial());
  }

  @override
  void didUpdateWidget(covariant SectionManagementScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    var needsReload = false;
    if (oldWidget.termId != widget.termId) {
      _termId = widget.termId;
      needsReload = true;
    }
    if (oldWidget.courseId != widget.courseId) {
      _courseId = widget.courseId;
      needsReload = true;
    }
    if (widget.availableCourses != null &&
        _courseId != null &&
        !widget.availableCourses!.any((c) => c.id == _courseId)) {
      _courseId = null;
      needsReload = true;
    }
    if (oldWidget.reloadToken != widget.reloadToken) {
      needsReload = true;
    }
    if (needsReload) {
      _loadPage(page: 1);
    }
  }

  @override
  void dispose() {
    _request++;
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final terms = widget.termId != null
          ? const <AdminSectionTermOption>[]
          : await widget.repository.getTerms();
      final pageData = await widget.repository.getSections(
        termId: _termId,
        courseId: _courseId,
        teachingPhase: _teachingPhase,
        status: _status.isEmpty ? null : _status,
        page: _page,
        pageSize: widget.pageSize,
      );
      if (!mounted || request != _request) return;
      setState(() {
        _terms = terms;
        _pageData = pageData;
        _loading = false;
      });
      widget.onTotalChanged?.call(pageData.total);
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = sectionErrorMessage(error);
        _loading = false;
      });
    }
  }

  Future<void> _loadPage({int? page}) async {
    final targetPage = page ?? _page;
    final request = ++_request;
    setState(() {
      _page = targetPage;
      _loading = true;
      _error = null;
    });
    try {
      final pageData = await widget.repository.getSections(
        termId: _termId,
        courseId: _courseId,
        teachingPhase: _teachingPhase,
        status: _status.isEmpty ? null : _status,
        page: targetPage,
        pageSize: widget.pageSize,
      );
      if (!mounted || request != _request) return;
      final byId = {
        for (final item in pageData.items)
          if (item.id != null) item.id!: item,
      };
      setState(() {
        _pageData = pageData;
        if (_recentBatchCreated.isNotEmpty) {
          _recentBatchCreated = _recentBatchCreated
              .map(
                (s) =>
                    (s.id != null && byId.containsKey(s.id)) ? byId[s.id]! : s,
              )
              .toList(growable: false);
        }
        _loading = false;
      });
      widget.onTotalChanged?.call(pageData.total);
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = sectionErrorMessage(error);
        _loading = false;
      });
    }
  }

  List<AdminCourseSection> get _visible {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _pageData.items;
    return _pageData.items
        .where(
          (section) =>
              section.sectionCode.toLowerCase().contains(q) ||
              section.courseCode.toLowerCase().contains(q) ||
              section.courseName.toLowerCase().contains(q) ||
              section.lecturerCode.toLowerCase().contains(q) ||
              (section.lecturerName?.toLowerCase().contains(q) ?? false),
        )
        .toList(growable: false);
  }

  Future<void> _openDetail(int sectionId) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings: AppScreen.sectionDetail.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: SectionDetailScreen(
            repository: widget.repository,
            sectionId: sectionId,
          ),
        ),
      ),
    );
    if (changed == true && mounted) {
      await _loadPage();
      widget.onSectionsChanged?.call();
    }
  }

  Future<void> _openCreate() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings: AppScreen.sectionCreate.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: SectionFormScreen(
            repository: widget.repository,
            initialTermId: _termId,
            initialCourseId: _courseId,
          ),
        ),
      ),
    );
    if (changed == true && mounted) {
      await _loadPage(page: 1);
      widget.onSectionsChanged?.call();
    }
  }

  Future<void> _openBatchCreate() async {
    final created = await Navigator.of(context).push<List<AdminCourseSection>>(
      MaterialPageRoute(
        settings: AppScreen.sectionBatchCreate.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: SectionBatchFormScreen(
            repository: widget.repository,
            initialTermId: _termId,
            initialCourseId: _courseId,
          ),
        ),
      ),
    );
    if (created != null && created.isNotEmpty && mounted) {
      setState(() => _recentBatchCreated = created);
      await _loadPage(page: 1);
      widget.onSectionsChanged?.call();
    }
  }

  LecturerDepartmentRepository? get _lecturerDepartmentRepo {
    final Object repo = widget.repository;
    if (repo is LecturerDepartmentRepository &&
        repo.supportsLecturerDepartmentManagement) {
      return repo;
    }
    return null;
  }

  Future<void> _openLecturerDepartments() async {
    final deptRepo = _lecturerDepartmentRepo;
    if (deptRepo == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: AppScreen.sectionLecturerDepartments.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: LecturerDepartmentScreen(repository: deptRepo),
        ),
      ),
    );
  }

  void _openStudents(AdminCourseSection section) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: AppScreen.sectionStudents.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: SectionStudentsScreen(section: section),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    final totalPages = _pageData.totalPages;
    final content = SafeArea(
      child: Column(
        children: [
          if (!widget.embedded)
            SectionUi.header(context, 'Hệ thống đăng ký học phần', menu: true),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await _loadPage();
                widget.onSectionsChanged?.call();
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Quản lý lớp học phần',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: SectionUi.ink,
                              ),
                            ),
                            Text(
                              'Theo dõi lớp và sĩ số đăng ký',
                              style: TextStyle(
                                fontSize: 11,
                                color: SectionUi.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: SectionUi.blueSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_pageData.total} lớp',
                          style: const TextStyle(
                            fontSize: 10,
                            color: SectionUi.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: const ValueKey('f11-search'),
                    controller: _search,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Tìm tên môn, mã lớp...',
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close),
                            ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: SectionUi.outline,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (widget.termId == null) ...[
                        Expanded(child: _termDropdown()),
                        const SizedBox(width: 10),
                      ] else if (widget.availableCourses != null) ...[
                        Expanded(
                          child: _courseDropdown(widget.availableCourses!),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(child: _statusDropdown()),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _phaseChip(null, 'Tất cả đợt'),
                      _phaseChip(1, 'Đợt 1'),
                      _phaseChip(2, 'Đợt 2'),
                      if (_lecturerDepartmentRepo != null)
                        ActionChip(
                          key: const ValueKey('f11-lecturer-departments'),
                          avatar: const Icon(
                            Icons.groups_outlined,
                            size: 16,
                            color: SectionUi.navy,
                          ),
                          label: const Text(
                            'Bộ môn giảng viên',
                            style: TextStyle(
                              fontSize: 11,
                              color: SectionUi.navy,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          backgroundColor: SectionUi.blueSoft,
                          onPressed: _openLecturerDepartments,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_recentBatchCreated.isNotEmpty) ...[
                    BatchCreatedSummaryCard(
                      sections: _recentBatchCreated,
                      onOpenSection: (section) {
                        if (section.id != null) {
                          _openDetail(section.id!);
                        }
                      },
                      onDismiss: () =>
                          setState(() => _recentBatchCreated = const []),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Danh sách lớp học phần',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: SectionUi.ink,
                          ),
                        ),
                      ),
                      Text(
                        'Trang ${_pageData.page} / $totalPages',
                        style: const TextStyle(
                          fontSize: 11,
                          color: SectionUi.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_error != null)
                    Center(
                      child: Column(
                        children: [
                          Text(_error!, textAlign: TextAlign.center),
                          TextButton(
                            onPressed: _terms.isEmpty
                                ? _loadInitial
                                : _loadPage,
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    )
                  else if (_pageData.items.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Chưa có lớp học phần nào.'),
                      ),
                    )
                  else if (visible.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Không tìm thấy lớp học phần phù hợp.'),
                      ),
                    )
                  else ...[
                    for (final section in visible) ...[
                      _sectionCard(section),
                      const SizedBox(height: 11),
                    ],
                    if (totalPages > 1) _paginationBar(totalPages),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: SectionUi.outline)),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final batchButton = FilledButton.icon(
                  key: const ValueKey('f11-add-batch'),
                  onPressed: _openBatchCreate,
                  style: FilledButton.styleFrom(
                    backgroundColor: SectionUi.blueSoft,
                    foregroundColor: SectionUi.navy,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 13,
                    ),
                  ),
                  icon: const Icon(Icons.playlist_add_rounded, size: 18),
                  label: const Text(
                    'Tạo nhiều lớp',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12),
                  ),
                );
                final singleButton = FilledButton.icon(
                  key: const ValueKey('f11-add'),
                  onPressed: _openCreate,
                  style: FilledButton.styleFrom(
                    backgroundColor: SectionUi.navy,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 13,
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(
                    'Thêm lớp học phần',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12),
                  ),
                );
                if (constraints.maxWidth < 310) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      batchButton,
                      const SizedBox(height: 8),
                      singleButton,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: batchButton),
                    const SizedBox(width: 10),
                    Expanded(child: singleButton),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
    return widget.embedded
        ? content
        : AppScaffold(backgroundColor: SectionUi.background, body: content);
  }

  Widget _termDropdown() {
    final termIds = _terms.map((t) => t.id).toSet();
    final safeValue = termIds.contains(_termId) ? _termId : null;
    return DropdownButtonFormField<int?>(
      key: const ValueKey('f11-filter-term'),
      initialValue: safeValue,
      isExpanded: true,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('Tất cả học kỳ', style: TextStyle(fontSize: 11)),
        ),
        for (final term in _terms)
          DropdownMenuItem<int?>(
            value: term.id,
            child: Text(
              term.label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
          ),
      ],
      onChanged: (value) {
        _termId = value;
        _loadPage(page: 1);
      },
    );
  }

  Widget _courseDropdown(List<AdminSectionCourseOption> courses) {
    final courseIds = courses.map((c) => c.id).toSet();
    final safeValue = courseIds.contains(_courseId) ? _courseId : null;
    return DropdownButtonFormField<int?>(
      key: const ValueKey('f11-filter-course'),
      initialValue: safeValue,
      isExpanded: true,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('Tất cả môn mở', style: TextStyle(fontSize: 11)),
        ),
        for (final course in courses)
          DropdownMenuItem<int?>(
            value: course.id,
            child: Text(
              '${course.code} · ${course.name}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
          ),
      ],
      onChanged: (value) {
        setState(() => _courseId = value);
        _loadPage(page: 1);
      },
    );
  }

  Widget _statusDropdown() => DropdownButtonFormField<String>(
    key: const ValueKey('f11-filter-status'),
    initialValue: _status,
    isExpanded: true,
    decoration: InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
    ),
    items:
        const [
              '',
              'DRAFT',
              'OPEN',
              'CLOSED',
              'IN_PROGRESS',
              'COMPLETED',
              'CANCELLED',
            ]
            .map(
              (choice) => DropdownMenuItem(
                value: choice,
                child: Text(
                  choice.isEmpty
                      ? 'Tất cả trạng thái'
                      : SectionUi.statusLabel(choice),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            )
            .toList(),
    onChanged: (value) {
      _status = value ?? '';
      _loadPage(page: 1);
    },
  );

  Widget _phaseChip(int? phase, String label) {
    final selected = _teachingPhase == phase;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      selected: selected,
      onSelected: (_) {
        if (_teachingPhase == phase) return;
        _teachingPhase = phase;
        _loadPage(page: 1);
      },
    );
  }

  Widget _paginationBar(int totalPages) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          key: const ValueKey('f11-page-prev'),
          tooltip: 'Trang trước',
          onPressed: _page > 1 ? () => _loadPage(page: _page - 1) : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Text(
          '$_page / $totalPages',
          key: const ValueKey('f11-page-indicator'),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: SectionUi.ink,
          ),
        ),
        IconButton(
          key: const ValueKey('f11-page-next'),
          tooltip: 'Trang sau',
          onPressed: _page < totalPages
              ? () => _loadPage(page: _page + 1)
              : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    ),
  );

  Widget _sectionCard(AdminCourseSection section) => SectionUi.accentCard(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                section.courseName,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: SectionUi.ink,
                ),
              ),
            ),
            SectionUi.statusPill(section.status, isFull: section.isFull),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          '${section.sectionCode} · ${section.credits} TC',
          style: const TextStyle(fontSize: 11, color: SectionUi.secondary),
        ),
        const SizedBox(height: 3),
        Text(
          '${section.termDisplay} · Đợt ${section.teachingPhase} · ${section.lecturerDisplay}',
          style: const TextStyle(fontSize: 11, color: SectionUi.secondary),
        ),
        const SizedBox(height: 5),
        Text(
          SectionUi.primarySchedule(section.timetable),
          style: const TextStyle(fontSize: 12, color: SectionUi.ink),
        ),
        const SizedBox(height: 10),
        SectionUi.occupancyBar(section),
        const Divider(height: 18),
        Row(
          children: [
            Flexible(
              child: TextButton(
                onPressed: section.id == null
                    ? null
                    : () => _openDetail(section.id!),
                child: const Text('Xem chi tiết lớp'),
              ),
            ),
            const Spacer(),
            Flexible(
              child: TextButton(
                onPressed: () => _openStudents(section),
                child: const Text('Xem danh sách SV ›'),
              ),
            ),
          ],
        ),
      ],
    ),
    accent: SectionUi.statusAccent(section.status, isFull: section.isFull),
  );
}
