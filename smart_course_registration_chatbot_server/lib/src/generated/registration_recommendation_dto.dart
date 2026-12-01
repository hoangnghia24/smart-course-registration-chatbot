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

abstract class RegistrationRecommendationDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RegistrationRecommendationDto._({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.curriculumSemester,
    required this.isRequired,
    required this.reasonCode,
    required this.reason,
    required this.sections,
  });

  factory RegistrationRecommendationDto({
    required int courseId,
    required String courseCode,
    required String courseName,
    required int credits,
    required int curriculumSemester,
    required bool isRequired,
    required String reasonCode,
    required String reason,
    required List<_i2.CourseSectionDto> sections,
  }) = _RegistrationRecommendationDtoImpl;

  factory RegistrationRecommendationDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RegistrationRecommendationDto(
      courseId: jsonSerialization['courseId'] as int,
      courseCode: jsonSerialization['courseCode'] as String,
      courseName: jsonSerialization['courseName'] as String,
      credits: jsonSerialization['credits'] as int,
      curriculumSemester: jsonSerialization['curriculumSemester'] as int,
      isRequired: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['isRequired'],
      ),
      reasonCode: jsonSerialization['reasonCode'] as String,
      reason: jsonSerialization['reason'] as String,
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

  bool isRequired;

  String reasonCode;

  String reason;

  List<_i2.CourseSectionDto> sections;

  /// Returns a shallow copy of this [RegistrationRecommendationDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegistrationRecommendationDto copyWith({
    int? courseId,
    String? courseCode,
    String? courseName,
    int? credits,
    int? curriculumSemester,
    bool? isRequired,
    String? reasonCode,
    String? reason,
    List<_i2.CourseSectionDto>? sections,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegistrationRecommendationDto',
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'credits': credits,
      'curriculumSemester': curriculumSemester,
      'isRequired': isRequired,
      'reasonCode': reasonCode,
      'reason': reason,
      'sections': sections.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RegistrationRecommendationDto',
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'credits': credits,
      'curriculumSemester': curriculumSemester,
      'isRequired': isRequired,
      'reasonCode': reasonCode,
      'reason': reason,
      'sections': sections.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _RegistrationRecommendationDtoImpl extends RegistrationRecommendationDto {
  _RegistrationRecommendationDtoImpl({
    required int courseId,
    required String courseCode,
    required String courseName,
    required int credits,
    required int curriculumSemester,
    required bool isRequired,
    required String reasonCode,
    required String reason,
    required List<_i2.CourseSectionDto> sections,
  }) : super._(
         courseId: courseId,
         courseCode: courseCode,
         courseName: courseName,
         credits: credits,
         curriculumSemester: curriculumSemester,
         isRequired: isRequired,
         reasonCode: reasonCode,
         reason: reason,
         sections: sections,
       );

  /// Returns a shallow copy of this [RegistrationRecommendationDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegistrationRecommendationDto copyWith({
    int? courseId,
    String? courseCode,
    String? courseName,
    int? credits,
    int? curriculumSemester,
    bool? isRequired,
    String? reasonCode,
    String? reason,
    List<_i2.CourseSectionDto>? sections,
  }) {
    return RegistrationRecommendationDto(
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      credits: credits ?? this.credits,
      curriculumSemester: curriculumSemester ?? this.curriculumSemester,
      isRequired: isRequired ?? this.isRequired,
      reasonCode: reasonCode ?? this.reasonCode,
      reason: reason ?? this.reason,
      sections: sections ?? this.sections.map((e0) => e0.copyWith()).toList(),
    );
  }
}
