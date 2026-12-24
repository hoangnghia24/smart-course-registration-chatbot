import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../domain/managed_curriculum.dart';
import 'curriculum_management_repository.dart';

/// Adapter kết nối F07 tới endpoint `curriculumAdmin` của Serverpod.
///
/// Chỉ tích hợp các RPC phục vụ màn hình hiện có (`listCurriculums`,
/// `getVersion`, `saveDraftVersion`), bảo toàn nguyên vẹn ID học phần,
/// số tín chỉ, nhóm kiến thức và thứ tự học phần khi ánh xạ.
class ServerpodCurriculumManagementRepository
    implements CurriculumManagementRepository {
  ServerpodCurriculumManagementRepository(Client client)
    : this.fromRpc(
        listCurriculums: client.curriculumAdmin.listCurriculums,
        getVersion: client.curriculumAdmin.getVersion,
        saveDraftVersion: client.curriculumAdmin.saveDraftVersion,
      );

  const ServerpodCurriculumManagementRepository.fromRpc({
    required Future<List<AdminCurriculumDto>> Function(String query)
    listCurriculums,
    required Future<AdminCurriculumVersionDetailDto> Function(int versionId)
    getVersion,
    required Future<AdminCurriculumVersionDetailDto> Function(
      CurriculumDraftInput input,
    )
    saveDraftVersion,
  }) : _listCurriculums = listCurriculums,
       _getVersion = getVersion,
       _saveDraftVersion = saveDraftVersion;

  final Future<List<AdminCurriculumDto>> Function(String query)
  _listCurriculums;
  final Future<AdminCurriculumVersionDetailDto> Function(int versionId)
  _getVersion;
  final Future<AdminCurriculumVersionDetailDto> Function(
    CurriculumDraftInput input,
  )
  _saveDraftVersion;

  /// Fail-closed: mọi trạng thái không phải `DRAFT` hoặc `PUBLISHED` được coi
  /// là chỉ đọc (`archived`) để không bao giờ mở quyền chỉnh sửa ngoài ý muốn.
  static F07VersionStatus parseStatus(String raw) =>
      switch (raw.trim().toUpperCase()) {
        'DRAFT' => F07VersionStatus.draft,
        'PUBLISHED' => F07VersionStatus.published,
        _ => F07VersionStatus.archived,
      };

  static ManagedCurriculumVersionSummary mapVersionSummary(
    AdminCurriculumVersionSummaryDto dto,
  ) => ManagedCurriculumVersionSummary(
    id: dto.id,
    curriculumId: dto.curriculumId,
    versionCode: dto.versionCode,
    effectiveYear: dto.effectiveYear,
    status: parseStatus(dto.status),
    totalCreditsRequired: dto.totalCreditsRequired ?? 0,
  );

  static ManagedCurriculum mapCurriculum(AdminCurriculumDto dto) =>
      ManagedCurriculum(
        id: dto.id,
        code: dto.code,
        name: dto.name,
        majorCode: dto.majorCode,
        versions: dto.versions.map(mapVersionSummary).toList(growable: false),
      );

  static ManagedCurriculumVersionDetail mapVersionDetail(
    AdminCurriculumVersionDetailDto dto,
  ) {
    final itemsByGroup = <String, List<ManagedCourseItem>>{};
    final ungroupedItems = <ManagedCourseItem>[];

    for (final item in dto.items) {
      final mapped = ManagedCourseItem(
        courseId: item.courseId,
        courseCode: item.courseCode ?? '#${item.courseId}',
        courseName: item.courseName ?? 'Học phần #${item.courseId}',
        credits: item.credits ?? 0,
        semester: item.semester,
        isRequired: item.isRequired,
        itemOrder: item.itemOrder,
      );
      final normalizedGroup = item.groupCode?.trim().toUpperCase();
      if (normalizedGroup == null || normalizedGroup.isEmpty) {
        ungroupedItems.add(mapped);
      } else {
        itemsByGroup
            .putIfAbsent(normalizedGroup, () => <ManagedCourseItem>[])
            .add(mapped);
      }
    }

    final sortedGroups = [...dto.groups]
      ..sort((a, b) {
        final byOrder = a.groupOrder.compareTo(b.groupOrder);
        return byOrder != 0 ? byOrder : a.groupCode.compareTo(b.groupCode);
      });

    final blocks = <ManagedKnowledgeBlock>[];
    final matchedGroupCodes = <String>{};
    var blockId = 1;
    for (final group in sortedGroups) {
      final normalizedCode = group.groupCode.trim().toUpperCase();
      matchedGroupCodes.add(normalizedCode);
      final groupItems = List<ManagedCourseItem>.unmodifiable(
        itemsByGroup[normalizedCode] ?? const <ManagedCourseItem>[],
      );
      final blockCredits = groupItems.fold<int>(
        0,
        (sum, item) => sum + item.credits,
      );
      blocks.add(
        ManagedKnowledgeBlock(
          id: blockId++,
          code: group.groupCode,
          name: group.groupName,
          displayOrder: group.groupOrder,
          requiredCredits: blockCredits,
          items: groupItems,
        ),
      );
    }

    // Phòng trường hợp item tham chiếu groupCode không có trong dto.groups:
    // giữ nguyên vào ungrouped để không mất học phần khi lưu.
    for (final entry in itemsByGroup.entries) {
      if (!matchedGroupCodes.contains(entry.key)) {
        ungroupedItems.addAll(entry.value);
      }
    }

    if (ungroupedItems.isNotEmpty) {
      final ungroupedCredits = ungroupedItems.fold<int>(
        0,
        (sum, item) => sum + item.credits,
      );
      blocks.add(
        ManagedKnowledgeBlock(
          id: blockId++,
          code: '',
          name: 'Học phần chưa phân khối',
          displayOrder: 999999,
          requiredCredits: ungroupedCredits,
          items: List<ManagedCourseItem>.unmodifiable(ungroupedItems),
          isUngrouped: true,
        ),
      );
    }

    return ManagedCurriculumVersionDetail(
      summary: mapVersionSummary(dto.summary),
      curriculumName: dto.curriculumName,
      curriculumCode: dto.curriculumCode,
      revision: dto.summary.revision,
      blocks: List<ManagedKnowledgeBlock>.unmodifiable(blocks),
    );
  }

  static CurriculumDraftInput toDraftInput(
    ManagedCurriculumVersionDetail version, {
    required int expectedRevision,
  }) {
    if (version.summary.id <= 0) {
      throw ArgumentError.value(
        version.summary.id,
        'versionId',
        'ID phiên bản phải > 0.',
      );
    }
    if (expectedRevision < 0) {
      throw ArgumentError.value(
        expectedRevision,
        'expectedRevision',
        'Revision không hợp lệ.',
      );
    }

    final groups = <AdminCurriculumGroupDto>[];
    final items = <AdminCurriculumItemDto>[];
    for (final block in version.blocks) {
      final String? groupCode;
      if (block.isUngrouped) {
        groupCode = null;
      } else {
        final normalizedCode = block.code.trim().toUpperCase();
        groupCode = normalizedCode;
        groups.add(
          AdminCurriculumGroupDto(
            groupCode: normalizedCode,
            groupName: block.name.trim(),
            groupOrder: block.displayOrder,
          ),
        );
      }
      for (final item in block.items) {
        items.add(
          AdminCurriculumItemDto(
            courseId: item.courseId,
            semester: item.semester,
            isRequired: item.isRequired,
            groupCode: groupCode,
            itemOrder: item.itemOrder,
          ),
        );
      }
    }

    return CurriculumDraftInput(
      versionId: version.summary.id,
      expectedRevision: expectedRevision,
      versionCode: version.summary.versionCode.trim().toUpperCase(),
      effectiveYear: version.summary.effectiveYear,
      totalCreditsRequired: version.summary.totalCreditsRequired > 0
          ? version.summary.totalCreditsRequired
          : null,
      groups: groups,
      items: items,
    );
  }

  @override
  Future<List<ManagedCurriculum>> listCurriculums({String query = ''}) async {
    final trimmed = query.trim();
    final dtos = await _listCurriculums(trimmed);
    return dtos.map(mapCurriculum).toList(growable: false);
  }

  @override
  Future<ManagedCurriculumVersionDetail> getVersionById(int versionId) async {
    if (versionId <= 0) {
      throw ArgumentError.value(
        versionId,
        'versionId',
        'ID phiên bản phải > 0.',
      );
    }
    final dto = await _getVersion(versionId);
    return mapVersionDetail(dto);
  }

  @override
  Future<ManagedCurriculumVersionDetail> saveDraftVersion(
    ManagedCurriculumVersionDetail version, {
    required int expectedRevision,
  }) async {
    final input = toDraftInput(version, expectedRevision: expectedRevision);
    final saved = await _saveDraftVersion(input);
    return mapVersionDetail(saved);
  }
}
