import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/shared_app_header.dart';
import 'admin_grade_sheet_tab.dart' show formatGradeScore;
import 'grade_entry_controller.dart';
import 'grade_entry_widgets.dart';
import 'grade_sheet_editor.dart';

/// Giảng viên nhập, sửa điểm ngay trên ứng dụng: lưu tạm nhiều lần, rồi lưu
/// chính thức để công bố và khóa điểm. Ngoài thời hạn hoặc đã khóa thì chỉ xem.
class GradeEditScreen extends StatefulWidget {
  const GradeEditScreen({super.key, required this.controller});
  final GradeEntryController controller;

  @override
  State<GradeEditScreen> createState() => _GradeEditScreenState();
}

class _GradeEditScreenState extends State<GradeEditScreen> {
  final _editor = GradeSheetEditor();
  final _search = TextEditingController();
  SectionGradeSheetDto? _shown;
  bool _missingOnly = false;
  String? _notice;

  GradeEntryController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_syncSheet);
    // Tải sau khung hình đầu vì bộ điều khiển dùng chung với màn hình trước.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.loadSheet();
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_syncSheet);
    _search.dispose();
    _editor.dispose();
    super.dispose();
  }

  void _syncSheet() {
    final sheet = _controller.sheet;
    if (sheet == null || identical(sheet, _shown)) return;
    _shown = sheet;
    _editor.load(sheet);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _notice = null);
    final saved = await _controller.saveDrafts(_editor.changes);
    if (saved && mounted) {
      setState(
        () => _notice =
            'Đã lưu tạm. Sinh viên chưa thấy điểm cho tới khi bạn lưu chính thức.',
      );
    }
  }

  Future<void> _lock() async {
    FocusScope.of(context).unfocus();
    final missing = _editor.incompleteCount;
    if (missing > 0) {
      setState(() {
        _missingOnly = true;
        _search.clear();
        _notice =
            'Còn $missing sinh viên chưa đủ điểm. '
            'Nhập đủ ba cột cho mọi sinh viên rồi mới lưu chính thức được.';
      });
      return;
    }
    final window = _controller.window;
    final lastChance =
        window?.state == 'extension' ||
        window?.state == 'reopened' ||
        window?.extensionEndAt != null;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lưu chính thức và khóa điểm?'),
        content: Text(
          'Điểm của ${_editor.rows.length} sinh viên sẽ được công bố ngay. '
          'Sau khi khóa, bạn không sửa được nữa. '
          '${lastChance ? 'Lớp đã dùng lượt gia hạn hoặc được mở lại, nên muốn '
                    'sửa tiếp phải nhờ Admin mở lại.' : 'Muốn sửa thì phải gia hạn, mỗi lớp chỉ một lần.'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Xem lại'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Khóa điểm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _notice = null);
    final locked = await _controller.lock(_editor.changes);
    if (locked && mounted) {
      setState(() {
        _missingOnly = false;
        _notice = 'Đã lưu chính thức và khóa điểm. Sinh viên đã xem được điểm.';
      });
    }
  }

  List<GradeRowEditor> _visibleRows() {
    final query = _search.text.trim().toLowerCase();
    return [
      for (final row in _editor.rows)
        if ((!_missingOnly || !row.isComplete) &&
            (query.isEmpty ||
                row.row.studentCode.toLowerCase().contains(query) ||
                (row.row.studentName ?? '').toLowerCase().contains(query)))
          row,
    ];
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final section = _controller.section;
      final canEdit = _controller.canEditNow;
      final loaded = _shown != null;
      return AppScaffold(
        backgroundColor: AppColors.background,
        hasUnsavedChanges: () => canEdit && _editor.isDirty,
        draftChanges: _editor,
        blockLeaving: _controller.busy != null && loaded,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SharedAppHeader.academic(
                sectionTitle: 'GIẢNG VIÊN · NHẬP VÀ SỬA ĐIỂM',
                identityLine: 'Giảng viên đang đăng nhập',
                onLeading: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: Listenable.merge([_search, _editor]),
                  builder: (context, _) => _list(section, canEdit, loaded),
                ),
              ),
              if (canEdit && loaded && _editor.rows.isNotEmpty) _actions(),
            ],
          ),
        ),
      );
    },
  );

  Widget _list(CourseSectionDto section, bool canEdit, bool loaded) {
    final rows = _visibleRows();
    final header = <Widget>[
      GradeEntryTitle(
        canEdit ? 'Nhập và sửa điểm' : 'Điểm của lớp',
        '${section.courseName} · ${section.sectionCode}',
      ),
      if (_controller.window != null) GradeWindowPanel(controller: _controller),
      if (_controller.busy case final busy?) GradeEntryBusy(busy),
      if (_controller.error case final error?)
        GradeEntryMessage(
          error,
          onRetry: loaded ? null : _controller.loadSheet,
        ),
      if (_notice case final notice?)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            notice,
            key: const ValueKey('grade-edit-notice'),
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      if (loaded && _editor.rows.isEmpty)
        const GradeEntryMessage('Lớp chưa có sinh viên đăng ký.')
      else if (loaded) ...[
        Text(
          _summary(),
          key: const ValueKey('grade-edit-summary'),
          style: const TextStyle(color: gradeEntryMuted),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('grade-edit-search'),
          controller: _search,
          decoration: const InputDecoration(
            hintText: 'Tìm theo họ tên hoặc MSSV...',
            prefixIcon: Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: FilterChip(
            key: const ValueKey('grade-edit-missing'),
            label: Text('Chưa đủ điểm (${_editor.incompleteCount})'),
            selected: _missingOnly,
            onSelected: (value) => setState(() => _missingOnly = value),
          ),
        ),
        const SizedBox(height: 4),
        if (rows.isEmpty)
          const GradeEntryMessage('Không có sinh viên phù hợp.'),
      ],
    ];
    return ListView.builder(
      key: const ValueKey('grade-edit-list'),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      itemCount: header.length + rows.length,
      itemBuilder: (context, index) => index < header.length
          ? header[index]
          : _GradeRowCard(
              key: ValueKey(rows[index - header.length].row.enrollmentId),
              editor: rows[index - header.length],
              enabled: canEdit && _controller.busy == null,
              editable: canEdit,
            ),
    );
  }

  String _summary() {
    final total = _editor.rows.length;
    final done = total - _editor.incompleteCount;
    final state = _controller.window?.isLocked == true
        ? 'điểm chính thức, sinh viên đã xem được'
        : _shown!.hasDraft
        ? 'đang lưu tạm, sinh viên chưa thấy phần đang lưu tạm'
        : 'chưa có phần lưu tạm';
    return 'Đủ điểm $done/$total sinh viên · $state';
  }

  Widget _actions() => ListenableBuilder(
    listenable: _editor,
    builder: (context, _) {
      final ready = _controller.busy == null && !_editor.hasErrors;
      return Material(
        color: Colors.white,
        elevation: 8,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              OutlinedButton(
                key: const ValueKey('grade-edit-save'),
                onPressed: ready && _editor.isDirty ? _save : null,
                child: const Text('Lưu tạm'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('grade-edit-lock'),
                  onPressed: ready ? _lock : null,
                  icon: const Icon(Icons.lock_outline_rounded, size: 18),
                  label: const FittedBox(
                    child: Text('Lưu chính thức (khóa điểm)'),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _GradeRowCard extends StatelessWidget {
  const _GradeRowCard({
    super.key,
    required this.editor,
    required this.enabled,
    required this.editable,
  });

  final GradeRowEditor editor;

  /// Đang gửi yêu cầu thì tạm khóa ô nhập.
  final bool enabled;

  /// Ngoài thời hạn hoặc đã khóa điểm thì chỉ hiện chữ.
  final bool editable;

  static const _ids = ['process', 'final', 'total'];
  static final _scoreFormat = FilteringTextInputFormatter.allow(
    RegExp(r'^\d{0,2}([.,]\d{0,2})?'),
  );

  @override
  Widget build(BuildContext context) {
    final row = editor.row;
    final error = editable ? editor.error : null;
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: BorderSide(
          color: error != null
              ? gradeEntryRed
              : editable && editor.isDirty
              ? AppColors.primary
              : Colors.transparent,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              row.studentName ?? row.studentCode,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              'MSSV: ${row.studentCode}'
              '${editable && editor.isDirty ? ' · chưa lưu' : ''}',
              style: const TextStyle(color: gradeEntryMuted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: editable ? _input(i) : _value(i)),
                ],
              ],
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  error,
                  style: const TextStyle(color: gradeEntryRed, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _input(int i) => Semantics(
    identifier: 'grade-${_ids[i]}-${editor.row.studentCode}',
    child: TextField(
      key: ValueKey('grade-${_ids[i]}-${editor.row.studentCode}'),
      controller: editor.fields[i],
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [_scoreFormat],
      textInputAction: TextInputAction.next,
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        labelText: GradeRowEditor.labels[i],
        labelStyle: const TextStyle(fontSize: 13),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        isDense: true,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  Widget _value(int i) => Column(
    children: [
      Text(
        GradeRowEditor.labels[i],
        style: const TextStyle(color: gradeEntryMuted, fontSize: 12),
      ),
      const SizedBox(height: 4),
      Text(
        formatGradeScore(parseGrade(editor.fields[i].text)),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ],
  );
}
