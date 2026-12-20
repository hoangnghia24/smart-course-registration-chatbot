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

abstract class BusyLecturerDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  BusyLecturerDto._({
    required this.lecturerId,
    required this.lecturerCode,
    required this.fullName,
    required this.conflictSectionCode,
  });

  factory BusyLecturerDto({
    required int lecturerId,
    required String lecturerCode,
    required String fullName,
    required String conflictSectionCode,
  }) = _BusyLecturerDtoImpl;

  factory BusyLecturerDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return BusyLecturerDto(
      lecturerId: jsonSerialization['lecturerId'] as int,
      lecturerCode: jsonSerialization['lecturerCode'] as String,
      fullName: jsonSerialization['fullName'] as String,
      conflictSectionCode: jsonSerialization['conflictSectionCode'] as String,
    );
  }

  int lecturerId;

  String lecturerCode;

  String fullName;

  String conflictSectionCode;

  /// Returns a shallow copy of this [BusyLecturerDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BusyLecturerDto copyWith({
    int? lecturerId,
    String? lecturerCode,
    String? fullName,
    String? conflictSectionCode,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BusyLecturerDto',
      'lecturerId': lecturerId,
      'lecturerCode': lecturerCode,
      'fullName': fullName,
      'conflictSectionCode': conflictSectionCode,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BusyLecturerDto',
      'lecturerId': lecturerId,
      'lecturerCode': lecturerCode,
      'fullName': fullName,
      'conflictSectionCode': conflictSectionCode,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _BusyLecturerDtoImpl extends BusyLecturerDto {
  _BusyLecturerDtoImpl({
    required int lecturerId,
    required String lecturerCode,
    required String fullName,
    required String conflictSectionCode,
  }) : super._(
         lecturerId: lecturerId,
         lecturerCode: lecturerCode,
         fullName: fullName,
         conflictSectionCode: conflictSectionCode,
       );

  /// Returns a shallow copy of this [BusyLecturerDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BusyLecturerDto copyWith({
    int? lecturerId,
    String? lecturerCode,
    String? fullName,
    String? conflictSectionCode,
  }) {
    return BusyLecturerDto(
      lecturerId: lecturerId ?? this.lecturerId,
      lecturerCode: lecturerCode ?? this.lecturerCode,
      fullName: fullName ?? this.fullName,
      conflictSectionCode: conflictSectionCode ?? this.conflictSectionCode,
    );
  }
}
