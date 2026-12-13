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

abstract class LecturerSectionGradeSummaryDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LecturerSectionGradeSummaryDto._({
    required this.sectionId,
    required this.sectionCode,
    required this.enrolledCount,
    required this.validSubmittedCount,
    required this.gradeState,
    required this.gradeWindowState,
    this.deadline,
  });

  factory LecturerSectionGradeSummaryDto({
    required int sectionId,
    required String sectionCode,
    required int enrolledCount,
    required int validSubmittedCount,
    required String gradeState,
    required String gradeWindowState,
    DateTime? deadline,
  }) = _LecturerSectionGradeSummaryDtoImpl;

  factory LecturerSectionGradeSummaryDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return LecturerSectionGradeSummaryDto(
      sectionId: jsonSerialization['sectionId'] as int,
      sectionCode: jsonSerialization['sectionCode'] as String,
      enrolledCount: jsonSerialization['enrolledCount'] as int,
      validSubmittedCount: jsonSerialization['validSubmittedCount'] as int,
      gradeState: jsonSerialization['gradeState'] as String,
      gradeWindowState: jsonSerialization['gradeWindowState'] as String,
      deadline: jsonSerialization['deadline'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['deadline']),
    );
  }

  int sectionId;

  String sectionCode;

  int enrolledCount;

  int validSubmittedCount;

  String gradeState;

  String gradeWindowState;

  DateTime? deadline;

  /// Returns a shallow copy of this [LecturerSectionGradeSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LecturerSectionGradeSummaryDto copyWith({
    int? sectionId,
    String? sectionCode,
    int? enrolledCount,
    int? validSubmittedCount,
    String? gradeState,
    String? gradeWindowState,
    DateTime? deadline,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LecturerSectionGradeSummaryDto',
      'sectionId': sectionId,
      'sectionCode': sectionCode,
      'enrolledCount': enrolledCount,
      'validSubmittedCount': validSubmittedCount,
      'gradeState': gradeState,
      'gradeWindowState': gradeWindowState,
      if (deadline != null) 'deadline': deadline?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LecturerSectionGradeSummaryDto',
      'sectionId': sectionId,
      'sectionCode': sectionCode,
      'enrolledCount': enrolledCount,
      'validSubmittedCount': validSubmittedCount,
      'gradeState': gradeState,
      'gradeWindowState': gradeWindowState,
      if (deadline != null) 'deadline': deadline?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LecturerSectionGradeSummaryDtoImpl
    extends LecturerSectionGradeSummaryDto {
  _LecturerSectionGradeSummaryDtoImpl({
    required int sectionId,
    required String sectionCode,
    required int enrolledCount,
    required int validSubmittedCount,
    required String gradeState,
    required String gradeWindowState,
    DateTime? deadline,
  }) : super._(
         sectionId: sectionId,
         sectionCode: sectionCode,
         enrolledCount: enrolledCount,
         validSubmittedCount: validSubmittedCount,
         gradeState: gradeState,
         gradeWindowState: gradeWindowState,
         deadline: deadline,
       );

  /// Returns a shallow copy of this [LecturerSectionGradeSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LecturerSectionGradeSummaryDto copyWith({
    int? sectionId,
    String? sectionCode,
    int? enrolledCount,
    int? validSubmittedCount,
    String? gradeState,
    String? gradeWindowState,
    Object? deadline = _Undefined,
  }) {
    return LecturerSectionGradeSummaryDto(
      sectionId: sectionId ?? this.sectionId,
      sectionCode: sectionCode ?? this.sectionCode,
      enrolledCount: enrolledCount ?? this.enrolledCount,
      validSubmittedCount: validSubmittedCount ?? this.validSubmittedCount,
      gradeState: gradeState ?? this.gradeState,
      gradeWindowState: gradeWindowState ?? this.gradeWindowState,
      deadline: deadline is DateTime? ? deadline : this.deadline,
    );
  }
}
