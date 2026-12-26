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

/// F21 - Mot dong trong bang diem cua lop hoc phan.
abstract class SectionGradeRowDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  SectionGradeRowDto._({
    required this.enrollmentId,
    required this.studentId,
    required this.studentCode,
    this.studentName,
    this.processScore,
    this.finalExamScore,
    this.score,
    this.letterGrade,
    this.gradePoint4,
    required this.gradeStatus,
    required this.resultStatus,
    this.submittedAt,
    this.publishedAt,
    this.draftProcessScore,
    this.draftFinalExamScore,
    this.draftScore,
  });

  factory SectionGradeRowDto({
    required int enrollmentId,
    required int studentId,
    required String studentCode,
    String? studentName,
    double? processScore,
    double? finalExamScore,
    double? score,
    String? letterGrade,
    double? gradePoint4,
    required String gradeStatus,
    required String resultStatus,
    DateTime? submittedAt,
    DateTime? publishedAt,
    double? draftProcessScore,
    double? draftFinalExamScore,
    double? draftScore,
  }) = _SectionGradeRowDtoImpl;

  factory SectionGradeRowDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return SectionGradeRowDto(
      enrollmentId: jsonSerialization['enrollmentId'] as int,
      studentId: jsonSerialization['studentId'] as int,
      studentCode: jsonSerialization['studentCode'] as String,
      studentName: jsonSerialization['studentName'] as String?,
      processScore: (jsonSerialization['processScore'] as num?)?.toDouble(),
      finalExamScore: (jsonSerialization['finalExamScore'] as num?)?.toDouble(),
      score: (jsonSerialization['score'] as num?)?.toDouble(),
      letterGrade: jsonSerialization['letterGrade'] as String?,
      gradePoint4: (jsonSerialization['gradePoint4'] as num?)?.toDouble(),
      gradeStatus: jsonSerialization['gradeStatus'] as String,
      resultStatus: jsonSerialization['resultStatus'] as String,
      submittedAt: jsonSerialization['submittedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['submittedAt'],
            ),
      publishedAt: jsonSerialization['publishedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['publishedAt'],
            ),
      draftProcessScore: (jsonSerialization['draftProcessScore'] as num?)
          ?.toDouble(),
      draftFinalExamScore: (jsonSerialization['draftFinalExamScore'] as num?)
          ?.toDouble(),
      draftScore: (jsonSerialization['draftScore'] as num?)?.toDouble(),
    );
  }

  int enrollmentId;

  int studentId;

  String studentCode;

  String? studentName;

  double? processScore;

  double? finalExamScore;

  /// Diem tong ket
  double? score;

  /// Diem chu (A+..F); null khi chua co diem tong ket
  String? letterGrade;

  /// Diem hoc phan thang 4; null khi chua co diem tong ket
  double? gradePoint4;

  /// NOT_ENTERED, DRAFT, FINALIZED, PUBLISHED
  String gradeStatus;

  /// PENDING, PASSED, FAILED
  String resultStatus;

  DateTime? submittedAt;

  DateTime? publishedAt;

  /// Diem dang luu tam; chi co khi giang vien cua lop xem, Admin luon nhan null.
  /// Ca ba cot null thi dong dang dung diem chinh thuc o tren.
  double? draftProcessScore;

  double? draftFinalExamScore;

  double? draftScore;

  /// Returns a shallow copy of this [SectionGradeRowDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SectionGradeRowDto copyWith({
    int? enrollmentId,
    int? studentId,
    String? studentCode,
    String? studentName,
    double? processScore,
    double? finalExamScore,
    double? score,
    String? letterGrade,
    double? gradePoint4,
    String? gradeStatus,
    String? resultStatus,
    DateTime? submittedAt,
    DateTime? publishedAt,
    double? draftProcessScore,
    double? draftFinalExamScore,
    double? draftScore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SectionGradeRowDto',
      'enrollmentId': enrollmentId,
      'studentId': studentId,
      'studentCode': studentCode,
      if (studentName != null) 'studentName': studentName,
      if (processScore != null) 'processScore': processScore,
      if (finalExamScore != null) 'finalExamScore': finalExamScore,
      if (score != null) 'score': score,
      if (letterGrade != null) 'letterGrade': letterGrade,
      if (gradePoint4 != null) 'gradePoint4': gradePoint4,
      'gradeStatus': gradeStatus,
      'resultStatus': resultStatus,
      if (submittedAt != null) 'submittedAt': submittedAt?.toJson(),
      if (publishedAt != null) 'publishedAt': publishedAt?.toJson(),
      if (draftProcessScore != null) 'draftProcessScore': draftProcessScore,
      if (draftFinalExamScore != null)
        'draftFinalExamScore': draftFinalExamScore,
      if (draftScore != null) 'draftScore': draftScore,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SectionGradeRowDto',
      'enrollmentId': enrollmentId,
      'studentId': studentId,
      'studentCode': studentCode,
      if (studentName != null) 'studentName': studentName,
      if (processScore != null) 'processScore': processScore,
      if (finalExamScore != null) 'finalExamScore': finalExamScore,
      if (score != null) 'score': score,
      if (letterGrade != null) 'letterGrade': letterGrade,
      if (gradePoint4 != null) 'gradePoint4': gradePoint4,
      'gradeStatus': gradeStatus,
      'resultStatus': resultStatus,
      if (submittedAt != null) 'submittedAt': submittedAt?.toJson(),
      if (publishedAt != null) 'publishedAt': publishedAt?.toJson(),
      if (draftProcessScore != null) 'draftProcessScore': draftProcessScore,
      if (draftFinalExamScore != null)
        'draftFinalExamScore': draftFinalExamScore,
      if (draftScore != null) 'draftScore': draftScore,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SectionGradeRowDtoImpl extends SectionGradeRowDto {
  _SectionGradeRowDtoImpl({
    required int enrollmentId,
    required int studentId,
    required String studentCode,
    String? studentName,
    double? processScore,
    double? finalExamScore,
    double? score,
    String? letterGrade,
    double? gradePoint4,
    required String gradeStatus,
    required String resultStatus,
    DateTime? submittedAt,
    DateTime? publishedAt,
    double? draftProcessScore,
    double? draftFinalExamScore,
    double? draftScore,
  }) : super._(
         enrollmentId: enrollmentId,
         studentId: studentId,
         studentCode: studentCode,
         studentName: studentName,
         processScore: processScore,
         finalExamScore: finalExamScore,
         score: score,
         letterGrade: letterGrade,
         gradePoint4: gradePoint4,
         gradeStatus: gradeStatus,
         resultStatus: resultStatus,
         submittedAt: submittedAt,
         publishedAt: publishedAt,
         draftProcessScore: draftProcessScore,
         draftFinalExamScore: draftFinalExamScore,
         draftScore: draftScore,
       );

  /// Returns a shallow copy of this [SectionGradeRowDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SectionGradeRowDto copyWith({
    int? enrollmentId,
    int? studentId,
    String? studentCode,
    Object? studentName = _Undefined,
    Object? processScore = _Undefined,
    Object? finalExamScore = _Undefined,
    Object? score = _Undefined,
    Object? letterGrade = _Undefined,
    Object? gradePoint4 = _Undefined,
    String? gradeStatus,
    String? resultStatus,
    Object? submittedAt = _Undefined,
    Object? publishedAt = _Undefined,
    Object? draftProcessScore = _Undefined,
    Object? draftFinalExamScore = _Undefined,
    Object? draftScore = _Undefined,
  }) {
    return SectionGradeRowDto(
      enrollmentId: enrollmentId ?? this.enrollmentId,
      studentId: studentId ?? this.studentId,
      studentCode: studentCode ?? this.studentCode,
      studentName: studentName is String? ? studentName : this.studentName,
      processScore: processScore is double? ? processScore : this.processScore,
      finalExamScore: finalExamScore is double?
          ? finalExamScore
          : this.finalExamScore,
      score: score is double? ? score : this.score,
      letterGrade: letterGrade is String? ? letterGrade : this.letterGrade,
      gradePoint4: gradePoint4 is double? ? gradePoint4 : this.gradePoint4,
      gradeStatus: gradeStatus ?? this.gradeStatus,
      resultStatus: resultStatus ?? this.resultStatus,
      submittedAt: submittedAt is DateTime? ? submittedAt : this.submittedAt,
      publishedAt: publishedAt is DateTime? ? publishedAt : this.publishedAt,
      draftProcessScore: draftProcessScore is double?
          ? draftProcessScore
          : this.draftProcessScore,
      draftFinalExamScore: draftFinalExamScore is double?
          ? draftFinalExamScore
          : this.draftFinalExamScore,
      draftScore: draftScore is double? ? draftScore : this.draftScore,
    );
  }
}
