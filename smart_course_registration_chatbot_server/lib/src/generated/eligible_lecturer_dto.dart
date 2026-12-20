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

/// Giang vien duoc phep day mot mon, sap xep theo uu tien: dung bo mon truoc,
/// roi it lop trong hoc ky truoc (can bang tai), roi theo ma giang vien.
abstract class EligibleLecturerDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  EligibleLecturerDto._({
    required this.lecturerId,
    required this.lecturerCode,
    required this.fullName,
    this.departmentCode,
    this.departmentName,
    required this.matchesCourseDepartment,
    required this.sectionCountInTerm,
    int? weeklyPeriodsPhase1,
    int? weeklyPeriodsPhase2,
  }) : weeklyPeriodsPhase1 = weeklyPeriodsPhase1 ?? 0,
       weeklyPeriodsPhase2 = weeklyPeriodsPhase2 ?? 0;

  factory EligibleLecturerDto({
    required int lecturerId,
    required String lecturerCode,
    required String fullName,
    String? departmentCode,
    String? departmentName,
    required bool matchesCourseDepartment,
    required int sectionCountInTerm,
    int? weeklyPeriodsPhase1,
    int? weeklyPeriodsPhase2,
  }) = _EligibleLecturerDtoImpl;

  factory EligibleLecturerDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return EligibleLecturerDto(
      lecturerId: jsonSerialization['lecturerId'] as int,
      lecturerCode: jsonSerialization['lecturerCode'] as String,
      fullName: jsonSerialization['fullName'] as String,
      departmentCode: jsonSerialization['departmentCode'] as String?,
      departmentName: jsonSerialization['departmentName'] as String?,
      matchesCourseDepartment: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['matchesCourseDepartment'],
      ),
      sectionCountInTerm: jsonSerialization['sectionCountInTerm'] as int,
      weeklyPeriodsPhase1: jsonSerialization['weeklyPeriodsPhase1'] as int?,
      weeklyPeriodsPhase2: jsonSerialization['weeklyPeriodsPhase2'] as int?,
    );
  }

  int lecturerId;

  String lecturerCode;

  String fullName;

  String? departmentCode;

  String? departmentName;

  /// Giang vien thuoc mot trong cac bo mon phu trach mon. False khi mon khong
  /// gan bo mon nao (giang vien nao cung day duoc).
  bool matchesCourseDepartment;

  /// So lop (khong tinh lop da huy) giang vien dang day trong hoc ky
  int sectionCountInTerm;

  /// Tiet/tuan dang day o tung dot cua hoc ky (lop chua co lich: uoc luong)
  int weeklyPeriodsPhase1;

  int weeklyPeriodsPhase2;

  /// Returns a shallow copy of this [EligibleLecturerDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  EligibleLecturerDto copyWith({
    int? lecturerId,
    String? lecturerCode,
    String? fullName,
    String? departmentCode,
    String? departmentName,
    bool? matchesCourseDepartment,
    int? sectionCountInTerm,
    int? weeklyPeriodsPhase1,
    int? weeklyPeriodsPhase2,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EligibleLecturerDto',
      'lecturerId': lecturerId,
      'lecturerCode': lecturerCode,
      'fullName': fullName,
      if (departmentCode != null) 'departmentCode': departmentCode,
      if (departmentName != null) 'departmentName': departmentName,
      'matchesCourseDepartment': matchesCourseDepartment,
      'sectionCountInTerm': sectionCountInTerm,
      'weeklyPeriodsPhase1': weeklyPeriodsPhase1,
      'weeklyPeriodsPhase2': weeklyPeriodsPhase2,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EligibleLecturerDto',
      'lecturerId': lecturerId,
      'lecturerCode': lecturerCode,
      'fullName': fullName,
      if (departmentCode != null) 'departmentCode': departmentCode,
      if (departmentName != null) 'departmentName': departmentName,
      'matchesCourseDepartment': matchesCourseDepartment,
      'sectionCountInTerm': sectionCountInTerm,
      'weeklyPeriodsPhase1': weeklyPeriodsPhase1,
      'weeklyPeriodsPhase2': weeklyPeriodsPhase2,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _EligibleLecturerDtoImpl extends EligibleLecturerDto {
  _EligibleLecturerDtoImpl({
    required int lecturerId,
    required String lecturerCode,
    required String fullName,
    String? departmentCode,
    String? departmentName,
    required bool matchesCourseDepartment,
    required int sectionCountInTerm,
    int? weeklyPeriodsPhase1,
    int? weeklyPeriodsPhase2,
  }) : super._(
         lecturerId: lecturerId,
         lecturerCode: lecturerCode,
         fullName: fullName,
         departmentCode: departmentCode,
         departmentName: departmentName,
         matchesCourseDepartment: matchesCourseDepartment,
         sectionCountInTerm: sectionCountInTerm,
         weeklyPeriodsPhase1: weeklyPeriodsPhase1,
         weeklyPeriodsPhase2: weeklyPeriodsPhase2,
       );

  /// Returns a shallow copy of this [EligibleLecturerDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  EligibleLecturerDto copyWith({
    int? lecturerId,
    String? lecturerCode,
    String? fullName,
    Object? departmentCode = _Undefined,
    Object? departmentName = _Undefined,
    bool? matchesCourseDepartment,
    int? sectionCountInTerm,
    int? weeklyPeriodsPhase1,
    int? weeklyPeriodsPhase2,
  }) {
    return EligibleLecturerDto(
      lecturerId: lecturerId ?? this.lecturerId,
      lecturerCode: lecturerCode ?? this.lecturerCode,
      fullName: fullName ?? this.fullName,
      departmentCode: departmentCode is String?
          ? departmentCode
          : this.departmentCode,
      departmentName: departmentName is String?
          ? departmentName
          : this.departmentName,
      matchesCourseDepartment:
          matchesCourseDepartment ?? this.matchesCourseDepartment,
      sectionCountInTerm: sectionCountInTerm ?? this.sectionCountInTerm,
      weeklyPeriodsPhase1: weeklyPeriodsPhase1 ?? this.weeklyPeriodsPhase1,
      weeklyPeriodsPhase2: weeklyPeriodsPhase2 ?? this.weeklyPeriodsPhase2,
    );
  }
}
