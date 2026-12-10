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
import 'course_section_dto.dart' as _i2;
import 'registration_condition_dto.dart' as _i3;
import 'registration_evidence_dto.dart' as _i4;
import 'registration_section_check_dto.dart' as _i5;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i6;

abstract class RegistrationRecommendationDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RegistrationRecommendationDto._({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.curriculumSemester,
    required this.isRequired,
    required this.reasonCode,
    required this.reason,
    required this.sections,
    this.eligible,
    this.eligibilityStatus,
    this.isPriority,
    this.priorityRank,
    this.checks,
    this.evidence,
    this.sectionChecks,
  });

  factory RegistrationRecommendationDto({
    required int courseId,
    required String courseCode,
    required String courseName,
    required int credits,
    required int curriculumSemester,
    required bool isRequired,
    required String reasonCode,
    required String reason,
    required List<_i2.CourseSectionDto> sections,
    bool? eligible,
    String? eligibilityStatus,
    bool? isPriority,
    int? priorityRank,
    List<_i3.RegistrationConditionDto>? checks,
    List<_i4.RegistrationEvidenceDto>? evidence,
    List<_i5.RegistrationSectionCheckDto>? sectionChecks,
  }) = _RegistrationRecommendationDtoImpl;

  factory RegistrationRecommendationDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RegistrationRecommendationDto(
      courseId: jsonSerialization['courseId'] as int,
      courseCode: jsonSerialization['courseCode'] as String,
      courseName: jsonSerialization['courseName'] as String,
      credits: jsonSerialization['credits'] as int,
      curriculumSemester: jsonSerialization['curriculumSemester'] as int,
      isRequired: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['isRequired'],
      ),
      reasonCode: jsonSerialization['reasonCode'] as String,
      reason: jsonSerialization['reason'] as String,
      sections: _i6.Protocol().deserialize<List<_i2.CourseSectionDto>>(
        jsonSerialization['sections'],
      ),
      eligible: jsonSerialization['eligible'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['eligible']),
      eligibilityStatus: jsonSerialization['eligibilityStatus'] as String?,
      isPriority: jsonSerialization['isPriority'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['isPriority']),
      priorityRank: jsonSerialization['priorityRank'] as int?,
      checks: jsonSerialization['checks'] == null
          ? null
          : _i6.Protocol().deserialize<List<_i3.RegistrationConditionDto>>(
              jsonSerialization['checks'],
            ),
      evidence: jsonSerialization['evidence'] == null
          ? null
          : _i6.Protocol().deserialize<List<_i4.RegistrationEvidenceDto>>(
              jsonSerialization['evidence'],
            ),
      sectionChecks: jsonSerialization['sectionChecks'] == null
          ? null
          : _i6.Protocol().deserialize<List<_i5.RegistrationSectionCheckDto>>(
              jsonSerialization['sectionChecks'],
            ),
    );
  }

  int courseId;

  String courseCode;

  String courseName;

  int credits;

  int curriculumSemester;

  bool isRequired;

  String reasonCode;

  String reason;

  List<_i2.CourseSectionDto> sections;

  /// Ket luan cap mon: co it nhat mot lop du dieu kien REGULAR; null khi UNKNOWN.
  bool? eligible;

  /// ELIGIBLE, INELIGIBLE, UNKNOWN. Nullable de tuong thich response cu.
  String? eligibilityStatus;

  /// Uu tien mon bat buoc chua dat/chua hoc, doc lap voi eligible.
  bool? isPriority;

  /// Thu tu tu 1 trong nhom uu tien cua response; null neu khong uu tien.
  int? priorityRank;

  /// Kiem tra cua lop du dieu kien dau tien, hoac lop chua ro/dau tien khi bi chan.
  List<_i3.RegistrationConditionDto>? checks;

  List<_i4.RegistrationEvidenceDto>? evidence;

  /// Chi tiet tung lop de khong ghep cac dieu kien cua nhieu lop.
  List<_i5.RegistrationSectionCheckDto>? sectionChecks;

  /// Returns a shallow copy of this [RegistrationRecommendationDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegistrationRecommendationDto copyWith({
    int? courseId,
    String? courseCode,
    String? courseName,
    int? credits,
    int? curriculumSemester,
    bool? isRequired,
    String? reasonCode,
    String? reason,
    List<_i2.CourseSectionDto>? sections,
    bool? eligible,
    String? eligibilityStatus,
    bool? isPriority,
    int? priorityRank,
    List<_i3.RegistrationConditionDto>? checks,
    List<_i4.RegistrationEvidenceDto>? evidence,
    List<_i5.RegistrationSectionCheckDto>? sectionChecks,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegistrationRecommendationDto',
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'credits': credits,
      'curriculumSemester': curriculumSemester,
      'isRequired': isRequired,
      'reasonCode': reasonCode,
      'reason': reason,
      'sections': sections.toJson(valueToJson: (v) => v.toJson()),
      if (eligible != null) 'eligible': eligible,
      if (eligibilityStatus != null) 'eligibilityStatus': eligibilityStatus,
      if (isPriority != null) 'isPriority': isPriority,
      if (priorityRank != null) 'priorityRank': priorityRank,
      if (checks != null)
        'checks': checks?.toJson(valueToJson: (v) => v.toJson()),
      if (evidence != null)
        'evidence': evidence?.toJson(valueToJson: (v) => v.toJson()),
      if (sectionChecks != null)
        'sectionChecks': sectionChecks?.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RegistrationRecommendationDto',
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'credits': credits,
      'curriculumSemester': curriculumSemester,
      'isRequired': isRequired,
      'reasonCode': reasonCode,
      'reason': reason,
      'sections': sections.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (eligible != null) 'eligible': eligible,
      if (eligibilityStatus != null) 'eligibilityStatus': eligibilityStatus,
      if (isPriority != null) 'isPriority': isPriority,
      if (priorityRank != null) 'priorityRank': priorityRank,
      if (checks != null)
        'checks': checks?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (evidence != null)
        'evidence': evidence?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (sectionChecks != null)
        'sectionChecks': sectionChecks?.toJson(
          valueToJson: (v) => v.toJsonForProtocol(),
        ),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RegistrationRecommendationDtoImpl extends RegistrationRecommendationDto {
  _RegistrationRecommendationDtoImpl({
    required int courseId,
    required String courseCode,
    required String courseName,
    required int credits,
    required int curriculumSemester,
    required bool isRequired,
    required String reasonCode,
    required String reason,
    required List<_i2.CourseSectionDto> sections,
    bool? eligible,
    String? eligibilityStatus,
    bool? isPriority,
    int? priorityRank,
    List<_i3.RegistrationConditionDto>? checks,
    List<_i4.RegistrationEvidenceDto>? evidence,
    List<_i5.RegistrationSectionCheckDto>? sectionChecks,
  }) : super._(
         courseId: courseId,
         courseCode: courseCode,
         courseName: courseName,
         credits: credits,
         curriculumSemester: curriculumSemester,
         isRequired: isRequired,
         reasonCode: reasonCode,
         reason: reason,
         sections: sections,
         eligible: eligible,
         eligibilityStatus: eligibilityStatus,
         isPriority: isPriority,
         priorityRank: priorityRank,
         checks: checks,
         evidence: evidence,
         sectionChecks: sectionChecks,
       );

  /// Returns a shallow copy of this [RegistrationRecommendationDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegistrationRecommendationDto copyWith({
    int? courseId,
    String? courseCode,
    String? courseName,
    int? credits,
    int? curriculumSemester,
    bool? isRequired,
    String? reasonCode,
    String? reason,
    List<_i2.CourseSectionDto>? sections,
    Object? eligible = _Undefined,
    Object? eligibilityStatus = _Undefined,
    Object? isPriority = _Undefined,
    Object? priorityRank = _Undefined,
    Object? checks = _Undefined,
    Object? evidence = _Undefined,
    Object? sectionChecks = _Undefined,
  }) {
    return RegistrationRecommendationDto(
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      credits: credits ?? this.credits,
      curriculumSemester: curriculumSemester ?? this.curriculumSemester,
      isRequired: isRequired ?? this.isRequired,
      reasonCode: reasonCode ?? this.reasonCode,
      reason: reason ?? this.reason,
      sections: sections ?? this.sections.map((e0) => e0.copyWith()).toList(),
      eligible: eligible is bool? ? eligible : this.eligible,
      eligibilityStatus: eligibilityStatus is String?
          ? eligibilityStatus
          : this.eligibilityStatus,
      isPriority: isPriority is bool? ? isPriority : this.isPriority,
      priorityRank: priorityRank is int? ? priorityRank : this.priorityRank,
      checks: checks is List<_i3.RegistrationConditionDto>?
          ? checks
          : this.checks?.map((e0) => e0.copyWith()).toList(),
      evidence: evidence is List<_i4.RegistrationEvidenceDto>?
          ? evidence
          : this.evidence?.map((e0) => e0.copyWith()).toList(),
      sectionChecks: sectionChecks is List<_i5.RegistrationSectionCheckDto>?
          ? sectionChecks
          : this.sectionChecks?.map((e0) => e0.copyWith()).toList(),
    );
  }
}
