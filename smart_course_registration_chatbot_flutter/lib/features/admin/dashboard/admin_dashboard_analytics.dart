import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../auth/data/f01_auth_gateway.dart';
import 'admin_dashboard_charts.dart';
import 'admin_dashboard_model.dart';
import 'admin_dashboard_repository.dart';

class AdminAnalyticsDashboard extends StatefulWidget {
  const AdminAnalyticsDashboard({
    super.key,
    required this.user,
    required this.repository,
    this.onSignOut,
  });

  final F01User? user;
  final AdminDashboardRepository? repository;
  final VoidCallback? onSignOut;

  @override
  State<AdminAnalyticsDashboard> createState() =>
      _AdminAnalyticsDashboardState();
}

class _AdminAnalyticsDashboardState extends State<AdminAnalyticsDashboard> {
  List<AdminDashboardTerm> _terms = const [];
  AdminDashboardSummary? _summary;
  int? _selectedTermId;
  int _request = 0;
  bool _loading = false;
  bool _loaded = false;
  bool _error = false;
  String? _errorMessage;

  bool get _allowed => widget.user?.role == F01Role.admin;

  AdminDashboardTerm? get _selectedTerm {
    for (final term in _terms) {
      if (term.id == _selectedTermId) return term;
    }
    return null;
  }

