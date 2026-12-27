import 'package:flutter/material.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/data/f01_auth_gateway.dart';
import '../../../auth/f01_auth_scope.dart';
import '../../course_management/domain/admin_course.dart';
import '../data/section_management_repository.dart';
import '../domain/admin_course_section.dart';
import 'section_error_message.dart';
import 'section_ui.dart';

/// Đối chiếu mã bộ môn duy nhất từ [LecturerDto.departmentCode] sang ID chính thức
/// trong danh sách [DepartmentDto]. Không tự suy đoán ID nếu không khớp duy nhất.
int? resolveDepartmentIdByUniqueCode(
  String? departmentCode,
  List<AdminDepartment> departments,
) {
  final normalized = departmentCode?.trim().toUpperCase();
  if (normalized == null || normalized.isEmpty) return null;
  final matches = departments
      .where((d) => d.code.trim().toUpperCase() == normalized)
      .toList(growable: false);
  if (matches.length != 1) return null;
  return matches.single.id;
}

class _DepartmentDraft {
  const _DepartmentDraft(this.departmentId);

  final int? departmentId;
}

/// Trang con "Bộ môn giảng viên" thuộc F11 dành riêng cho Admin (TASK 25.2).
class LecturerDepartmentScreen extends StatefulWidget {
  const LecturerDepartmentScreen({
    super.key,
    required this.repository,
    this.pageSize = 20,
  });

  final LecturerDepartmentRepository repository;
  final int pageSize;

  @override
  State<LecturerDepartmentScreen> createState() =>
      _LecturerDepartmentScreenState();
}

class _LecturerDepartmentScreenState extends State<LecturerDepartmentScreen> {
  final _search = TextEditingController();

  List<AdminDepartment> _departments = const [];
  AdminLecturerPage _pageData = const AdminLecturerPage(
    items: [],
    page: 1,
    pageSize: 20,
    totalItems: 0,
    hasMore: false,
  );
  final Map<int, _DepartmentDraft> _drafts = {};
  final Map<int, String> _saveErrors = {};

  String _query = '';
  int _page = 1;
  bool _loading = true;
  bool _departmentsLoaded = false;
  int? _savingLecturerId;
  String? _error;

  int _loadRequest = 0;
  int _saveRequest = 0;

  bool get _isAdminAllowed {
    final auth = F01AuthScope.maybeOf(context);
    return auth == null || auth.currentRole == F01Role.admin;
  }

