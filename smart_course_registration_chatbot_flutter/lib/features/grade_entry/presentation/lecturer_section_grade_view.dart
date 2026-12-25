import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../data/grade_entry_repository.dart';
import '../data/grade_entry_view_models.dart';
import 'admin_grade_sheet_tab.dart'
    show
        formatGradeScore,
        gradeResultStatusLabel,
        gradeRowStatusLabel,
        gradeSheetStateLabel;

/// Bảng điểm xem nhanh của lớp; dòng đang lưu tạm hiện điểm lưu tạm.
class LecturerSectionGradeView extends StatefulWidget {
  const LecturerSectionGradeView({
    super.key,
    required this.repository,
    required this.sectionId,
  });

  final GradeEntryRepository repository;
  final int sectionId;

  @override
  State<LecturerSectionGradeView> createState() =>
      _LecturerSectionGradeViewState();
}

class _LecturerSectionGradeViewState extends State<LecturerSectionGradeView> {
  SectionGradeSheetDto? _sheet;
  Object? _error;
  bool _loading = true;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(LecturerSectionGradeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sectionId != widget.sectionId ||
        !identical(oldWidget.repository, widget.repository)) {
      _load();
    }
  }

  @override
  void dispose() {
    _requestId++;
    super.dispose();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _sheet = null;
      _error = null;
    });
    try {
      final sheet = await widget.repository.sectionGrades(widget.sectionId);
      if (!mounted || requestId != _requestId) return;
      if (sheet.sectionId != widget.sectionId) {
        throw StateError('Bảng điểm trả về không đúng lớp đã chọn.');
      }
      setState(() {
        _sheet = sheet;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(
            key: ValueKey('lecturer-grade-loading'),
          ),
        ),
      );
    }
    if (_error != null) {
      return Padding(
        key: const ValueKey('lecturer-grade-error'),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Không tải được bảng điểm lớp.'),
            TextButton.icon(
              key: const ValueKey('lecturer-grade-retry'),
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }
    final sheet = _sheet!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trạng thái bảng điểm: ${gradeSheetStateLabel(sheet.gradeState)}',
            key: const ValueKey('lecturer-grade-state'),
          ),
          if (sheet.publishedAt != null)
            Text('Công bố gần nhất: ${_dateTime(sheet.publishedAt)}'),
          Text('Số sinh viên: ${sheet.rows.length}'),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const ValueKey('lecturer-grade-refresh'),
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Tải lại bảng điểm'),
            ),
          ),
          if (sheet.rows.isEmpty)
            const Text(
              'Lớp chưa có sinh viên trong bảng điểm.',
              key: ValueKey('lecturer-grade-empty'),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                    key: const ValueKey('lecturer-grade-table'),
                    columns: const [
                      DataColumn(label: Text('MSSV')),
                      DataColumn(label: Text('Họ tên')),
                      DataColumn(label: Text('Quá trình')),
                      DataColumn(label: Text('Cuối kỳ')),
                      DataColumn(label: Text('Tổng kết')),
                      DataColumn(label: Text('Điểm chữ')),
                      DataColumn(label: Text('Thang 4')),
                      DataColumn(label: Text('Trạng thái điểm')),
                      DataColumn(label: Text('Kết quả')),
                      DataColumn(label: Text('Nộp điểm')),
                      DataColumn(label: Text('Công bố')),
                    ],
                    rows: [
                      for (final row in sheet.rows)
                        DataRow(
                          key: ValueKey(
                            'lecturer-grade-row-${row.studentCode}',
                          ),
                          cells: [
                            DataCell(Text(row.studentCode)),
                            DataCell(Text(row.studentName ?? '—')),
                            for (final score in _workingScores(row))
                              DataCell(Text(formatGradeScore(score))),
                            DataCell(
                              Text(
                                row.hasDraft
                                    ? '—'
                                    : _textOrDash(row.letterGrade),
                              ),
                            ),
                            DataCell(
                              Text(
                                formatGradeScore(
                                  row.hasDraft ? null : row.gradePoint4,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                gradeRowStatusLabel(
                                  row.hasDraft ? 'DRAFT' : row.gradeStatus,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(gradeResultStatusLabel(row.resultStatus)),
                            ),
                            DataCell(Text(_dateTime(row.submittedAt))),
                            DataCell(Text(_dateTime(row.publishedAt))),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<double?> _workingScores(SectionGradeRowDto row) => row.hasDraft
      ? [row.draftProcessScore, row.draftFinalExamScore, row.draftScore]
      : [row.processScore, row.finalExamScore, row.score];

  String _textOrDash(String? value) =>
      value == null || value.trim().isEmpty ? '—' : value;

  String _dateTime(DateTime? value) {
    if (value == null) return '—';
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
  }
}
