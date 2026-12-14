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
import 'study_roadmap_elective_group.dart' as _i3;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i4;

abstract class StudyRoadmapSemester
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StudyRoadmapSemester._({
    required this.semesterNumber,
    this.semesterCode,
    required this.semesterTitle,
    required this.requiredCourses,
    required this.electiveGroups,
  });

  factory StudyRoadmapSemester({
    required int semesterNumber,
    String? semesterCode,
    required String semesterTitle,
    required List<_i2.StudyRoadmapCourse> requiredCourses,
    required List<_i3.StudyRoadmapElectiveGroup> electiveGroups,
  }) = _StudyRoadmapSemesterImpl;

  factory StudyRoadmapSemester.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return StudyRoadmapSemester(
      semesterNumber: jsonSerialization['semesterNumber'] as int,
      semesterCode: jsonSerialization['semesterCode'] as String?,
      semesterTitle: jsonSerialization['semesterTitle'] as String,
      requiredCourses: _i4.Protocol().deserialize<List<_i2.StudyRoadmapCourse>>(
        jsonSerialization['requiredCourses'],
      ),
      electiveGroups: _i4.Protocol()
          .deserialize<List<_i3.StudyRoadmapElectiveGroup>>(
            jsonSerialization['electiveGroups'],
          ),
    );
  }

  int semesterNumber;

  String? semesterCode;

  String semesterTitle;

  List<_i2.StudyRoadmapCourse> requiredCourses;

  List<_i3.StudyRoadmapElectiveGroup> electiveGroups;

  /// Returns a shallow copy of this [StudyRoadmapSemester]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StudyRoadmapSemester copyWith({
    int? semesterNumber,
    String? semesterCode,
    String? semesterTitle,
    List<_i2.StudyRoadmapCourse>? requiredCourses,
    List<_i3.StudyRoadmapElectiveGroup>? electiveGroups,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudyRoadmapSemester',
      'semesterNumber': semesterNumber,
      if (semesterCode != null) 'semesterCode': semesterCode,
      'semesterTitle': semesterTitle,
      'requiredCourses': requiredCourses.toJson(valueToJson: (v) => v.toJson()),
      'electiveGroups': electiveGroups.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudyRoadmapSemester',
      'semesterNumber': semesterNumber,
      if (semesterCode != null) 'semesterCode': semesterCode,
      'semesterTitle': semesterTitle,
      'requiredCourses': requiredCourses.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'electiveGroups': electiveGroups.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StudyRoadmapSemesterImpl extends StudyRoadmapSemester {
  _StudyRoadmapSemesterImpl({
    required int semesterNumber,
    String? semesterCode,
    required String semesterTitle,
    required List<_i2.StudyRoadmapCourse> requiredCourses,
    required List<_i3.StudyRoadmapElectiveGroup> electiveGroups,
  }) : super._(
         semesterNumber: semesterNumber,
         semesterCode: semesterCode,
         semesterTitle: semesterTitle,
         requiredCourses: requiredCourses,
         electiveGroups: electiveGroups,
       );

  /// Returns a shallow copy of this [StudyRoadmapSemester]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StudyRoadmapSemester copyWith({
    int? semesterNumber,
    Object? semesterCode = _Undefined,
    String? semesterTitle,
    List<_i2.StudyRoadmapCourse>? requiredCourses,
    List<_i3.StudyRoadmapElectiveGroup>? electiveGroups,
  }) {
    return StudyRoadmapSemester(
      semesterNumber: semesterNumber ?? this.semesterNumber,
      semesterCode: semesterCode is String? ? semesterCode : this.semesterCode,
      semesterTitle: semesterTitle ?? this.semesterTitle,
      requiredCourses:
          requiredCourses ??
          this.requiredCourses.map((e0) => e0.copyWith()).toList(),
      electiveGroups:
          electiveGroups ??
          this.electiveGroups.map((e0) => e0.copyWith()).toList(),
    );
  }
}
