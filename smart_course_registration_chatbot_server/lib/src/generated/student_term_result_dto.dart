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

abstract class StudentTermResultDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StudentTermResultDto._({
    required this.enrollmentId,
    required this.sectionId,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    this.processScore,
    this.finalExamScore,
    this.totalScore,
    required this.gradeStatus,
    required this.resultStatus,
    this.classAverageScore,
    required this.validGradedCount,
    required this.comparisonStatus,
  });

  factory StudentTermResultDto({
    required int enrollmentId,
    required int sectionId,
    required int courseId,
    required String courseCode,
    required String courseName,
    double? processScore,
    double? finalExamScore,
    double? totalScore,
    required String gradeStatus,
    required String resultStatus,
    double? classAverageScore,
    required int validGradedCount,
    required String comparisonStatus,
  }) = _StudentTermResultDtoImpl;

  factory StudentTermResultDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return StudentTermResultDto(
      enrollmentId: jsonSerialization['enrollmentId'] as int,
      sectionId: jsonSerialization['sectionId'] as int,
      courseId: jsonSerialization['courseId'] as int,
      courseCode: jsonSerialization['courseCode'] as String,
      courseName: jsonSerialization['courseName'] as String,
      processScore: (jsonSerialization['processScore'] as num?)?.toDouble(),
      finalExamScore: (jsonSerialization['finalExamScore'] as num?)?.toDouble(),
      totalScore: (jsonSerialization['totalScore'] as num?)?.toDouble(),
      gradeStatus: jsonSerialization['gradeStatus'] as String,
      resultStatus: jsonSerialization['resultStatus'] as String,
      classAverageScore: (jsonSerialization['classAverageScore'] as num?)
          ?.toDouble(),
      validGradedCount: jsonSerialization['validGradedCount'] as int,
      comparisonStatus: jsonSerialization['comparisonStatus'] as String,
    );
  }

  int enrollmentId;

  int sectionId;

  int courseId;

  String courseCode;

  String courseName;

  double? processScore;

  double? finalExamScore;

  double? totalScore;

  String gradeStatus;

  String resultStatus;

  double? classAverageScore;

  int validGradedCount;

  String comparisonStatus;

  /// Returns a shallow copy of this [StudentTermResultDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StudentTermResultDto copyWith({
    int? enrollmentId,
    int? sectionId,
    int? courseId,
    String? courseCode,
    String? courseName,
    double? processScore,
    double? finalExamScore,
    double? totalScore,
    String? gradeStatus,
    String? resultStatus,
    double? classAverageScore,
    int? validGradedCount,
    String? comparisonStatus,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudentTermResultDto',
      'enrollmentId': enrollmentId,
      'sectionId': sectionId,
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      if (processScore != null) 'processScore': processScore,
      if (finalExamScore != null) 'finalExamScore': finalExamScore,
      if (totalScore != null) 'totalScore': totalScore,
      'gradeStatus': gradeStatus,
      'resultStatus': resultStatus,
      if (classAverageScore != null) 'classAverageScore': classAverageScore,
      'validGradedCount': validGradedCount,
      'comparisonStatus': comparisonStatus,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudentTermResultDto',
      'enrollmentId': enrollmentId,
      'sectionId': sectionId,
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      if (processScore != null) 'processScore': processScore,
      if (finalExamScore != null) 'finalExamScore': finalExamScore,
      if (totalScore != null) 'totalScore': totalScore,
      'gradeStatus': gradeStatus,
      'resultStatus': resultStatus,
      if (classAverageScore != null) 'classAverageScore': classAverageScore,
      'validGradedCount': validGradedCount,
      'comparisonStatus': comparisonStatus,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StudentTermResultDtoImpl extends StudentTermResultDto {
  _StudentTermResultDtoImpl({
    required int enrollmentId,
    required int sectionId,
    required int courseId,
    required String courseCode,
    required String courseName,
    double? processScore,
    double? finalExamScore,
    double? totalScore,
    required String gradeStatus,
    required String resultStatus,
    double? classAverageScore,
    required int validGradedCount,
    required String comparisonStatus,
  }) : super._(
         enrollmentId: enrollmentId,
         sectionId: sectionId,
         courseId: courseId,
         courseCode: courseCode,
         courseName: courseName,
         processScore: processScore,
         finalExamScore: finalExamScore,
         totalScore: totalScore,
         gradeStatus: gradeStatus,
         resultStatus: resultStatus,
         classAverageScore: classAverageScore,
         validGradedCount: validGradedCount,
         comparisonStatus: comparisonStatus,
       );

  /// Returns a shallow copy of this [StudentTermResultDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StudentTermResultDto copyWith({
    int? enrollmentId,
    int? sectionId,
    int? courseId,
    String? courseCode,
    String? courseName,
    Object? processScore = _Undefined,
    Object? finalExamScore = _Undefined,
    Object? totalScore = _Undefined,
    String? gradeStatus,
    String? resultStatus,
    Object? classAverageScore = _Undefined,
    int? validGradedCount,
    String? comparisonStatus,
  }) {
    return StudentTermResultDto(
      enrollmentId: enrollmentId ?? this.enrollmentId,
      sectionId: sectionId ?? this.sectionId,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      processScore: processScore is double? ? processScore : this.processScore,
      finalExamScore: finalExamScore is double?
          ? finalExamScore
          : this.finalExamScore,
      totalScore: totalScore is double? ? totalScore : this.totalScore,
      gradeStatus: gradeStatus ?? this.gradeStatus,
      resultStatus: resultStatus ?? this.resultStatus,
      classAverageScore: classAverageScore is double?
          ? classAverageScore
          : this.classAverageScore,
      validGradedCount: validGradedCount ?? this.validGradedCount,
      comparisonStatus: comparisonStatus ?? this.comparisonStatus,
    );
  }
}
