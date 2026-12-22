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

abstract class DraftLecturerOptionDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  DraftLecturerOptionDto._({
    required this.lecturerId,
    required this.lecturerCode,
    required this.fullName,
    this.departmentCode,
    required this.isCurrent,
    required this.weeklyPeriodsBefore,
    required this.weeklyPeriodsAfter,
  });

  factory DraftLecturerOptionDto({
    required int lecturerId,
    required String lecturerCode,
    required String fullName,
    String? departmentCode,
    required bool isCurrent,
    required int weeklyPeriodsBefore,
    required int weeklyPeriodsAfter,
  }) = _DraftLecturerOptionDtoImpl;

  factory DraftLecturerOptionDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return DraftLecturerOptionDto(
      lecturerId: jsonSerialization['lecturerId'] as int,
      lecturerCode: jsonSerialization['lecturerCode'] as String,
      fullName: jsonSerialization['fullName'] as String,
      departmentCode: jsonSerialization['departmentCode'] as String?,
      isCurrent: _i1.BoolJsonExtension.fromJson(jsonSerialization['isCurrent']),
      weeklyPeriodsBefore: jsonSerialization['weeklyPeriodsBefore'] as int,
      weeklyPeriodsAfter: jsonSerialization['weeklyPeriodsAfter'] as int,
    );
  }

  int lecturerId;

  String lecturerCode;

  String fullName;

  String? departmentCode;

  bool isCurrent;

  /// Tiet/tuan o dot cua lop, khong tinh lop dang doi
  int weeklyPeriodsBefore;

  int weeklyPeriodsAfter;

  /// Returns a shallow copy of this [DraftLecturerOptionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  DraftLecturerOptionDto copyWith({
    int? lecturerId,
    String? lecturerCode,
    String? fullName,
    String? departmentCode,
    bool? isCurrent,
    int? weeklyPeriodsBefore,
    int? weeklyPeriodsAfter,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DraftLecturerOptionDto',
      'lecturerId': lecturerId,
      'lecturerCode': lecturerCode,
      'fullName': fullName,
      if (departmentCode != null) 'departmentCode': departmentCode,
      'isCurrent': isCurrent,
      'weeklyPeriodsBefore': weeklyPeriodsBefore,
      'weeklyPeriodsAfter': weeklyPeriodsAfter,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DraftLecturerOptionDto',
      'lecturerId': lecturerId,
      'lecturerCode': lecturerCode,
      'fullName': fullName,
      if (departmentCode != null) 'departmentCode': departmentCode,
      'isCurrent': isCurrent,
      'weeklyPeriodsBefore': weeklyPeriodsBefore,
      'weeklyPeriodsAfter': weeklyPeriodsAfter,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DraftLecturerOptionDtoImpl extends DraftLecturerOptionDto {
  _DraftLecturerOptionDtoImpl({
    required int lecturerId,
    required String lecturerCode,
    required String fullName,
    String? departmentCode,
    required bool isCurrent,
    required int weeklyPeriodsBefore,
    required int weeklyPeriodsAfter,
  }) : super._(
         lecturerId: lecturerId,
         lecturerCode: lecturerCode,
         fullName: fullName,
         departmentCode: departmentCode,
         isCurrent: isCurrent,
         weeklyPeriodsBefore: weeklyPeriodsBefore,
         weeklyPeriodsAfter: weeklyPeriodsAfter,
       );

  /// Returns a shallow copy of this [DraftLecturerOptionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  DraftLecturerOptionDto copyWith({
    int? lecturerId,
    String? lecturerCode,
    String? fullName,
    Object? departmentCode = _Undefined,
    bool? isCurrent,
    int? weeklyPeriodsBefore,
    int? weeklyPeriodsAfter,
  }) {
    return DraftLecturerOptionDto(
      lecturerId: lecturerId ?? this.lecturerId,
      lecturerCode: lecturerCode ?? this.lecturerCode,
      fullName: fullName ?? this.fullName,
      departmentCode: departmentCode is String?
          ? departmentCode
          : this.departmentCode,
      isCurrent: isCurrent ?? this.isCurrent,
      weeklyPeriodsBefore: weeklyPeriodsBefore ?? this.weeklyPeriodsBefore,
      weeklyPeriodsAfter: weeklyPeriodsAfter ?? this.weeklyPeriodsAfter,
    );
  }
}
