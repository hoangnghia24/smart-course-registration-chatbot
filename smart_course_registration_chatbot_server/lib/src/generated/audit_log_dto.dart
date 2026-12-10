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
import 'account_role.dart' as _i2;

/// F35 - Một dòng nhật ký quản trị trả về cho Admin
abstract class AuditLogDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AuditLogDto._({
    required this.id,
    required this.createdAt,
    required this.action,
    this.details,
    required this.actorAccountId,
    this.actorName,
    required this.actorEmail,
    required this.actorRole,
    this.targetAccountId,
    this.targetEmail,
  });

  factory AuditLogDto({
    required int id,
    required DateTime createdAt,
    required String action,
    String? details,
    required int actorAccountId,
    String? actorName,
    required String actorEmail,
    required _i2.AccountRole actorRole,
    int? targetAccountId,
    String? targetEmail,
  }) = _AuditLogDtoImpl;

  factory AuditLogDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return AuditLogDto(
      id: jsonSerialization['id'] as int,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      action: jsonSerialization['action'] as String,
      details: jsonSerialization['details'] as String?,
      actorAccountId: jsonSerialization['actorAccountId'] as int,
      actorName: jsonSerialization['actorName'] as String?,
      actorEmail: jsonSerialization['actorEmail'] as String,
      actorRole: _i2.AccountRole.fromJson(
        (jsonSerialization['actorRole'] as String),
      ),
      targetAccountId: jsonSerialization['targetAccountId'] as int?,
      targetEmail: jsonSerialization['targetEmail'] as String?,
    );
  }

  int id;

  DateTime createdAt;

  /// Mã hành động, ví dụ REGISTRATION_CREATED, SECTION_CANCELLED
  String action;

  /// Mô tả ngắn để Admin đọc
  String? details;

  /// Người thực hiện
  int actorAccountId;

  String? actorName;

  String actorEmail;

  _i2.AccountRole actorRole;

  /// Tài khoản bị tác động (nếu có)
  int? targetAccountId;

  String? targetEmail;

  /// Returns a shallow copy of this [AuditLogDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AuditLogDto copyWith({
    int? id,
    DateTime? createdAt,
    String? action,
    String? details,
    int? actorAccountId,
    String? actorName,
    String? actorEmail,
    _i2.AccountRole? actorRole,
    int? targetAccountId,
    String? targetEmail,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AuditLogDto',
      'id': id,
      'createdAt': createdAt.toJson(),
      'action': action,
      if (details != null) 'details': details,
      'actorAccountId': actorAccountId,
      if (actorName != null) 'actorName': actorName,
      'actorEmail': actorEmail,
      'actorRole': actorRole.toJson(),
      if (targetAccountId != null) 'targetAccountId': targetAccountId,
      if (targetEmail != null) 'targetEmail': targetEmail,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AuditLogDto',
      'id': id,
      'createdAt': createdAt.toJson(),
      'action': action,
      if (details != null) 'details': details,
      'actorAccountId': actorAccountId,
      if (actorName != null) 'actorName': actorName,
      'actorEmail': actorEmail,
      'actorRole': actorRole.toJson(),
      if (targetAccountId != null) 'targetAccountId': targetAccountId,
      if (targetEmail != null) 'targetEmail': targetEmail,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AuditLogDtoImpl extends AuditLogDto {
  _AuditLogDtoImpl({
    required int id,
    required DateTime createdAt,
    required String action,
    String? details,
    required int actorAccountId,
    String? actorName,
    required String actorEmail,
    required _i2.AccountRole actorRole,
    int? targetAccountId,
    String? targetEmail,
  }) : super._(
         id: id,
         createdAt: createdAt,
         action: action,
         details: details,
         actorAccountId: actorAccountId,
         actorName: actorName,
         actorEmail: actorEmail,
         actorRole: actorRole,
         targetAccountId: targetAccountId,
         targetEmail: targetEmail,
       );

  /// Returns a shallow copy of this [AuditLogDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AuditLogDto copyWith({
    int? id,
    DateTime? createdAt,
    String? action,
    Object? details = _Undefined,
    int? actorAccountId,
    Object? actorName = _Undefined,
    String? actorEmail,
    _i2.AccountRole? actorRole,
    Object? targetAccountId = _Undefined,
    Object? targetEmail = _Undefined,
  }) {
    return AuditLogDto(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      action: action ?? this.action,
      details: details is String? ? details : this.details,
      actorAccountId: actorAccountId ?? this.actorAccountId,
      actorName: actorName is String? ? actorName : this.actorName,
      actorEmail: actorEmail ?? this.actorEmail,
      actorRole: actorRole ?? this.actorRole,
      targetAccountId: targetAccountId is int?
          ? targetAccountId
          : this.targetAccountId,
      targetEmail: targetEmail is String? ? targetEmail : this.targetEmail,
    );
  }
}
