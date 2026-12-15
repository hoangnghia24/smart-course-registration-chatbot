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

/// Mot lan hoc cua mon trong mot hoc ky thuc te.
abstract class AcademicCourseAttemptDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AcademicCourseAttemptDto._({
    required this.enrollmentId,
    required this.sectionId,
    required this.sectionCode,
    required this.termId,
    required this.academicYear,
    required this.termName,
    required this.termStartAt,
    this.processScore,
    this.finalExamScore,
    this.totalScore,
    required this.gradeStatus,
    required this.resultStatus,
    this.submittedAt,
  });

  factory AcademicCourseAttemptDto({
    required int enrollmentId,
    required int sectionId,
    required String sectionCode,
    required int termId,
    required String academicYear,
    required String termName,
    required DateTime termStartAt,
    double? processScore,
    double? finalExamScore,
    double? totalScore,
    required String gradeStatus,
    required String resultStatus,
    DateTime? submittedAt,
  }) = _AcademicCourseAttemptDtoImpl;

  factory AcademicCourseAttemptDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AcademicCourseAttemptDto(
      enrollmentId: jsonSerialization['enrollmentId'] as int,
      sectionId: jsonSerialization['sectionId'] as int,
      sectionCode: jsonSerialization['sectionCode'] as String,
      termId: jsonSerialization['termId'] as int,
      academicYear: jsonSerialization['academicYear'] as String,
      termName: jsonSerialization['termName'] as String,
      termStartAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['termStartAt'],
      ),
      processScore: (jsonSerialization['processScore'] as num?)?.toDouble(),
      finalExamScore: (jsonSerialization['finalExamScore'] as num?)?.toDouble(),
      totalScore: (jsonSerialization['totalScore'] as num?)?.toDouble(),
      gradeStatus: jsonSerialization['gradeStatus'] as String,
      resultStatus: jsonSerialization['resultStatus'] as String,
      submittedAt: jsonSerialization['submittedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['submittedAt'],
            ),
    );
  }

  int enrollmentId;

  int sectionId;

  String sectionCode;

  int termId;

  String academicYear;

  String termName;

  DateTime termStartAt;

  double? processScore;

  double? finalExamScore;

  double? totalScore;

  /// FINALIZED hoac PUBLISHED khi duoc phep xem diem.
  String gradeStatus;

  /// PASSED/FAILED chi khi ket qua da cong bo; con lai PENDING.
  String resultStatus;

  DateTime? submittedAt;

  /// Returns a shallow copy of this [AcademicCourseAttemptDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AcademicCourseAttemptDto copyWith({
    int? enrollmentId,
    int? sectionId,
    String? sectionCode,
    int? termId,
    String? academicYear,
    String? termName,
    DateTime? termStartAt,
    double? processScore,
    double? finalExamScore,
    double? totalScore,
    String? gradeStatus,
    String? resultStatus,
    DateTime? submittedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AcademicCourseAttemptDto',
      'enrollmentId': enrollmentId,
      'sectionId': sectionId,
      'sectionCode': sectionCode,
      'termId': termId,
      'academicYear': academicYear,
      'termName': termName,
      'termStartAt': termStartAt.toJson(),
      if (processScore != null) 'processScore': processScore,
      if (finalExamScore != null) 'finalExamScore': finalExamScore,
      if (totalScore != null) 'totalScore': totalScore,
      'gradeStatus': gradeStatus,
      'resultStatus': resultStatus,
      if (submittedAt != null) 'submittedAt': submittedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AcademicCourseAttemptDto',
      'enrollmentId': enrollmentId,
      'sectionId': sectionId,
      'sectionCode': sectionCode,
      'termId': termId,
      'academicYear': academicYear,
      'termName': termName,
      'termStartAt': termStartAt.toJson(),
      if (processScore != null) 'processScore': processScore,
      if (finalExamScore != null) 'finalExamScore': finalExamScore,
      if (totalScore != null) 'totalScore': totalScore,
      'gradeStatus': gradeStatus,
      'resultStatus': resultStatus,
      if (submittedAt != null) 'submittedAt': submittedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AcademicCourseAttemptDtoImpl extends AcademicCourseAttemptDto {
  _AcademicCourseAttemptDtoImpl({
    required int enrollmentId,
    required int sectionId,
    required String sectionCode,
    required int termId,
    required String academicYear,
    required String termName,
    required DateTime termStartAt,
    double? processScore,
    double? finalExamScore,
    double? totalScore,
    required String gradeStatus,
    required String resultStatus,
    DateTime? submittedAt,
  }) : super._(
         enrollmentId: enrollmentId,
         sectionId: sectionId,
         sectionCode: sectionCode,
         termId: termId,
         academicYear: academicYear,
         termName: termName,
         termStartAt: termStartAt,
         processScore: processScore,
         finalExamScore: finalExamScore,
         totalScore: totalScore,
         gradeStatus: gradeStatus,
         resultStatus: resultStatus,
         submittedAt: submittedAt,
       );

  /// Returns a shallow copy of this [AcademicCourseAttemptDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AcademicCourseAttemptDto copyWith({
    int? enrollmentId,
    int? sectionId,
    String? sectionCode,
    int? termId,
    String? academicYear,
    String? termName,
    DateTime? termStartAt,
    Object? processScore = _Undefined,
    Object? finalExamScore = _Undefined,
    Object? totalScore = _Undefined,
    String? gradeStatus,
    String? resultStatus,
    Object? submittedAt = _Undefined,
  }) {
    return AcademicCourseAttemptDto(
      enrollmentId: enrollmentId ?? this.enrollmentId,
      sectionId: sectionId ?? this.sectionId,
      sectionCode: sectionCode ?? this.sectionCode,
      termId: termId ?? this.termId,
      academicYear: academicYear ?? this.academicYear,
      termName: termName ?? this.termName,
      termStartAt: termStartAt ?? this.termStartAt,
      processScore: processScore is double? ? processScore : this.processScore,
      finalExamScore: finalExamScore is double?
          ? finalExamScore
          : this.finalExamScore,
      totalScore: totalScore is double? ? totalScore : this.totalScore,
      gradeStatus: gradeStatus ?? this.gradeStatus,
      resultStatus: resultStatus ?? this.resultStatus,
      submittedAt: submittedAt is DateTime? ? submittedAt : this.submittedAt,
    );
  }
}
