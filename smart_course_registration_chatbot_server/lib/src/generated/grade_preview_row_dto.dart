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

abstract class GradePreviewRowDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GradePreviewRowDto._({
    required this.rowNumber,
    required this.studentCode,
    required this.studentName,
    this.processScore,
    this.finalExamScore,
    this.totalScore,
  });

  factory GradePreviewRowDto({
    required int rowNumber,
    required String studentCode,
    required String studentName,
    double? processScore,
    double? finalExamScore,
    double? totalScore,
  }) = _GradePreviewRowDtoImpl;

  factory GradePreviewRowDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return GradePreviewRowDto(
      rowNumber: jsonSerialization['rowNumber'] as int,
      studentCode: jsonSerialization['studentCode'] as String,
      studentName: jsonSerialization['studentName'] as String,
      processScore: (jsonSerialization['processScore'] as num?)?.toDouble(),
      finalExamScore: (jsonSerialization['finalExamScore'] as num?)?.toDouble(),
      totalScore: (jsonSerialization['totalScore'] as num?)?.toDouble(),
    );
  }

  int rowNumber;

  String studentCode;

  String studentName;

  double? processScore;

  double? finalExamScore;

  double? totalScore;

  /// Returns a shallow copy of this [GradePreviewRowDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GradePreviewRowDto copyWith({
    int? rowNumber,
    String? studentCode,
    String? studentName,
    double? processScore,
    double? finalExamScore,
    double? totalScore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GradePreviewRowDto',
      'rowNumber': rowNumber,
      'studentCode': studentCode,
      'studentName': studentName,
      if (processScore != null) 'processScore': processScore,
      if (finalExamScore != null) 'finalExamScore': finalExamScore,
      if (totalScore != null) 'totalScore': totalScore,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GradePreviewRowDto',
      'rowNumber': rowNumber,
      'studentCode': studentCode,
      'studentName': studentName,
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

class _GradePreviewRowDtoImpl extends GradePreviewRowDto {
  _GradePreviewRowDtoImpl({
    required int rowNumber,
    required String studentCode,
    required String studentName,
    double? processScore,
    double? finalExamScore,
    double? totalScore,
  }) : super._(
         rowNumber: rowNumber,
         studentCode: studentCode,
         studentName: studentName,
         processScore: processScore,
         finalExamScore: finalExamScore,
         totalScore: totalScore,
       );

  /// Returns a shallow copy of this [GradePreviewRowDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GradePreviewRowDto copyWith({
    int? rowNumber,
    String? studentCode,
    String? studentName,
    Object? processScore = _Undefined,
    Object? finalExamScore = _Undefined,
    Object? totalScore = _Undefined,
  }) {
    return GradePreviewRowDto(
      rowNumber: rowNumber ?? this.rowNumber,
      studentCode: studentCode ?? this.studentCode,
      studentName: studentName ?? this.studentName,
      processScore: processScore is double? ? processScore : this.processScore,
      finalExamScore: finalExamScore is double?
          ? finalExamScore
          : this.finalExamScore,
      totalScore: totalScore is double? ? totalScore : this.totalScore,
    );
  }
}
