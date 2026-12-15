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

abstract class GradeHistoryDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GradeHistoryDto._({
    required this.action,
    required this.createdAt,
    this.actorName,
    this.details,
  });

  factory GradeHistoryDto({
    required String action,
    required DateTime createdAt,
    String? actorName,
    String? details,
  }) = _GradeHistoryDtoImpl;

  factory GradeHistoryDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return GradeHistoryDto(
      action: jsonSerialization['action'] as String,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      actorName: jsonSerialization['actorName'] as String?,
      details: jsonSerialization['details'] as String?,
    );
  }

  String action;

  DateTime createdAt;

  String? actorName;

  String? details;

  /// Returns a shallow copy of this [GradeHistoryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GradeHistoryDto copyWith({
    String? action,
    DateTime? createdAt,
    String? actorName,
    String? details,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GradeHistoryDto',
      'action': action,
      'createdAt': createdAt.toJson(),
      if (actorName != null) 'actorName': actorName,
      if (details != null) 'details': details,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GradeHistoryDto',
      'action': action,
      'createdAt': createdAt.toJson(),
      if (actorName != null) 'actorName': actorName,
      if (details != null) 'details': details,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GradeHistoryDtoImpl extends GradeHistoryDto {
  _GradeHistoryDtoImpl({
    required String action,
    required DateTime createdAt,
    String? actorName,
    String? details,
  }) : super._(
         action: action,
         createdAt: createdAt,
         actorName: actorName,
         details: details,
       );

  /// Returns a shallow copy of this [GradeHistoryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GradeHistoryDto copyWith({
    String? action,
    DateTime? createdAt,
    Object? actorName = _Undefined,
    Object? details = _Undefined,
  }) {
    return GradeHistoryDto(
      action: action ?? this.action,
      createdAt: createdAt ?? this.createdAt,
      actorName: actorName is String? ? actorName : this.actorName,
      details: details is String? ? details : this.details,
    );
  }
}
