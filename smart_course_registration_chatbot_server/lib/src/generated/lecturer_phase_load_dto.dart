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

abstract class LecturerPhaseLoadDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LecturerPhaseLoadDto._({
    required this.existingPeriods,
    required this.plannedPeriods,
    required this.totalPeriods,
    required this.estimatedPeriods,
    required this.sectionCount,
  });

  factory LecturerPhaseLoadDto({
    required int existingPeriods,
    required int plannedPeriods,
    required int totalPeriods,
    required int estimatedPeriods,
    required int sectionCount,
  }) = _LecturerPhaseLoadDtoImpl;

  factory LecturerPhaseLoadDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return LecturerPhaseLoadDto(
      existingPeriods: jsonSerialization['existingPeriods'] as int,
      plannedPeriods: jsonSerialization['plannedPeriods'] as int,
      totalPeriods: jsonSerialization['totalPeriods'] as int,
      estimatedPeriods: jsonSerialization['estimatedPeriods'] as int,
      sectionCount: jsonSerialization['sectionCount'] as int,
    );
  }

  /// Tiet/tuan cua lop da co trong DB
  int existingPeriods;

  /// Tiet/tuan cua lop trong ban nhap
  int plannedPeriods;

  int totalPeriods;

  /// Phan cua total la uoc luong (lop chua co lich)
  int estimatedPeriods;

  int sectionCount;

  /// Returns a shallow copy of this [LecturerPhaseLoadDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LecturerPhaseLoadDto copyWith({
    int? existingPeriods,
    int? plannedPeriods,
    int? totalPeriods,
    int? estimatedPeriods,
    int? sectionCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LecturerPhaseLoadDto',
      'existingPeriods': existingPeriods,
      'plannedPeriods': plannedPeriods,
      'totalPeriods': totalPeriods,
      'estimatedPeriods': estimatedPeriods,
      'sectionCount': sectionCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LecturerPhaseLoadDto',
      'existingPeriods': existingPeriods,
      'plannedPeriods': plannedPeriods,
      'totalPeriods': totalPeriods,
      'estimatedPeriods': estimatedPeriods,
      'sectionCount': sectionCount,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _LecturerPhaseLoadDtoImpl extends LecturerPhaseLoadDto {
  _LecturerPhaseLoadDtoImpl({
    required int existingPeriods,
    required int plannedPeriods,
    required int totalPeriods,
    required int estimatedPeriods,
    required int sectionCount,
  }) : super._(
         existingPeriods: existingPeriods,
         plannedPeriods: plannedPeriods,
         totalPeriods: totalPeriods,
         estimatedPeriods: estimatedPeriods,
         sectionCount: sectionCount,
       );

  /// Returns a shallow copy of this [LecturerPhaseLoadDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LecturerPhaseLoadDto copyWith({
    int? existingPeriods,
    int? plannedPeriods,
    int? totalPeriods,
    int? estimatedPeriods,
    int? sectionCount,
  }) {
    return LecturerPhaseLoadDto(
      existingPeriods: existingPeriods ?? this.existingPeriods,
      plannedPeriods: plannedPeriods ?? this.plannedPeriods,
      totalPeriods: totalPeriods ?? this.totalPeriods,
      estimatedPeriods: estimatedPeriods ?? this.estimatedPeriods,
      sectionCount: sectionCount ?? this.sectionCount,
    );
  }
}
