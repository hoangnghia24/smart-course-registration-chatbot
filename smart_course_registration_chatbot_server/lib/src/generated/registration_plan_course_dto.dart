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
import 'course_section_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class RegistrationPlanCourseDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RegistrationPlanCourseDto._({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.curriculumSemester,
    this.isInCurrentPlan,
    required this.isRequired,
    required this.status,
    this.registrationCategory,
    this.reasonCode,
    this.reason,
    required this.sections,
  });

  factory RegistrationPlanCourseDto({
    required int courseId,
    required String courseCode,
    required String courseName,
    required int credits,
    required int curriculumSemester,
    bool? isInCurrentPlan,
    required bool isRequired,
    required String status,
    String? registrationCategory,
    String? reasonCode,
    String? reason,
    required List<_i2.CourseSectionDto> sections,
  }) = _RegistrationPlanCourseDtoImpl;

  factory RegistrationPlanCourseDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RegistrationPlanCourseDto(
      courseId: jsonSerialization['courseId'] as int,
      courseCode: jsonSerialization['courseCode'] as String,
      courseName: jsonSerialization['courseName'] as String,
      credits: jsonSerialization['credits'] as int,
      curriculumSemester: jsonSerialization['curriculumSemester'] as int,
      isInCurrentPlan: jsonSerialization['isInCurrentPlan'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(
              jsonSerialization['isInCurrentPlan'],
            ),
      isRequired: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['isRequired'],
      ),
      status: jsonSerialization['status'] as String,
      registrationCategory:
          jsonSerialization['registrationCategory'] as String?,
      reasonCode: jsonSerialization['reasonCode'] as String?,
      reason: jsonSerialization['reason'] as String?,
      sections: _i3.Protocol().deserialize<List<_i2.CourseSectionDto>>(
        jsonSerialization['sections'],
      ),
    );
  }

  int courseId;

  String courseCode;

  String courseName;

  int credits;

  int curriculumSemester;

  bool? isInCurrentPlan;

  bool isRequired;

  String status;

  String? registrationCategory;

  String? reasonCode;

  String? reason;

  List<_i2.CourseSectionDto> sections;

  /// Returns a shallow copy of this [RegistrationPlanCourseDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegistrationPlanCourseDto copyWith({
    int? courseId,
    String? courseCode,
    String? courseName,
    int? credits,
    int? curriculumSemester,
    bool? isInCurrentPlan,
    bool? isRequired,
    String? status,
    String? registrationCategory,
    String? reasonCode,
    String? reason,
    List<_i2.CourseSectionDto>? sections,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegistrationPlanCourseDto',
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'credits': credits,
      'curriculumSemester': curriculumSemester,
      if (isInCurrentPlan != null) 'isInCurrentPlan': isInCurrentPlan,
      'isRequired': isRequired,
      'status': status,
      if (registrationCategory != null)
        'registrationCategory': registrationCategory,
      if (reasonCode != null) 'reasonCode': reasonCode,
      if (reason != null) 'reason': reason,
      'sections': sections.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RegistrationPlanCourseDto',
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'credits': credits,
      'curriculumSemester': curriculumSemester,
      if (isInCurrentPlan != null) 'isInCurrentPlan': isInCurrentPlan,
      'isRequired': isRequired,
      'status': status,
      if (registrationCategory != null)
        'registrationCategory': registrationCategory,
      if (reasonCode != null) 'reasonCode': reasonCode,
      if (reason != null) 'reason': reason,
      'sections': sections.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RegistrationPlanCourseDtoImpl extends RegistrationPlanCourseDto {
  _RegistrationPlanCourseDtoImpl({
    required int courseId,
    required String courseCode,
    required String courseName,
    required int credits,
    required int curriculumSemester,
    bool? isInCurrentPlan,
    required bool isRequired,
    required String status,
    String? registrationCategory,
    String? reasonCode,
    String? reason,
    required List<_i2.CourseSectionDto> sections,
  }) : super._(
         courseId: courseId,
         courseCode: courseCode,
         courseName: courseName,
         credits: credits,
         curriculumSemester: curriculumSemester,
         isInCurrentPlan: isInCurrentPlan,
         isRequired: isRequired,
         status: status,
         registrationCategory: registrationCategory,
         reasonCode: reasonCode,
         reason: reason,
         sections: sections,
       );

  /// Returns a shallow copy of this [RegistrationPlanCourseDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegistrationPlanCourseDto copyWith({
    int? courseId,
    String? courseCode,
    String? courseName,
    int? credits,
    int? curriculumSemester,
    Object? isInCurrentPlan = _Undefined,
    bool? isRequired,
    String? status,
    Object? registrationCategory = _Undefined,
    Object? reasonCode = _Undefined,
    Object? reason = _Undefined,
    List<_i2.CourseSectionDto>? sections,
  }) {
    return RegistrationPlanCourseDto(
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      credits: credits ?? this.credits,
      curriculumSemester: curriculumSemester ?? this.curriculumSemester,
      isInCurrentPlan: isInCurrentPlan is bool?
          ? isInCurrentPlan
          : this.isInCurrentPlan,
      isRequired: isRequired ?? this.isRequired,
      status: status ?? this.status,
      registrationCategory: registrationCategory is String?
          ? registrationCategory
          : this.registrationCategory,
      reasonCode: reasonCode is String? ? reasonCode : this.reasonCode,
      reason: reason is String? ? reason : this.reason,
      sections: sections ?? this.sections.map((e0) => e0.copyWith()).toList(),
    );
  }
}
