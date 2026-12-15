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

abstract class RegistrationWindowSummaryDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RegistrationWindowSummaryDto._({
    required this.status,
    this.startAt,
    this.endAt,
    required this.serverNow,
  });

  factory RegistrationWindowSummaryDto({
    required String status,
    DateTime? startAt,
    DateTime? endAt,
    required DateTime serverNow,
  }) = _RegistrationWindowSummaryDtoImpl;

  factory RegistrationWindowSummaryDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RegistrationWindowSummaryDto(
      status: jsonSerialization['status'] as String,
      startAt: jsonSerialization['startAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['startAt']),
      endAt: jsonSerialization['endAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['endAt']),
      serverNow: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['serverNow'],
      ),
    );
  }

  String status;

  DateTime? startAt;

  DateTime? endAt;

  DateTime serverNow;

  /// Returns a shallow copy of this [RegistrationWindowSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegistrationWindowSummaryDto copyWith({
    String? status,
    DateTime? startAt,
    DateTime? endAt,
    DateTime? serverNow,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegistrationWindowSummaryDto',
      'status': status,
      if (startAt != null) 'startAt': startAt?.toJson(),
      if (endAt != null) 'endAt': endAt?.toJson(),
      'serverNow': serverNow.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RegistrationWindowSummaryDto',
      'status': status,
      if (startAt != null) 'startAt': startAt?.toJson(),
      if (endAt != null) 'endAt': endAt?.toJson(),
      'serverNow': serverNow.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RegistrationWindowSummaryDtoImpl extends RegistrationWindowSummaryDto {
  _RegistrationWindowSummaryDtoImpl({
    required String status,
    DateTime? startAt,
    DateTime? endAt,
    required DateTime serverNow,
  }) : super._(
         status: status,
         startAt: startAt,
         endAt: endAt,
         serverNow: serverNow,
       );

  /// Returns a shallow copy of this [RegistrationWindowSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegistrationWindowSummaryDto copyWith({
    String? status,
    Object? startAt = _Undefined,
    Object? endAt = _Undefined,
    DateTime? serverNow,
  }) {
    return RegistrationWindowSummaryDto(
      status: status ?? this.status,
      startAt: startAt is DateTime? ? startAt : this.startAt,
      endAt: endAt is DateTime? ? endAt : this.endAt,
      serverNow: serverNow ?? this.serverNow,
    );
  }
}
