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

abstract class GradeValidationErrorDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GradeValidationErrorDto._({
    this.rowNumber,
    this.studentCode,
    required this.message,
  });

  factory GradeValidationErrorDto({
    int? rowNumber,
    String? studentCode,
    required String message,
  }) = _GradeValidationErrorDtoImpl;

  factory GradeValidationErrorDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return GradeValidationErrorDto(
      rowNumber: jsonSerialization['rowNumber'] as int?,
      studentCode: jsonSerialization['studentCode'] as String?,
      message: jsonSerialization['message'] as String,
    );
  }

  /// null khi loi chung cua ca file
  int? rowNumber;

  String? studentCode;

  String message;

  /// Returns a shallow copy of this [GradeValidationErrorDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GradeValidationErrorDto copyWith({
    int? rowNumber,
    String? studentCode,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GradeValidationErrorDto',
      if (rowNumber != null) 'rowNumber': rowNumber,
      if (studentCode != null) 'studentCode': studentCode,
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GradeValidationErrorDto',
      if (rowNumber != null) 'rowNumber': rowNumber,
      if (studentCode != null) 'studentCode': studentCode,
      'message': message,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GradeValidationErrorDtoImpl extends GradeValidationErrorDto {
  _GradeValidationErrorDtoImpl({
    int? rowNumber,
    String? studentCode,
    required String message,
  }) : super._(
         rowNumber: rowNumber,
         studentCode: studentCode,
         message: message,
       );

  /// Returns a shallow copy of this [GradeValidationErrorDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GradeValidationErrorDto copyWith({
    Object? rowNumber = _Undefined,
    Object? studentCode = _Undefined,
    String? message,
  }) {
    return GradeValidationErrorDto(
      rowNumber: rowNumber is int? ? rowNumber : this.rowNumber,
      studentCode: studentCode is String? ? studentCode : this.studentCode,
      message: message ?? this.message,
    );
  }
}
