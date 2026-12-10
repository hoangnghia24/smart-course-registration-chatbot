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
import 'academic_term.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class RegistrationContextDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RegistrationContextDto._({
    required this.status,
    this.term,
    required this.serverTime,
    this.windowType,
    this.windowStartAt,
    this.windowEndAt,
  });

  factory RegistrationContextDto({
    required String status,
    _i2.AcademicTerm? term,
    required DateTime serverTime,
    String? windowType,
    DateTime? windowStartAt,
    DateTime? windowEndAt,
  }) = _RegistrationContextDtoImpl;

  factory RegistrationContextDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RegistrationContextDto(
      status: jsonSerialization['status'] as String,
      term: jsonSerialization['term'] == null
          ? null
          : _i3.Protocol().deserialize<_i2.AcademicTerm>(
              jsonSerialization['term'],
            ),
      serverTime: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['serverTime'],
      ),
      windowType: jsonSerialization['windowType'] as String?,
      windowStartAt: jsonSerialization['windowStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['windowStartAt'],
            ),
      windowEndAt: jsonSerialization['windowEndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['windowEndAt'],
            ),
    );
  }

  /// OPEN, CLOSED, MULTIPLE_OPEN_TERMS.
  String status;

  _i2.AcademicTerm? term;

  DateTime serverTime;

  /// INITIAL or ADJUSTMENT when OPEN.
  String? windowType;

  DateTime? windowStartAt;

  DateTime? windowEndAt;

  /// Returns a shallow copy of this [RegistrationContextDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegistrationContextDto copyWith({
    String? status,
    _i2.AcademicTerm? term,
    DateTime? serverTime,
    String? windowType,
    DateTime? windowStartAt,
    DateTime? windowEndAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegistrationContextDto',
      'status': status,
      if (term != null) 'term': term?.toJson(),
      'serverTime': serverTime.toJson(),
      if (windowType != null) 'windowType': windowType,
      if (windowStartAt != null) 'windowStartAt': windowStartAt?.toJson(),
      if (windowEndAt != null) 'windowEndAt': windowEndAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RegistrationContextDto',
      'status': status,
      if (term != null) 'term': term?.toJsonForProtocol(),
      'serverTime': serverTime.toJson(),
      if (windowType != null) 'windowType': windowType,
      if (windowStartAt != null) 'windowStartAt': windowStartAt?.toJson(),
      if (windowEndAt != null) 'windowEndAt': windowEndAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RegistrationContextDtoImpl extends RegistrationContextDto {
  _RegistrationContextDtoImpl({
    required String status,
    _i2.AcademicTerm? term,
    required DateTime serverTime,
    String? windowType,
    DateTime? windowStartAt,
    DateTime? windowEndAt,
  }) : super._(
         status: status,
         term: term,
         serverTime: serverTime,
         windowType: windowType,
         windowStartAt: windowStartAt,
         windowEndAt: windowEndAt,
       );

  /// Returns a shallow copy of this [RegistrationContextDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegistrationContextDto copyWith({
    String? status,
    Object? term = _Undefined,
    DateTime? serverTime,
    Object? windowType = _Undefined,
    Object? windowStartAt = _Undefined,
    Object? windowEndAt = _Undefined,
  }) {
    return RegistrationContextDto(
      status: status ?? this.status,
      term: term is _i2.AcademicTerm? ? term : this.term?.copyWith(),
      serverTime: serverTime ?? this.serverTime,
      windowType: windowType is String? ? windowType : this.windowType,
      windowStartAt: windowStartAt is DateTime?
          ? windowStartAt
          : this.windowStartAt,
      windowEndAt: windowEndAt is DateTime? ? windowEndAt : this.windowEndAt,
    );
  }
}
