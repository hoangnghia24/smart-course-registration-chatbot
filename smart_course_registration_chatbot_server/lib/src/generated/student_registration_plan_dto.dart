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
import 'academic_term.dart' as _i2;
import 'registration_plan_course_dto.dart' as _i3;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i4;

abstract class StudentRegistrationPlanDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StudentRegistrationPlanDto._({
    required this.term,
    this.plannedSemester,
    required this.planResolutionStatus,
    this.planResolutionMessage,
    required this.registrationOpen,
    required this.maxAllowedCredits,
    required this.registeredCredits,
    required this.courses,
  });

  factory StudentRegistrationPlanDto({
    required _i2.AcademicTerm term,
    int? plannedSemester,
    required String planResolutionStatus,
    String? planResolutionMessage,
    required bool registrationOpen,
    required double maxAllowedCredits,
    required double registeredCredits,
    required List<_i3.RegistrationPlanCourseDto> courses,
  }) = _StudentRegistrationPlanDtoImpl;

  factory StudentRegistrationPlanDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return StudentRegistrationPlanDto(
      term: _i4.Protocol().deserialize<_i2.AcademicTerm>(
        jsonSerialization['term'],
      ),
      plannedSemester: jsonSerialization['plannedSemester'] as int?,
      planResolutionStatus: jsonSerialization['planResolutionStatus'] as String,
      planResolutionMessage:
          jsonSerialization['planResolutionMessage'] as String?,
      registrationOpen: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['registrationOpen'],
      ),
      maxAllowedCredits: (jsonSerialization['maxAllowedCredits'] as num)
          .toDouble(),
      registeredCredits: (jsonSerialization['registeredCredits'] as num)
          .toDouble(),
      courses: _i4.Protocol().deserialize<List<_i3.RegistrationPlanCourseDto>>(
        jsonSerialization['courses'],
      ),
    );
  }

  _i2.AcademicTerm term;

  int? plannedSemester;

  String planResolutionStatus;

  String? planResolutionMessage;

  bool registrationOpen;

  double maxAllowedCredits;

  double registeredCredits;

  List<_i3.RegistrationPlanCourseDto> courses;

  /// Returns a shallow copy of this [StudentRegistrationPlanDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StudentRegistrationPlanDto copyWith({
    _i2.AcademicTerm? term,
    int? plannedSemester,
    String? planResolutionStatus,
    String? planResolutionMessage,
    bool? registrationOpen,
    double? maxAllowedCredits,
    double? registeredCredits,
    List<_i3.RegistrationPlanCourseDto>? courses,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudentRegistrationPlanDto',
      'term': term.toJson(),
      if (plannedSemester != null) 'plannedSemester': plannedSemester,
      'planResolutionStatus': planResolutionStatus,
      if (planResolutionMessage != null)
        'planResolutionMessage': planResolutionMessage,
      'registrationOpen': registrationOpen,
      'maxAllowedCredits': maxAllowedCredits,
      'registeredCredits': registeredCredits,
      'courses': courses.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudentRegistrationPlanDto',
      'term': term.toJsonForProtocol(),
      if (plannedSemester != null) 'plannedSemester': plannedSemester,
      'planResolutionStatus': planResolutionStatus,
      if (planResolutionMessage != null)
        'planResolutionMessage': planResolutionMessage,
      'registrationOpen': registrationOpen,
      'maxAllowedCredits': maxAllowedCredits,
      'registeredCredits': registeredCredits,
      'courses': courses.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StudentRegistrationPlanDtoImpl extends StudentRegistrationPlanDto {
  _StudentRegistrationPlanDtoImpl({
    required _i2.AcademicTerm term,
    int? plannedSemester,
    required String planResolutionStatus,
    String? planResolutionMessage,
    required bool registrationOpen,
    required double maxAllowedCredits,
    required double registeredCredits,
    required List<_i3.RegistrationPlanCourseDto> courses,
  }) : super._(
         term: term,
         plannedSemester: plannedSemester,
         planResolutionStatus: planResolutionStatus,
         planResolutionMessage: planResolutionMessage,
         registrationOpen: registrationOpen,
         maxAllowedCredits: maxAllowedCredits,
         registeredCredits: registeredCredits,
         courses: courses,
       );

  /// Returns a shallow copy of this [StudentRegistrationPlanDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StudentRegistrationPlanDto copyWith({
    _i2.AcademicTerm? term,
    Object? plannedSemester = _Undefined,
    String? planResolutionStatus,
    Object? planResolutionMessage = _Undefined,
    bool? registrationOpen,
    double? maxAllowedCredits,
    double? registeredCredits,
    List<_i3.RegistrationPlanCourseDto>? courses,
  }) {
    return StudentRegistrationPlanDto(
      term: term ?? this.term.copyWith(),
      plannedSemester: plannedSemester is int?
          ? plannedSemester
          : this.plannedSemester,
      planResolutionStatus: planResolutionStatus ?? this.planResolutionStatus,
      planResolutionMessage: planResolutionMessage is String?
          ? planResolutionMessage
          : this.planResolutionMessage,
      registrationOpen: registrationOpen ?? this.registrationOpen,
      maxAllowedCredits: maxAllowedCredits ?? this.maxAllowedCredits,
      registeredCredits: registeredCredits ?? this.registeredCredits,
      courses: courses ?? this.courses.map((e0) => e0.copyWith()).toList(),
    );
  }
}
