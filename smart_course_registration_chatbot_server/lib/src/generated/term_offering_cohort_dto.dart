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

abstract class TermOfferingCohortDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TermOfferingCohortDto._({
    required this.curriculumVersionId,
    required this.programCode,
    required this.admissionYear,
    this.plannedSemester,
    this.teachingPhase,
    required this.expectedStudents,
  });

  factory TermOfferingCohortDto({
    required int curriculumVersionId,
    required String programCode,
    required int admissionYear,
    int? plannedSemester,
    int? teachingPhase,
    required int expectedStudents,
  }) = _TermOfferingCohortDtoImpl;

  factory TermOfferingCohortDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return TermOfferingCohortDto(
      curriculumVersionId: jsonSerialization['curriculumVersionId'] as int,
      programCode: jsonSerialization['programCode'] as String,
      admissionYear: jsonSerialization['admissionYear'] as int,
      plannedSemester: jsonSerialization['plannedSemester'] as int?,
      teachingPhase: jsonSerialization['teachingPhase'] as int?,
      expectedStudents: jsonSerialization['expectedStudents'] as int,
    );
  }

  int curriculumVersionId;

  String programCode;

  int admissionYear;

  int? plannedSemester;

  /// Dot ghi trong CTDT cua khoa; null = khong ghi
  int? teachingPhase;

  int expectedStudents;

  /// Returns a shallow copy of this [TermOfferingCohortDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TermOfferingCohortDto copyWith({
    int? curriculumVersionId,
    String? programCode,
    int? admissionYear,
    int? plannedSemester,
    int? teachingPhase,
    int? expectedStudents,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TermOfferingCohortDto',
      'curriculumVersionId': curriculumVersionId,
      'programCode': programCode,
      'admissionYear': admissionYear,
      if (plannedSemester != null) 'plannedSemester': plannedSemester,
      if (teachingPhase != null) 'teachingPhase': teachingPhase,
      'expectedStudents': expectedStudents,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TermOfferingCohortDto',
      'curriculumVersionId': curriculumVersionId,
      'programCode': programCode,
      'admissionYear': admissionYear,
      if (plannedSemester != null) 'plannedSemester': plannedSemester,
      if (teachingPhase != null) 'teachingPhase': teachingPhase,
      'expectedStudents': expectedStudents,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TermOfferingCohortDtoImpl extends TermOfferingCohortDto {
  _TermOfferingCohortDtoImpl({
    required int curriculumVersionId,
    required String programCode,
    required int admissionYear,
    int? plannedSemester,
    int? teachingPhase,
    required int expectedStudents,
  }) : super._(
         curriculumVersionId: curriculumVersionId,
         programCode: programCode,
         admissionYear: admissionYear,
         plannedSemester: plannedSemester,
         teachingPhase: teachingPhase,
         expectedStudents: expectedStudents,
       );

  /// Returns a shallow copy of this [TermOfferingCohortDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TermOfferingCohortDto copyWith({
    int? curriculumVersionId,
    String? programCode,
    int? admissionYear,
    Object? plannedSemester = _Undefined,
    Object? teachingPhase = _Undefined,
    int? expectedStudents,
  }) {
    return TermOfferingCohortDto(
      curriculumVersionId: curriculumVersionId ?? this.curriculumVersionId,
      programCode: programCode ?? this.programCode,
      admissionYear: admissionYear ?? this.admissionYear,
      plannedSemester: plannedSemester is int?
          ? plannedSemester
          : this.plannedSemester,
      teachingPhase: teachingPhase is int? ? teachingPhase : this.teachingPhase,
      expectedStudents: expectedStudents ?? this.expectedStudents,
    );
  }
}
