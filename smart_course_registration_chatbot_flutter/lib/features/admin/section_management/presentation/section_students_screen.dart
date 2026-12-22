import 'package:flutter/material.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../data/section_management_repository.dart';
import '../data/section_management_repository_scope.dart';
import '../domain/admin_course_section.dart';
import 'section_error_message.dart';
import 'section_ui.dart';

/// Màn hình F11.5 (Danh sách sinh viên đã đăng ký lớp) chỉ đọc cho Admin.
/// Sử dụng `courseSection.getRegisteredStudents(sectionId)` và hiển thị toàn bộ
/// sinh viên Backend trả về (gồm cả `ENROLLED` và `COMPLETED`).
class SectionStudentsScreen extends StatefulWidget {
  const SectionStudentsScreen({
    super.key,
    required this.section,
    this.repository,
  });

  final AdminCourseSection section;
  final SectionManagementRepository? repository;

  @override
  State<SectionStudentsScreen> createState() => _SectionStudentsScreenState();
}

class _SectionStudentsScreenState extends State<SectionStudentsScreen> {
  final _searchCtrl = TextEditingController();

  List<AdminRegisteredStudent> _students = const [];
  String _query = '';
  bool _loading = true;
  String? _error;
  int _request = 0;
  SectionManagementRepository? _loadedRepo;
  int? _loadedSectionId;

