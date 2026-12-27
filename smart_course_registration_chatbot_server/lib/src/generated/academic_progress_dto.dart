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
import 'academic_course_progress_dto.dart' as _i2;
import 'academic_year_summary_dto.dart' as _i3;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i4;

/// F23 - Tong hop tien do hoc tap
abstract class AcademicProgressDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AcademicProgressDto._({
    required this.curriculumVersionId,
    this.totalCredits,
    this.earnedCredits,
    this.remainingCredits,
    required this.creditStatus,
    this.gpa,
    this.gpa4,
    required this.gpaStatus,
    this.academicStatus,
    this.academicStatusLabel,
    required this.courses,
    this.years,
  });

  factory AcademicProgressDto({
    required int curriculumVersionId,
    double? totalCredits,
    double? earnedCredits,
    double? remainingCredits,
    required String creditStatus,
    double? gpa,
    double? gpa4,
    required String gpaStatus,
    String? academicStatus,
    String? academicStatusLabel,
    required List<_i2.AcademicCourseProgressDto> courses,
    List<_i3.AcademicYearSummaryDto>? years,
  }) = _AcademicProgressDtoImpl;

  factory AcademicProgressDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return AcademicProgressDto(
      curriculumVersionId: jsonSerialization['curriculumVersionId'] as int,
      totalCredits: (jsonSerialization['totalCredits'] as num?)?.toDouble(),
      earnedCredits: (jsonSerialization['earnedCredits'] as num?)?.toDouble(),
      remainingCredits: (jsonSerialization['remainingCredits'] as num?)
          ?.toDouble(),
      creditStatus: jsonSerialization['creditStatus'] as String,
      gpa: (jsonSerialization['gpa'] as num?)?.toDouble(),
      gpa4: (jsonSerialization['gpa4'] as num?)?.toDouble(),
      gpaStatus: jsonSerialization['gpaStatus'] as String,
      academicStatus: jsonSerialization['academicStatus'] as String?,
      academicStatusLabel: jsonSerialization['academicStatusLabel'] as String?,
      courses: _i4.Protocol().deserialize<List<_i2.AcademicCourseProgressDto>>(
        jsonSerialization['courses'],
      ),
      years: jsonSerialization['years'] == null
          ? null
          : _i4.Protocol().deserialize<List<_i3.AcademicYearSummaryDto>>(
              jsonSerialization['years'],
            ),
    );
  }

  /// Phien ban CTDT cua sinh vien
  int curriculumVersionId;

  /// Tong tin chi CTDT yeu cau
  double? totalCredits;

  /// Tin chi da duoc cong nhan
  double? earnedCredits;

  /// Tin chi con thieu
  double? remainingCredits;

  /// CONFIRMED, POLICY_PENDING
  String creditStatus;

  /// Diem trung binh tich luy thang 10 (trong so tin chi), chi tinh mon da dat
  double? gpa;

  /// Diem trung binh tich luy thang 4, quy doi tung mon theo bang HCMUTE
  double? gpa4;

  /// AVAILABLE, NO_DATA, POLICY_PENDING
  String gpaStatus;

  /// Trang thai hoc tap cua sinh vien: STUDYING, SUSPENDED, ...
  String? academicStatus;

  /// Nhan tieng Viet cua academicStatus
  String? academicStatusLabel;

  /// Danh sach tien do tung hoc phan
  List<_i2.AcademicCourseProgressDto> courses;

  /// Diem trung binh va xep loai theo nam hoc, hoc ky; nam moi truoc
  List<_i3.AcademicYearSummaryDto>? years;

  /// Returns a shallow copy of this [AcademicProgressDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AcademicProgressDto copyWith({
    int? curriculumVersionId,
    double? totalCredits,
    double? earnedCredits,
    double? remainingCredits,
    String? creditStatus,
    double? gpa,
    double? gpa4,
    String? gpaStatus,
    String? academicStatus,
    String? academicStatusLabel,
    List<_i2.AcademicCourseProgressDto>? courses,
    List<_i3.AcademicYearSummaryDto>? years,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AcademicProgressDto',
      'curriculumVersionId': curriculumVersionId,
      if (totalCredits != null) 'totalCredits': totalCredits,
      if (earnedCredits != null) 'earnedCredits': earnedCredits,
      if (remainingCredits != null) 'remainingCredits': remainingCredits,
      'creditStatus': creditStatus,
      if (gpa != null) 'gpa': gpa,
      if (gpa4 != null) 'gpa4': gpa4,
      'gpaStatus': gpaStatus,
      if (academicStatus != null) 'academicStatus': academicStatus,
      if (academicStatusLabel != null)
        'academicStatusLabel': academicStatusLabel,
      'courses': courses.toJson(valueToJson: (v) => v.toJson()),
      if (years != null) 'years': years?.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AcademicProgressDto',
      'curriculumVersionId': curriculumVersionId,
      if (totalCredits != null) 'totalCredits': totalCredits,
      if (earnedCredits != null) 'earnedCredits': earnedCredits,
      if (remainingCredits != null) 'remainingCredits': remainingCredits,
      'creditStatus': creditStatus,
      if (gpa != null) 'gpa': gpa,
      if (gpa4 != null) 'gpa4': gpa4,
      'gpaStatus': gpaStatus,
      if (academicStatus != null) 'academicStatus': academicStatus,
      if (academicStatusLabel != null)
        'academicStatusLabel': academicStatusLabel,
      'courses': courses.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (years != null)
        'years': years?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AcademicProgressDtoImpl extends AcademicProgressDto {
  _AcademicProgressDtoImpl({
    required int curriculumVersionId,
    double? totalCredits,
    double? earnedCredits,
    double? remainingCredits,
    required String creditStatus,
    double? gpa,
    double? gpa4,
    required String gpaStatus,
    String? academicStatus,
    String? academicStatusLabel,
    required List<_i2.AcademicCourseProgressDto> courses,
    List<_i3.AcademicYearSummaryDto>? years,
  }) : super._(
         curriculumVersionId: curriculumVersionId,
         totalCredits: totalCredits,
         earnedCredits: earnedCredits,
         remainingCredits: remainingCredits,
         creditStatus: creditStatus,
         gpa: gpa,
         gpa4: gpa4,
         gpaStatus: gpaStatus,
         academicStatus: academicStatus,
         academicStatusLabel: academicStatusLabel,
         courses: courses,
         years: years,
       );

  /// Returns a shallow copy of this [AcademicProgressDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AcademicProgressDto copyWith({
    int? curriculumVersionId,
    Object? totalCredits = _Undefined,
    Object? earnedCredits = _Undefined,
    Object? remainingCredits = _Undefined,
    String? creditStatus,
    Object? gpa = _Undefined,
    Object? gpa4 = _Undefined,
    String? gpaStatus,
    Object? academicStatus = _Undefined,
    Object? academicStatusLabel = _Undefined,
    List<_i2.AcademicCourseProgressDto>? courses,
    Object? years = _Undefined,
  }) {
    return AcademicProgressDto(
      curriculumVersionId: curriculumVersionId ?? this.curriculumVersionId,
      totalCredits: totalCredits is double? ? totalCredits : this.totalCredits,
      earnedCredits: earnedCredits is double?
          ? earnedCredits
          : this.earnedCredits,
      remainingCredits: remainingCredits is double?
          ? remainingCredits
          : this.remainingCredits,
      creditStatus: creditStatus ?? this.creditStatus,
      gpa: gpa is double? ? gpa : this.gpa,
      gpa4: gpa4 is double? ? gpa4 : this.gpa4,
      gpaStatus: gpaStatus ?? this.gpaStatus,
      academicStatus: academicStatus is String?
          ? academicStatus
          : this.academicStatus,
      academicStatusLabel: academicStatusLabel is String?
          ? academicStatusLabel
          : this.academicStatusLabel,
      courses: courses ?? this.courses.map((e0) => e0.copyWith()).toList(),
      years: years is List<_i3.AcademicYearSummaryDto>?
          ? years
          : this.years?.map((e0) => e0.copyWith()).toList(),
    );
  }
}
