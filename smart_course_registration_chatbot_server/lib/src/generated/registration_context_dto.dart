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
    this.roundNumber,
    this.windowStartAt,
    this.windowEndAt,
    this.editablePhases,
    this.studyYear,
  });

  factory RegistrationContextDto({
    required String status,
    _i2.AcademicTerm? term,
    required DateTime serverTime,
    int? roundNumber,
    DateTime? windowStartAt,
    DateTime? windowEndAt,
    List<int>? editablePhases,
    int? studyYear,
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
      roundNumber: jsonSerialization['roundNumber'] as int?,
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
      editablePhases: jsonSerialization['editablePhases'] == null
          ? null
          : _i3.Protocol().deserialize<List<int>>(
              jsonSerialization['editablePhases'],
            ),
      studyYear: jsonSerialization['studyYear'] as int?,
    );
  }

  /// OPEN, NOT_YET_OPEN, CLOSED, MULTIPLE_OPEN_TERMS.
  String status;

  _i2.AcademicTerm? term;

  DateTime serverTime;

  /// 1 hoac 2 khi OPEN hoac NOT_YET_OPEN.
  int? roundNumber;

  /// Gio mo rieng cua sinh vien (theo nhom nam) va gio ket thuc chung cua dot.
  DateTime? windowStartAt;

  DateTime? windowEndAt;

  /// Dot giang day duoc dang ky/huy/doi lop: [1, 2] o dot 1, [2] o dot 2.
  List<int>? editablePhases;

  /// Nam hoc cua sinh vien trong hoc ky (null neu thieu nam nhap hoc).
  int? studyYear;

  /// Returns a shallow copy of this [RegistrationContextDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegistrationContextDto copyWith({
    String? status,
    _i2.AcademicTerm? term,
    DateTime? serverTime,
    int? roundNumber,
    DateTime? windowStartAt,
    DateTime? windowEndAt,
    List<int>? editablePhases,
    int? studyYear,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegistrationContextDto',
      'status': status,
      if (term != null) 'term': term?.toJson(),
      'serverTime': serverTime.toJson(),
      if (roundNumber != null) 'roundNumber': roundNumber,
      if (windowStartAt != null) 'windowStartAt': windowStartAt?.toJson(),
      if (windowEndAt != null) 'windowEndAt': windowEndAt?.toJson(),
      if (editablePhases != null) 'editablePhases': editablePhases?.toJson(),
      if (studyYear != null) 'studyYear': studyYear,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RegistrationContextDto',
      'status': status,
      if (term != null) 'term': term?.toJsonForProtocol(),
      'serverTime': serverTime.toJson(),
      if (roundNumber != null) 'roundNumber': roundNumber,
      if (windowStartAt != null) 'windowStartAt': windowStartAt?.toJson(),
      if (windowEndAt != null) 'windowEndAt': windowEndAt?.toJson(),
      if (editablePhases != null) 'editablePhases': editablePhases?.toJson(),
      if (studyYear != null) 'studyYear': studyYear,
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
    int? roundNumber,
    DateTime? windowStartAt,
    DateTime? windowEndAt,
    List<int>? editablePhases,
    int? studyYear,
  }) : super._(
         status: status,
         term: term,
         serverTime: serverTime,
         roundNumber: roundNumber,
         windowStartAt: windowStartAt,
         windowEndAt: windowEndAt,
         editablePhases: editablePhases,
         studyYear: studyYear,
       );

  /// Returns a shallow copy of this [RegistrationContextDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegistrationContextDto copyWith({
    String? status,
    Object? term = _Undefined,
    DateTime? serverTime,
    Object? roundNumber = _Undefined,
    Object? windowStartAt = _Undefined,
    Object? windowEndAt = _Undefined,
    Object? editablePhases = _Undefined,
    Object? studyYear = _Undefined,
  }) {
    return RegistrationContextDto(
      status: status ?? this.status,
      term: term is _i2.AcademicTerm? ? term : this.term?.copyWith(),
      serverTime: serverTime ?? this.serverTime,
      roundNumber: roundNumber is int? ? roundNumber : this.roundNumber,
      windowStartAt: windowStartAt is DateTime?
          ? windowStartAt
          : this.windowStartAt,
      windowEndAt: windowEndAt is DateTime? ? windowEndAt : this.windowEndAt,
      editablePhases: editablePhases is List<int>?
          ? editablePhases
          : this.editablePhases?.map((e0) => e0).toList(),
      studyYear: studyYear is int? ? studyYear : this.studyYear,
    );
  }
}