  SectionManagementRepository? get _repo =>
      widget.repository ?? SectionManagementRepositoryScope.maybeOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repo = _repo;
    if (!identical(_loadedRepo, repo) ||
        _loadedSectionId != widget.section.id) {
      _loadedRepo = repo;
      _loadedSectionId = widget.section.id;
      _searchCtrl.clear();
      _query = '';
      _load();
    }
  }

  @override
  void didUpdateWidget(covariant SectionStudentsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final repo = _repo;
    if (!identical(_loadedRepo, repo) ||
        _loadedSectionId != widget.section.id) {
      _loadedRepo = repo;
      _loadedSectionId = widget.section.id;
      _searchCtrl.clear();
      _query = '';
      _load();
    }
  }

  @override
  void dispose() {
    _request++;
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = _repo;
    final sectionId = widget.section.id;
    final req = ++_request;

    if (repo == null || sectionId == null || sectionId <= 0) {
      setState(() {
        _loading = false;
        _students = const [];
        _error = 'Không xác định được lớp học phần để tải danh sách sinh viên.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final loaded = await repo.getRegisteredStudents(sectionId);
      if (!mounted || req != _request) return;
      setState(() {
        _students = loaded;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted || req != _request) return;
      setState(() {
        _loading = false;
        _error = sectionErrorMessage(error);
      });
    }
  }

  List<AdminRegisteredStudent> get _visibleStudents {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _students;
    return _students
        .where(
          (s) =>
              s.studentCode.toLowerCase().contains(q) ||
              (s.studentName?.toLowerCase().contains(q) ?? false) ||
              s.schoolEmail.toLowerCase().contains(q) ||
              s.statusLabel.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  String _formatDate(DateTime value) {
    final local = value.toLocal();
    final dd = local.day.toString().padLeft(2, '0');
    final mm = local.month.toString().padLeft(2, '0');
    final yyyy = local.year.toString();
    return '$dd/$mm/$yyyy';
  }

  Widget _enrollmentStatusPill(AdminRegisteredStudent student) {
    final code = student.status.trim().toUpperCase();
    final (fg, bg) = switch (code) {
      'COMPLETED' => (SectionUi.navy, SectionUi.blueSoft),
      'ENROLLED' => (SectionUi.green, SectionUi.greenSoft),
      'DROPPED' => (SectionUi.red, SectionUi.redSoft),
      _ => (SectionUi.secondary, const Color(0xFFEDF0F4)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        student.statusLabel,
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final visible = _visibleStudents;
    final displayedCount = _loading || _error != null
        ? section.currentEnrollment
        : _students.length;

    return AppScaffold(
      backgroundColor: SectionUi.background,
      body: SafeArea(
        child: Column(
          children: [
            SectionUi.header(context, 'Danh sách sinh viên'),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Danh sách sinh viên',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: SectionUi.ink,
                                ),
                              ),
                              Text(
                                'Sinh viên đã đăng ký lớp (chỉ đọc)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: SectionUi.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          key: const ValueKey('f11-students-count-badge'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: SectionUi.blueSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$displayedCount/${section.capacity} SV',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: SectionUi.navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SectionUi.accentCard(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  section.courseName,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: SectionUi.ink,
                                  ),
                                ),
                              ),
                              if (section.isOnline) ...[
                                SectionUi.deliveryPill(section.deliveryMode),
                                const SizedBox(width: 6),
                              ],
                              SectionUi.statusPill(
                                section.status,
                                isFull: section.isFull,
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${section.sectionCode} · ${section.credits} TC',
                            style: const TextStyle(
                              fontSize: 11,
                              color: SectionUi.secondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            SectionUi.primarySchedule(
                              section.timetable,
                              isOnline: section.isOnline,
                            ),
                            style: const TextStyle(
                              fontSize: 11,
                              color: SectionUi.ink,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SectionUi.occupancyBar(section),
                          const SizedBox(height: 6),
                          Text(
                            'Sĩ số tối thiểu: ${section.minimumEnrollment} · Dự phòng: ${section.reservedSeats}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: SectionUi.secondary,
                            ),
                          ),
                        ],
                      ),
                      accent: SectionUi.statusAccent(
                        section.status,
                        isFull: section.isFull,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      key: const ValueKey('f11-students-search'),
                      controller: _searchCtrl,
                      onChanged: (value) =>
                          setState(() => _query = value.trim()),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Tìm theo MSSV, họ tên, email...',
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                key: const ValueKey(
                                  'f11-students-search-clear',
                                ),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close),
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: SectionUi.outline,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_loading)
                      const Center(
                        key: ValueKey('f11-students-loading'),
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_error != null)
                      Container(
                        key: const ValueKey('f11-students-error'),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: SectionUi.redSoft,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: SectionUi.red.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: SectionUi.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              key: const ValueKey('f11-students-retry'),
                              onPressed: _load,
                              icon: const Icon(Icons.refresh_rounded, size: 16),
                              label: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      )
                    else if (_students.isEmpty)
                      const Center(
                        key: ValueKey('f11-students-empty'),
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Chưa có sinh viên nào đăng ký lớp này.',
                            style: TextStyle(color: SectionUi.secondary),
                          ),
                        ),
                      )
                    else if (visible.isEmpty)
                      const Center(
                        key: ValueKey('f11-students-search-empty'),
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Không tìm thấy sinh viên phù hợp.',
                            style: TextStyle(color: SectionUi.secondary),
                          ),
                        ),
                      )
                    else ...[
                      for (var i = 0; i < visible.length; i++) ...[
                        _studentCard(visible[i], index: i + 1),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: SectionUi.outline)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: SectionUi.blueSoft,
                    foregroundColor: SectionUi.navy,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: const Text('‹ Quay lại chi tiết lớp'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _studentCard(AdminRegisteredStudent student, {required int index}) =>
      SectionUi.card(
        Column(
          key: ValueKey('f11-student-item-${student.studentId}'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$index. ${student.displayName}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: SectionUi.ink,
                    ),
                  ),
                ),
                _enrollmentStatusPill(student),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'MSSV: ${student.studentCode} · ${student.schoolEmail}',
              style: const TextStyle(fontSize: 11, color: SectionUi.secondary),
            ),
            const SizedBox(height: 2),
            Text(
              'Ngày đăng ký: ${_formatDate(student.registeredAt)}',
              style: const TextStyle(fontSize: 11, color: SectionUi.secondary),
            ),
          ],
        ),
      );
}
