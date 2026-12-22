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

/// Mon du kien mo trong hoc ky (F10). hasSections = true neu da co bat ky
/// lop hoc phan nao cua mon trong hoc ky, ke ca lop da huy.
abstract class AcademicTermCourseDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AcademicTermCourseDto._({
    required this.courseId,
    required this.code,
    required this.name,
    required this.credits,
    required this.isActive,
    required this.hasSections,
    bool? canOpenOnline,
  }) : canOpenOnline = canOpenOnline ?? false;

  factory AcademicTermCourseDto({
    required int courseId,
    required String code,
    required String name,
    required int credits,
    required bool isActive,
    required bool hasSections,
    bool? canOpenOnline,
  }) = _AcademicTermCourseDtoImpl;

  factory AcademicTermCourseDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AcademicTermCourseDto(
      courseId: jsonSerialization['courseId'] as int,
      code: jsonSerialization['code'] as String,
      name: jsonSerialization['name'] as String,
      credits: jsonSerialization['credits'] as int,
      isActive: _i1.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      hasSections: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['hasSections'],
      ),
      canOpenOnline: jsonSerialization['canOpenOnline'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['canOpenOnline']),
    );
  }

  int courseId;

  String code;

  String name;

  int credits;

  bool isActive;

  bool hasSections;

  /// false: mon chi duoc mo lop truc tiep
  bool canOpenOnline;

  /// Returns a shallow copy of this [AcademicTermCourseDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AcademicTermCourseDto copyWith({
    int? courseId,
    String? code,
    String? name,
    int? credits,
    bool? isActive,
    bool? hasSections,
    bool? canOpenOnline,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AcademicTermCourseDto',
      'courseId': courseId,
      'code': code,
      'name': name,
      'credits': credits,
      'isActive': isActive,
      'hasSections': hasSections,
      'canOpenOnline': canOpenOnline,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AcademicTermCourseDto',
      'courseId': courseId,
      'code': code,
      'name': name,
      'credits': credits,
      'isActive': isActive,
      'hasSections': hasSections,
      'canOpenOnline': canOpenOnline,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _AcademicTermCourseDtoImpl extends AcademicTermCourseDto {
  _AcademicTermCourseDtoImpl({
    required int courseId,
    required String code,
    required String name,
    required int credits,
    required bool isActive,
    required bool hasSections,
    bool? canOpenOnline,
  }) : super._(
         courseId: courseId,
         code: code,
         name: name,
         credits: credits,
         isActive: isActive,
         hasSections: hasSections,
         canOpenOnline: canOpenOnline,
       );

  /// Returns a shallow copy of this [AcademicTermCourseDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AcademicTermCourseDto copyWith({
    int? courseId,
    String? code,
    String? name,
    int? credits,
    bool? isActive,
    bool? hasSections,
    bool? canOpenOnline,
  }) {
    return AcademicTermCourseDto(
      courseId: courseId ?? this.courseId,
      code: code ?? this.code,
      name: name ?? this.name,
      credits: credits ?? this.credits,
      isActive: isActive ?? this.isActive,
      hasSections: hasSections ?? this.hasSections,
      canOpenOnline: canOpenOnline ?? this.canOpenOnline,
    );
  }
}
