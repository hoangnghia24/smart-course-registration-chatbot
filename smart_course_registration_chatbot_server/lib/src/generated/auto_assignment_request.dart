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
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i2;

abstract class AutoAssignmentRequest
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AutoAssignmentRequest._({
    required this.termId,
    required this.courseId,
    required this.curriculumVersionId,
    required this.admissionYear,
    this.plannedSemester,
    required this.sectionIds,
  });

  factory AutoAssignmentRequest({
    required int termId,
    required int courseId,
    required int curriculumVersionId,
    required int admissionYear,
    int? plannedSemester,
    required List<int> sectionIds,
  }) = _AutoAssignmentRequestImpl;

  factory AutoAssignmentRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AutoAssignmentRequest(
      termId: jsonSerialization['termId'] as int,
      courseId: jsonSerialization['courseId'] as int,
      curriculumVersionId: jsonSerialization['curriculumVersionId'] as int,
      admissionYear: jsonSerialization['admissionYear'] as int,
      plannedSemester: jsonSerialization['plannedSemester'] as int?,
      sectionIds: _i2.Protocol().deserialize<List<int>>(
        jsonSerialization['sectionIds'],
      ),
    );
  }

  int termId;

  int courseId;

  int curriculumVersionId;

  int admissionYear;

  /// null = server tu tinh theo khoa tuyen sinh va hoc ky
  int? plannedSemester;

  /// Rong = moi lop DRAFT/OPEN/CLOSED cua mon trong hoc ky
  List<int> sectionIds;

  /// Returns a shallow copy of this [AutoAssignmentRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AutoAssignmentRequest copyWith({
    int? termId,
    int? courseId,
    int? curriculumVersionId,
    int? admissionYear,
    int? plannedSemester,
    List<int>? sectionIds,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AutoAssignmentRequest',
      'termId': termId,
      'courseId': courseId,
      'curriculumVersionId': curriculumVersionId,
      'admissionYear': admissionYear,
      if (plannedSemester != null) 'plannedSemester': plannedSemester,
      'sectionIds': sectionIds.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AutoAssignmentRequest',
      'termId': termId,
      'courseId': courseId,
      'curriculumVersionId': curriculumVersionId,
      'admissionYear': admissionYear,
      if (plannedSemester != null) 'plannedSemester': plannedSemester,
      'sectionIds': sectionIds.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AutoAssignmentRequestImpl extends AutoAssignmentRequest {
  _AutoAssignmentRequestImpl({
    required int termId,
    required int courseId,
    required int curriculumVersionId,
    required int admissionYear,
    int? plannedSemester,
    required List<int> sectionIds,
  }) : super._(
         termId: termId,
         courseId: courseId,
         curriculumVersionId: curriculumVersionId,
         admissionYear: admissionYear,
         plannedSemester: plannedSemester,
         sectionIds: sectionIds,
       );

  /// Returns a shallow copy of this [AutoAssignmentRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AutoAssignmentRequest copyWith({
    int? termId,
    int? courseId,
    int? curriculumVersionId,
    int? admissionYear,
    Object? plannedSemester = _Undefined,
    List<int>? sectionIds,
  }) {
    return AutoAssignmentRequest(
      termId: termId ?? this.termId,
      courseId: courseId ?? this.courseId,
      curriculumVersionId: curriculumVersionId ?? this.curriculumVersionId,
      admissionYear: admissionYear ?? this.admissionYear,
      plannedSemester: plannedSemester is int?
          ? plannedSemester
          : this.plannedSemester,
      sectionIds: sectionIds ?? this.sectionIds.map((e0) => e0).toList(),
    );
  }
}
