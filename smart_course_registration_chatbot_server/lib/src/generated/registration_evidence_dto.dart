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

abstract class RegistrationEvidenceDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RegistrationEvidenceDto._({
    required this.code,
    required this.value,
    this.sectionId,
  });

  factory RegistrationEvidenceDto({
    required String code,
    required String value,
    int? sectionId,
  }) = _RegistrationEvidenceDtoImpl;

  factory RegistrationEvidenceDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RegistrationEvidenceDto(
      code: jsonSerialization['code'] as String,
      value: jsonSerialization['value'] as String,
      sectionId: jsonSerialization['sectionId'] as int?,
    );
  }

  /// CURRICULUM_REQUIREMENT, ACADEMIC_STATUS, CREDIT_LIMIT.
  String code;

  String value;

  /// Co gia tri khi du kien thuoc mot lop cu the.
  int? sectionId;

  /// Returns a shallow copy of this [RegistrationEvidenceDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegistrationEvidenceDto copyWith({
    String? code,
    String? value,
    int? sectionId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegistrationEvidenceDto',
      'code': code,
      'value': value,
      if (sectionId != null) 'sectionId': sectionId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RegistrationEvidenceDto',
      'code': code,
      'value': value,
      if (sectionId != null) 'sectionId': sectionId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RegistrationEvidenceDtoImpl extends RegistrationEvidenceDto {
  _RegistrationEvidenceDtoImpl({
    required String code,
    required String value,
    int? sectionId,
  }) : super._(
         code: code,
         value: value,
         sectionId: sectionId,
       );

  /// Returns a shallow copy of this [RegistrationEvidenceDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegistrationEvidenceDto copyWith({
    String? code,
    String? value,
    Object? sectionId = _Undefined,
  }) {
    return RegistrationEvidenceDto(
      code: code ?? this.code,
      value: value ?? this.value,
      sectionId: sectionId is int? ? sectionId : this.sectionId,
    );
  }
}
