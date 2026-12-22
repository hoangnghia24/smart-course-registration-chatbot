import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../../core/widgets/shared_app_header.dart';
import '../../auth/f01_auth_scope.dart';
import '../../auth/data/f01_auth_gateway.dart';
import '../data/grade_entry_repository.dart';
import 'grade_entry_controller.dart';
import 'lecturer_section_grade_view.dart';

const _blue = Color(0xFF0D47A1);
const _muted = Color(0xFF68788D);

class LecturerGradeSectionsScreen extends StatefulWidget {
  const LecturerGradeSectionsScreen({super.key, required this.repository});
  final GradeEntryRepository repository;

  @override
  State<LecturerGradeSectionsScreen> createState() =>
      _LecturerGradeSectionsScreenState();
}

class _LecturerGradeSectionsScreenState
    extends State<LecturerGradeSectionsScreen> {
  List<CourseSectionDto>? sections;
  String? error;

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
      final result = await widget.repository.mySections();
      if (mounted) setState(() => sections = result);
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) => DashboardScaffold(
    header: SharedAppHeader.academic(
      sectionTitle: 'GIẢNG VIÊN · DANH SÁCH SINH VIÊN',
      identityLine: 'Giảng viên đang đăng nhập',
      onLeading: () => Navigator.of(context).maybePop(),
    ),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Title(
          'Lớp học phần phụ trách',
          'Chọn lớp để xem danh sách sinh viên và nhập điểm',
        ),
        if (sections == null && error == null)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: CircularProgressIndicator(),
            ),
          )
        else if (error != null)
          _Message(error!, onRetry: _load)
        else if (sections!.isEmpty)
          const _Message('Chưa có lớp học phần được phân công.')
        else
          for (final section in sections!)
            _Card(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  section.courseName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${section.sectionCode} · ${section.termName} ${section.academicYear}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    settings: AppScreen.teachingRoster.settings,
                    builder: (_) => F01RoleGuard(
                      allowedRoles: const {F01Role.lecturer},
                      child: LecturerRosterScreen(
                        repository: widget.repository,
                        section: section,
                      ),
                    ),
                  ),
                ),
              ),
            ),
      ],
    ),
  );
}

class LecturerRosterScreen extends StatefulWidget {
  const LecturerRosterScreen({
    super.key,
    required this.repository,
    required this.section,
  });
  final GradeEntryRepository repository;
  final CourseSectionDto section;

  @override
  State<LecturerRosterScreen> createState() => _LecturerRosterScreenState();
}

class _LecturerRosterScreenState extends State<LecturerRosterScreen> {
  late final GradeEntryController controller;
  String query = '';
  bool _showGrades = false;