  bool get _hasAnyUnsavedChanges =>
      _pageData.items.any((lecturer) => _hasDraftChange(lecturer));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isAdminAllowed) {
        _loadInitial();
      }
    });
  }

  @override
  void didUpdateWidget(covariant LecturerDepartmentScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository) ||
        oldWidget.pageSize != widget.pageSize) {
      _loadRequest++;
      _saveRequest++;
      _departments = const [];
      _departmentsLoaded = false;
      _drafts.clear();
      _saveErrors.clear();
      _savingLecturerId = null;
      _error = null;
      if (_isAdminAllowed) {
        _loadInitial();
      }
    }
  }

  @override
  void dispose() {
    _loadRequest++;
    _saveRequest++;
    _search.dispose();
    super.dispose();
  }

  int? _resolvedCurrentDepartmentId(AdminManagedLecturer lecturer) =>
      resolveDepartmentIdByUniqueCode(lecturer.departmentCode, _departments);

  bool _hasUnmatchedCurrentDepartment(AdminManagedLecturer lecturer) {
    final code = lecturer.departmentCode?.trim() ?? '';
    return code.isNotEmpty && _resolvedCurrentDepartmentId(lecturer) == null;
  }

  int? _effectiveDropdownValue(AdminManagedLecturer lecturer) {
    final draft = _drafts[lecturer.lecturerId];
    if (draft != null) return draft.departmentId;
    return _resolvedCurrentDepartmentId(lecturer);
  }

  bool _hasDraftChange(AdminManagedLecturer lecturer) {
    if (!_departmentsLoaded) return false;
    final draft = _drafts[lecturer.lecturerId];
    if (draft == null) return false;
    if (_hasUnmatchedCurrentDepartment(lecturer)) return true;
    return draft.departmentId != _resolvedCurrentDepartmentId(lecturer);
  }

  Future<void> _loadInitial() async {
    if (!_isAdminAllowed) return;
    final request = ++_loadRequest;
    setState(() {
      _loading = true;
      _departmentsLoaded = false;
      _error = null;
      _drafts.clear();
      _saveErrors.clear();
    });
    try {
      final departmentsFuture = widget.repository.getDepartments();
      final pageFuture = widget.repository.getLecturersPage(
        query: _query.isEmpty ? null : _query,
        page: 1,
        pageSize: widget.pageSize,
      );
      final departments = await departmentsFuture;
      final pageData = await pageFuture;
      if (!mounted || request != _loadRequest) return;
      setState(() {
        _departments = departments;
        _departmentsLoaded = true;
        _pageData = pageData;
        _page = pageData.page;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted || request != _loadRequest) return;
      setState(() {
        _departments = const [];
        _departmentsLoaded = false;
        _loading = false;
        _error = sectionErrorMessage(error);
      });
    }
  }

  Future<void> _loadPage({required int page}) async {
    if (!_isAdminAllowed) return;
    if (!_departmentsLoaded) {
      await _loadInitial();
      return;
    }
    final request = ++_loadRequest;
    setState(() {
      _loading = true;
      _error = null;
      _drafts.clear();
      _saveErrors.clear();
    });
    try {
      final pageData = await widget.repository.getLecturersPage(
        query: _query.isEmpty ? null : _query,
        page: page,
        pageSize: widget.pageSize,
      );
      if (!mounted || request != _loadRequest) return;
      setState(() {
        _pageData = pageData;
        _page = pageData.page;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted || request != _loadRequest) return;
      setState(() {
        _loading = false;
        _error = sectionErrorMessage(error);
      });
    }
  }

  Future<void> _submitSearch() async {
    if (_savingLecturerId != null) return;
    setState(() => _query = _search.text.trim());
    await _loadPage(page: 1);
  }

  Future<void> _clearSearch() async {
    if (_savingLecturerId != null) return;
    _search.clear();
    setState(() => _query = '');
    await _loadPage(page: 1);
  }

  void _onSelectDepartment(AdminManagedLecturer lecturer, int? departmentId) {
    if (!_departmentsLoaded || _loading || _savingLecturerId != null) return;
    setState(() {
      _drafts[lecturer.lecturerId] = _DepartmentDraft(departmentId);
      _saveErrors.remove(lecturer.lecturerId);
    });
  }

  Future<void> _saveLecturerDepartment(AdminManagedLecturer lecturer) async {
    if (!_isAdminAllowed ||
        !_departmentsLoaded ||
        _loading ||
        _savingLecturerId != null ||
        !_hasDraftChange(lecturer)) {
      return;
    }
    final draft = _drafts[lecturer.lecturerId];
    if (draft == null) return;
    final saveReq = ++_saveRequest;
    setState(() {
      _savingLecturerId = lecturer.lecturerId;
      _saveErrors.remove(lecturer.lecturerId);
    });
    try {
      final updated = await widget.repository.setLecturerDepartment(
        lecturerId: lecturer.lecturerId,
        departmentId: draft.departmentId,
      );
      if (!mounted || saveReq != _saveRequest) return;
      final updatedItems = _pageData.items
          .map((item) => item.lecturerId == updated.lecturerId ? updated : item)
          .toList(growable: false);
      setState(() {
        _pageData = AdminLecturerPage(
          items: updatedItems,
          page: _pageData.page,
          pageSize: _pageData.pageSize,
          totalItems: _pageData.totalItems,
          hasMore: _pageData.hasMore,
        );
        _drafts.remove(lecturer.lecturerId);
        _saveErrors.remove(lecturer.lecturerId);
        _savingLecturerId = null;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Đã cập nhật bộ môn cho ${updated.lecturerCode}: ${updated.departmentLabel}.',
            ),
          ),
        );
    } catch (error) {
      if (!mounted || saveReq != _saveRequest) return;
      final message = sectionErrorMessage(error);
      setState(() {
        _saveErrors[lecturer.lecturerId] = message;
        _savingLecturerId = null;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdminAllowed) {
      return AppScaffold(
        backgroundColor: SectionUi.background,
        body: SafeArea(
          child: Column(
            children: [
              SectionUi.header(context, 'Bộ môn giảng viên'),
              const Expanded(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Chỉ Quản trị viên (Admin) được phép cấu hình bộ môn giảng viên.',
                      key: ValueKey('f11-lect-dept-forbidden'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return AppScaffold(
      blockLeaving: _savingLecturerId != null,
      hasUnsavedChanges: () => _hasAnyUnsavedChanges,
      backgroundColor: SectionUi.background,
      body: SafeArea(
        child: Column(
          children: [
            SectionUi.header(context, 'Bộ môn giảng viên'),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _loadPage(page: _page),
                child: ListView(
                  key: const ValueKey('f11-lect-dept-list'),
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bộ môn giảng viên',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: SectionUi.ink,
                                ),
                              ),
                              Text(
                                'Gán mỗi giảng viên vào một bộ môn hoặc để chưa phân bộ môn',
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
                            '${_pageData.totalItems} GV',
                            style: const TextStyle(
                              fontSize: 10,
                              color: SectionUi.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const ValueKey('f11-lect-dept-search'),
                      controller: _search,
                      enabled: _savingLecturerId == null,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _submitSearch(),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Tìm mã giảng viên, họ tên hoặc email...',
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_search.text.isNotEmpty || _query.isNotEmpty)
                              IconButton(
                                key: const ValueKey(
                                  'f11-lect-dept-search-clear',
                                ),
                                tooltip: 'Xóa tìm kiếm',
                                onPressed: _savingLecturerId != null
                                    ? null
                                    : _clearSearch,
                                icon: const Icon(Icons.close),
                              ),
                            IconButton(
                              key: const ValueKey('f11-lect-dept-search-btn'),
                              tooltip: 'Tìm kiếm',
                              onPressed: _savingLecturerId != null
                                  ? null
                                  : _submitSearch,
                              icon: const Icon(Icons.arrow_forward_rounded),
                            ),
                          ],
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
                    SectionUi.card(
                      const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: SectionUi.navy,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Thay đổi bộ môn của giảng viên không ảnh hưởng các lớp học phần đã phân công trước đó và áp dụng ngay cho danh sách giảng viên phù hợp khi mở lớp mới.',
                              style: TextStyle(
                                fontSize: 11,
                                color: SectionUi.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(10),
                    ),
                    const SizedBox(height: 14),
                    if (_loading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(
                            key: ValueKey('f11-lect-dept-loading'),
                          ),
                        ),
                      )
                    else if (_error != null)
                      Center(
                        child: Column(
                          children: [
                            Text(
                              _error!,
                              key: const ValueKey('f11-lect-dept-error'),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            FilledButton.icon(
                              key: const ValueKey('f11-lect-dept-retry'),
                              onPressed: _departmentsLoaded
                                  ? () => _loadPage(page: _page)
                                  : _loadInitial,
                              icon: const Icon(Icons.refresh_rounded, size: 16),
                              label: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      )
                    else if (_pageData.items.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _query.isEmpty
                                ? 'Chưa có giảng viên nào.'
                                : 'Không tìm thấy giảng viên phù hợp.',
                            key: const ValueKey('f11-lect-dept-empty'),
                          ),
                        ),
                      )
                    else ...[
                      for (final lecturer in _pageData.items) ...[
                        _lecturerCard(lecturer),
                        const SizedBox(height: 10),
                      ],
                      if (_page > 1 || _pageData.hasMore) _paginationBar(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lecturerCard(AdminManagedLecturer lecturer) {
    final isSavingThis = _savingLecturerId == lecturer.lecturerId;
    final anySaving = _savingLecturerId != null;
    final selectedDepartmentId = _effectiveDropdownValue(lecturer);
    final hasChange = _hasDraftChange(lecturer);
    final unmatched = _hasUnmatchedCurrentDepartment(lecturer);
    final saveError = _saveErrors[lecturer.lecturerId];

    return SectionUi.accentCard(
      Column(
        key: ValueKey('f11-lect-dept-card-${lecturer.lecturerId}'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lecturer.displayName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: SectionUi.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Mã GV: ${lecturer.lecturerCode}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: SectionUi.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: lecturer.isActive
                      ? SectionUi.greenSoft
                      : SectionUi.amberSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  lecturer.isActive ? 'Đang hoạt động' : 'Ngừng hoạt động',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: lecturer.isActive
                        ? SectionUi.green
                        : SectionUi.amber,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Bộ môn hiện tại: ${lecturer.departmentLabel}',
            key: ValueKey('f11-lect-dept-current-${lecturer.lecturerId}'),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: SectionUi.ink,
            ),
          ),
          if (unmatched && !_drafts.containsKey(lecturer.lecturerId))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Mã bộ môn hiện tại (${lecturer.departmentCode}) không khớp duy nhất trong danh mục bộ môn; chọn bộ môn mới để cập nhật.',
                style: const TextStyle(fontSize: 10, color: SectionUi.amber),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: InputDecorator(
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide: const BorderSide(color: SectionUi.outline),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int?>(
                      key: ValueKey(
                        'f11-lect-dept-dropdown-${lecturer.lecturerId}',
                      ),
                      value: selectedDepartmentId,
                      isExpanded: true,
                      isDense: true,
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text(
                            'Chưa phân bộ môn',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        for (final dept in _departments)
                          DropdownMenuItem<int?>(
                            value: dept.id,
                            child: Text(
                              '${dept.code} — ${dept.name}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                      ],
                      onChanged: (anySaving || !_departmentsLoaded)
                          ? null
                          : (value) => _onSelectDepartment(lecturer, value),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: ValueKey('f11-lect-dept-save-${lecturer.lecturerId}'),
                onPressed: (!hasChange || anySaving || !_departmentsLoaded)
                    ? null
                    : () => _saveLecturerDepartment(lecturer),
                style: FilledButton.styleFrom(
                  backgroundColor: SectionUi.navy,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
                child: isSavingThis
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Lưu', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          if (saveError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                saveError,
                key: ValueKey(
                  'f11-lect-dept-save-error-${lecturer.lecturerId}',
                ),
                style: const TextStyle(fontSize: 11, color: SectionUi.red),
              ),
            ),
        ],
      ),
      accent: lecturer.isActive ? SectionUi.navy : SectionUi.amber,
    );
  }

  Widget _paginationBar() => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          key: const ValueKey('f11-lect-dept-prev'),
          tooltip: 'Trang trước',
          onPressed: (_page > 1 && !_loading && _savingLecturerId == null)
              ? () => _loadPage(page: _page - 1)
              : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Text(
          'Trang $_page / ${_pageData.totalPages}',
          key: const ValueKey('f11-lect-dept-page'),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: SectionUi.ink,
          ),
        ),
        IconButton(
          key: const ValueKey('f11-lect-dept-next'),
          tooltip: 'Trang sau',
          onPressed:
              (_pageData.hasMore && !_loading && _savingLecturerId == null)
              ? () => _loadPage(page: _page + 1)
              : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    ),
  );
}
