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

abstract class StudyRoadmapCourseReference
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StudyRoadmapCourseReference._({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
  });

  factory StudyRoadmapCourseReference({
    required int courseId,
    required String courseCode,
    required String courseName,
  }) = _StudyRoadmapCourseReferenceImpl;

  factory StudyRoadmapCourseReference.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return StudyRoadmapCourseReference(
      courseId: jsonSerialization['courseId'] as int,
      courseCode: jsonSerialization['courseCode'] as String,
      courseName: jsonSerialization['courseName'] as String,
    );
  }

  int courseId;

  String courseCode;

  String courseName;

  /// Returns a shallow copy of this [StudyRoadmapCourseReference]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StudyRoadmapCourseReference copyWith({
    int? courseId,
    String? courseCode,
    String? courseName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudyRoadmapCourseReference',
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudyRoadmapCourseReference',
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _StudyRoadmapCourseReferenceImpl extends StudyRoadmapCourseReference {
  _StudyRoadmapCourseReferenceImpl({
    required int courseId,
    required String courseCode,
    required String courseName,
  }) : super._(
         courseId: courseId,
         courseCode: courseCode,
         courseName: courseName,
       );

  /// Returns a shallow copy of this [StudyRoadmapCourseReference]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StudyRoadmapCourseReference copyWith({
    int? courseId,
    String? courseCode,
    String? courseName,
  }) {
    return StudyRoadmapCourseReference(
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
    );
  }
}
