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
import 'term_offering_cohort_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class TermOfferingPhaseDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TermOfferingPhaseDto._({
    this.teachingPhase,
    required this.expectedStudents,
    required this.cohorts,
  });

  factory TermOfferingPhaseDto({
    int? teachingPhase,
    required int expectedStudents,
    required List<_i2.TermOfferingCohortDto> cohorts,
  }) = _TermOfferingPhaseDtoImpl;

  factory TermOfferingPhaseDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return TermOfferingPhaseDto(
      teachingPhase: jsonSerialization['teachingPhase'] as int?,
      expectedStudents: jsonSerialization['expectedStudents'] as int,
      cohorts: _i3.Protocol().deserialize<List<_i2.TermOfferingCohortDto>>(
        jsonSerialization['cohorts'],
      ),
    );
  }

  /// 1, 2 hoac null (CTDT khong ghi)
  int? teachingPhase;

  int expectedStudents;

  List<_i2.TermOfferingCohortDto> cohorts;

  /// Returns a shallow copy of this [TermOfferingPhaseDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TermOfferingPhaseDto copyWith({
    int? teachingPhase,
    int? expectedStudents,
    List<_i2.TermOfferingCohortDto>? cohorts,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TermOfferingPhaseDto',
      if (teachingPhase != null) 'teachingPhase': teachingPhase,
      'expectedStudents': expectedStudents,
      'cohorts': cohorts.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TermOfferingPhaseDto',
      if (teachingPhase != null) 'teachingPhase': teachingPhase,
      'expectedStudents': expectedStudents,
      'cohorts': cohorts.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TermOfferingPhaseDtoImpl extends TermOfferingPhaseDto {
  _TermOfferingPhaseDtoImpl({
    int? teachingPhase,
    required int expectedStudents,
    required List<_i2.TermOfferingCohortDto> cohorts,
  }) : super._(
         teachingPhase: teachingPhase,
         expectedStudents: expectedStudents,
         cohorts: cohorts,
       );

  /// Returns a shallow copy of this [TermOfferingPhaseDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TermOfferingPhaseDto copyWith({
    Object? teachingPhase = _Undefined,
    int? expectedStudents,
    List<_i2.TermOfferingCohortDto>? cohorts,
  }) {
    return TermOfferingPhaseDto(
      teachingPhase: teachingPhase is int? ? teachingPhase : this.teachingPhase,
      expectedStudents: expectedStudents ?? this.expectedStudents,
      cohorts: cohorts ?? this.cohorts.map((e0) => e0.copyWith()).toList(),
    );
  }
}
