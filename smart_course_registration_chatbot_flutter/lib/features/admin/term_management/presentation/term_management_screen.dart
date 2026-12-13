import 'package:flutter/material.dart';
import '../../../auth/data/f01_auth_gateway.dart';
import '../../../auth/f01_auth_scope.dart';
import '../data/term_management_repository.dart';
import '../domain/admin_academic_term.dart';
import 'term_detail_screen.dart';
import 'term_error_message.dart';
import 'term_form_screen.dart';
import 'term_ui.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/navigation/app_screen.dart';

class TermManagementScreen extends StatefulWidget {
  const TermManagementScreen({super.key, required this.repository});
  final TermManagementRepository repository;
  @override
  State<TermManagementScreen> createState() => _TermManagementScreenState();
}

class _TermManagementScreenState extends State<TermManagementScreen> {
  final _search = TextEditingController();
  List<AdminAcademicTerm> _terms = const [];
  String _year = '', _status = '', _query = '';
  String? _error;
  bool _loading = true;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _request++;
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final terms = await widget.repository.getTerms();
      if (!mounted || request != _request) return;
      setState(() {
        _terms = terms;
        if (_year.isNotEmpty &&
            !terms.any((term) => term.academicYear == _year)) {
          _year = '';
        }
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

  List<AdminAcademicTerm> get _visible => _terms
      .where((term) {
        final query = _query.toLowerCase();
        return (query.isEmpty ||
                term.termName.toLowerCase().contains(query) ||
                term.academicYear.toLowerCase().contains(query)) &&
            (_year.isEmpty || term.academicYear == _year) &&
            (_status.isEmpty || term.status == _status);
      })
      .toList(growable: false);

  Future<void> _openForm([int? id]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings:
            (id == null ? AppScreen.termCreate : AppScreen.termEdit).settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: TermFormScreen(repository: widget.repository, termId: id),
        ),
      ),
    );
    if (changed == true && mounted) await _load();
  }

  Future<void> _openDetail(int id) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings: AppScreen.termDetail.settings,
        builder: (_) => F01RoleGuard(
          allowedRoles: const {F01Role.admin},
          child: TermDetailScreen(repository: widget.repository, termId: id),
        ),
      ),
    );
    if (changed == true && mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final years = _terms.map((e) => e.academicYear).toSet().toList();
    final visible = _visible;
    return AppScaffold(
      backgroundColor: TermUi.background,
      body: SafeArea(
        child: Column(
          children: [
            TermUi.header(
              context,
              'Danh mục học kỳ',
              menu: true,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Quản lý học kỳ',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: TermUi.ink,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6EFFD),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_terms.length} học kỳ',
                            style: const TextStyle(
                              fontSize: 10,
                              color: TermUi.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'Theo dõi và thiết lập các học kỳ đào tạo',
                      style: TextStyle(fontSize: 11, color: TermUi.secondary),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      key: const ValueKey('f10-search'),
                      controller: _search,
                      onChanged: (value) =>
                          setState(() => _query = value.trim()),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Tìm tên học kỳ, năm học...',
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
                          borderSide: const BorderSide(color: TermUi.outline),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _dropdown('Năm học', _year, [
                            '',
                            ...years,
                          ], (value) => setState(() => _year = value)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _dropdown('Trạng thái', _status, const [
                            '',
                            'PLANNED',
                            'ACTIVE',
                            'CLOSED',
                            'COMPLETED',
                          ], (value) => setState(() => _status = value)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Danh sách học kỳ',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: TermUi.ink,
                            ),
                          ),
                        ),
                        const Text(
                          'Mới nhất trước',
                          style: TextStyle(
                            fontSize: 10,
                            color: TermUi.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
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
                              onPressed: _load,
                              child: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      )
                    else if (_terms.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text('Chưa có học kỳ nào.'),
                        ),
                      )
                    else if (visible.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text('Không tìm thấy học kỳ phù hợp.'),
                        ),
                      )
                    else
                      for (final term in visible) ...[
                        _card(term),
                        const SizedBox(height: 11),
                      ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: TermUi.outline)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey('f10-add'),
                  onPressed: () => _openForm(),
                  style: FilledButton.styleFrom(
                    backgroundColor: TermUi.navy,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Thêm học kỳ'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown(
    String label,
    String value,
    List<String> choices,
    ValueChanged<String> onChange,
  ) => DropdownButtonFormField<String>(
    initialValue: choices.contains(value) ? value : '',
    isExpanded: true,
    decoration: InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
    ),
    items: choices
        .map(
          (choice) => DropdownMenuItem(
            value: choice,
            child: Text(
              choice.isEmpty
                  ? '$label: Tất cả'
                  : label == 'Trạng thái'
                  ? TermUi.status(choice)
                  : choice,
              style: const TextStyle(fontSize: 11),
            ),
          ),
        )
        .toList(),
    onChanged: (choice) => onChange(choice ?? ''),
  );

  Widget _card(AdminAcademicTerm term) => TermUi.accentCard(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                term.termName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: TermUi.ink,
                ),
              ),
            ),
            TermUi.statusPill(term.status),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          'Năm học ${term.academicYear}',
          style: const TextStyle(fontSize: 11, color: TermUi.secondary),
        ),
        const SizedBox(height: 12),
        Text(
          '${TermTime.date(term.startAt)} – ${TermTime.date(term.endAt)}',
          style: const TextStyle(fontSize: 12, color: TermUi.ink),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: Text(
                'Giới hạn: ${TermUi.credits(term.maxCreditsPerTerm)} tín chỉ',
                style: const TextStyle(fontSize: 11, color: TermUi.secondary),
              ),
            ),
            Text(
              [
                    term.phase1StartAt,
                    term.phase1EndAt,
                    term.phase2StartAt,
                    term.phase2EndAt,
                  ].every((d) => d != null)
                  ? '2 đợt giảng dạy'
                  : 'Chưa thiết lập đợt',
              style: const TextStyle(fontSize: 10, color: TermUi.secondary),
            ),
          ],
        ),
        const Divider(height: 20),
        Row(
          children: [
            Flexible(
              child: TextButton(
                onPressed: term.id == null ? null : () => _openDetail(term.id!),
                child: const Text('Xem chi tiết'),
              ),
            ),
            const Spacer(),
            Flexible(
              child: TextButton(
                onPressed: term.id == null ? null : () => _openForm(term.id!),
                child: const Text('Chỉnh sửa ›'),
              ),
            ),
          ],
        ),
      ],
    ),
    accent: TermUi.statusAccent(term.status),
  );
}
