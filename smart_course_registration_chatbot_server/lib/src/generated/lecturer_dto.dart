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

abstract class LecturerDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LecturerDto._({
    required this.lecturerId,
    required this.lecturerCode,
    required this.fullName,
    required this.email,
    required this.isActive,
    this.departmentCode,
    this.departmentName,
  });

  factory LecturerDto({
    required int lecturerId,
    required String lecturerCode,
    required String fullName,
    required String email,
    required bool isActive,
    String? departmentCode,
    String? departmentName,
  }) = _LecturerDtoImpl;

  factory LecturerDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return LecturerDto(
      lecturerId: jsonSerialization['lecturerId'] as int,
      lecturerCode: jsonSerialization['lecturerCode'] as String,
      fullName: jsonSerialization['fullName'] as String,
      email: jsonSerialization['email'] as String,
      isActive: _i1.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      departmentCode: jsonSerialization['departmentCode'] as String?,
      departmentName: jsonSerialization['departmentName'] as String?,
    );
  }

  /// ID cua app_lecturer, dung truc tiep trong CourseSectionInput.lecturerId.
  int lecturerId;

  String lecturerCode;

  String fullName;

  String email;

  /// Ca ho so giang vien va tai khoan deu dang hoat dong.
  bool isActive;

  /// Bo mon cua giang vien; null neu chua phan bo mon.
  String? departmentCode;

  String? departmentName;

  /// Returns a shallow copy of this [LecturerDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LecturerDto copyWith({
    int? lecturerId,
    String? lecturerCode,
    String? fullName,
    String? email,
    bool? isActive,
    String? departmentCode,
    String? departmentName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LecturerDto',
      'lecturerId': lecturerId,
      'lecturerCode': lecturerCode,
      'fullName': fullName,
      'email': email,
      'isActive': isActive,
      if (departmentCode != null) 'departmentCode': departmentCode,
      if (departmentName != null) 'departmentName': departmentName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LecturerDto',
      'lecturerId': lecturerId,
      'lecturerCode': lecturerCode,
      'fullName': fullName,
      'email': email,
      'isActive': isActive,
      if (departmentCode != null) 'departmentCode': departmentCode,
      if (departmentName != null) 'departmentName': departmentName,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LecturerDtoImpl extends LecturerDto {
  _LecturerDtoImpl({
    required int lecturerId,
    required String lecturerCode,
    required String fullName,
    required String email,
    required bool isActive,
    String? departmentCode,
    String? departmentName,
  }) : super._(
         lecturerId: lecturerId,
         lecturerCode: lecturerCode,
         fullName: fullName,
         email: email,
         isActive: isActive,
         departmentCode: departmentCode,
         departmentName: departmentName,
       );

  /// Returns a shallow copy of this [LecturerDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LecturerDto copyWith({
    int? lecturerId,
    String? lecturerCode,
    String? fullName,
    String? email,
    bool? isActive,
    Object? departmentCode = _Undefined,
    Object? departmentName = _Undefined,
  }) {
    return LecturerDto(
      lecturerId: lecturerId ?? this.lecturerId,
      lecturerCode: lecturerCode ?? this.lecturerCode,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      isActive: isActive ?? this.isActive,
      departmentCode: departmentCode is String?
          ? departmentCode
          : this.departmentCode,
      departmentName: departmentName is String?
          ? departmentName
          : this.departmentName,
    );
  }
}
