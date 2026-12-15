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
import 'grade_preview_row_dto.dart' as _i2;
import 'grade_validation_error_dto.dart' as _i3;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i4;

/// Ket qua kiem tra file diem truoc khi tai len
abstract class GradePreviewDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GradePreviewDto._({
    required this.totalStudents,
    required this.validRows,
    required this.errorRows,
    required this.isValid,
    required this.rows,
    required this.errors,
  });

  factory GradePreviewDto({
    required int totalStudents,
    required int validRows,
    required int errorRows,
    required bool isValid,
    required List<_i2.GradePreviewRowDto> rows,
    required List<_i3.GradeValidationErrorDto> errors,
  }) = _GradePreviewDtoImpl;

  factory GradePreviewDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return GradePreviewDto(
      totalStudents: jsonSerialization['totalStudents'] as int,
      validRows: jsonSerialization['validRows'] as int,
      errorRows: jsonSerialization['errorRows'] as int,
      isValid: _i1.BoolJsonExtension.fromJson(jsonSerialization['isValid']),
      rows: _i4.Protocol().deserialize<List<_i2.GradePreviewRowDto>>(
        jsonSerialization['rows'],
      ),
      errors: _i4.Protocol().deserialize<List<_i3.GradeValidationErrorDto>>(
        jsonSerialization['errors'],
      ),
    );
  }

  int totalStudents;

  int validRows;

  int errorRows;

  bool isValid;

  List<_i2.GradePreviewRowDto> rows;

  List<_i3.GradeValidationErrorDto> errors;

  /// Returns a shallow copy of this [GradePreviewDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GradePreviewDto copyWith({
    int? totalStudents,
    int? validRows,
    int? errorRows,
    bool? isValid,
    List<_i2.GradePreviewRowDto>? rows,
    List<_i3.GradeValidationErrorDto>? errors,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GradePreviewDto',
      'totalStudents': totalStudents,
      'validRows': validRows,
      'errorRows': errorRows,
      'isValid': isValid,
      'rows': rows.toJson(valueToJson: (v) => v.toJson()),
      'errors': errors.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GradePreviewDto',
      'totalStudents': totalStudents,
      'validRows': validRows,
      'errorRows': errorRows,
      'isValid': isValid,
      'rows': rows.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'errors': errors.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _GradePreviewDtoImpl extends GradePreviewDto {
  _GradePreviewDtoImpl({
    required int totalStudents,
    required int validRows,
    required int errorRows,
    required bool isValid,
    required List<_i2.GradePreviewRowDto> rows,
    required List<_i3.GradeValidationErrorDto> errors,
  }) : super._(
         totalStudents: totalStudents,
         validRows: validRows,
         errorRows: errorRows,
         isValid: isValid,
         rows: rows,
         errors: errors,
       );

  /// Returns a shallow copy of this [GradePreviewDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GradePreviewDto copyWith({
    int? totalStudents,
    int? validRows,
    int? errorRows,
    bool? isValid,
    List<_i2.GradePreviewRowDto>? rows,
    List<_i3.GradeValidationErrorDto>? errors,
  }) {
    return GradePreviewDto(
      totalStudents: totalStudents ?? this.totalStudents,
      validRows: validRows ?? this.validRows,
      errorRows: errorRows ?? this.errorRows,
      isValid: isValid ?? this.isValid,
      rows: rows ?? this.rows.map((e0) => e0.copyWith()).toList(),
      errors: errors ?? this.errors.map((e0) => e0.copyWith()).toList(),
    );
  }
}
