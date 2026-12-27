import 'package:flutter/material.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/shared_app_header.dart';
import '../data/curriculum_management_repository.dart';
import '../domain/managed_curriculum.dart';
import 'f07_error_message.dart';
import 'f07_ui.dart';

class CurriculumVersionScreen extends StatefulWidget {
  const CurriculumVersionScreen({
    super.key,
    required this.repository,
    required this.versionId,
    this.preview = false,
  });

  final CurriculumManagementRepository repository;
  final int versionId;
  final bool preview;

  @override
  State<CurriculumVersionScreen> createState() =>
      _CurriculumVersionScreenState();
}

class _CurriculumVersionScreenState extends State<CurriculumVersionScreen> {
  ManagedCurriculumVersionDetail? _version;
  String? _error;
  bool _loading = true;
  int _loadGeneration = 0;
  final Set<int> _expandedBlockIds = <int>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant CurriculumVersionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository) ||
        oldWidget.versionId != widget.versionId) {
      final generation = ++_loadGeneration;
      _version = null;
      _error = null;
      _loading = true;
      _expandedBlockIds.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && generation == _loadGeneration) _load();
      });
    }
  }

  @override
  void dispose() {
    _loadGeneration++;
    super.dispose();
  }

  Future<void> _load() async {
    final generation = ++_loadGeneration;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await widget.repository.getVersionById(widget.versionId);
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _version = data;
        // Frame-24: hiển thị sẵn học phần của khối đầu tiên.
        _expandedBlockIds
          ..clear()
          ..addAll(
            data.blocks.isEmpty ? <int>[] : <int>[data.blocks.first.id],
          );
      });
    } catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() => _error = curriculumErrorMessage(e));
    } finally {
      if (mounted && generation == _loadGeneration) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final version = _version;
    return AppScaffold(
      backgroundColor: F07Ui.background,
      body: SafeArea(
        child: Column(
          children: [
            SharedAppHeader.academic(
              sectionTitle: 'ADMIN · QUẢN LÝ CTĐT',
              identityLine: 'Quản trị hệ thống · Admin',
              detail: 'Phiên bản chương trình đào tạo',
              onLeading: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: ListView(
                key: const ValueKey('f07-version-scroll'),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                children: [
                  const Text(
                    'Chi tiết phiên bản CTĐT',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: F07Ui.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Phân nhóm học phần theo khối kiến thức',
                    style: TextStyle(color: F07Ui.muted),
                  ),
                  const SizedBox(height: 16),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(50),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_error != null)
                    F07Panel(
                      child: Column(
                        children: [
                          Text(
                            _error!,
                            key: const ValueKey('f07-version-error'),
                          ),
                          TextButton(
                            onPressed: _load,
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    )
                  else if (version == null)
                    const F07Panel(child: Text('Không tìm thấy phiên bản'))
                  else ...[
                    _versionSummary(version),
                    const SizedBox(height: 20),
                    F07SectionTitle(
                      title: 'Khối kiến thức',
                      trailing: '${version.blocks.length} khối',
                    ),
                    const SizedBox(height: 12),
                    for (final block in version.blocks) _blockCard(block),
                    if (widget.preview)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'CHẾ ĐỘ XEM TRƯỚC · Không ghi dữ liệu lên máy chủ',
                          style: TextStyle(fontSize: 12, color: F07Ui.primary),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _versionSummary(ManagedCurriculumVersionDetail version) => F07Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                version.curriculumName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: F07Ui.ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          '${version.curriculumCode} · Phiên bản ${version.summary.versionCode}',
          style: const TextStyle(color: F07Ui.muted),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                'Niên khóa áp dụng: ${version.summary.effectiveYear}',
                style: const TextStyle(color: F07Ui.muted),
              ),
            ),
            F07VersionPill(status: version.summary.status),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Tổng tín chỉ yêu cầu: ${version.summary.totalCreditsRequired > 0 ? '${version.summary.totalCreditsRequired} TC' : 'Chưa cấu hình'}',
          style: const TextStyle(fontWeight: FontWeight.w600, color: F07Ui.ink),
        ),
      ],
    ),
  );

  void _toggleBlock(int blockId) {
    setState(() {
      if (!_expandedBlockIds.add(blockId)) {
        _expandedBlockIds.remove(blockId);
      }
    });
  }

  /// Khối kiến thức mở rộng trực tiếp như Frame-24.svg.
  /// Không dùng bottom sheet; trạng thái hoàn thành của sinh viên không thuộc F07 Admin.
  Widget _blockCard(ManagedKnowledgeBlock block) {
    final expanded = _expandedBlockIds.contains(block.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: F07Panel(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: true,
              label:
                  '${block.name}, ${block.requiredCredits} tín chỉ, '
                  '${block.items.length} học phần. '
                  '${expanded ? 'Thu gọn' : 'Mở rộng'}',
              child: InkWell(
                key: ValueKey('f07-block-header-${block.id}'),
                borderRadius: BorderRadius.circular(10),
                onTap: () => _toggleBlock(block.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 4,
                        height: 53,
                        decoration: BoxDecoration(
                          color: F07Ui.primary,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              block.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: F07Ui.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${block.items.length} học phần',
                              style: const TextStyle(
                                fontSize: 12,
                                color: F07Ui.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: F07Ui.paleBlue,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${block.requiredCredits} TC',
                              style: const TextStyle(
                                color: F07Ui.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Icon(
                            expanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: F07Ui.primary,
                            size: 23,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 0,
              children: [
                TextButton.icon(
                  key: ValueKey('f07-toggle-block-${block.id}'),
                  onPressed: () => _toggleBlock(block.id),
                  icon: Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                  ),
                  label: Text(expanded ? 'Thu gọn học phần' : 'Xem học phần'),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              alignment: Alignment.topCenter,
              child: expanded
                  ? Column(
                      key: ValueKey('f07-inline-courses-${block.id}'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 8, color: F07Ui.outline),
                        if (block.items.isEmpty && block.electiveGroups.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Text(
                              'Chưa có học phần trong khối kiến thức này.',
                              style: TextStyle(
                                color: F07Ui.muted,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        for (
                          var index = 0;
                          index < block.items.length;
                          index++
                        ) ...[
                          if (index > 0)
                            const Divider(height: 1, color: F07Ui.outline),
                          _courseRow(block.items[index]),
                        ],
                        if (block.electiveGroups.isNotEmpty) ...[
                          const Divider(height: 12, color: F07Ui.outline),
                          const Padding(
                            padding: EdgeInsets.only(top: 5, bottom: 3),
                            child: Text(
                              'Nhóm học phần tự chọn',
                              style: TextStyle(
                                color: F07Ui.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          for (final group in block.electiveGroups)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.checklist_rounded,
                                    size: 19,
                                    color: F07Ui.primary,
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      '${group.name} · Tối thiểu ${group.minCredits} TC',
                                      style: const TextStyle(
                                        color: F07Ui.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _courseRow(ManagedCourseItem item) => Padding(
    key: ValueKey('f07-course-${item.courseId}'),
    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 25,
          height: 25,
          decoration: const BoxDecoration(
            color: F07Ui.paleBlue,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.menu_book_outlined,
            color: F07Ui.primary,
            size: 15,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.courseName,
                style: const TextStyle(
                  color: F07Ui.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${item.credits} TC · '
                '${item.isRequired ? 'Bắt buộc' : 'Tự chọn'} · '
                '${item.courseCode} · HK ${item.semester}',
                style: const TextStyle(
                  color: F07Ui.muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
