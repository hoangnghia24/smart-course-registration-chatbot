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
import 'lecturer_phase_load_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

/// Khoi luong giang vien theo hai dot, chi de tham khao khi can doi.
abstract class LecturerWorkloadDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LecturerWorkloadDto._({
    required this.lecturerId,
    required this.lecturerCode,
    required this.fullName,
    this.departmentCode,
    required this.phase1,
    required this.phase2,
  });

  factory LecturerWorkloadDto({
    required int lecturerId,
    required String lecturerCode,
    required String fullName,
    String? departmentCode,
    required _i2.LecturerPhaseLoadDto phase1,
    required _i2.LecturerPhaseLoadDto phase2,
  }) = _LecturerWorkloadDtoImpl;

  factory LecturerWorkloadDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return LecturerWorkloadDto(
      lecturerId: jsonSerialization['lecturerId'] as int,
      lecturerCode: jsonSerialization['lecturerCode'] as String,
      fullName: jsonSerialization['fullName'] as String,
      departmentCode: jsonSerialization['departmentCode'] as String?,
      phase1: _i3.Protocol().deserialize<_i2.LecturerPhaseLoadDto>(
        jsonSerialization['phase1'],
      ),
      phase2: _i3.Protocol().deserialize<_i2.LecturerPhaseLoadDto>(
        jsonSerialization['phase2'],
      ),
    );
  }

  int lecturerId;

  String lecturerCode;

  String fullName;

  String? departmentCode;

  _i2.LecturerPhaseLoadDto phase1;

  _i2.LecturerPhaseLoadDto phase2;

  /// Returns a shallow copy of this [LecturerWorkloadDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LecturerWorkloadDto copyWith({
    int? lecturerId,
    String? lecturerCode,
    String? fullName,
    String? departmentCode,
    _i2.LecturerPhaseLoadDto? phase1,
    _i2.LecturerPhaseLoadDto? phase2,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LecturerWorkloadDto',
      'lecturerId': lecturerId,
      'lecturerCode': lecturerCode,
      'fullName': fullName,
      if (departmentCode != null) 'departmentCode': departmentCode,
      'phase1': phase1.toJson(),
      'phase2': phase2.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LecturerWorkloadDto',
      'lecturerId': lecturerId,
      'lecturerCode': lecturerCode,
      'fullName': fullName,
      if (departmentCode != null) 'departmentCode': departmentCode,
      'phase1': phase1.toJsonForProtocol(),
      'phase2': phase2.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LecturerWorkloadDtoImpl extends LecturerWorkloadDto {
  _LecturerWorkloadDtoImpl({
    required int lecturerId,
    required String lecturerCode,
    required String fullName,
    String? departmentCode,
    required _i2.LecturerPhaseLoadDto phase1,
    required _i2.LecturerPhaseLoadDto phase2,
  }) : super._(
         lecturerId: lecturerId,
         lecturerCode: lecturerCode,
         fullName: fullName,
         departmentCode: departmentCode,
         phase1: phase1,
         phase2: phase2,
       );

  /// Returns a shallow copy of this [LecturerWorkloadDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LecturerWorkloadDto copyWith({
    int? lecturerId,
    String? lecturerCode,
    String? fullName,
    Object? departmentCode = _Undefined,
    _i2.LecturerPhaseLoadDto? phase1,
    _i2.LecturerPhaseLoadDto? phase2,
  }) {
    return LecturerWorkloadDto(
      lecturerId: lecturerId ?? this.lecturerId,
      lecturerCode: lecturerCode ?? this.lecturerCode,
      fullName: fullName ?? this.fullName,
      departmentCode: departmentCode is String?
          ? departmentCode
          : this.departmentCode,
      phase1: phase1 ?? this.phase1.copyWith(),
      phase2: phase2 ?? this.phase2.copyWith(),
    );
  }
}
