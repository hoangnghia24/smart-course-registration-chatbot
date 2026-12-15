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

abstract class StudyRoadmapProgram
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StudyRoadmapProgram._({
    this.curriculumId,
    this.curriculumCode,
    this.curriculumName,
    this.majorCode,
    this.majorName,
    this.curriculumVersionId,
    this.curriculumVersionCode,
    this.effectiveYear,
    this.facultyName,
    this.totalCredits,
    this.specializationName,
  });

  factory StudyRoadmapProgram({
    int? curriculumId,
    String? curriculumCode,
    String? curriculumName,
    String? majorCode,
    String? majorName,
    int? curriculumVersionId,
    String? curriculumVersionCode,
    int? effectiveYear,
    String? facultyName,
    int? totalCredits,
    String? specializationName,
  }) = _StudyRoadmapProgramImpl;

  factory StudyRoadmapProgram.fromJson(Map<String, dynamic> jsonSerialization) {
    return StudyRoadmapProgram(
      curriculumId: jsonSerialization['curriculumId'] as int?,
      curriculumCode: jsonSerialization['curriculumCode'] as String?,
      curriculumName: jsonSerialization['curriculumName'] as String?,
      majorCode: jsonSerialization['majorCode'] as String?,
      majorName: jsonSerialization['majorName'] as String?,
      curriculumVersionId: jsonSerialization['curriculumVersionId'] as int?,
      curriculumVersionCode:
          jsonSerialization['curriculumVersionCode'] as String?,
      effectiveYear: jsonSerialization['effectiveYear'] as int?,
      facultyName: jsonSerialization['facultyName'] as String?,
      totalCredits: jsonSerialization['totalCredits'] as int?,
      specializationName: jsonSerialization['specializationName'] as String?,
    );
  }

  int? curriculumId;

  String? curriculumCode;

  String? curriculumName;

  String? majorCode;

  String? majorName;

  int? curriculumVersionId;

  String? curriculumVersionCode;

  int? effectiveYear;

  String? facultyName;

  int? totalCredits;

  String? specializationName;

  /// Returns a shallow copy of this [StudyRoadmapProgram]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StudyRoadmapProgram copyWith({
    int? curriculumId,
    String? curriculumCode,
    String? curriculumName,
    String? majorCode,
    String? majorName,
    int? curriculumVersionId,
    String? curriculumVersionCode,
    int? effectiveYear,
    String? facultyName,
    int? totalCredits,
    String? specializationName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudyRoadmapProgram',
      if (curriculumId != null) 'curriculumId': curriculumId,
      if (curriculumCode != null) 'curriculumCode': curriculumCode,
      if (curriculumName != null) 'curriculumName': curriculumName,
      if (majorCode != null) 'majorCode': majorCode,
      if (majorName != null) 'majorName': majorName,
      if (curriculumVersionId != null)
        'curriculumVersionId': curriculumVersionId,
      if (curriculumVersionCode != null)
        'curriculumVersionCode': curriculumVersionCode,
      if (effectiveYear != null) 'effectiveYear': effectiveYear,
      if (facultyName != null) 'facultyName': facultyName,
      if (totalCredits != null) 'totalCredits': totalCredits,
      if (specializationName != null) 'specializationName': specializationName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudyRoadmapProgram',
      if (curriculumId != null) 'curriculumId': curriculumId,
      if (curriculumCode != null) 'curriculumCode': curriculumCode,
      if (curriculumName != null) 'curriculumName': curriculumName,
      if (majorCode != null) 'majorCode': majorCode,
      if (majorName != null) 'majorName': majorName,
      if (curriculumVersionId != null)
        'curriculumVersionId': curriculumVersionId,
      if (curriculumVersionCode != null)
        'curriculumVersionCode': curriculumVersionCode,
      if (effectiveYear != null) 'effectiveYear': effectiveYear,
      if (facultyName != null) 'facultyName': facultyName,
      if (totalCredits != null) 'totalCredits': totalCredits,
      if (specializationName != null) 'specializationName': specializationName,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StudyRoadmapProgramImpl extends StudyRoadmapProgram {
  _StudyRoadmapProgramImpl({
    int? curriculumId,
    String? curriculumCode,
    String? curriculumName,
    String? majorCode,
    String? majorName,
    int? curriculumVersionId,
    String? curriculumVersionCode,
    int? effectiveYear,
    String? facultyName,
    int? totalCredits,
    String? specializationName,
  }) : super._(
         curriculumId: curriculumId,
         curriculumCode: curriculumCode,
         curriculumName: curriculumName,
         majorCode: majorCode,
         majorName: majorName,
         curriculumVersionId: curriculumVersionId,
         curriculumVersionCode: curriculumVersionCode,
         effectiveYear: effectiveYear,
         facultyName: facultyName,
         totalCredits: totalCredits,
         specializationName: specializationName,
       );

  /// Returns a shallow copy of this [StudyRoadmapProgram]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StudyRoadmapProgram copyWith({
    Object? curriculumId = _Undefined,
    Object? curriculumCode = _Undefined,
    Object? curriculumName = _Undefined,
    Object? majorCode = _Undefined,
    Object? majorName = _Undefined,
    Object? curriculumVersionId = _Undefined,
    Object? curriculumVersionCode = _Undefined,
    Object? effectiveYear = _Undefined,
    Object? facultyName = _Undefined,
    Object? totalCredits = _Undefined,
    Object? specializationName = _Undefined,
  }) {
    return StudyRoadmapProgram(
      curriculumId: curriculumId is int? ? curriculumId : this.curriculumId,
      curriculumCode: curriculumCode is String?
          ? curriculumCode
          : this.curriculumCode,
      curriculumName: curriculumName is String?
          ? curriculumName
          : this.curriculumName,
      majorCode: majorCode is String? ? majorCode : this.majorCode,
      majorName: majorName is String? ? majorName : this.majorName,
      curriculumVersionId: curriculumVersionId is int?
          ? curriculumVersionId
          : this.curriculumVersionId,
      curriculumVersionCode: curriculumVersionCode is String?
          ? curriculumVersionCode
          : this.curriculumVersionCode,
      effectiveYear: effectiveYear is int? ? effectiveYear : this.effectiveYear,
      facultyName: facultyName is String? ? facultyName : this.facultyName,
      totalCredits: totalCredits is int? ? totalCredits : this.totalCredits,
      specializationName: specializationName is String?
          ? specializationName
          : this.specializationName,
    );
  }
}
