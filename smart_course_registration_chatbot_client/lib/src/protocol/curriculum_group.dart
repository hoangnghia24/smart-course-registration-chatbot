/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:serverpod_client/serverpod_client.dart' as _i1;

abstract class CurriculumGroup implements _i1.SerializableModel {
  CurriculumGroup._({
    this.id,
    required this.curriculumVersionId,
    required this.groupCode,
    required this.groupName,
    required this.groupOrder,
    this.parentGroupId,
    String? groupType,
    this.requiredCredits,
    this.minCourses,
    this.selectionNote,
    this.specializationId,
  }) : groupType = groupType ?? 'REQUIRED';

  factory CurriculumGroup({
    int? id,
    required int curriculumVersionId,
    required String groupCode,
    required String groupName,
    required int groupOrder,
    int? parentGroupId,
    String? groupType,
    int? requiredCredits,
    int? minCourses,
    String? selectionNote,
    int? specializationId,
  }) = _CurriculumGroupImpl;

  factory CurriculumGroup.fromJson(Map<String, dynamic> jsonSerialization) {
    return CurriculumGroup(
      id: jsonSerialization['id'] as int?,
      curriculumVersionId: jsonSerialization['curriculumVersionId'] as int,
      groupCode: jsonSerialization['groupCode'] as String,
      groupName: jsonSerialization['groupName'] as String,
      groupOrder: jsonSerialization['groupOrder'] as int,
      parentGroupId: jsonSerialization['parentGroupId'] as int?,
      groupType: jsonSerialization['groupType'] as String?,
      requiredCredits: jsonSerialization['requiredCredits'] as int?,
      minCourses: jsonSerialization['minCourses'] as int?,
      selectionNote: jsonSerialization['selectionNote'] as String?,
      specializationId: jsonSerialization['specializationId'] as int?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int curriculumVersionId;

  String groupCode;

  String groupName;

  int groupOrder;

  /// Khối cha theo cách đánh số của PDF (II.3.2 thuộc II.3); null = khối gốc
  int? parentGroupId;

  /// REQUIRED (bắt buộc), ELECTIVE (tự chọn), NON_DEGREE (không tính tín chỉ
  /// tốt nghiệp: GDTC, GDQP, chuyên đề bổ trợ)
  String groupType;

  /// Số tín chỉ cần tích lũy trong khối
  int? requiredCredits;

  /// Số học phần phải chọn (khối tự chọn), ví dụ "chọn 3"
  int? minCourses;

  /// Ghi chú cách chọn, ví dụ "chọn 2 học phần trong cùng một nhóm"
  String? selectionNote;

  /// Khối riêng của một chuyên ngành; null = chung cho mọi sinh viên
  int? specializationId;

  /// Returns a shallow copy of this [CurriculumGroup]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CurriculumGroup copyWith({
    int? id,
    int? curriculumVersionId,
    String? groupCode,
    String? groupName,
    int? groupOrder,
    int? parentGroupId,
    String? groupType,
    int? requiredCredits,
    int? minCourses,
    String? selectionNote,
    int? specializationId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CurriculumGroup',
      if (id != null) 'id': id,
      'curriculumVersionId': curriculumVersionId,
      'groupCode': groupCode,
      'groupName': groupName,
      'groupOrder': groupOrder,
      if (parentGroupId != null) 'parentGroupId': parentGroupId,
      'groupType': groupType,
      if (requiredCredits != null) 'requiredCredits': requiredCredits,
      if (minCourses != null) 'minCourses': minCourses,
      if (selectionNote != null) 'selectionNote': selectionNote,
      if (specializationId != null) 'specializationId': specializationId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CurriculumGroupImpl extends CurriculumGroup {
  _CurriculumGroupImpl({
    int? id,
    required int curriculumVersionId,
    required String groupCode,
    required String groupName,
    required int groupOrder,
    int? parentGroupId,
    String? groupType,
    int? requiredCredits,
    int? minCourses,
    String? selectionNote,
    int? specializationId,
  }) : super._(
         id: id,
         curriculumVersionId: curriculumVersionId,
         groupCode: groupCode,
         groupName: groupName,
         groupOrder: groupOrder,
         parentGroupId: parentGroupId,
         groupType: groupType,
         requiredCredits: requiredCredits,
         minCourses: minCourses,
         selectionNote: selectionNote,
         specializationId: specializationId,
       );

  /// Returns a shallow copy of this [CurriculumGroup]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CurriculumGroup copyWith({
    Object? id = _Undefined,
    int? curriculumVersionId,
    String? groupCode,
    String? groupName,
    int? groupOrder,
    Object? parentGroupId = _Undefined,
    String? groupType,
    Object? requiredCredits = _Undefined,
    Object? minCourses = _Undefined,
    Object? selectionNote = _Undefined,
    Object? specializationId = _Undefined,
  }) {
    return CurriculumGroup(
      id: id is int? ? id : this.id,
      curriculumVersionId: curriculumVersionId ?? this.curriculumVersionId,
      groupCode: groupCode ?? this.groupCode,
      groupName: groupName ?? this.groupName,
      groupOrder: groupOrder ?? this.groupOrder,
      parentGroupId: parentGroupId is int? ? parentGroupId : this.parentGroupId,
      groupType: groupType ?? this.groupType,
      requiredCredits: requiredCredits is int?
          ? requiredCredits
          : this.requiredCredits,
      minCourses: minCourses is int? ? minCourses : this.minCourses,
      selectionNote: selectionNote is String?
          ? selectionNote
          : this.selectionNote,
      specializationId: specializationId is int?
          ? specializationId
          : this.specializationId,
    );
  }
}