  bool _sameRepository(
    AdminDashboardRepository? previous,
    AdminDashboardRepository? current,
  ) =>
      identical(previous, current) ||
      (previous is ServerpodAdminDashboardRepository &&
          current is ServerpodAdminDashboardRepository &&
          previous.sharesClientWith(current));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_load());
    });
  }

  @override
  void didUpdateWidget(covariant AdminAnalyticsDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user?.accountId != widget.user?.accountId ||
        oldWidget.user?.role != widget.user?.role ||
        !_sameRepository(oldWidget.repository, widget.repository)) {
      ++_request;
      _terms = const [];
      _summary = null;
      _selectedTermId = null;
      _loaded = false;
      _error = false;
      _errorMessage = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_load());
      });
    }
  }

  Future<void> _load() async {
    final source = widget.repository;
    if (!_allowed || source == null) return;
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = false;
      _errorMessage = null;
    });
    try {
      final terms = await source.getTerms();
      if (!mounted || request != _request) return;
      final previous = _selectedTermId;
      final availableIds = terms.map((term) => term.id).toSet();
      final active = terms.where((term) => term.status == 'ACTIVE').toList();
      final selected = previous != null && availableIds.contains(previous)
          ? previous
          : active.length == 1
          ? active.single.id
          : terms.length == 1
          ? terms.single.id
          : null;
      final summary = await source.getSummary(termId: selected);
      if (!mounted || request != _request) return;
      setState(() {
        _terms = terms;
        _selectedTermId = selected;
        _summary = summary;
        _loaded = true;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = true;
        _errorMessage = _failureMessage(error);
        _loading = false;
      });
    }
  }

  Future<void> _selectTerm(int? id) async {
    final source = widget.repository;
    if (!_allowed || source == null || id == _selectedTermId) return;
    final request = ++_request;
    setState(() {
      _selectedTermId = id;
      _summary = null;
      _loading = true;
      _error = false;
      _errorMessage = null;
    });
    try {
      final summary = await source.getSummary(termId: id);
      if (!mounted || request != _request) return;
      setState(() {
        _summary = summary;
        _loading = false;
        _loaded = true;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = true;
        _errorMessage = _failureMessage(error);
        _loading = false;
      });
    }
  }

  String _failureMessage(Object error) {
    final code = error.toString().toUpperCase();
    if (code.contains('AUTH_REQUIRED') || code.contains('UNAUTHENTICATED')) {
      return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
    }
    if (code.contains('FORBIDDEN') || code.contains('ACCOUNT_INACTIVE')) {
      return 'Tài khoản không có quyền xem Dashboard Admin.';
    }
    return 'Không tải được dữ liệu Dashboard.';
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final canRead = _allowed && widget.repository != null;
    return DashboardScaffold(
      header: DashboardHeader(
        role: 'Quản trị viên',
        name: user?.displayName ?? 'Chưa đăng nhập',
        subtitle: user == null ? '' : 'Tài khoản #${user.accountId}',
        avatarIcon: Icons.admin_panel_settings_outlined,
        onSignOut: widget.onSignOut,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tổng quan hệ thống',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('admin-dashboard-refresh'),
                tooltip: 'Làm mới dữ liệu',
                onPressed: canRead && !_loading ? _load : null,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _termCard(canRead),
          const SizedBox(height: 16),
          _statistics(),
          const SizedBox(height: 16),
          _sectionCard(),
          const SizedBox(height: 16),
          _registrationCard(),
          const SizedBox(height: 16),
          _occupancyCard(),
          const SizedBox(height: 16),
          _registrationWindowCard(),
        ],
      ),
    );
  }

  Widget _panel(String title, Widget child, {Key? key}) => SizedBox(
    width: double.infinity,
    child: Card(
      key: key,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    ),
  );

  Widget _message(String message, {VoidCallback? retry}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(message, style: const TextStyle(color: AppColors.mutedText)),
      if (retry != null)
        TextButton(onPressed: retry, child: const Text('Thử lại')),
    ],
  );

  Widget _termCard(bool canRead) => _panel(
    'Học kỳ',
    !canRead
        ? _message(
            !_allowed
                ? 'Chưa có phiên Admin được xác thực.'
                : 'Chưa kết nối dữ liệu Dashboard.',
          )
        : _loading && !_loaded
        ? const LinearProgressIndicator()
        : _error
        ? _message(
            _errorMessage ?? 'Không tải được dữ liệu Dashboard.',
            retry: _load,
          )
        : !_loaded || _terms.isEmpty
        ? _message('Chưa có học kỳ để hiển thị.')
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KeyedSubtree(
                key: ValueKey('selected-term-$_selectedTermId'),
                child: DropdownButtonFormField<int>(
                  key: const ValueKey('admin-term-selector'),
                  initialValue: _selectedTermId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Chọn học kỳ',
                  ),
                  items: [
                    for (final term in _terms)
                      DropdownMenuItem(
                        value: term.id,
                        child: Text(
                          term.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _selectTerm,
                ),
              ),
              if (_selectedTermId == null) ...[
                const SizedBox(height: 8),
                _message('Hãy chọn học kỳ để xem số liệu lớp học phần.'),
              ],
              if (_loading) ...[
                const SizedBox(height: 10),
                const LinearProgressIndicator(),
              ],
            ],
          ),
    key: const ValueKey('admin-term-card'),
  );

  Widget _statistics() {
    final summary = !_loading && !_error ? _summary : null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final width = constraints.maxWidth >= 320 && scale < 1.7
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _stat(
              'Sinh viên',
              summary?.studentCount,
              Icons.school_outlined,
              width,
            ),
            _stat(
              'Giảng viên',
              summary?.lecturerCount,
              Icons.co_present_outlined,
              width,
            ),
            _stat(
              'Môn học',
              summary?.courseCount,
              Icons.menu_book_outlined,
              width,
            ),
            _stat(
              'Chương trình đào tạo',
              summary?.curriculumCount,
              Icons.account_tree_outlined,
              width,
            ),
          ],
        );
      },
    );
  }

  Widget _stat(String label, int? value, IconData icon, double width) =>
      SizedBox(
        width: width,
        child: Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: AppColors.primary, size: 24),
                const SizedBox(height: 12),
                Text(
                  value?.toString() ?? '—',
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  value == null ? 'Chờ dữ liệu Backend' : 'Toàn hệ thống',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _sectionCard() {
    final counts = !_loading && !_error
        ? _summary?.sectionCountsByStatus
        : null;
    return _panel(
      'Tình trạng lớp học phần',
      _selectedTermId == null
          ? _message('Chọn học kỳ để xem tình trạng lớp.')
          : counts == null
          ? _message(
              _error
                  ? 'Không tải được số lớp theo trạng thái.'
                  : 'Đang tải số lớp theo trạng thái.',
            )
          : Column(
              children: [
                SectionStatusDonut(
                  counts: counts,
                  total: _summary?.totalSectionCount,
                ),
                if (_summary?.totalSectionCount == 0) ...[
                  const SizedBox(height: 10),
                  _message('Học kỳ này chưa có lớp học phần.'),
                ],
              ],
            ),
      key: const ValueKey('admin-section-card'),
    );
  }

  Widget _registrationCard() {
    final summary = !_loading && !_error ? _summary : null;
    final ratio = summary?.fillRatio;
    return _panel(
      'Tình hình đăng ký học phần',
      _selectedTermId == null
          ? _message('Chọn học kỳ để xem tình hình đăng ký.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _metric(
                  'Lượt đăng ký chính thức',
                  summary?.officialEnrollmentCount,
                ),
                const SizedBox(height: 8),
                _metric('Tổng sức chứa', summary?.totalCapacity),
                const SizedBox(height: 8),
                Text(
                  ratio == null
                      ? summary?.totalCapacity == 0
                            ? 'Tỷ lệ lấp đầy: Chưa xác định (sức chứa bằng 0)'
                            : 'Tỷ lệ lấp đầy: Chưa có dữ liệu'
                      : 'Tỷ lệ lấp đầy: ${(ratio * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (ratio != null) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: ratio.clamp(0.0, 1.0)),
                ],
              ],
            ),
      key: const ValueKey('admin-registration-card'),
    );
  }

  Widget _metric(String label, int? value) => Row(
    children: [
      Expanded(
        child: Text(label, style: const TextStyle(color: AppColors.mutedText)),
      ),
      const SizedBox(width: 8),
      Text(
        value?.toString() ?? '—',
        style: const TextStyle(
          color: AppColors.text,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );

  Widget _occupancyCard() {
    final summary = !_loading && !_error ? _summary : null;
    final buckets = summary?.occupancyBuckets;
    final maximum = buckets == null || buckets.isEmpty
        ? 0
        : buckets.values.reduce((a, b) => a > b ? a : b);
    return _panel(
      'Phân bố sĩ số lớp học phần',
      _selectedTermId == null
          ? _message('Chọn học kỳ để xem phân bố sĩ số.')
          : buckets == null
          ? _message(
              _error
                  ? 'Không tải được phân bố sĩ số theo học kỳ.'
                  : 'Đang tải phân bố sĩ số theo học kỳ.',
            )
          : summary?.totalSectionCount == 0 || buckets.isEmpty
          ? _message('Chưa có lớp học phần để phân tích sĩ số.')
          : Column(
              children: [
                for (final entry in buckets.entries) ...[
                  Row(
                    children: [
                      Expanded(child: Text(entry.key)),
                      Text('${entry.value} lớp'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(
                    value: maximum == 0 ? 0 : entry.value / maximum,
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
      key: const ValueKey('admin-occupancy-card'),
    );
  }

  Widget _registrationWindowCard() {
    final term = _selectedTerm;
    final status = !_loading && !_error ? _summary?.registrationStatus : null;
    return _panel(
      'Đợt đăng ký học phần',
      term == null
          ? _message('Chọn học kỳ để xem đợt đăng ký.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  term.label,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  status == null
                      ? 'Trạng thái: Chờ Backend xác định theo giờ máy chủ'
                      : 'Trạng thái: ${_registrationStatusLabel(status)}',
                  style: const TextStyle(color: AppColors.mutedText),
                ),
                const SizedBox(height: 8),
                Text(
                  'Đợt 1 · Năm 3+: ${_schoolTime(term.round1SeniorStartAt)}',
                ),
                Text(
                  'Đợt 1 · Năm 1–2: ${_schoolTime(term.round1JuniorStartAt)}',
                ),
                Text('Đợt 1 · Kết thúc: ${_schoolTime(term.round1EndAt)}'),
                Text(
                  'Đợt 2 · Năm 3+: ${_schoolTime(term.round2SeniorStartAt)}',
                ),
                Text(
                  'Đợt 2 · Năm 1–2: ${_schoolTime(term.round2JuniorStartAt)}',
                ),
                Text('Đợt 2 · Kết thúc: ${_schoolTime(term.round2EndAt)}'),
              ],
            ),
      key: const ValueKey('admin-registration-window-card'),
    );
  }

  String _schoolTime(DateTime? value) {
    if (value == null) return 'Chưa cấu hình';
    // Display in HCMUTE's UTC+7 time zone without consulting the device clock.
    final time = value.toUtc().add(const Duration(hours: 7));
    String two(int number) => number.toString().padLeft(2, '0');
    return '${two(time.day)}/${two(time.month)}/${time.year} '
        '${two(time.hour)}:${two(time.minute)} (UTC+7)';
  }

  String _registrationStatusLabel(String status) => switch (status) {
    'OPEN' => 'Đang mở',
    'NOT_YET_OPEN' => 'Chưa mở',
    'ENDED' => 'Đã kết thúc',
    'NOT_CONFIGURED' => 'Chưa cấu hình',
    _ => status,
  };
}
