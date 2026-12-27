import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../auth/f01_auth_scope.dart';
import '../data/grade_entry_repository.dart';
import 'grade_error_text.dart';

const _blue = Color(0xFF0D47A1);
const _muted = Color(0xFF68788D);

/// Read-only F21 view. All scores and states come directly from the server.
class AdminGradeSheetTab extends StatefulWidget {
  const AdminGradeSheetTab({super.key, required this.repository});

  final GradeEntryRepository repository;

  @override
  State<AdminGradeSheetTab> createState() => _AdminGradeSheetTabState();
}

class _AdminGradeSheetTabState extends State<AdminGradeSheetTab> {
  List<AcademicTerm>? _terms;
  List<CourseSectionDto>? _sections;
  SectionGradeSheetDto? _sheet;
  int? _termId;
  int? _sectionId;
  String _sectionQuery = '';
  String _studentQuery = '';
  String? _error;
  bool _loadingSheet = false;
  int _request = 0;
  bool _initialized = false;
  String? _principal;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = F01AuthScope.maybeOf(context);
    final principal = scope == null
        ? 'standalone'
        : '${scope.authenticatedUser?.accountId}:${scope.currentRole}';
    if (!_initialized || principal != _principal) {
      _initialized = true;
      _principal = principal;
      _reset();
      _loadTerms();
    }
  }

  @override
  void didUpdateWidget(AdminGradeSheetTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository)) {
      _reset();
      _loadTerms();
    }
  }

  void _reset() {
    _request++;
    _terms = null;
    _sections = null;
    _sheet = null;
    _termId = null;
    _sectionId = null;
    _sectionQuery = '';
    _studentQuery = '';
    _error = null;
    _loadingSheet = false;
  }

  Future<void> _fail(Object error, int request) async {
    if (!mounted || request != _request) return;
    final handled =
        await F01AuthScope.maybeOf(context)?.handleSessionError(error) ?? false;
    if (!mounted || request != _request) return;
    setState(() {
      _sheet = null;
      _loadingSheet = false;
      _error = handled ? 'Phiên đăng nhập đã kết thúc.' : gradeErrorText(error);
    });
  }

  Future<void> _loadTerms() async {
    final request = ++_request;
    setState(() {
      _terms = null;
      _sections = null;
      _sheet = null;
      _error = null;
    });
    try {
      final terms = await widget.repository.gradeTerms();
      if (!mounted || request != _request) return;
      setState(() => _terms = terms.where((term) => term.id != null).toList());
    } catch (error) {
      await _fail(error, request);
    }
  }

  Future<void> _selectTerm(int? termId) async {
    final request = ++_request;
    setState(() {
      _termId = termId;
      _sectionId = null;
      _sections = null;
      _sheet = null;
      _sectionQuery = '';
      _studentQuery = '';
      _error = null;
      _loadingSheet = false;
    });
    if (termId == null) return;
    try {
      final sections = await widget.repository.gradeSections(termId);
      if (!mounted || request != _request) return;
      setState(() => _sections = sections);
    } catch (error) {
      await _fail(error, request);
    }
  }

  void _selectSection(int? sectionId) {
    ++_request;
    setState(() {
      _sectionId = sectionId;
      _sheet = null;
      _studentQuery = '';
      _error = null;
      _loadingSheet = false;
    });
  }

  Future<void> _loadSheet() async {
    final sectionId = _sectionId;
    if (sectionId == null) return;
    final request = ++_request;
    setState(() {
      _sheet = null;
      _error = null;
      _loadingSheet = true;
    });
    try {
      final sheet = await widget.repository.sectionGrades(sectionId);
      if (!mounted || request != _request || _sectionId != sectionId) {
        return;
      }
      if (sheet.sectionId != sectionId) {
        throw StateError('Backend trả bảng điểm không đúng lớp đã chọn.');
      }
      setState(() {
        _sheet = sheet;
        _loadingSheet = false;
      });
    } catch (error) {
      await _fail(error, request);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _sectionQuery.trim().toLowerCase();
    final matching = (_sections ?? <CourseSectionDto>[])
        .where(
          (section) =>
              section.sectionCode.toLowerCase().contains(query) ||
              section.courseCode.toLowerCase().contains(query) ||
              section.courseName.toLowerCase().contains(query),
        )
        .toList();
    final selected = _sections?.where((s) => s.id == _sectionId).firstOrNull;
    final studentQuery = _studentQuery.trim().toLowerCase();
    final rows =
        _sheet?.rows
            .where(
              (row) =>
                  row.studentCode.toLowerCase().contains(studentQuery) ||
                  (row.studentName ?? '').toLowerCase().contains(studentQuery),
            )
            .toList() ??
        <SectionGradeRowDto>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Bảng điểm lớp',
          style: TextStyle(
            fontSize: 23,
            color: _blue,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          key: ValueKey('grade-term-$_principal'),
          initialValue: _termId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Học kỳ',
            border: OutlineInputBorder(),
          ),
          hint: Text(_terms == null ? 'Đang tải học kỳ...' : 'Chọn học kỳ'),
          items: [
            for (final term in _terms ?? <AcademicTerm>[])
              DropdownMenuItem(
                value: term.id!,
                child: Text(
                  '${term.termName} · ${term.academicYear}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: _terms == null ? null : _selectTerm,
        ),
        if (_terms != null && _terms!.isEmpty)
          const _Message('Chưa có học kỳ.', null),
        if (_termId != null) ...[
          const SizedBox(height: 12),
          TextField(
            key: ValueKey('grade-section-query-$_termId'),
            onChanged: (value) {
              ++_request;
              setState(() {
                _sectionQuery = value;
                _sectionId = null;
                _sheet = null;
                _error = null;
                _loadingSheet = false;
              });
            },
            decoration: const InputDecoration(
              labelText: 'Tìm mã/tên học phần hoặc mã lớp',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            key: ValueKey('grade-section-$_termId-$_sectionQuery'),
            initialValue: matching.any((s) => s.id == _sectionId)
                ? _sectionId
                : null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Lớp học phần',
              border: OutlineInputBorder(),
            ),
            hint: Text(_sections == null ? 'Đang tải lớp...' : 'Chọn lớp'),
            items: [
              for (final section in matching)
                DropdownMenuItem(
                  value: section.id,
                  child: Text(
                    '${section.sectionCode} · ${section.courseCode} · ${section.courseName}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: _sections == null ? null : _selectSection,
          ),
          if (_sections != null && matching.isEmpty)
            _Message(
              _sections!.isEmpty
                  ? 'Học kỳ chưa có lớp học phần.'
                  : 'Không tìm thấy lớp phù hợp.',
              null,
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _sectionId == null || _loadingSheet ? null : _loadSheet,
            icon: const Icon(Icons.table_chart_outlined),
            label: const Text('Xem bảng điểm'),
          ),
        ],
        if ((_terms == null && _error == null) ||
            (_termId != null && _sections == null && _error == null) ||
            _loadingSheet)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_error != null)
          _Message(
            _error!,
            _termId == null
                ? _loadTerms
                : _sections == null
                ? () => _selectTerm(_termId)
                : _loadSheet,
          ),
        if (_sheet != null && selected != null) ...[
          const SizedBox(height: 20),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_sheet!.courseName} (${_sheet!.courseCode})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _blue,
                    ),
                  ),
                  Text('Mã lớp: ${_sheet!.sectionCode}'),
                  Text(
                    'Học kỳ: ${selected.termName} · ${selected.academicYear}',
                  ),
                  Text(
                    'Giảng viên: ${selected.lecturerName ?? selected.lecturerCode}',
                  ),
                  Text('Sĩ số: ${_sheet!.rows.length}'),
                  Text(
                    'Trạng thái lớp: ${gradeSheetStateLabel(_sheet!.gradeState)}',
                  ),
                  Text(
                    'Đã công bố: ${_sheet!.rows.where((r) => r.gradeStatus == 'PUBLISHED').length}/${_sheet!.rows.length}',
                    style: const TextStyle(color: _muted),
                  ),
                ],
              ),
            ),
          ),
          if (_sheet!.rows.isEmpty)
            const _Message('Lớp chưa có sinh viên ghi danh.', null)
          else ...[
            const SizedBox(height: 12),
            TextField(
              key: ValueKey('grade-student-query-${_sheet!.sectionId}'),
              onChanged: (value) => setState(() => _studentQuery = value),
              decoration: const InputDecoration(
                labelText: 'Tìm MSSV hoặc họ tên',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            if (rows.isEmpty)
              const _Message('Không tìm thấy sinh viên phù hợp.', null),
            if (rows.isNotEmpty)
              LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('MSSV')),
                        DataColumn(label: Text('Họ tên')),
                        DataColumn(label: Text('Quá trình')),
                        DataColumn(label: Text('Cuối kỳ')),
                        DataColumn(label: Text('Tổng kết')),
                        DataColumn(label: Text('Trạng thái điểm')),
                        DataColumn(label: Text('Kết quả')),
                      ],
                      rows: [
                        for (final row in rows)
                          DataRow(
                            cells: [
                              DataCell(Text(row.studentCode)),
                              DataCell(Text(row.studentName ?? '—')),
                              DataCell(
                                Text(formatGradeScore(row.processScore)),
                              ),
                              DataCell(
                                Text(formatGradeScore(row.finalExamScore)),
                              ),
                              DataCell(Text(formatGradeScore(row.score))),
                              DataCell(
                                Text(gradeRowStatusLabel(row.gradeStatus)),
                              ),
                              DataCell(
                                Text(gradeResultStatusLabel(row.resultStatus)),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ],
    );
  }
}

String formatGradeScore(double? score) =>
    score == null ? '—' : score.toString();

String gradeSheetStateLabel(String state) => switch (state) {
  'NO_STUDENTS' => 'Chưa có sinh viên',
  'NOT_ENTERED' => 'Chưa nhập điểm',
  'DRAFT' => 'Đang lưu tạm, chưa công bố',
  'PARTIAL' => 'Đã nhập một phần',
  'PUBLISHED' => 'Đã công bố',
  _ => state,
};

String gradeRowStatusLabel(String state) => switch (state) {
  'NOT_ENTERED' => 'Chưa nhập',
  'DRAFT' => 'Lưu tạm',
  'FINALIZED' => 'Đã chốt',
  'PUBLISHED' => 'Đã công bố',
  _ => state,
};

String gradeResultStatusLabel(String state) => switch (state) {
  'PENDING' => 'Chưa có kết quả',
  'PASSED' => 'Đạt',
  'FAILED' => 'Không đạt',
  _ => state,
};

class _Message extends StatelessWidget {
  const _Message(this.message, this.retry);
  final String message;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(message),
          if (retry != null)
            TextButton(onPressed: retry, child: const Text('Thử lại')),
        ],
      ),
    ),
  );
}
