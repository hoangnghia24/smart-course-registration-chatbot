import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../../core/widgets/shared_app_header.dart';
import '../../auth/f01_auth_scope.dart';
import '../../auth/data/f01_auth_gateway.dart';
import '../data/grade_entry_repository.dart';
import '../data/grade_entry_view_models.dart';
import 'admin_grade_sheet_tab.dart';
import 'grade_error_text.dart';

const _muted = Color(0xFF68788D);
const _blue = Color(0xFF0D47A1);

class AdminGradeSectionsScreen extends StatefulWidget {
  const AdminGradeSectionsScreen({super.key, required this.repository});
  final GradeEntryRepository repository;

  @override
  State<AdminGradeSectionsScreen> createState() =>
      _AdminGradeSectionsScreenState();
}

class _AdminGradeSectionsScreenState extends State<AdminGradeSectionsScreen> {
  int _tab = 0;
  List<CourseSectionDto>? sections;
  Map<int, GradeWindowStatus> statuses = {};
  String? error;
  String query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      sections = null;
      error = null;
    });
    try {
      final loaded = await widget.repository.adminSections();
      final current = widget.repository.supportsF19Api
          ? (await Future.wait(
              loaded
                  .map((section) => section.termId)
                  .toSet()
                  .map(widget.repository.termStatuses),
            )).expand((items) => items)
          : const <GradeWindowStatus>[];
      if (mounted) {
        setState(() {
          sections = loaded;
          statuses = {for (final item in current) item.sectionId: item};
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = gradeErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = sections
        ?.where(
          (s) =>
              s.sectionCode.toLowerCase().contains(query.toLowerCase()) ||
              s.courseName.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    return DashboardScaffold(
      header: SharedAppHeader.academic(
        sectionTitle: 'QUẢN TRỊ · QUẢN LÝ HẠN NHẬP ĐIỂM',
        identityLine: 'Quản trị hệ thống · Admin',
        onLeading: () => Navigator.of(context).maybePop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Quản lý hạn nhập điểm')),
                ButtonSegment(value: 1, label: Text('Bảng điểm lớp')),
              ],
              selected: {_tab},
              onSelectionChanged: (value) => setState(() => _tab = value.first),
            ),
          ),
          const SizedBox(height: 16),
          if (_tab == 1)
            AdminGradeSheetTab(repository: widget.repository)
          else ...[
            const Text(
              'Quản lý hạn nhập điểm',
              style: TextStyle(
                fontSize: 23,
                color: _blue,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (!widget.repository.supportsF19Api)
              const _AdminMessage(
                'Backend chưa cung cấp trạng thái hạn, lịch sử và quyết định mở lại điểm F19.',
                null,
              ),
            TextField(
              onChanged: (value) => setState(() => query = value),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Tìm lớp học phần...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'DANH SÁCH LỚP HỌC PHẦN · ${visible?.length ?? 0} lớp',
              style: const TextStyle(color: _muted, fontSize: 11),
            ),
            if (sections == null && error == null)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (error != null)
              _AdminMessage(error!, _load)
            else if (visible!.isEmpty)
              const _AdminMessage('Không có lớp học phần phù hợp.', null)
            else
              for (final section in visible)
                Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          section.courseName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${section.sectionCode} · ${section.termName} ${section.academicYear}',
                          style: const TextStyle(color: _muted),
                        ),
                        Text(
                          widget.repository.supportsF19Api
                              ? _stateLabel(
                                  statuses[section.id]?.state ?? 'unconfigured',
                                )
                              : 'Trạng thái F19 chưa có API',
                          style: const TextStyle(
                            color: _blue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          section.gradeEntryEndAt == null
                              ? 'Chưa thiết lập thời hạn'
                              : 'Hạn ban đầu: ${_vn(section.gradeEntryEndAt!)}',
                        ),
                        TextButton.icon(
                          onPressed: () => Navigator.of(context)
                              .push(
                                MaterialPageRoute<void>(
                                  settings:
                                      AppScreen.gradeDeadlineDetail.settings,
                                  builder: (_) => F01RoleGuard(
                                    allowedRoles: const {F01Role.admin},
                                    child: AdminGradeDetailScreen(
                                      repository: widget.repository,
                                      section: section,
                                    ),
                                  ),
                                ),
                              )
                              .then((_) => _load()),
                          icon: const Icon(Icons.edit_calendar_outlined),
                          label: const Text('Thiết lập / điều chỉnh thời hạn'),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class AdminGradeDetailScreen extends StatefulWidget {
  const AdminGradeDetailScreen({
    super.key,
    required this.repository,
    required this.section,
  });
  final GradeEntryRepository repository;
  final CourseSectionDto section;

  @override
  State<AdminGradeDetailScreen> createState() => _AdminGradeDetailScreenState();
}

class _AdminGradeDetailScreenState extends State<AdminGradeDetailScreen> {
  GradeWindowStatus? status;
  List<GradeHistory> history = [];
  DateTime? start;
  DateTime? end;
  DateTime? reopenStart;
  DateTime? reopenEnd;
  final reason = TextEditingController();
  DateTime? _savedStart;
  DateTime? _savedEnd;
  bool _savedApprove = true;
  DateTime? _savedReopenStart;
  DateTime? _savedReopenEnd;
  String _savedReason = '';
  bool approve = true;
  bool busy = false;
  String? error;
  String? notice;

  /// Kết quả lưu quyết định, hiện ngay trên nút lưu vì đầu trang đã cuộn khuất.
  String? decisionError;
  String? decisionNotice;

  @override
  void initState() {
    super.initState();
    start = widget.section.gradeEntryStartAt;
    end = widget.section.gradeEntryEndAt;
    _savedStart = start;
    _savedEnd = end;
    _load();
  }

  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final loadedStatus = widget.repository.supportsF19Api
          ? await widget.repository.status(widget.section.id)
          : null;
      final loadedHistory = widget.repository.supportsF19Api
          ? await widget.repository.history(widget.section.id)
          : <GradeHistory>[];
      if (mounted) {
        setState(() {
          status = loadedStatus;
          history = loadedHistory;
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = gradeErrorText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// Hạn ban đầu không sửa được khi lớp đã gia hạn hoặc đã khóa điểm.
  bool get _windowFrozen =>
      busy ||
      (widget.repository.supportsF19Api && status == null) ||
      status?.extensionEndAt != null ||
      status?.isLocked == true;

  Future<DateTime?> _choose(DateTime? current) async {
    final today = (status?.serverNow ?? DateTime.now().toUtc()).toUtc().add(
      const Duration(hours: 7),
    );
    final vn = current?.toUtc().add(const Duration(hours: 7));
    if (!mounted) return null;
    final isVi = Localizations.localeOf(context).languageCode == 'vi';
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: DateTime(
        vn?.year ?? today.year,
        vn?.month ?? today.month,
        vn?.day ?? today.day,
      ),
      cancelText: isVi ? 'Hủy' : null,
      confirmText: isVi ? 'Xác nhận' : null,
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: vn?.hour ?? 8, minute: vn?.minute ?? 0),
      cancelText: isVi ? 'Hủy' : null,
      confirmText: isVi ? 'Xác nhận' : null,
    );
    if (time == null) return null;
    // Date/time entered by Admin is always Asia/Ho_Chi_Minh (UTC+07).
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      time.hour - 7,
      time.minute,
    );
  }

  Future<void> _saveWindow() async {
    if (start == null || end == null || !start!.isBefore(end!)) {
      setState(() => error = 'Chọn thời gian bắt đầu và kết thúc hợp lệ.');
      return;
    }
    await _act(
      () async {
        await widget.repository.setWindow(widget.section.id, start!, end!);
        _savedStart = start;
        _savedEnd = end;
      },
      'Đã lưu thời hạn nhập điểm.',
    );
  }

  Future<void> _decide() async {
    final decision = approve;
    final start = reopenStart;
    final end = reopenEnd;
    final input = reason.text;
    if (input.trim().isEmpty ||
        (decision && (start == null || end == null || !start.isBefore(end)))) {
      setState(() {
        decisionNotice = null;
        decisionError = 'Nhập lý do và khoảng mở lại hợp lệ.';
      });
      return;
    }
    await _act(
      () async {
        await widget.repository.decide(
          widget.section.id,
          decision,
          input.trim(),
          start,
          end,
        );
        if (!mounted) return;
        _savedApprove = decision;
        _savedReopenStart = start;
        _savedReopenEnd = end;
        _savedReason = input;
      },
      'Đã lưu quyết định của Admin.',
      besideDecision: true,
    );
  }

  Future<void> _act(
    Future<void> Function() action,
    String success, {
    bool besideDecision = false,
  }) async {
    setState(() {
      busy = true;
      error = null;
      notice = null;
      decisionError = null;
      decisionNotice = null;
    });
    try {
      await action();
      if (mounted) {
        setState(
          () => besideDecision ? decisionNotice = success : notice = success,
        );
      }
      await _load();
    } catch (e) {
      final message = gradeErrorText(e);
      if (mounted) {
        setState(
          () => besideDecision ? decisionError = message : error = message,
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => DashboardScaffold(
    hasUnsavedChanges: () =>
        start != _savedStart ||
        end != _savedEnd ||
        approve != _savedApprove ||
        reopenStart != _savedReopenStart ||
        reopenEnd != _savedReopenEnd ||
        reason.text != _savedReason,
    blockLeaving: busy,
    draftChanges: reason,
    header: SharedAppHeader.academic(
      sectionTitle: 'QUẢN TRỊ · THỜI HẠN NHẬP ĐIỂM',
      identityLine: 'Quản trị hệ thống · Admin',
      onLeading: () => Navigator.of(context).maybePop(),
    ),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Thiết lập thời hạn nhập điểm',
          style: const TextStyle(
            fontSize: 23,
            color: _blue,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          '${widget.section.courseName} · ${widget.section.sectionCode}',
          style: const TextStyle(color: _muted),
        ),
        const SizedBox(height: 12),
        if (busy) const Center(child: CircularProgressIndicator()),
        if (error != null) _AdminMessage(error!, _load),
        if (notice != null) _AdminMessage(notice!, null),
        if (!widget.repository.supportsF19Api)
          const _AdminMessage(
            'Backend chưa cung cấp trạng thái hạn, lịch sử và quyết định mở lại điểm F19. Chỉ có thể thiết lập hạn nhập điểm cơ bản.',
            null,
          ),
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'THỜI GIAN NHẬP ĐIỂM',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                _DateButton(
                  'Bắt đầu',
                  start,
                  _windowFrozen
                      ? null
                      : () async {
                          final picked = await _choose(start);
                          if (picked != null) setState(() => start = picked);
                        },
                ),
                _DateButton(
                  'Kết thúc',
                  end,
                  _windowFrozen
                      ? null
                      : () async {
                          final picked = await _choose(end);
                          if (picked != null) setState(() => end = picked);
                        },
                ),
                const Text(
                  'Trong thời gian này giảng viên tải file điểm một lần, sửa điểm '
                  'trên ứng dụng rồi lưu chính thức để khóa điểm.',
                  style: TextStyle(color: _muted),
                ),
                if (status?.isLocked == true)
                  const Text(
                    'Giảng viên đã khóa điểm. Muốn cho sửa tiếp, hãy mở lại ở phần bên dưới và ghi lý do.',
                    style: TextStyle(color: Color(0xFFB42318)),
                  )
                else if (status?.extensionEndAt != null)
                  const Text(
                    'Lớp đã sử dụng gia hạn. Quyết định mở lại ở phần bên dưới và ghi lý do.',
                    style: TextStyle(color: Color(0xFFB42318)),
                  ),
                FilledButton(
                  onPressed: _windowFrozen ? null : _saveWindow,
                  child: const Text('Lưu thời hạn nhập điểm'),
                ),
              ],
            ),
          ),
        ),
        if (status != null)
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'TÌNH TRẠNG HIỆN TẠI',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(_stateLabel(status!.state)),
                  Text(
                    'Gia hạn: ${status!.extensionEndAt == null ? 'chưa sử dụng' : 'đã sử dụng 1/1 lượt'}',
                  ),
                  if (status!.extensionEndAt != null)
                    Text('Kết thúc gia hạn: ${_vn(status!.extensionEndAt!)}'),
                  if (status!.fileUploadedAt case final uploadedAt?)
                    Text('Tải file điểm: ${_vn(uploadedAt)}'),
                  if (status!.lockedAt case final lockedAt?)
                    Text('Khóa điểm: ${_vn(lockedAt)}'),
                ],
              ),
            ),
          ),
        if (status?.state == 'locked' ||
            status?.state == 'awaitingAdmin' ||
            status?.state == 'reopenScheduled' ||
            status?.state == 'reopened')
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'QUYẾT ĐỊNH CỦA ADMIN',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  RadioGroup<bool>(
                    groupValue: approve,
                    onChanged: (value) =>
                        setState(() => approve = value ?? false),
                    child: const Column(
                      children: [
                        RadioListTile<bool>(
                          value: true,
                          title: Text('Cho phép cập nhật điểm trở lại'),
                        ),
                        RadioListTile<bool>(
                          value: false,
                          title: Text('Không cho phép cập nhật'),
                        ),
                      ],
                    ),
                  ),
                  if (approve) ...[
                    _DateButton('Từ ngày / giờ', reopenStart, () async {
                      final picked = await _choose(reopenStart);
                      if (picked != null) setState(() => reopenStart = picked);
                    }),
                    _DateButton('Đến ngày / giờ', reopenEnd, () async {
                      final picked = await _choose(reopenEnd);
                      if (picked != null) setState(() => reopenEnd = picked);
                    }),
                  ],
                  TextField(
                    controller: reason,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Lý do quyết định',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (decisionError ?? decisionNotice case final message?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        message,
                        style: TextStyle(
                          color: decisionError != null
                              ? const Color(0xFFB42318)
                              : AppColors.green,
                        ),
                      ),
                    ),
                  FilledButton(
                    onPressed: busy ? null : _decide,
                    child: const Text('Lưu quyết định của Admin'),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'LỊCH SỬ CẬP NHẬT VÀ GIA HẠN',
          style: TextStyle(fontWeight: FontWeight.w700, color: _blue),
        ),
        if (widget.repository.supportsF19Api && !busy && history.isEmpty)
          const _AdminMessage('Chưa có lịch sử.', null),
        for (final event in history)
          Card(
            color: Colors.white,
            child: ListTile(
              title: Text(_eventLabel(event.action)),
              subtitle: Text(
                '${event.actorName ?? 'Tài khoản hệ thống'} · ${_vn(event.createdAt)}\n${formatGradeHistoryDetails(event.details)}',
              ),
            ),
          ),
      ],
    ),
  );
}

class _DateButton extends StatelessWidget {
  const _DateButton(this.label, this.date, this.onTap);
  final String label;
  final DateTime? date;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: const Icon(Icons.calendar_today_outlined),
    label: Text('$label: ${date == null ? 'Chọn thời điểm' : _vn(date!)}'),
  );
}

