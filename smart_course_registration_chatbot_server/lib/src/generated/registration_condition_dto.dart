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

abstract class RegistrationConditionDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RegistrationConditionDto._({
    required this.code,
    required this.title,
    required this.status,
    required this.isBlocking,
    required this.message,
    this.errorCode,
  });

  factory RegistrationConditionDto({
    required String code,
    required String title,
    required String status,
    required bool isBlocking,
    required String message,
    String? errorCode,
  }) = _RegistrationConditionDtoImpl;

  factory RegistrationConditionDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RegistrationConditionDto(
      code: jsonSerialization['code'] as String,
      title: jsonSerialization['title'] as String,
      status: jsonSerialization['status'] as String,
      isBlocking: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['isBlocking'],
      ),
      message: jsonSerialization['message'] as String,
      errorCode: jsonSerialization['errorCode'] as String?,
    );
  }

  String code;

  String title;

  String status;

  bool isBlocking;

  String message;

  String? errorCode;

  /// Returns a shallow copy of this [RegistrationConditionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegistrationConditionDto copyWith({
    String? code,
    String? title,
    String? status,
    bool? isBlocking,
    String? message,
    String? errorCode,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegistrationConditionDto',
      'code': code,
      'title': title,
      'status': status,
      'isBlocking': isBlocking,
      'message': message,
      if (errorCode != null) 'errorCode': errorCode,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RegistrationConditionDto',
      'code': code,
      'title': title,
      'status': status,
      'isBlocking': isBlocking,
      'message': message,
      if (errorCode != null) 'errorCode': errorCode,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RegistrationConditionDtoImpl extends RegistrationConditionDto {
  _RegistrationConditionDtoImpl({
    required String code,
    required String title,
    required String status,
    required bool isBlocking,
    required String message,
    String? errorCode,
  }) : super._(
         code: code,
         title: title,
         status: status,
         isBlocking: isBlocking,
         message: message,
         errorCode: errorCode,
       );

  /// Returns a shallow copy of this [RegistrationConditionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegistrationConditionDto copyWith({
    String? code,
    String? title,
    String? status,
    bool? isBlocking,
    String? message,
    Object? errorCode = _Undefined,
  }) {
    return RegistrationConditionDto(
      code: code ?? this.code,
      title: title ?? this.title,
      status: status ?? this.status,
      isBlocking: isBlocking ?? this.isBlocking,
      message: message ?? this.message,
      errorCode: errorCode is String? ? errorCode : this.errorCode,
    );
  }
}