  @override
  void initState() {
    super.initState();
    controller = GradeEntryController(widget.repository, widget.section)
      ..load();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final filtered = controller.students
          .where(
            (student) =>
                student.studentCode.toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                (student.studentName ?? '').toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                student.schoolEmail.toLowerCase().contains(
                  query.toLowerCase(),
                ),
          )
          .toList();
      return DashboardScaffold(
        header: SharedAppHeader.academic(
          sectionTitle: 'GIẢNG VIÊN · DANH SÁCH SINH VIÊN',
          identityLine: 'Giảng viên đang đăng nhập',
          onLeading: () => Navigator.of(context).maybePop(),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Title('Sinh viên trong lớp', ''),
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'LỚP HỌC PHẦN ĐANG XEM',
                    style: TextStyle(fontSize: 10, color: _muted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.section.courseName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${widget.section.sectionCode} · ${widget.section.credits} tín chỉ',
                    style: const TextStyle(color: _muted),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Sĩ số đăng ký: ${controller.students.length}/${widget.section.capacity} SV',
                    style: const TextStyle(
                      color: _blue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Card(
              child: ExpansionTile(
                key: const ValueKey('lecturer-grade-expand'),
                tilePadding: EdgeInsets.zero,
                title: const Text('Bảng điểm lớp'),
                subtitle: const Text('Xem điểm đã nhập và trạng thái công bố'),
                onExpansionChanged: (expanded) =>
                    setState(() => _showGrades = expanded),
                children: [
                  if (_showGrades)
                    LecturerSectionGradeView(
                      repository: widget.repository,
                      sectionId: widget.section.id,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (!controller.supportsF19Api)
              const _Message(
                'Backend chưa cung cấp kiểm tra file và trạng thái hạn F19. Tải mẫu Excel vẫn khả dụng; cập nhật điểm đang tạm khóa.',
              ),
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Danh sách sinh viên',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${controller.students.length} đang đăng ký',
                    style: const TextStyle(color: _muted),
                  ),
                  const SizedBox(height: 12),
                  _Action(
                    'Tải danh sách sinh viên (Excel)',
                    Icons.download_outlined,
                    controller.busy == null ? controller.download : null,
                  ),
                  const SizedBox(height: 8),
                  _Action(
                    'Tải bảng điểm Excel lên',
                    Icons.upload_file_outlined,
                    controller.busy == null && controller.canUploadNow
                        ? () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              settings: AppScreen.gradeUpload.settings,
                              builder: (_) =>
                                  GradeUploadScreen(controller: controller),
                            ),
                          )
                        : null,
                  ),
                  if (controller.window != null &&
                      !controller.canUploadNow) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: controller.busy == null
                          ? () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                settings: AppScreen.gradeUpload.settings,
                                builder: (_) =>
                                    GradeUploadScreen(controller: controller),
                              ),
                            )
                          : null,
                      child: const Text('Xem trạng thái thời hạn nhập điểm'),
                    ),
                  ],
                ],
              ),
            ),
            if (controller.busy != null) _Busy(controller.busy!),
            if (controller.error != null)
              _Message(controller.error!, onRetry: controller.load),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Tìm theo họ tên hoặc MSSV...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => query = value),
            ),
            const SizedBox(height: 12),
            if (controller.busy == null &&
                controller.students.isEmpty &&
                controller.error == null)
              const _Message('Lớp chưa có sinh viên đăng ký.')
            else if (filtered.isEmpty && controller.students.isNotEmpty)
              const _Message('Không tìm thấy sinh viên phù hợp.')
            else
              for (final student in filtered)
                _Card(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFEAF1FC),
                      child: Icon(Icons.person, color: _blue),
                    ),
                    title: Text(
                      (student.studentName ?? '').trim().isNotEmpty
                          ? student.studentName!
                          : student.schoolEmail,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'MSSV: ${student.studentCode} · ${student.schoolEmail}',
                    ),
                    trailing: const Text(
                      'Đã ĐK',
                      style: TextStyle(color: Color(0xFF2A7A4B)),
                    ),
                  ),
                ),
          ],
        ),
      );
    },
  );
}

