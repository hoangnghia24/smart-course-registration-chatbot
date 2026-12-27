import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/dashboard_widgets.dart';
import '../../../../core/widgets/shared_app_header.dart';
import '../data/audit_log_repository.dart';

class AdminAuditLogScreen extends StatefulWidget {
  const AdminAuditLogScreen({super.key, required this.repository});

  final AuditLogRepository repository;

  @override
  State<AdminAuditLogScreen> createState() => _AdminAuditLogScreenState();
}

class _AdminAuditLogScreenState extends State<AdminAuditLogScreen> {
  final _actionController = TextEditingController();
  final _actorController = TextEditingController();
  DateTime? _fromDay;
  DateTime? _toDay;
  int _pageSize = 20;
  AuditLogQuery _query = const AuditLogQuery();
  AuditLogPage? _result;
  Object? _error;
  String? _filterError;
  bool _loading = true;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load(_query);
  }

  @override
  void didUpdateWidget(AdminAuditLogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository)) _load(_query);
  }

  @override
  void dispose() {
    _requestId++;
    _actionController.dispose();
    _actorController.dispose();
    super.dispose();
  }

  Future<void> _load(AuditLogQuery query) async {
    final request = ++_requestId;
    setState(() {
      _query = query;
      _loading = true;
      _result = null;
      _error = null;
    });
    try {
      final result = await widget.repository.getLogs(query);
      if (!mounted || request != _requestId) return;
      setState(() {
        _result = result;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _requestId) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _applyFilters() {
    final rawActor = _actorController.text.trim();
    final actor = rawActor.isEmpty ? null : int.tryParse(rawActor);
    if (rawActor.isNotEmpty && (actor == null || actor <= 0)) {
      setState(() => _filterError = 'Mã tài khoản phải là số nguyên dương.');
      return;
    }
    if (_fromDay != null && _toDay != null && _fromDay!.isAfter(_toDay!)) {
      setState(() => _filterError = 'Ngày bắt đầu phải trước ngày kết thúc.');
      return;
    }
    setState(() => _filterError = null);
    final action = _actionController.text.trim().toUpperCase();
    _load(
      AuditLogQuery(
        action: action.isEmpty ? null : action,
        actorAccountId: actor,
        from: _fromDay,
        to: _toDay == null
            ? null
            : DateTime(
                _toDay!.year,
                _toDay!.month,
                _toDay!.day + 1,
              ).subtract(const Duration(microseconds: 1)),
        pageSize: _pageSize,
      ),
    );
  }

  Future<void> _chooseDate({required bool from}) async {
    final isVi = Localizations.localeOf(context).languageCode == 'vi';
    final selected = await showDatePicker(
      context: context,
      initialDate: (from ? _fromDay : _toDay) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      cancelText: isVi ? 'Hủy' : null,
      confirmText: isVi ? 'Xác nhận' : null,
    );
    if (!mounted || selected == null) return;
    setState(() {
      if (from) {
        _fromDay = selected;
      } else {
        _toDay = selected;
      }
    });
  }

  @override
  Widget build(BuildContext context) => DashboardScaffold(
    header: SharedAppHeader.academic(
      sectionTitle: 'QUẢN TRỊ · NHẬT KÝ QUẢN TRỊ',
      identityLine: 'Quản trị hệ thống · Admin',
      onLeading: () => Navigator.of(context).maybePop(),
    ),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Nhật ký quản trị',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        const Text('Lịch sử thao tác hệ thống · chỉ xem'),
        const SizedBox(height: 16),
        _filters(),
        const SizedBox(height: 16),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(key: ValueKey('audit-loading')),
            ),
          )
        else if (_error != null)
          _message(
            'Không tải được nhật ký quản trị.',
            key: 'audit-error',
            onRetry: () => _load(_query),
          )
        else if (_result!.items.isEmpty)
          _message('Không có nhật ký phù hợp.', key: 'audit-empty')
        else ...[
          Text(
            'Tổng ${_result!.total} nhật ký',
            key: const ValueKey('audit-total'),
          ),
          const SizedBox(height: 8),
          for (final entry in _result!.items) _entryCard(entry),
        ],
        if (!_loading && _error == null && _result != null) _pagination(),
      ],
    ),
  );

  Widget _filters() => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Bộ lọc', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 250,
                child: TextField(
                  key: const ValueKey('audit-action'),
                  controller: _actionController,
                  decoration: const InputDecoration(
                    labelText: 'Mã hành động',
                    hintText: 'VD: REGISTRATION_CANCELLED',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                width: 180,
                child: TextField(
                  key: const ValueKey('audit-actor'),
                  controller: _actorController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Mã tài khoản thực hiện',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              _dateField(
                'Từ ngày',
                _fromDay,
                'audit-from',
                () => _chooseDate(from: true),
                () => setState(() => _fromDay = null),
              ),
              _dateField(
                'Đến ngày',
                _toDay,
                'audit-to',
                () => _chooseDate(from: false),
                () => setState(() => _toDay = null),
              ),
              SizedBox(
                width: 140,
                child: DropdownButtonFormField<int>(
                  key: const ValueKey('audit-page-size'),
                  initialValue: _pageSize,
                  decoration: const InputDecoration(
                    labelText: 'Dòng mỗi trang',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: const [10, 20, 50, 100]
                      .map(
                        (size) => DropdownMenuItem(
                          value: size,
                          child: Text('$size'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _pageSize = value);
                  },
                ),
              ),
            ],
          ),
          if (_filterError != null) ...[
            const SizedBox(height: 8),
            Text(
              _filterError!,
              key: const ValueKey('audit-filter-error'),
              style: const TextStyle(color: Colors.red),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const ValueKey('audit-apply'),
            onPressed: _applyFilters,
            icon: const Icon(Icons.filter_alt_outlined),
            label: const Text('Áp dụng bộ lọc'),
          ),
        ],
      ),
    ),
  );

  Widget _dateField(
    String label,
    DateTime? day,
    String key,
    VoidCallback onPick,
    VoidCallback onClear,
  ) => SizedBox(
    width: 170,
    child: OutlinedButton(
      key: ValueKey(key),
      onPressed: onPick,
      child: Row(
        children: [
          Expanded(child: Text(day == null ? label : _date(day))),
          if (day != null)
            IconButton(
              key: ValueKey('$key-clear'),
              onPressed: onClear,
              icon: const Icon(Icons.close, size: 16),
              tooltip: 'Xóa $label',
            ),
        ],
      ),
    ),
  );

  Widget _entryCard(AuditLogEntry entry) => Card(
    key: ValueKey('audit-row-${entry.id}'),
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      onTap: () => _showDetail(entry),
      title: Text(
        _actionLabel(entry.action),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_dateTime(entry.createdAt)),
          Text('Người thực hiện: ${entry.actorLabel}'),
          Text('Đối tượng: ${entry.targetLabel}'),
          Text(
            'Chi tiết: ${_detail(entry.details)}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
    ),
  );

  void _showDetail(AuditLogEntry entry) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Nhật ký #${entry.id}'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Thời gian: ${_dateTime(entry.createdAt)}'),
            Text('Hành động: ${_actionLabel(entry.action)}'),
            Text('Mã hành động: ${entry.action}'),
            Text('Người thực hiện: ${entry.actorLabel}'),
            Text('Mã tài khoản: ${entry.actorAccountId}'),
            if (entry.actorEmail.isNotEmpty) Text('Email: ${entry.actorEmail}'),
            Text('Vai trò: ${entry.actorRole.name}'),
            Text('Đối tượng: ${entry.targetLabel}'),
            if (entry.targetAccountId != null)
              Text('Mã tài khoản đích: ${entry.targetAccountId}'),
            const SizedBox(height: 12),
            const Text(
              'Nội dung nhật ký:',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(_detail(entry.details)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Đóng'),
        ),
      ],
    ),
  );

  Widget _pagination() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Wrap(
      key: const ValueKey('audit-pagination'),
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        OutlinedButton(
          key: const ValueKey('audit-prev'),
          onPressed: _result!.page > 1
              ? () => _load(_query.withPage(_result!.page - 1))
              : null,
          child: const Text('Trước'),
        ),
        Text('Trang ${_result!.page}/${_result!.pageCount}'),
        OutlinedButton(
          key: const ValueKey('audit-next'),
          onPressed: _result!.page < _result!.pageCount
              ? () => _load(_query.withPage(_result!.page + 1))
              : null,
          child: const Text('Tiếp'),
        ),
      ],
    ),
  );

  Widget _message(
    String message, {
    required String key,
    VoidCallback? onRetry,
  }) => Card(
    key: ValueKey(key),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(message),
          if (onRetry != null)
            TextButton.icon(
              key: const ValueKey('audit-retry'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
        ],
      ),
    ),
  );

  String _detail(String? value) => value == null || value.trim().isEmpty
      ? 'Không có chi tiết'
      : value.trim();

  String _actionLabel(String action) => switch (action.trim().toUpperCase()) {
    'SECTION_OPENED' => 'Mở lớp học phần',
    'SECTION_CLOSED' => 'Đóng lớp học phần',
    'SECTION_CANCELLED' => 'Hủy lớp học phần',
    'SECTION_CREATED' => 'Tạo lớp học phần',
    'SECTION_UPDATED' => 'Cập nhật lớp học phần',
    'REGISTRATION_CREATED' => 'Đăng ký học phần',
    'REGISTRATION_CANCELLED' => 'Hủy đăng ký học phần',
    'REGISTRATION_SWITCHED' => 'Chuyển nhóm học phần',
    'GRADE_IMPORTED' => 'Nhập điểm từ Excel',
    'GRADE_SUBMITTED' => 'Nộp bảng điểm',
    'GRADE_PUBLISHED' => 'Công bố điểm',
    'GRADE_LOCKED' => 'Lưu chính thức và khóa điểm',
    'GRADE_WINDOW_UPDATED' => 'Cập nhật hạn nhập điểm',
    'GRADE_REOPEN_APPROVED' => 'Duyệt mở lại hạn nhập điểm',
    'GRADE_REOPEN_REJECTED' => 'Từ chối mở lại hạn nhập điểm',
    'AUTO_ASSIGNMENT_EXECUTED' => 'Phân lớp tự động',
    'TERM_CREATED' => 'Tạo học kỳ',
    'TERM_UPDATED' => 'Cập nhật học kỳ',
    'COURSE_CREATED' => 'Tạo môn học',
    'COURSE_UPDATED' => 'Cập nhật môn học',
    'COURSE_DEACTIVATED' => 'Tạm ẩn môn học',
    _ => action,
  };

  String _date(DateTime value) =>
      '${_two(value.day)}/${_two(value.month)}/${value.year}';

  String _dateTime(DateTime value) {
    final local = value.toLocal();
    return '${_date(local)} ${_two(local.hour)}:${_two(local.minute)}';
  }

  String _two(int value) => value.toString().padLeft(2, '0');
}
