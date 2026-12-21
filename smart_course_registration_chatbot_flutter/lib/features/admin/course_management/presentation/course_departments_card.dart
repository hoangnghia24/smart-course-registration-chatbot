import 'package:flutter/material.dart';

import '../../../auth/data/f01_auth_gateway.dart';
import '../../../auth/f01_auth_scope.dart';
import '../data/course_management_repository.dart';
import '../domain/admin_course.dart';
import 'course_error_message.dart';
import 'f06_figma_components.dart';

/// Mục cấu hình "Bộ môn phụ trách" cho một môn học trong F06 (TASK 25.1).
/// Tách biệt hoàn toàn thao tác lưu bộ môn khỏi CRUD môn học.
class CourseDepartmentsCard extends StatefulWidget {
  const CourseDepartmentsCard({
    super.key,
    required this.repository,
    required this.courseId,
    this.onDirtyChanged,
    this.onSavingChanged,
  });

  final CourseDepartmentRepository repository;
  final int courseId;
  final ValueChanged<bool>? onDirtyChanged;
  final ValueChanged<bool>? onSavingChanged;

  @override
  State<CourseDepartmentsCard> createState() => _CourseDepartmentsCardState();
}

class _CourseDepartmentsCardState extends State<CourseDepartmentsCard> {
  List<AdminDepartment> _allDepartments = const [];
  List<AdminDepartment> _savedDepartments = const [];
  final Set<int> _draftIds = <int>{};

  bool _loading = true;
  bool _loaded = false;
  bool _saving = false;
  String? _loadError;
  String? _saveError;

  int _loadRequest = 0;
  int _saveRequest = 0;
  bool _lastNotifiedDirty = false;
  bool _lastNotifiedSaving = false;

  Set<int> get _savedIds => {for (final d in _savedDepartments) d.id};

  bool get _hasChanges {
    if (!_loaded) return false;
    final saved = _savedIds;
    return saved.length != _draftIds.length || !saved.containsAll(_draftIds);
  }

