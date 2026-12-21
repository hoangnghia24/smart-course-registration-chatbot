import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/widgets/app_scaffold.dart';
import '../academic_progress/academic_credit_presentation.dart';
import '../academic_progress/academic_progress_repository_scope.dart';
import '../academic_progress/data/academic_progress_repository.dart';
import '../academic_progress/data/academic_progress_session_repository.dart';
import 'data/curriculum_lookup_repository.dart';
import '../../core/widgets/shared_app_header.dart';

/// Màu lấy theo SVG Figma F04 do HAN cung cấp (390 x 844).
class _Palette {
  static const primary = Color(0xFF0D47A1);
  static const accent = Color(0xFF1D70C9);
  static const background = Color(0xFFF5F7FA);
  static const ink = Color(0xFF273447);
  static const muted = Color(0xFF68788D);
  static const border = Color(0xFFDDE5F0);
  static const blueSoft = Color(0xFFE4EFFF);
}

enum _CourseFilter { all, mandatory, elective }

/// F04: bản Flutter tái tạo bố cục SVG của HAN, dùng dữ liệu Serverpod thật.
/// Không dùng con số tiến độ, điểm số hay trạng thái môn trong SVG làm dữ liệu.
class CurriculumLookupScreen extends StatefulWidget {
  const CurriculumLookupScreen({
    super.key,
    required this.repository,
    this.progressRepository,
    this.studentDisplayName,
    this.studentIdentifier,
  });

  final CurriculumLookupRepository repository;
  final AcademicProgressRepository? progressRepository;

  /// Chỉ truyền từ F01/account.me() khi đã xác minh; để null nếu không có.
  final String? studentDisplayName;
  final String? studentIdentifier;

  @override
  State<CurriculumLookupScreen> createState() => _CurriculumLookupScreenState();
}