class _AdminMessage extends StatelessWidget {
  const _AdminMessage(this.message, this.retry);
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

String _vn(DateTime utc) {
  final value = utc.toUtc().add(const Duration(hours: 7));
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(value.day)}/${two(value.month)}/${value.year} · ${two(value.hour)}:${two(value.minute)}';
}

final RegExp _isoTimestampPattern = RegExp(
  r'\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(?::\d{2}(?:\.\d+)?)?(?:Z|[+-]\d{2}:?\d{2})',
);

/// Chuẩn hóa các chuỗi thời gian ISO-8601 UTC trong mô tả lịch sử sang giờ Việt Nam.
/// Chỉ phục vụ hiển thị; không thay đổi dữ liệu UTC gửi Backend.
String formatGradeHistoryDetails(String? details) {
  if (details == null || details.isEmpty) return '';
  return details.replaceAllMapped(_isoTimestampPattern, (match) {
    final parsed = DateTime.tryParse(match.group(0)!);
    return parsed == null ? match.group(0)! : _vn(parsed);
  });
}

String _stateLabel(String state) => switch (state) {
  'open' => 'Đang trong hạn',
  'upcoming' => 'Chưa đến hạn',
  'expired' => 'Đã quá hạn · có thể gia hạn tự động',
  'extension' => 'Đang gia hạn',
  'reopened' => 'Được Admin mở lại',
  'reopenScheduled' => 'Đã lên lịch mở lại',
  'awaitingAdmin' => 'Đã hết hạn · chờ quyết định Admin',
  'locked' => 'Đã khóa điểm',
  'cancelled' => 'Lớp đã hủy',
  _ => 'Chưa thiết lập thời hạn',
};

String _eventLabel(String action) => switch (action) {
  'WINDOW_SET' => 'Thiết lập thời hạn',
  'EXTENSION_ACTIVATED' => 'Kích hoạt gia hạn tự động',
  'GRADES_UPLOADED' => 'Tải file điểm',
  'GRADES_SAVED' => 'Lưu tạm điểm',
  'GRADES_LOCKED' => 'Lưu chính thức và khóa điểm',
  'REOPEN_APPROVED' => 'Admin cho phép mở lại',
  'REOPEN_DENIED' => 'Admin không cho phép mở lại',
  _ => action,
};
