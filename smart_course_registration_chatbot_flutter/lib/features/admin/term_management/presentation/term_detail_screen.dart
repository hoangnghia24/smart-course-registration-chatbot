import 'package:flutter/material.dart';
import '../../../auth/data/f01_auth_gateway.dart';
import '../../../auth/f01_auth_scope.dart';
import '../data/term_management_repository.dart';
import '../domain/admin_academic_term.dart';
import 'term_error_message.dart';
import 'term_form_screen.dart';
import 'term_ui.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/navigation/app_screen.dart';

class TermDetailScreen extends StatefulWidget {
  const TermDetailScreen({
    super.key,
    required this.repository,
    required this.termId,
  });
  final TermManagementRepository repository;
  final int termId;
  @override
  State<TermDetailScreen> createState() => _TermDetailScreenState();
}

class _TermDetailScreenState extends State<TermDetailScreen> {
  AdminAcademicTerm? _term;
  String? _error;
  bool _loading = true, _changed = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _request++;
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final term = await widget.repository.getTermDetails(widget.termId);
      if (!mounted || request != _request) return;
      setState(() {
        _term = term;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = termErrorMessage(error);
        _loading = false;
      });
    }
  }

  Future<void> _edit() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings: AppScreen.termEdit.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: TermFormScreen(
            repository: widget.repository,
            termId: widget.termId,
          ),
        ),
      ),
    );
    if (changed == true && mounted) {
      _changed = true;
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final term = _term;
    return AppScaffold(
      leaveResult: () => _changed,
      backgroundColor: TermUi.background,
      body: SafeArea(
        child: Column(
          children: [
            TermUi.header(context, 'Chi tiết học kỳ'),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (_loading)
                      const Center(child: CircularProgressIndicator())
                    else if (_error != null)
                      Center(
                        child: Column(
                          children: [
                            Text(
                              _changed
                                  ? 'Đã lưu thay đổi nhưng không tải lại được chi tiết. $_error'
                                  : _error!,
                            ),
                            TextButton(
                              onPressed: _load,
                              child: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      )
                    else if (term != null) ...[
                      TermUi.accentCard(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    term.termName,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                TermUi.statusPill(term.status),
                              ],
                            ),
                            Text(
                              'Năm học ${term.academicYear}',
                              style: const TextStyle(
                                color: TermUi.secondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _row('Ngày bắt đầu', TermTime.date(term.startAt)),
                            _row('Ngày kết thúc', TermTime.date(term.endAt)),
                            _row(
                              'Tín chỉ tối đa',
                              '${TermUi.credits(term.maxCreditsPerTerm)} tín chỉ',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _heading(
                        'Kế hoạch giảng dạy',
                        'Hai đợt trong cùng một học kỳ',
                      ),
                      const SizedBox(height: 12),
                      _phase('Đợt 1', term.phase1StartAt, term.phase1EndAt),
                      const SizedBox(height: 9),
                      _phase('Đợt 2', term.phase2StartAt, term.phase2EndAt),
                      const SizedBox(height: 22),
                      _heading('Mốc đăng ký học phần', null),
                      const SizedBox(height: 12),
                      TermUi.card(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Đợt đăng ký 1'),
                            _window(
                              'Năm 3 trở lên',
                              term.round1SeniorStartAt,
                              term.round1EndAt,
                            ),
                            _window(
                              'Năm 1–2',
                              term.round1JuniorStartAt,
                              term.round1EndAt,
                            ),
                            const Divider(height: 22),
                            const Text('Đợt đăng ký 2'),
                            _window(
                              'Năm 3 trở lên',
                              term.round2SeniorStartAt,
                              term.round2EndAt,
                            ),
                            _window(
                              'Năm 1–2',
                              term.round2JuniorStartAt,
                              term.round2EndAt,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6EFFD),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Lưu ý\nLớp học phần được phân theo đợt 1 hoặc đợt 2.',
                          style: TextStyle(fontSize: 11, color: TermUi.navy),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (term != null && !_loading && _error == null)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                color: Colors.white,
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _edit,
                    style: FilledButton.styleFrom(
                      backgroundColor: TermUi.navy,
                    ),
                    child: const Text('Chỉnh sửa học kỳ'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: TermUi.secondary, fontSize: 11),
              ),
            ),
            Text(
              value,
              style: const TextStyle(color: TermUi.ink, fontSize: 12),
            ),
          ],
        ),
      ),
      const Divider(height: 13, color: TermUi.outline),
    ],
  );

  Widget _window(String title, DateTime? start, DateTime? end) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFE6EFFD),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.calendar_month_outlined,
          size: 17,
          color: TermUi.navy,
        ),
      ),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: TermUi.ink,
                fontSize: 12,
              ),
            ),
            Text(
              '${TermTime.dateTime(start)} – ${TermTime.dateTime(end)}',
              style: const TextStyle(color: TermUi.secondary, fontSize: 12),
            ),
          ],
        ),
      ),
    ],
  );
  Widget _heading(String title, String? subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: TermUi.ink,
        ),
      ),
      if (subtitle != null)
        Text(
          subtitle,
          style: const TextStyle(fontSize: 11, color: TermUi.secondary),
        ),
    ],
  );
  Widget _phase(String name, DateTime? start, DateTime? end) => TermUi.card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE6EFFD),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            name,
            style: const TextStyle(
              fontSize: 10,
              color: TermUi.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          start == null || end == null
              ? 'Chưa cấu hình'
              : '${TermTime.date(start)} – ${TermTime.date(end)}',
          style: const TextStyle(fontSize: 13, color: TermUi.ink),
        ),
      ],
    ),
  );
}