class GradeUploadScreen extends StatelessWidget {
  const GradeUploadScreen({super.key, required this.controller});
  final GradeEntryController controller;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final window = controller.window;
      return DashboardScaffold(
        hasUnsavedChanges: () =>
            controller.selectedFile != null && controller.updatedCount == null,
        onDiscard: controller.discardSelection,
        draftChanges: controller,
        blockLeaving: controller.busy != null,
        header: SharedAppHeader.academic(
          sectionTitle: 'GIẢNG VIÊN · CẬP NHẬT ĐIỂM',
          identityLine: 'Giảng viên đang đăng nhập',
          onLeading: () => Navigator.of(context).maybePop(),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Title(
              controller.canUploadNow
                  ? 'Cập nhật điểm từ Excel'
                  : 'Quản lý nhập điểm',
              '${controller.section.courseName} · ${controller.section.sectionCode}',
            ),
            if (!controller.supportsF19Api)
              const _Message(
                'Backend chưa cung cấp kiểm tra file, trạng thái hạn và mở lại điểm F19.',
              )
            else if (window == null)
              _Message(
                'Chưa tải được thời hạn.',
                onRetry: controller.refreshWindow,
              )
            else
              _WindowPanel(controller: controller),
            if (controller.busy != null) _Busy(controller.busy!),
            if (controller.error != null)
              _Message(controller.error!, onRetry: controller.refreshWindow),
            if (controller.updatedCount != null || controller.canUploadNow) ...[
              if (controller.updatedCount case final count?)
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: 48,
                        color: Color(0xFF2A7A4B),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Cập nhật điểm thành công',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Sinh viên được cập nhật: $count',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      _Action(
                        'Tải file Excel khác lên',
                        Icons.upload_file,
                        controller.busy == null && controller.canUploadNow
                            ? controller.selectFile
                            : null,
                      ),
                    ],
                  ),
                )
              else ...[
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        controller.selectedFile == null
                            ? 'CHỌN FILE ĐIỂM'
                            : 'FILE ĐÃ CHỌN',
                        style: const TextStyle(fontSize: 11, color: _muted),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        controller.selectedFile?.name ??
                            'Chọn file Excel đã nhập điểm',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Text(
                        'Định dạng hỗ trợ: .xlsx',
                        style: TextStyle(color: _muted),
                      ),
                      const SizedBox(height: 12),
                      _Action(
                        controller.selectedFile == null
                            ? 'Chọn tệp Excel'
                            : 'Chọn file khác',
                        Icons.attach_file,
                        controller.busy == null ? controller.selectFile : null,
                      ),
                    ],
                  ),
                ),
                if (controller.selectedFile != null &&
                    controller.preview == null) ...[
                  const SizedBox(height: 12),
                  _Action(
                    'Kiểm tra dữ liệu',
                    Icons.fact_check_outlined,
                    controller.busy == null ? controller.validate : null,
                  ),
                ],
                if (controller.preview case final preview?) ...[
                  const SizedBox(height: 12),
                  _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          preview.isValid
                              ? 'File hợp lệ · Xem trước điểm'
                              : 'File có lỗi cần điều chỉnh',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: preview.isValid
                                ? const Color(0xFF2A7A4B)
                                : const Color(0xFFB42318),
                          ),
                        ),
                        Text(
                          'Tổng ${preview.totalStudents} sinh viên · ${preview.validRows} dòng hợp lệ · ${preview.errorRows} lỗi',
                        ),
                        if (preview.errors.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          for (final issue in preview.errors)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                '${issue.rowNumber == null ? '' : 'Dòng ${issue.rowNumber} · '}'
                                '${issue.studentCode ?? ''} · ${issue.message}',
                                style: const TextStyle(
                                  color: Color(0xFFB42318),
                                ),
                              ),
                            ),
                        ],
                        if (preview.rows.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('MSSV')),
                                DataColumn(label: Text('Họ tên')),
                                DataColumn(label: Text('Quá trình')),
                                DataColumn(label: Text('Cuối kỳ')),
                                DataColumn(label: Text('Tổng kết')),
                              ],
                              rows: [
                                for (final row in preview.rows)
                                  DataRow(
                                    cells: [
                                      DataCell(Text(row.studentCode)),
                                      DataCell(Text(row.studentName)),
                                      DataCell(
                                        Text('${row.processScore ?? ''}'),
                                      ),
                                      DataCell(
                                        Text('${row.finalExamScore ?? ''}'),
                                      ),
                                      DataCell(Text('${row.totalScore ?? ''}')),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        if (preview.isValid)
                          _Action(
                            'Xác nhận cập nhật điểm',
                            Icons.check,
                            controller.busy == null ? controller.confirm : null,
                          )
                        else
                          _Action(
                            'Chọn file Excel đã chỉnh sửa',
                            Icons.upload_file,
                            controller.busy == null
                                ? controller.selectFile
                                : null,
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ],
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Quay lại danh sách sinh viên'),
            ),
          ],
        ),
      );
    },
  );
}