class _CurriculumLookupScreenState extends State<CurriculumLookupScreen> {
  CurriculumDetails? _details;
  bool _loading = true;
  String? _error;
  _CourseFilter _filter = _CourseFilter.all;
  int _requestId = 0;
  AcademicProgressRepository? _progressSource;
  AcademicProgressSessionRepository? _progressSession;
  bool _ownsProgressSession = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bindProgressRepository();
  }

  @override
  void didUpdateWidget(covariant CurriculumLookupScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.progressRepository, widget.progressRepository)) {
      _bindProgressRepository();
    }
    if (!identical(oldWidget.repository, widget.repository)) {
      ++_requestId;
      _details = null;
      _error = null;
      _loading = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load();
      });
    }
  }

  void _bindProgressRepository() {
    final source =
        widget.progressRepository ??
        AcademicProgressRepositoryScope.maybeOf(context);
    if (identical(source, _progressSource)) return;
    _progressSession?.removeListener(_onProgressChanged);
    if (_ownsProgressSession) _progressSession?.dispose();
    _progressSource = source;
    _ownsProgressSession =
        source != null && source is! AcademicProgressSessionRepository;
    _progressSession = source == null
        ? null
        : source is AcademicProgressSessionRepository
        ? source
        : AcademicProgressSessionRepository(source);
    _progressSession?.addListener(_onProgressChanged);
    final session = _progressSession;
    if (session != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && identical(_progressSession, session)) {
          _loadProgress();
        }
      });
    }
  }

  void _onProgressChanged() {
    if (mounted) setState(() {});
  }

  void _loadProgress({bool refresh = false}) {
    final session = _progressSession;
    if (session == null) return;
    unawaited(
      (refresh ? session.refresh() : session.getMyProgress()).then(
        (_) {},
        onError: (Object _) {},
      ),
    );
  }

  @override
  void dispose() {
    ++_requestId;
    _progressSession?.removeListener(_onProgressChanged);
    if (_ownsProgressSession) _progressSession?.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final details = await widget.repository.getMyCurriculum();
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _loading = false;
        _details = details;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      final code = error.toString().toUpperCase();
      setState(() {
        _loading = false;
        _details = null;
        _error =
            code.contains('AUTH_REQUIRED') || code.contains('UNAUTHENTICATED')
            ? 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'
            : code.contains('FORBIDDEN') ||
                  code.contains('ACCOUNT_NOT_PROVISIONED') ||
                  code.contains('ACCOUNT_INACTIVE')
            ? 'Tài khoản không có quyền xem chương trình đào tạo này.'
            : 'Không tải được chương trình đào tạo. Hãy kiểm tra kết nối và thử lại.';
      });
    }
  }

  Future<void> _refreshAll() async {
    _loadProgress(refresh: true);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: _Palette.background,
      body: Column(
        children: [
          SharedAppHeader.academic(
            sectionTitle: 'CHƯƠNG TRÌNH ĐÀO TẠO',
            identityLine: widget.studentDisplayName?.trim().isNotEmpty == true
                ? widget.studentDisplayName!.trim()
                : 'Sinh viên đang đăng nhập',
            detail: widget.studentIdentifier?.trim(),
            leadingIcon: Icons.arrow_back_rounded,
            leadingKey: const ValueKey('f04-back'),
            onLeading: () => Navigator.of(context).maybePop(),
          ),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(
        child: Column(
          key: ValueKey('f04-loading'),
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Đang tải chương trình đào tạo...'),
          ],
        ),
      );
    }
    if (_error != null) {
      return _message(
        keyName: 'f04-error',
        icon: Icons.wifi_off_outlined,
        message: _error!,
        retry: true,
      );
    }
    final details = _details;
    if (details == null) {
      return _message(
        keyName: 'f04-unassigned',
        icon: Icons.assignment_late_outlined,
        message:
            'Sinh viên chưa được gán chương trình đào tạo hoặc dữ liệu CTĐT chưa đầy đủ.',
        retry: true,
      );
    }

    final courses = details.items.where((course) {
      return switch (_filter) {
        _CourseFilter.all => true,
        _CourseFilter.mandatory => course.isRequired,
        _CourseFilter.elective => !course.isRequired,
      };
    }).toList()..sort(_compareByKnowledgeGroup);

    // Dùng groupCode/groupName thực từ API. Nếu thiếu, chỉ dựa vào semester
    // được API trả về làm NHÓM DỰ PHÒNG và ghi rõ "chưa phân nhóm".
    final groupMap = <String, _KnowledgeGroup>{};
    for (final course in courses) {
      final code = (course.groupCode ?? '').trim();
      final name = (course.groupName ?? '').trim();
      final hasGroup = code.isNotEmpty || name.isNotEmpty;
      final id = hasGroup
          ? 'group:${code.isNotEmpty ? code : name}'
          : 'semester:${course.semester}';
      final title = hasGroup
          ? (name.isNotEmpty ? name : code)
          : (course.semester > 0
                ? 'Học kỳ ${course.semester} (chưa phân nhóm)'
                : 'Chưa phân nhóm kiến thức');
      groupMap
          .putIfAbsent(
            id,
            () => _KnowledgeGroup(
              id: id,
              title: title,
              order: course.groupOrder,
              isFallback: !hasGroup,
            ),
          )
          .courses
          .add(course);
    }
    final groups = groupMap.values.toList()
      ..sort((a, b) {
        if (a.isFallback != b.isFallback) return a.isFallback ? 1 : -1;
        const last = 0x7fffffff;
        final byOrder = (a.order ?? last).compareTo(b.order ?? last);
        if (byOrder != 0) return byOrder;
        return a.title.compareTo(b.title);
      });
    final statuses = _courseStatuses(details);

    return RefreshIndicator(
      onRefresh: _refreshAll,
      child: ListView(
        key: const ValueKey('f04-scroll-view'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
        children: [
          _curriculumHeading(details),
          const SizedBox(height: 14),
          _ProgressCard(
            session: _progressSession,
            onRetry: () => _loadProgress(refresh: true),
          ),
          const SizedBox(height: 16),
          _filterBar(),
          const SizedBox(height: 17),
          const Text(
            'Học phần theo khối kiến thức',
            style: TextStyle(
              fontSize: 20,
              color: _Palette.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Chọn khối kiến thức để xem danh sách học phần',
            style: TextStyle(fontSize: 13, color: _Palette.muted),
          ),
          const SizedBox(height: 14),
          if (details.items.isEmpty)
            _emptyCard(
              keyName: 'f04-empty-items',
              message: 'Chương trình này chưa có danh sách học phần.',
            )
          else if (courses.isEmpty)
            _emptyCard(
              keyName: 'f04-filter-empty',
              message: 'Không có học phần phù hợp với bộ lọc.',
            )
          else
            for (final group in groups) ...[
              _KnowledgeGroupCard(
                key: ValueKey('f04-group-${group.id}'),
                // Mỗi bộ lọc có trạng thái mở/đóng riêng. Nếu dùng chung
                // PageStorageKey giữa “Tất cả” và “Tự chọn”, khối trước đó
                // bị thu gọn có thể vẫn đóng khi trở thành khối đầu tiên.
                groupId: '${_filter.name}:${group.id}',
                title: group.title,
                courses: group.courses,
                statuses: statuses,
                initiallyExpanded: group.id == groups.first.id,
              ),
              const SizedBox(height: 12),
            ],
          const SizedBox(height: 6),
          const Text(
            'Khối kiến thức lấy từ phiên bản CTĐT. Các môn chưa phân nhóm được ghi chú riêng; số liệu tiến độ lấy từ hệ thống kết quả học tập.',
            style: TextStyle(
              color: _Palette.muted,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, String> _courseStatuses(CurriculumDetails details) {
    final progress = _progressSession?.snapshot;
    if (progress == null) return const {};
    final curriculumCounts = <String, int>{};
    for (final course in details.items) {
      final code = _normalizedCode(course.code);
      if (code.isNotEmpty) {
        curriculumCounts.update(code, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    final progressByCode = <String, List<AcademicCourseProgress>>{};
    for (final course in progress.courses) {
      final code = _normalizedCode(course.code);
      if (code.isNotEmpty) {
        progressByCode.putIfAbsent(code, () => []).add(course);
      }
    }
    final statuses = <String, String>{};
    for (final entry in curriculumCounts.entries) {
      final matches = progressByCode[entry.key];
      // Both APIs must identify exactly one curriculum item and one official
      // aggregate. Attempts belong to that aggregate and are never selected here.
      if (entry.value == 1 && matches?.length == 1) {
        statuses[entry.key] = matches!.single.status;
      }
    }
    return statuses;
  }

  Widget _curriculumHeading(CurriculumDetails d) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                d.name,
                key: const ValueKey('f04-curriculum-name'),
                style: const TextStyle(
                  fontSize: 21,
                  color: _Palette.ink,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: _Palette.blueSoft,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                'Bản ${d.versionCode}',
                style: const TextStyle(
                  color: _Palette.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          'Mã CTĐT: ${d.code}  •  Mã ngành: ${d.majorCode}',
          style: const TextStyle(color: _Palette.muted, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          'Năm hiệu lực: ${d.effectiveYear}  •  Trạng thái: ${d.versionStatus}',
          style: const TextStyle(color: _Palette.muted, fontSize: 12),
        ),
      ],
    );
  }

  Widget _filterBar() {
    return Row(
      key: const ValueKey('f04-filter-bar'),
      children: [
        _filterButton(_CourseFilter.all, 'Tất cả'),
        const SizedBox(width: 8),
        _filterButton(_CourseFilter.mandatory, 'Bắt buộc'),
        const SizedBox(width: 8),
        _filterButton(_CourseFilter.elective, 'Tự chọn'),
      ],
    );
  }

  Widget _filterButton(_CourseFilter filter, String text) {
    final selected = _filter == filter;
    return Expanded(
      child: InkWell(
        key: ValueKey('f04-filter-${filter.name}'),
        onTap: () => setState(() => _filter = filter),
        borderRadius: BorderRadius.circular(24),
        child: Container(
          alignment: Alignment.center,
          constraints: const BoxConstraints(minHeight: 42),
          decoration: BoxDecoration(
            color: selected ? _Palette.primary : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? _Palette.primary : _Palette.border,
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: selected ? Colors.white : _Palette.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _message({
    required String keyName,
    required IconData icon,
    required String message,
    required bool retry,
  }) {
    return Center(
      child: Padding(
        key: ValueKey(keyName),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 50, color: _Palette.primary),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (retry) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _emptyCard({required String keyName, required String message}) {
    return Container(
      key: ValueKey(keyName),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
      ),
      child: Text(message, style: const TextStyle(color: _Palette.muted)),
    );
  }
}

String _normalizedCode(String code) => code.trim().toUpperCase();

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.session, required this.onRetry});

  final AcademicProgressSessionRepository? session;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('f04-progress-card'),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tiến độ tích lũy',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: _Palette.ink,
            ),
          ),
          const SizedBox(height: 12),
          if (session?.loading == true)
            const Text(
              'Đang tải tiến độ học tập...',
              key: ValueKey('f04-progress-loading'),
            )
          else if (session?.error != null) ...[
            Text(
              _progressError(session!.error!),
              key: const ValueKey('f04-progress-error'),
            ),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Tải lại tiến độ'),
            ),
          ] else if (session?.snapshot case final data?) ...[
            if (data.completionRatio case final ratio?) ...[
              Text(
                '${(ratio * 100).round()}% hoàn thành',
                key: const ValueKey('f04-progress-percent'),
                style: const TextStyle(
                  fontSize: 16,
                  color: _Palette.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: ratio,
                key: const ValueKey('f04-progress-bar'),
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 10),
            ],
            Text('Tổng tín chỉ CTĐT: ${_credits(data.confirmedTotalCredits)}'),
            Text('Đã tích lũy: ${_credits(data.confirmedEarnedCredits)}'),
            Text('Còn lại: ${_credits(data.confirmedRemainingCredits)}'),
            if (data.completionRatio == null ||
                data.confirmedRemainingCredits == null) ...[
              const SizedBox(height: 7),
              Text(
                data.creditExplanation,
                key: const ValueKey('f04-progress-unconfirmed'),
                style: const TextStyle(color: _Palette.muted, fontSize: 12),
              ),
            ],
          ] else ...[
            const Text(
              'Chưa có dữ liệu tiến độ học tập được xác nhận.',
              key: ValueKey('f04-progress-unavailable'),
            ),
            if (session?.hasLoaded == true)
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Tải lại tiến độ'),
              ),
          ],
        ],
      ),
    );
  }

  String _credits(double? value) =>
      value == null ? 'Chưa xác định' : '${formatCredits(value)} TC';

  String _progressError(Object error) {
    final code = error.toString().toUpperCase();
    if (code.contains('AUTH_REQUIRED') || code.contains('UNAUTHENTICATED')) {
      return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
    }
    if (code.contains('FORBIDDEN') || code.contains('ACCOUNT_INACTIVE')) {
      return 'Tài khoản không có quyền xem tiến độ học tập.';
    }
    return 'Không tải được tiến độ học tập. Hãy kiểm tra kết nối và thử lại.';
  }
}

/// Một nhóm hiển thị của phiên bản CTĐT.
class _KnowledgeGroup {
  _KnowledgeGroup({
    required this.id,
    required this.title,
    required this.order,
    required this.isFallback,
  });
  final String id;
  final String title;
  final int? order;
  final bool isFallback;
  final List<CurriculumCourse> courses = [];
}

int _compareByKnowledgeGroup(CurriculumCourse a, CurriculumCourse b) {
  const last = 0x7fffffff;
  final byGroup = (a.groupOrder ?? last).compareTo(b.groupOrder ?? last);
  if (byGroup != 0) return byGroup;
  final aGroup = (a.groupCode ?? a.groupName ?? '').trim();
  final bGroup = (b.groupCode ?? b.groupName ?? '').trim();
  final byGroupName = aGroup.compareTo(bGroup);
  if (byGroupName != 0) return byGroupName;
  final byItem = (a.itemOrder ?? last).compareTo(b.itemOrder ?? last);
  if (byItem != 0) return byItem;
  final bySemester = a.semester.compareTo(b.semester);
  return bySemester != 0 ? bySemester : a.code.compareTo(b.code);
}

class _KnowledgeGroupCard extends StatelessWidget {
  const _KnowledgeGroupCard({
    super.key,
    required this.groupId,
    required this.title,
    required this.courses,
    required this.statuses,
    required this.initiallyExpanded,
  });

  final String groupId;
  final String title;
  final List<CurriculumCourse> courses;
  final Map<String, String> statuses;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: PageStorageKey('group-$groupId'),
        initiallyExpanded: initiallyExpanded,
        iconColor: _Palette.primary,
        collapsedIconColor: _Palette.muted,
        tilePadding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 11),
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: _Palette.primary,
          ),
        ),
        subtitle: const Padding(
          padding: EdgeInsets.only(top: 5),
          child: Text(
            'Học phần thuộc khối kiến thức',
            style: TextStyle(color: _Palette.muted, fontSize: 11),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: _Palette.blueSoft,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                '${courses.length} môn',
                style: const TextStyle(
                  color: _Palette.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 5),
            const Icon(Icons.unfold_more_rounded, color: _Palette.primary),
          ],
        ),
        children: [
          for (final course in courses)
            _CourseLine(
              course: course,
              status: statuses[_normalizedCode(course.code)],
            ),
        ],
      ),
    );
  }
}

class _CourseLine extends StatelessWidget {
  const _CourseLine({required this.course, required this.status});

  final CurriculumCourse course;
  final String? status;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('f04-course-${course.code}'),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _Palette.border)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _Palette.blueSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.menu_book_outlined,
              color: _Palette.accent,
              size: 15,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _Palette.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${course.code} · ${course.credits} TC · ${course.isRequired ? 'Bắt buộc' : 'Tự chọn'}${course.semester > 0 ? ' · HK ${course.semester}' : ''}",
                  style: const TextStyle(fontSize: 12, color: _Palette.muted),
                ),
                if (course.description != null &&
                    course.description!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    course.description!.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: _Palette.muted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
            decoration: BoxDecoration(
              color: _Palette.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              switch (status) {
                'PASSED' => 'Đã đạt',
                'FAILED' => 'Chưa đạt',
                'IN_PROGRESS' => 'Đang học',
                'NOT_STARTED' => 'Chưa học',
                _ => 'Chưa xác định',
              },
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _Palette.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
