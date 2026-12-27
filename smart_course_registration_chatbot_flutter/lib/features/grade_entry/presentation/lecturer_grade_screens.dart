import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../../core/widgets/shared_app_header.dart';
import '../../auth/f01_auth_scope.dart';
import '../../auth/data/f01_auth_gateway.dart';
import '../data/grade_entry_repository.dart';
import 'grade_edit_screen.dart';
import 'grade_entry_controller.dart';
import 'grade_entry_widgets.dart';
import 'grade_error_text.dart';
import 'lecturer_section_grade_view.dart';

const _blue = Color(0xFF0D47A1);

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
      if (mounted) setState(() => error = gradeErrorText(e));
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
        const GradeEntryTitle(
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
          GradeEntryMessage(error!, onRetry: _load)
        else if (sections!.isEmpty)
          const GradeEntryMessage('Chưa có lớp học phần được phân công.')
        else
          for (final section in sections!)
            GradeEntryCard(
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
  int _gradeRevision = 0;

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

  Future<void> _open(AppScreen screen, Widget child) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(settings: screen.settings, builder: (_) => child),
    );
    // Điểm có thể vừa được sửa: bảng điểm đang mở phải đọc lại.
    if (mounted) setState(() => _gradeRevision++);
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
            const GradeEntryTitle('Sinh viên trong lớp', ''),
            GradeEntryCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'LỚP HỌC PHẦN ĐANG XEM',
                    style: TextStyle(fontSize: 10, color: gradeEntryMuted),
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
                    style: const TextStyle(color: gradeEntryMuted),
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
            GradeEntryCard(
              child: ExpansionTile(
                key: const ValueKey('lecturer-grade-expand'),
                tilePadding: EdgeInsets.zero,
                title: const Text('Bảng điểm lớp'),
                subtitle: const Text('Xem nhanh điểm và trạng thái công bố'),
                onExpansionChanged: (expanded) =>
                    setState(() => _showGrades = expanded),
                children: [
                  if (_showGrades)
                    LecturerSectionGradeView(
                      key: ValueKey(_gradeRevision),
                      repository: widget.repository,
                      sectionId: widget.section.id,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (!controller.supportsF19Api)
              const GradeEntryMessage(
                'Backend chưa cung cấp kiểm tra file và trạng thái hạn F19. Tải mẫu Excel vẫn khả dụng; cập nhật điểm đang tạm khóa.',
              ),
            GradeEntryCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Danh sách sinh viên',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${controller.students.length} đang đăng ký',
                    style: const TextStyle(color: gradeEntryMuted),
                  ),
                  const SizedBox(height: 12),
                  GradeEntryAction(
                    'Tải danh sách sinh viên (Excel)',
                    Icons.download_outlined,
                    controller.busy == null ? controller.download : null,
                  ),
                  const SizedBox(height: 8),
                  GradeEntryAction(
                    'Tải bảng điểm Excel lên',
                    Icons.upload_file_outlined,
                    controller.busy == null && controller.canUploadNow
                        ? () => _open(
                            AppScreen.gradeUpload,
                            GradeUploadScreen(controller: controller),
                          )
                        : null,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    controller.window?.fileUploadedAt == null
                        ? 'Mỗi lớp chỉ được tải file điểm lên một lần.'
                        : 'Đã tải file lúc '
                              '${formatGradeDate(controller.window!.fileUploadedAt!)}. '
                              'Mỗi lớp chỉ được tải một lần, '
                              'hãy sửa điểm trên ứng dụng.',
                    key: const ValueKey('grade-upload-note'),
                    style: const TextStyle(
                      color: gradeEntryMuted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GradeEntryAction(
                    controller.canEditNow
                        ? 'Nhập và sửa điểm'
                        : 'Xem điểm và thời hạn nhập điểm',
                    controller.canEditNow
                        ? Icons.edit_note_rounded
                        : Icons.fact_check_outlined,
                    controller.busy == null && controller.window != null
                        ? () => _open(
                            AppScreen.gradeEdit,
                            GradeEditScreen(controller: controller),
                          )
                        : null,
                  ),
                ],
              ),
            ),
            if (controller.busy != null) GradeEntryBusy(controller.busy!),
            if (controller.error != null)
              GradeEntryMessage(controller.error!, onRetry: controller.load),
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
              const GradeEntryMessage('Lớp chưa có sinh viên đăng ký.')
            else if (filtered.isEmpty && controller.students.isNotEmpty)
              const GradeEntryMessage('Không tìm thấy sinh viên phù hợp.')
            else
              for (final student in filtered)
                GradeEntryCard(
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
          sectionTitle: 'GIẢNG VIÊN · TẢI FILE ĐIỂM',
          identityLine: 'Giảng viên đang đăng nhập',
          onLeading: () => Navigator.of(context).maybePop(),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GradeEntryTitle(
              controller.canUploadNow
                  ? 'Tải điểm từ file Excel'
                  : 'Quản lý nhập điểm',
              '${controller.section.courseName} · ${controller.section.sectionCode}',
            ),
            if (!controller.supportsF19Api)
              const GradeEntryMessage(
                'Backend chưa cung cấp kiểm tra file, trạng thái hạn và mở lại điểm F19.',
              )
            else if (window == null)
              GradeEntryMessage(
                'Chưa tải được thời hạn.',
                onRetry: controller.refreshWindow,
              )
            else
              GradeWindowPanel(controller: controller),
            if (controller.busy != null) GradeEntryBusy(controller.busy!),
            if (controller.error != null)
              GradeEntryMessage(
                controller.error!,
                onRetry: controller.refreshWindow,
              ),
            if (controller.updatedCount != null || controller.canUploadNow) ...[
              if (controller.updatedCount case final count?)
                GradeEntryCard(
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
                        'Đã lưu tạm điểm từ file',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Số sinh viên có điểm: $count',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Sinh viên chưa thấy điểm. Hãy xem lại, sửa nếu cần '
                        'rồi bấm Lưu chính thức (khóa điểm).',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: gradeEntryMuted),
                      ),
                      const SizedBox(height: 12),
                      GradeEntryAction(
                        'Xem và sửa điểm',
                        Icons.edit_note_rounded,
                        controller.busy == null
                            ? () => Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  settings: AppScreen.gradeEdit.settings,
                                  builder: (_) =>
                                      GradeEditScreen(controller: controller),
                                ),
                              )
                            : null,
                      ),
                    ],
                  ),
                )
              else ...[
                GradeEntryCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        controller.selectedFile == null
                            ? 'CHỌN FILE ĐIỂM'
                            : 'FILE ĐÃ CHỌN',
                        style: const TextStyle(
                          fontSize: 11,
                          color: gradeEntryMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        controller.selectedFile?.name ??
                            'Chọn file Excel đã nhập điểm',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Text(
                        'Định dạng hỗ trợ: .xlsx',
                        style: TextStyle(color: gradeEntryMuted),
                      ),
                      const SizedBox(height: 12),
                      GradeEntryAction(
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
                  GradeEntryAction(
                    'Kiểm tra dữ liệu',
                    Icons.fact_check_outlined,
                    controller.busy == null ? controller.validate : null,
                  ),
                ],
                if (controller.preview case final preview?) ...[
                  const SizedBox(height: 12),
                  GradeEntryCard(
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
                        if (preview.isValid) ...[
                          const Text(
                            'Mỗi lớp chỉ được tải file lên một lần. Điểm trong '
                            'file thay cho điểm đang lưu tạm của lớp.',
                            style: TextStyle(color: gradeEntryMuted),
                          ),
                          const SizedBox(height: 8),
                          GradeEntryAction(
                            'Lưu tạm điểm từ file',
                            Icons.save_outlined,
                            controller.busy == null ? controller.confirm : null,
                          ),
                        ] else
                          GradeEntryAction(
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
