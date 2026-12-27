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

abstract class DepartmentDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  DepartmentDto._({
    required this.id,
    required this.code,
    required this.name,
    required this.lecturerCount,
    required this.courseCount,
  });

  factory DepartmentDto({
    required int id,
    required String code,
    required String name,
    required int lecturerCount,
    required int courseCount,
  }) = _DepartmentDtoImpl;

  factory DepartmentDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return DepartmentDto(
      id: jsonSerialization['id'] as int,
      code: jsonSerialization['code'] as String,
      name: jsonSerialization['name'] as String,
      lecturerCount: jsonSerialization['lecturerCount'] as int,
      courseCount: jsonSerialization['courseCount'] as int,
    );
  }

  int id;

  String code;

  String name;

  /// So giang vien thuoc bo mon
  int lecturerCount;

  /// So mon hoc gan voi bo mon
  int courseCount;

  /// Returns a shallow copy of this [DepartmentDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  DepartmentDto copyWith({
    int? id,
    String? code,
    String? name,
    int? lecturerCount,
    int? courseCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DepartmentDto',
      'id': id,
      'code': code,
      'name': name,
      'lecturerCount': lecturerCount,
      'courseCount': courseCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DepartmentDto',
      'id': id,
      'code': code,
      'name': name,
      'lecturerCount': lecturerCount,
      'courseCount': courseCount,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _DepartmentDtoImpl extends DepartmentDto {
  _DepartmentDtoImpl({
    required int id,
    required String code,
    required String name,
    required int lecturerCount,
    required int courseCount,
  }) : super._(
         id: id,
         code: code,
         name: name,
         lecturerCount: lecturerCount,
         courseCount: courseCount,
       );

  /// Returns a shallow copy of this [DepartmentDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  DepartmentDto copyWith({
    int? id,
    String? code,
    String? name,
    int? lecturerCount,
    int? courseCount,
  }) {
    return DepartmentDto(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      lecturerCount: lecturerCount ?? this.lecturerCount,
      courseCount: courseCount ?? this.courseCount,
    );
  }
}
