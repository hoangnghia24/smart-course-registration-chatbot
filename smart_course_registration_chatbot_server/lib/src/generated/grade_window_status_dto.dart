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

/// state: unconfigured, upcoming, open, expired, extension,
/// reopenScheduled, reopened, awaitingAdmin, locked, cancelled
abstract class GradeWindowStatusDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GradeWindowStatusDto._({
    required this.sectionId,
    required this.state,
    required this.serverNow,
    required this.canUpload,
    bool? canEdit,
    required this.canExtend,
    this.startAt,
    this.endAt,
    this.extensionEndAt,
    this.reopenStartAt,
    this.reopenEndAt,
    this.fileUploadedAt,
    this.lockedAt,
  }) : canEdit = canEdit ?? false;

  factory GradeWindowStatusDto({
    required int sectionId,
    required String state,
    required DateTime serverNow,
    required bool canUpload,
    bool? canEdit,
    required bool canExtend,
    DateTime? startAt,
    DateTime? endAt,
    DateTime? extensionEndAt,
    DateTime? reopenStartAt,
    DateTime? reopenEndAt,
    DateTime? fileUploadedAt,
    DateTime? lockedAt,
  }) = _GradeWindowStatusDtoImpl;

  factory GradeWindowStatusDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return GradeWindowStatusDto(
      sectionId: jsonSerialization['sectionId'] as int,
      state: jsonSerialization['state'] as String,
      serverNow: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['serverNow'],
      ),
      canUpload: _i1.BoolJsonExtension.fromJson(jsonSerialization['canUpload']),
      canEdit: jsonSerialization['canEdit'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['canEdit']),
      canExtend: _i1.BoolJsonExtension.fromJson(jsonSerialization['canExtend']),
      startAt: jsonSerialization['startAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['startAt']),
      endAt: jsonSerialization['endAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['endAt']),
      extensionEndAt: jsonSerialization['extensionEndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['extensionEndAt'],
            ),
      reopenStartAt: jsonSerialization['reopenStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['reopenStartAt'],
            ),
      reopenEndAt: jsonSerialization['reopenEndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['reopenEndAt'],
            ),
      fileUploadedAt: jsonSerialization['fileUploadedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['fileUploadedAt'],
            ),
      lockedAt: jsonSerialization['lockedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['lockedAt']),
    );
  }

  int sectionId;

  String state;

  DateTime serverNow;

  /// Con duoc tai file diem: dang trong han, chua khoa diem va chua tung tai file
  bool canUpload;

  /// Duoc sua diem, luu tam va khoa diem tren ung dung
  bool canEdit;

  bool canExtend;

  DateTime? startAt;

  DateTime? endAt;

  DateTime? extensionEndAt;

  DateTime? reopenStartAt;

  DateTime? reopenEndAt;

  /// Luc tai file diem len (moi lop chi mot lan)
  DateTime? fileUploadedAt;

  /// Luc giang vien luu chinh thuc va khoa diem
  DateTime? lockedAt;

  /// Returns a shallow copy of this [GradeWindowStatusDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GradeWindowStatusDto copyWith({
    int? sectionId,
    String? state,
    DateTime? serverNow,
    bool? canUpload,
    bool? canEdit,
    bool? canExtend,
    DateTime? startAt,
    DateTime? endAt,
    DateTime? extensionEndAt,
    DateTime? reopenStartAt,
    DateTime? reopenEndAt,
    DateTime? fileUploadedAt,
    DateTime? lockedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GradeWindowStatusDto',
      'sectionId': sectionId,
      'state': state,
      'serverNow': serverNow.toJson(),
      'canUpload': canUpload,
      'canEdit': canEdit,
      'canExtend': canExtend,
      if (startAt != null) 'startAt': startAt?.toJson(),
      if (endAt != null) 'endAt': endAt?.toJson(),
      if (extensionEndAt != null) 'extensionEndAt': extensionEndAt?.toJson(),
      if (reopenStartAt != null) 'reopenStartAt': reopenStartAt?.toJson(),
      if (reopenEndAt != null) 'reopenEndAt': reopenEndAt?.toJson(),
      if (fileUploadedAt != null) 'fileUploadedAt': fileUploadedAt?.toJson(),
      if (lockedAt != null) 'lockedAt': lockedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GradeWindowStatusDto',
      'sectionId': sectionId,
      'state': state,
      'serverNow': serverNow.toJson(),
      'canUpload': canUpload,
      'canEdit': canEdit,
      'canExtend': canExtend,
      if (startAt != null) 'startAt': startAt?.toJson(),
      if (endAt != null) 'endAt': endAt?.toJson(),
      if (extensionEndAt != null) 'extensionEndAt': extensionEndAt?.toJson(),
      if (reopenStartAt != null) 'reopenStartAt': reopenStartAt?.toJson(),
      if (reopenEndAt != null) 'reopenEndAt': reopenEndAt?.toJson(),
      if (fileUploadedAt != null) 'fileUploadedAt': fileUploadedAt?.toJson(),
      if (lockedAt != null) 'lockedAt': lockedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GradeWindowStatusDtoImpl extends GradeWindowStatusDto {
  _GradeWindowStatusDtoImpl({
    required int sectionId,
    required String state,
    required DateTime serverNow,
    required bool canUpload,
    bool? canEdit,
    required bool canExtend,
    DateTime? startAt,
    DateTime? endAt,
    DateTime? extensionEndAt,
    DateTime? reopenStartAt,
    DateTime? reopenEndAt,
    DateTime? fileUploadedAt,
    DateTime? lockedAt,
  }) : super._(
         sectionId: sectionId,
         state: state,
         serverNow: serverNow,
         canUpload: canUpload,
         canEdit: canEdit,
         canExtend: canExtend,
         startAt: startAt,
         endAt: endAt,
         extensionEndAt: extensionEndAt,
         reopenStartAt: reopenStartAt,
         reopenEndAt: reopenEndAt,
         fileUploadedAt: fileUploadedAt,
         lockedAt: lockedAt,
       );

  /// Returns a shallow copy of this [GradeWindowStatusDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GradeWindowStatusDto copyWith({
    int? sectionId,
    String? state,
    DateTime? serverNow,
    bool? canUpload,
    bool? canEdit,
    bool? canExtend,
    Object? startAt = _Undefined,
    Object? endAt = _Undefined,
    Object? extensionEndAt = _Undefined,
    Object? reopenStartAt = _Undefined,
    Object? reopenEndAt = _Undefined,
    Object? fileUploadedAt = _Undefined,
    Object? lockedAt = _Undefined,
  }) {
    return GradeWindowStatusDto(
      sectionId: sectionId ?? this.sectionId,
      state: state ?? this.state,
      serverNow: serverNow ?? this.serverNow,
      canUpload: canUpload ?? this.canUpload,
      canEdit: canEdit ?? this.canEdit,
      canExtend: canExtend ?? this.canExtend,
      startAt: startAt is DateTime? ? startAt : this.startAt,
      endAt: endAt is DateTime? ? endAt : this.endAt,
      extensionEndAt: extensionEndAt is DateTime?
          ? extensionEndAt
          : this.extensionEndAt,
      reopenStartAt: reopenStartAt is DateTime?
          ? reopenStartAt
          : this.reopenStartAt,
      reopenEndAt: reopenEndAt is DateTime? ? reopenEndAt : this.reopenEndAt,
      fileUploadedAt: fileUploadedAt is DateTime?
          ? fileUploadedAt
          : this.fileUploadedAt,
      lockedAt: lockedAt is DateTime? ? lockedAt : this.lockedAt,
    );
  }
}