class _WindowPanel extends StatelessWidget {
  const _WindowPanel({required this.controller});
  final GradeEntryController controller;

  @override
  Widget build(BuildContext context) {
    final window = controller.window!;
    final state = window.state;
    final label = controller.extensionActivatedLocally && window.canExtend
        ? 'Đã kích hoạt gia hạn · đang làm mới trạng thái'
        : !controller.canUploadNow &&
              (state == 'open' || state == 'extension' || state == 'reopened')
        ? 'Đã hết hạn · đang làm mới trạng thái'
        : switch (state) {
            'open' => 'Đang trong hạn',
            'extension' => 'Đang gia hạn',
            'expired' => 'Đã quá hạn',
            'reopened' => 'Được Admin mở lại',
            'upcoming' => 'Chưa đến hạn',
            'unconfigured' => 'Chưa thiết lập thời hạn',
            _ => 'Đã hết hạn gia hạn · Liên hệ Admin',
          };
    final date = window.extensionEndAt ?? window.endAt;
    final rawRemaining = date?.difference(
      controller.estimatedServerNow ?? window.serverNow,
    );
    final remaining = rawRemaining == null
        ? null
        : rawRemaining.isNegative
        ? Duration.zero
        : rawRemaining;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: controller.canUploadNow
                  ? const Color(0xFF2A7A4B)
                  : const Color(0xFFB42318),
            ),
          ),
          if (window.endAt != null)
            Text(
              'Hạn ban đầu: ${_date(window.endAt!)}',
              style: const TextStyle(color: _muted),
            ),
          if (state == 'extension' && remaining != null)
            Text(
              'Còn ${remaining.inDays} ngày ${remaining.inHours % 24} giờ · đến ${_date(window.extensionEndAt!)}',
            ),
          if (state == 'reopened' && window.reopenEndAt != null)
            Text('Mở lại đến ${_date(window.reopenEndAt!)}'),
          if (controller.extensionActivatedLocally && window.canExtend) ...[
            const SizedBox(height: 12),
            const Text(
              'Đã kích hoạt gia hạn. Tải lại trạng thái để nhập điểm.',
            ),
            TextButton(
              onPressed: controller.busy == null
                  ? controller.refreshWindow
                  : null,
              child: const Text('Tải lại trạng thái'),
            ),
          ],
          if (window.canExtend && !controller.extensionActivatedLocally) ...[
            const SizedBox(height: 12),
            const Text('Mỗi lớp chỉ có một lượt gia hạn tự động 3 ngày.'),
            const SizedBox(height: 8),
            _Action(
              'Gia hạn tự động 3 ngày',
              Icons.schedule,
              controller.canRequestExtension ? controller.extend : null,
            ),
          ],
          if (!window.canUpload &&
              !window.canExtend &&
              !controller.extensionActivatedLocally)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Quyền cập nhật điểm đang bị khóa trên hệ thống.'),
            ),
        ],
      ),
    );
  }
}

String _date(DateTime utc) {
  final time = utc.toUtc().add(const Duration(hours: 7));
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(time.day)}/${two(time.month)}/${time.year} · ${two(time.hour)}:${two(time.minute)}';
}

class _Title extends StatelessWidget {
  const _Title(this.title, this.subtitle);
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            color: Color(0xFF173B69),
          ),
        ),
        if (subtitle.isNotEmpty)
          Text(subtitle, style: const TextStyle(fontSize: 12, color: _muted)),
      ],
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    child: Padding(padding: const EdgeInsets.all(15), child: child),
  );
}

class _Action extends StatelessWidget {
  const _Action(this.label, this.icon, this.onPressed);
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
    ),
    icon: Icon(icon, size: 18),
    label: Text(label),
  );
}

class _Busy extends StatelessWidget {
  const _Busy(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 12),
        Text(label),
      ],
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.label, {this.onRetry});
  final String label;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => _Card(
    child: Column(
      children: [
        Text(label, textAlign: TextAlign.center),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('Thử lại')),
      ],
    ),
  );
}
