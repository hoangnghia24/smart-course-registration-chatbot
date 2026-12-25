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

/// F19 - Diem giang vien sua tren ung dung cho mot sinh vien. Cot de trong la
/// chua nhap; ca ba cot trong thi bo diem dang luu tam cua sinh vien do.
abstract class GradeDraftInput
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GradeDraftInput._({
    required this.enrollmentId,
    this.processScore,
    this.finalExamScore,
    this.totalScore,
  });

  factory GradeDraftInput({
    required int enrollmentId,
    double? processScore,
    double? finalExamScore,
    double? totalScore,
  }) = _GradeDraftInputImpl;

  factory GradeDraftInput.fromJson(Map<String, dynamic> jsonSerialization) {
    return GradeDraftInput(
      enrollmentId: jsonSerialization['enrollmentId'] as int,
      processScore: (jsonSerialization['processScore'] as num?)?.toDouble(),
      finalExamScore: (jsonSerialization['finalExamScore'] as num?)?.toDouble(),
      totalScore: (jsonSerialization['totalScore'] as num?)?.toDouble(),
    );
  }

  int enrollmentId;

  double? processScore;

  double? finalExamScore;

  double? totalScore;

  /// Returns a shallow copy of this [GradeDraftInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GradeDraftInput copyWith({
    int? enrollmentId,
    double? processScore,
    double? finalExamScore,
    double? totalScore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GradeDraftInput',
      'enrollmentId': enrollmentId,
      if (processScore != null) 'processScore': processScore,
      if (finalExamScore != null) 'finalExamScore': finalExamScore,
      if (totalScore != null) 'totalScore': totalScore,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GradeDraftInput',
      'enrollmentId': enrollmentId,
      if (processScore != null) 'processScore': processScore,
      if (finalExamScore != null) 'finalExamScore': finalExamScore,
      if (totalScore != null) 'totalScore': totalScore,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GradeDraftInputImpl extends GradeDraftInput {
  _GradeDraftInputImpl({
    required int enrollmentId,
    double? processScore,
    double? finalExamScore,
    double? totalScore,
  }) : super._(
         enrollmentId: enrollmentId,
         processScore: processScore,
         finalExamScore: finalExamScore,
         totalScore: totalScore,
       );

  /// Returns a shallow copy of this [GradeDraftInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GradeDraftInput copyWith({
    int? enrollmentId,
    Object? processScore = _Undefined,
    Object? finalExamScore = _Undefined,
    Object? totalScore = _Undefined,
  }) {
    return GradeDraftInput(
      enrollmentId: enrollmentId ?? this.enrollmentId,
      processScore: processScore is double? ? processScore : this.processScore,
      finalExamScore: finalExamScore is double?
          ? finalExamScore
          : this.finalExamScore,
      totalScore: totalScore is double? ? totalScore : this.totalScore,
    );
  }
}
