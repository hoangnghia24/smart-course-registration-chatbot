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
import 'study_roadmap_course_reference.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class StudyRoadmapCourse
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StudyRoadmapCourse._({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    this.credits,
    this.theoryPeriods,
    this.practicePeriods,
    this.displayOrder,
    this.countsTowardDegree,
    required this.prerequisiteCourses,
    required this.priorCourses,
    required this.equivalentCourses,
  });

  factory StudyRoadmapCourse({
    required int courseId,
    required String courseCode,
    required String courseName,
    int? credits,
    int? theoryPeriods,
    int? practicePeriods,
    int? displayOrder,
    bool? countsTowardDegree,
    required List<_i2.StudyRoadmapCourseReference> prerequisiteCourses,
    required List<_i2.StudyRoadmapCourseReference> priorCourses,
    required List<_i2.StudyRoadmapCourseReference> equivalentCourses,
  }) = _StudyRoadmapCourseImpl;

  factory StudyRoadmapCourse.fromJson(Map<String, dynamic> jsonSerialization) {
    return StudyRoadmapCourse(
      courseId: jsonSerialization['courseId'] as int,
      courseCode: jsonSerialization['courseCode'] as String,
      courseName: jsonSerialization['courseName'] as String,
      credits: jsonSerialization['credits'] as int?,
      theoryPeriods: jsonSerialization['theoryPeriods'] as int?,
      practicePeriods: jsonSerialization['practicePeriods'] as int?,
      displayOrder: jsonSerialization['displayOrder'] as int?,
      countsTowardDegree: jsonSerialization['countsTowardDegree'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(
              jsonSerialization['countsTowardDegree'],
            ),
      prerequisiteCourses: _i3.Protocol()
          .deserialize<List<_i2.StudyRoadmapCourseReference>>(
            jsonSerialization['prerequisiteCourses'],
          ),
      priorCourses: _i3.Protocol()
          .deserialize<List<_i2.StudyRoadmapCourseReference>>(
            jsonSerialization['priorCourses'],
          ),
      equivalentCourses: _i3.Protocol()
          .deserialize<List<_i2.StudyRoadmapCourseReference>>(
            jsonSerialization['equivalentCourses'],
          ),
    );
  }

  int courseId;

  String courseCode;

  String courseName;

  int? credits;

  int? theoryPeriods;

  int? practicePeriods;

  int? displayOrder;

  /// false: không tính vào tín chỉ tốt nghiệp (GDTC, GDQP, chuyên đề bổ trợ)
  bool? countsTowardDegree;

  List<_i2.StudyRoadmapCourseReference> prerequisiteCourses;

  List<_i2.StudyRoadmapCourseReference> priorCourses;

  List<_i2.StudyRoadmapCourseReference> equivalentCourses;

  /// Returns a shallow copy of this [StudyRoadmapCourse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StudyRoadmapCourse copyWith({
    int? courseId,
    String? courseCode,
    String? courseName,
    int? credits,
    int? theoryPeriods,
    int? practicePeriods,
    int? displayOrder,
    bool? countsTowardDegree,
    List<_i2.StudyRoadmapCourseReference>? prerequisiteCourses,
    List<_i2.StudyRoadmapCourseReference>? priorCourses,
    List<_i2.StudyRoadmapCourseReference>? equivalentCourses,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudyRoadmapCourse',
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      if (credits != null) 'credits': credits,
      if (theoryPeriods != null) 'theoryPeriods': theoryPeriods,
      if (practicePeriods != null) 'practicePeriods': practicePeriods,
      if (displayOrder != null) 'displayOrder': displayOrder,
      if (countsTowardDegree != null) 'countsTowardDegree': countsTowardDegree,
      'prerequisiteCourses': prerequisiteCourses.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'priorCourses': priorCourses.toJson(valueToJson: (v) => v.toJson()),
      'equivalentCourses': equivalentCourses.toJson(
        valueToJson: (v) => v.toJson(),
      ),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudyRoadmapCourse',
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      if (credits != null) 'credits': credits,
      if (theoryPeriods != null) 'theoryPeriods': theoryPeriods,
      if (practicePeriods != null) 'practicePeriods': practicePeriods,
      if (displayOrder != null) 'displayOrder': displayOrder,
      if (countsTowardDegree != null) 'countsTowardDegree': countsTowardDegree,
      'prerequisiteCourses': prerequisiteCourses.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'priorCourses': priorCourses.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'equivalentCourses': equivalentCourses.toJson(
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

class _StudyRoadmapCourseImpl extends StudyRoadmapCourse {
  _StudyRoadmapCourseImpl({
    required int courseId,
    required String courseCode,
    required String courseName,
    int? credits,
    int? theoryPeriods,
    int? practicePeriods,
    int? displayOrder,
    bool? countsTowardDegree,
    required List<_i2.StudyRoadmapCourseReference> prerequisiteCourses,
    required List<_i2.StudyRoadmapCourseReference> priorCourses,
    required List<_i2.StudyRoadmapCourseReference> equivalentCourses,
  }) : super._(
         courseId: courseId,
         courseCode: courseCode,
         courseName: courseName,
         credits: credits,
         theoryPeriods: theoryPeriods,
         practicePeriods: practicePeriods,
         displayOrder: displayOrder,
         countsTowardDegree: countsTowardDegree,
         prerequisiteCourses: prerequisiteCourses,
         priorCourses: priorCourses,
         equivalentCourses: equivalentCourses,
       );

  /// Returns a shallow copy of this [StudyRoadmapCourse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StudyRoadmapCourse copyWith({
    int? courseId,
    String? courseCode,
    String? courseName,
    Object? credits = _Undefined,
    Object? theoryPeriods = _Undefined,
    Object? practicePeriods = _Undefined,
    Object? displayOrder = _Undefined,
    Object? countsTowardDegree = _Undefined,
    List<_i2.StudyRoadmapCourseReference>? prerequisiteCourses,
    List<_i2.StudyRoadmapCourseReference>? priorCourses,
    List<_i2.StudyRoadmapCourseReference>? equivalentCourses,
  }) {
    return StudyRoadmapCourse(
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      credits: credits is int? ? credits : this.credits,
      theoryPeriods: theoryPeriods is int? ? theoryPeriods : this.theoryPeriods,
      practicePeriods: practicePeriods is int?
          ? practicePeriods
          : this.practicePeriods,
      displayOrder: displayOrder is int? ? displayOrder : this.displayOrder,
      countsTowardDegree: countsTowardDegree is bool?
          ? countsTowardDegree
          : this.countsTowardDegree,
      prerequisiteCourses:
          prerequisiteCourses ??
          this.prerequisiteCourses.map((e0) => e0.copyWith()).toList(),
      priorCourses:
          priorCourses ?? this.priorCourses.map((e0) => e0.copyWith()).toList(),
      equivalentCourses:
          equivalentCourses ??
          this.equivalentCourses.map((e0) => e0.copyWith()).toList(),
    );
  }
}