  bool get _isAdminAllowed {
    final auth = F01AuthScope.maybeOf(context);
    return auth == null || auth.currentRole == F01Role.admin;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isAdminAllowed) {
        _load();
      }
    });
  }

  @override
  void didUpdateWidget(covariant CourseDepartmentsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.courseId != widget.courseId ||
        !identical(oldWidget.repository, widget.repository)) {
      _loadRequest++;
      _saveRequest++;
      _allDepartments = const [];
      _savedDepartments = const [];
      _draftIds.clear();
      _loaded = false;
      _saving = false;
      _loadError = null;
      _saveError = null;
      _notifyParentFlags();
      if (_isAdminAllowed) {
        _load();
      }
    }
  }

  @override
  void dispose() {
    _loadRequest++;
    _saveRequest++;
    super.dispose();
  }

  void _notifyParentFlags() {
    final dirty = _hasChanges;
    if (dirty != _lastNotifiedDirty) {
      _lastNotifiedDirty = dirty;
      widget.onDirtyChanged?.call(dirty);
    }
    if (_saving != _lastNotifiedSaving) {
      _lastNotifiedSaving = _saving;
      widget.onSavingChanged?.call(_saving);
    }
  }

  Future<void> _load() async {
    if (!_isAdminAllowed) return;
    final request = ++_loadRequest;
    final targetCourseId = widget.courseId;
    setState(() {
      _loading = true;
      _loaded = false;
      _loadError = null;
      _saveError = null;
      _allDepartments = const [];
      _savedDepartments = const [];
      _draftIds.clear();
    });
    _notifyParentFlags();

    try {
      final allFuture = widget.repository.getDepartments();
      final currentFuture = widget.repository.getCourseDepartments(
        targetCourseId,
      );
      final all = await allFuture;
      final current = await currentFuture;

      if (!mounted ||
          request != _loadRequest ||
          widget.courseId != targetCourseId) {
        return;
      }

      setState(() {
        _allDepartments = all;
        _savedDepartments = current;
        _draftIds
          ..clear()
          ..addAll(current.map((d) => d.id));
        _loading = false;
        _loaded = true;
        _loadError = null;
      });
      _notifyParentFlags();
    } catch (error) {
      if (!mounted ||
          request != _loadRequest ||
          widget.courseId != targetCourseId) {
        return;
      }
      setState(() {
        _loading = false;
        _loaded = false;
        _allDepartments = const [];
        _savedDepartments = const [];
        _draftIds.clear();
        _loadError = courseErrorMessage(error);
      });
      _notifyParentFlags();
    }
  }

  void _toggleDepartment(int departmentId, bool selected) {
    if (!_loaded || _loading || _saving) return;
    setState(() {
      if (selected) {
        _draftIds.add(departmentId);
      } else {
        _draftIds.remove(departmentId);
      }
      _saveError = null;
    });
    _notifyParentFlags();
  }

  void _clearSelectionToShared() {
    if (!_loaded || _loading || _saving || _draftIds.isEmpty) return;
    setState(() {
      _draftIds.clear();
      _saveError = null;
    });
    _notifyParentFlags();
  }

  Future<void> _save() async {
    if (!_isAdminAllowed || !_loaded || _loading || _saving || !_hasChanges) {
      return;
    }
    if (_allDepartments.isEmpty && _savedDepartments.isNotEmpty) {
      return;
    }
    final saveReq = ++_saveRequest;
    final targetCourseId = widget.courseId;
    final selectedIds = _allDepartments
        .where((d) => _draftIds.contains(d.id))
        .map((d) => d.id)
        .toList(growable: false);

    setState(() {
      _saving = true;
      _saveError = null;
    });
    _notifyParentFlags();

    try {
      final updated = await widget.repository.setCourseDepartments(
        targetCourseId,
        selectedIds,
      );
      if (!mounted ||
          saveReq != _saveRequest ||
          widget.courseId != targetCourseId) {
        return;
      }
      List<AdminDepartment>? refreshedAll;
      try {
        refreshedAll = await widget.repository.getDepartments();
      } catch (_) {
        refreshedAll = null;
      }
      if (!mounted ||
          saveReq != _saveRequest ||
          widget.courseId != targetCourseId) {
        return;
      }
      setState(() {
        if (refreshedAll != null) {
          _allDepartments = refreshedAll;
        }
        _savedDepartments = updated;
        _draftIds
          ..clear()
          ..addAll(updated.map((d) => d.id));
        _saving = false;
        _saveError = null;
      });
      _notifyParentFlags();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              updated.isEmpty
                  ? 'Đã lưu cấu hình: Môn học dùng chung.'
                  : 'Đã lưu bộ môn phụ trách.',
            ),
          ),
        );
    } catch (error) {
      if (!mounted ||
          saveReq != _saveRequest ||
          widget.courseId != targetCourseId) {
        return;
      }
      final message = courseErrorMessage(error);
      setState(() {
        _saving = false;
        _saveError = message;
      });
      _notifyParentFlags();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdminAllowed) {
      return const F06Panel(
        child: Text(
          'Chỉ Quản trị viên (Admin) được phép cấu hình bộ môn phụ trách.',
          key: ValueKey('f06-dept-forbidden'),
          style: TextStyle(color: F06Ui.secondary, fontSize: 12),
        ),
      );
    }

    return F06Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Row(
                key: ValueKey('f06-dept-loading'),
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Đang tải danh sách bộ môn phụ trách...',
                      style: TextStyle(color: F06Ui.secondary, fontSize: 13),
                    ),
                  ),
                ],
              ),
            )
          else if (_loadError != null || !_loaded)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _loadError ?? 'Không thể tải cấu hình bộ môn phụ trách.',
                  key: const ValueKey('f06-dept-error'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const ValueKey('f06-dept-retry'),
                  onPressed: _load,
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                  label: const Text('Thử lại'),
                ),
              ],
            )
          else ...[
            const Text(
              'Cấu hình hiện tại',
              style: TextStyle(
                color: F06Ui.secondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            if (_savedDepartments.isEmpty)
              Container(
                key: const ValueKey('f06-dept-shared-label'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: F06Ui.paleBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Môn học dùng chung',
                  style: TextStyle(
                    color: F06Ui.navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              )
            else
              Wrap(
                key: const ValueKey('f06-dept-saved-list'),
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final dept in _savedDepartments)
                    Container(
                      key: ValueKey('f06-dept-saved-chip-${dept.id}'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: F06Ui.paleBlue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        dept.label,
                        style: const TextStyle(
                          color: F06Ui.navy,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 12),
            const Divider(color: F06Ui.outline, height: 1),
            const SizedBox(height: 10),
            if (_allDepartments.isEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chưa có danh mục bộ môn nào từ hệ thống.',
                    key: ValueKey('f06-dept-catalog-empty'),
                    style: TextStyle(color: F06Ui.secondary, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('f06-dept-empty-retry'),
                    onPressed: _load,
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: const Text('Tải lại'),
                  ),
                ],
              )
            else ...[
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Chọn bộ môn phụ trách',
                      style: TextStyle(
                        color: F06Ui.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (_draftIds.isNotEmpty)
                    TextButton(
                      key: const ValueKey('f06-dept-make-shared'),
                      onPressed: _saving ? null : _clearSelectionToShared,
                      child: const Text(
                        'Đặt dùng chung',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ),
              if (_draftIds.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Text(
                    'Đang chọn: Môn học dùng chung (không giới hạn bộ môn).',
                    key: ValueKey('f06-dept-draft-shared'),
                    style: TextStyle(color: F06Ui.secondary, fontSize: 12),
                  ),
                ),
              for (final dept in _allDepartments)
                CheckboxListTile(
                  key: ValueKey('f06-dept-checkbox-${dept.id}'),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _draftIds.contains(dept.id),
                  onChanged: _saving
                      ? null
                      : (checked) =>
                            _toggleDepartment(dept.id, checked ?? false),
                  title: Text(
                    '${dept.code} — ${dept.name}',
                    style: const TextStyle(
                      color: F06Ui.ink,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    '${dept.lecturerCount} giảng viên · ${dept.courseCount} môn học',
                    style: const TextStyle(
                      color: F06Ui.secondary,
                      fontSize: 11,
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              const Text(
                'Lưu bộ môn sẽ thay thế toàn bộ danh sách bộ môn của môn học và không tự động thay đổi giảng viên của các lớp đã phân công trước đó.',
                style: TextStyle(color: F06Ui.secondary, fontSize: 11),
              ),
              if (_saveError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _saveError!,
                  key: const ValueKey('f06-dept-save-error'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('f06-dept-save'),
                  onPressed: (_saving || !_hasChanges) ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: F06Ui.navy,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Lưu bộ môn phụ trách',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
