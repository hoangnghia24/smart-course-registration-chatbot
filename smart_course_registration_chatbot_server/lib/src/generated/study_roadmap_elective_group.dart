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

import 'package:serverpod/serverpod.dart' as _i1;
import 'study_roadmap_course.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class StudyRoadmapElectiveGroup
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StudyRoadmapElectiveGroup._({
    this.groupId,
    this.groupCode,
    required this.groupName,
    this.requiredCredits,
    this.minCourses,
    this.selectionNote,
    this.displayOrder,
    required this.courses,
  });

  factory StudyRoadmapElectiveGroup({
    int? groupId,
    String? groupCode,
    required String groupName,
    int? requiredCredits,
    int? minCourses,
    String? selectionNote,
    int? displayOrder,
    required List<_i2.StudyRoadmapCourse> courses,
  }) = _StudyRoadmapElectiveGroupImpl;

  factory StudyRoadmapElectiveGroup.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return StudyRoadmapElectiveGroup(
      groupId: jsonSerialization['groupId'] as int?,
      groupCode: jsonSerialization['groupCode'] as String?,
      groupName: jsonSerialization['groupName'] as String,
      requiredCredits: jsonSerialization['requiredCredits'] as int?,
      minCourses: jsonSerialization['minCourses'] as int?,
      selectionNote: jsonSerialization['selectionNote'] as String?,
      displayOrder: jsonSerialization['displayOrder'] as int?,
      courses: _i3.Protocol().deserialize<List<_i2.StudyRoadmapCourse>>(
        jsonSerialization['courses'],
      ),
    );
  }

  int? groupId;

  String? groupCode;

  String groupName;

  int? requiredCredits;

  int? minCourses;

  String? selectionNote;

  int? displayOrder;

  List<_i2.StudyRoadmapCourse> courses;

  /// Returns a shallow copy of this [StudyRoadmapElectiveGroup]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StudyRoadmapElectiveGroup copyWith({
    int? groupId,
    String? groupCode,
    String? groupName,
    int? requiredCredits,
    int? minCourses,
    String? selectionNote,
    int? displayOrder,
    List<_i2.StudyRoadmapCourse>? courses,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudyRoadmapElectiveGroup',
      if (groupId != null) 'groupId': groupId,
      if (groupCode != null) 'groupCode': groupCode,
      'groupName': groupName,
      if (requiredCredits != null) 'requiredCredits': requiredCredits,
      if (minCourses != null) 'minCourses': minCourses,
      if (selectionNote != null) 'selectionNote': selectionNote,
      if (displayOrder != null) 'displayOrder': displayOrder,
      'courses': courses.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudyRoadmapElectiveGroup',
      if (groupId != null) 'groupId': groupId,
      if (groupCode != null) 'groupCode': groupCode,
      'groupName': groupName,
      if (requiredCredits != null) 'requiredCredits': requiredCredits,
      if (minCourses != null) 'minCourses': minCourses,
      if (selectionNote != null) 'selectionNote': selectionNote,
      if (displayOrder != null) 'displayOrder': displayOrder,
      'courses': courses.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StudyRoadmapElectiveGroupImpl extends StudyRoadmapElectiveGroup {
  _StudyRoadmapElectiveGroupImpl({
    int? groupId,
    String? groupCode,
    required String groupName,
    int? requiredCredits,
    int? minCourses,
    String? selectionNote,
    int? displayOrder,
    required List<_i2.StudyRoadmapCourse> courses,
  }) : super._(
         groupId: groupId,
         groupCode: groupCode,
         groupName: groupName,
         requiredCredits: requiredCredits,
         minCourses: minCourses,
         selectionNote: selectionNote,
         displayOrder: displayOrder,
         courses: courses,
       );

  /// Returns a shallow copy of this [StudyRoadmapElectiveGroup]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StudyRoadmapElectiveGroup copyWith({
    Object? groupId = _Undefined,
    Object? groupCode = _Undefined,
    String? groupName,
    Object? requiredCredits = _Undefined,
    Object? minCourses = _Undefined,
    Object? selectionNote = _Undefined,
    Object? displayOrder = _Undefined,
    List<_i2.StudyRoadmapCourse>? courses,
  }) {
    return StudyRoadmapElectiveGroup(
      groupId: groupId is int? ? groupId : this.groupId,
      groupCode: groupCode is String? ? groupCode : this.groupCode,
      groupName: groupName ?? this.groupName,
      requiredCredits: requiredCredits is int?
          ? requiredCredits
          : this.requiredCredits,
      minCourses: minCourses is int? ? minCourses : this.minCourses,
      selectionNote: selectionNote is String?
          ? selectionNote
          : this.selectionNote,
      displayOrder: displayOrder is int? ? displayOrder : this.displayOrder,
      courses: courses ?? this.courses.map((e0) => e0.copyWith()).toList(),
    );
  }
}
