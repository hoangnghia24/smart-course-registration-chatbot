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
import 'term_offering_phase_dto.dart' as _i2;
import 'term_offering_cohort_dto.dart' as _i3;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i4;

abstract class TermOfferingItemDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TermOfferingItemDto._({
    required this.courseId,
    required this.code,
    required this.name,
    required this.credits,
    this.teachingPhase,
    required this.phaseConflict,
    required this.phaseOptions,
    required this.expectedStudents,
    required this.cohorts,
    required this.alreadyOffered,
    required this.existingSectionCount,
    required this.existingSectionCountPhase1,
    required this.existingSectionCountPhase2,
    required this.suggestedSessionPeriods,
    required this.canOpenOnline,
  });

  factory TermOfferingItemDto({
    required int courseId,
    required String code,
    required String name,
    required int credits,
    int? teachingPhase,
    required bool phaseConflict,
    required List<_i2.TermOfferingPhaseDto> phaseOptions,
    required int expectedStudents,
    required List<_i3.TermOfferingCohortDto> cohorts,
    required bool alreadyOffered,
    required int existingSectionCount,
    required int existingSectionCountPhase1,
    required int existingSectionCountPhase2,
    required int suggestedSessionPeriods,
    required bool canOpenOnline,
  }) = _TermOfferingItemDtoImpl;

  factory TermOfferingItemDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return TermOfferingItemDto(
      courseId: jsonSerialization['courseId'] as int,
      code: jsonSerialization['code'] as String,
      name: jsonSerialization['name'] as String,
      credits: jsonSerialization['credits'] as int,
      teachingPhase: jsonSerialization['teachingPhase'] as int?,
      phaseConflict: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['phaseConflict'],
      ),
      phaseOptions: _i4.Protocol().deserialize<List<_i2.TermOfferingPhaseDto>>(
        jsonSerialization['phaseOptions'],
      ),
      expectedStudents: jsonSerialization['expectedStudents'] as int,
      cohorts: _i4.Protocol().deserialize<List<_i3.TermOfferingCohortDto>>(
        jsonSerialization['cohorts'],
      ),
      alreadyOffered: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['alreadyOffered'],
      ),
      existingSectionCount: jsonSerialization['existingSectionCount'] as int,
      existingSectionCountPhase1:
          jsonSerialization['existingSectionCountPhase1'] as int,
      existingSectionCountPhase2:
          jsonSerialization['existingSectionCountPhase2'] as int,
      suggestedSessionPeriods:
          jsonSerialization['suggestedSessionPeriods'] as int,
      canOpenOnline: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['canOpenOnline'],
      ),
    );
  }

  int courseId;

  String code;

  String name;

  int credits;

  /// Dot de xuat; null = khong CTDT nao ghi, Admin phai chon
  int? teachingPhase;

  /// Co khoa ghi dot 1 va co khoa ghi dot 2
  bool phaseConflict;

  List<_i2.TermOfferingPhaseDto> phaseOptions;

  /// Chi sinh vien dung tien do, chua hoc dat mon va da dat mon tien quyet
  int expectedStudents;

  List<_i3.TermOfferingCohortDto> cohorts;

  /// Da duoc chon mo trong hoc ky
  bool alreadyOffered;

  /// Lop chua huy = dot 1 + dot 2
  int existingSectionCount;

  int existingSectionCountPhase1;

  int existingSectionCountPhase2;

  /// 5 = mon co thuc hanh, 3 = mon khac
  int suggestedSessionPeriods;

  bool canOpenOnline;

  /// Returns a shallow copy of this [TermOfferingItemDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TermOfferingItemDto copyWith({
    int? courseId,
    String? code,
    String? name,
    int? credits,
    int? teachingPhase,
    bool? phaseConflict,
    List<_i2.TermOfferingPhaseDto>? phaseOptions,
    int? expectedStudents,
    List<_i3.TermOfferingCohortDto>? cohorts,
    bool? alreadyOffered,
    int? existingSectionCount,
    int? existingSectionCountPhase1,
    int? existingSectionCountPhase2,
    int? suggestedSessionPeriods,
    bool? canOpenOnline,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TermOfferingItemDto',
      'courseId': courseId,
      'code': code,
      'name': name,
      'credits': credits,
      if (teachingPhase != null) 'teachingPhase': teachingPhase,
      'phaseConflict': phaseConflict,
      'phaseOptions': phaseOptions.toJson(valueToJson: (v) => v.toJson()),
      'expectedStudents': expectedStudents,
      'cohorts': cohorts.toJson(valueToJson: (v) => v.toJson()),
      'alreadyOffered': alreadyOffered,
      'existingSectionCount': existingSectionCount,
      'existingSectionCountPhase1': existingSectionCountPhase1,
      'existingSectionCountPhase2': existingSectionCountPhase2,
      'suggestedSessionPeriods': suggestedSessionPeriods,
      'canOpenOnline': canOpenOnline,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TermOfferingItemDto',
      'courseId': courseId,
      'code': code,
      'name': name,
      'credits': credits,
      if (teachingPhase != null) 'teachingPhase': teachingPhase,
      'phaseConflict': phaseConflict,
      'phaseOptions': phaseOptions.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'expectedStudents': expectedStudents,
      'cohorts': cohorts.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'alreadyOffered': alreadyOffered,
      'existingSectionCount': existingSectionCount,
      'existingSectionCountPhase1': existingSectionCountPhase1,
      'existingSectionCountPhase2': existingSectionCountPhase2,
      'suggestedSessionPeriods': suggestedSessionPeriods,
      'canOpenOnline': canOpenOnline,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TermOfferingItemDtoImpl extends TermOfferingItemDto {
  _TermOfferingItemDtoImpl({
    required int courseId,
    required String code,
    required String name,
    required int credits,
    int? teachingPhase,
    required bool phaseConflict,
    required List<_i2.TermOfferingPhaseDto> phaseOptions,
    required int expectedStudents,
    required List<_i3.TermOfferingCohortDto> cohorts,
    required bool alreadyOffered,
    required int existingSectionCount,
    required int existingSectionCountPhase1,
    required int existingSectionCountPhase2,
    required int suggestedSessionPeriods,
    required bool canOpenOnline,
  }) : super._(
         courseId: courseId,
         code: code,
         name: name,
         credits: credits,
         teachingPhase: teachingPhase,
         phaseConflict: phaseConflict,
         phaseOptions: phaseOptions,
         expectedStudents: expectedStudents,
         cohorts: cohorts,
         alreadyOffered: alreadyOffered,
         existingSectionCount: existingSectionCount,
         existingSectionCountPhase1: existingSectionCountPhase1,
         existingSectionCountPhase2: existingSectionCountPhase2,
         suggestedSessionPeriods: suggestedSessionPeriods,
         canOpenOnline: canOpenOnline,
       );

  /// Returns a shallow copy of this [TermOfferingItemDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TermOfferingItemDto copyWith({
    int? courseId,
    String? code,
    String? name,
    int? credits,
    Object? teachingPhase = _Undefined,
    bool? phaseConflict,
    List<_i2.TermOfferingPhaseDto>? phaseOptions,
    int? expectedStudents,
    List<_i3.TermOfferingCohortDto>? cohorts,
    bool? alreadyOffered,
    int? existingSectionCount,
    int? existingSectionCountPhase1,
    int? existingSectionCountPhase2,
    int? suggestedSessionPeriods,
    bool? canOpenOnline,
  }) {
    return TermOfferingItemDto(
      courseId: courseId ?? this.courseId,
      code: code ?? this.code,
      name: name ?? this.name,
      credits: credits ?? this.credits,
      teachingPhase: teachingPhase is int? ? teachingPhase : this.teachingPhase,
      phaseConflict: phaseConflict ?? this.phaseConflict,
      phaseOptions:
          phaseOptions ?? this.phaseOptions.map((e0) => e0.copyWith()).toList(),
      expectedStudents: expectedStudents ?? this.expectedStudents,
      cohorts: cohorts ?? this.cohorts.map((e0) => e0.copyWith()).toList(),
      alreadyOffered: alreadyOffered ?? this.alreadyOffered,
      existingSectionCount: existingSectionCount ?? this.existingSectionCount,
      existingSectionCountPhase1:
          existingSectionCountPhase1 ?? this.existingSectionCountPhase1,
      existingSectionCountPhase2:
          existingSectionCountPhase2 ?? this.existingSectionCountPhase2,
      suggestedSessionPeriods:
          suggestedSessionPeriods ?? this.suggestedSessionPeriods,
      canOpenOnline: canOpenOnline ?? this.canOpenOnline,
    );
  }
}
