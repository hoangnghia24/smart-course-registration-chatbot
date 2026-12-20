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
import 'term_auto_assignment_course_row.dart' as _i2;
import 'term_auto_assignment_unassigned.dart' as _i3;
import 'auto_assignment_skipped_section.dart' as _i4;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i5;

/// Ket qua phan lop tu dong cho ca hoc ky.
abstract class TermAutoAssignmentResult
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TermAutoAssignmentResult._({
    required this.termId,
    required this.confirmed,
    required this.totalStudents,
    required this.assignedEnrollments,
    required this.alreadyEnrolledEnrollments,
    required this.unassignedEnrollments,
    required this.unassignedStudents,
    required this.courses,
    required this.unassigned,
    required this.skippedSections,
  });

  factory TermAutoAssignmentResult({
    required int termId,
    required bool confirmed,
    required int totalStudents,
    required int assignedEnrollments,
    required int alreadyEnrolledEnrollments,
    required int unassignedEnrollments,
    required int unassignedStudents,
    required List<_i2.TermAutoAssignmentCourseRow> courses,
    required List<_i3.TermAutoAssignmentUnassigned> unassigned,
    required List<_i4.AutoAssignmentSkippedSection> skippedSections,
  }) = _TermAutoAssignmentResultImpl;

  factory TermAutoAssignmentResult.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return TermAutoAssignmentResult(
      termId: jsonSerialization['termId'] as int,
      confirmed: _i1.BoolJsonExtension.fromJson(jsonSerialization['confirmed']),
      totalStudents: jsonSerialization['totalStudents'] as int,
      assignedEnrollments: jsonSerialization['assignedEnrollments'] as int,
      alreadyEnrolledEnrollments:
          jsonSerialization['alreadyEnrolledEnrollments'] as int,
      unassignedEnrollments: jsonSerialization['unassignedEnrollments'] as int,
      unassignedStudents: jsonSerialization['unassignedStudents'] as int,
      courses: _i5.Protocol()
          .deserialize<List<_i2.TermAutoAssignmentCourseRow>>(
            jsonSerialization['courses'],
          ),
      unassigned: _i5.Protocol()
          .deserialize<List<_i3.TermAutoAssignmentUnassigned>>(
            jsonSerialization['unassigned'],
          ),
      skippedSections: _i5.Protocol()
          .deserialize<List<_i4.AutoAssignmentSkippedSection>>(
            jsonSerialization['skippedSections'],
          ),
    );
  }

  int termId;

  bool confirmed;

  int totalStudents;

  /// So luot sinh vien - mon xep duoc trong lan chay nay
  int assignedEnrollments;

  /// So luot da co lop tu truoc
  int alreadyEnrolledEnrollments;

  /// So LUOT chua xep duoc = unassigned.length
  int unassignedEnrollments;

  /// So SINH VIEN duy nhat trong unassigned
  int unassignedStudents;

  List<_i2.TermAutoAssignmentCourseRow> courses;

  List<_i3.TermAutoAssignmentUnassigned> unassigned;

  List<_i4.AutoAssignmentSkippedSection> skippedSections;

  /// Returns a shallow copy of this [TermAutoAssignmentResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TermAutoAssignmentResult copyWith({
    int? termId,
    bool? confirmed,
    int? totalStudents,
    int? assignedEnrollments,
    int? alreadyEnrolledEnrollments,
    int? unassignedEnrollments,
    int? unassignedStudents,
    List<_i2.TermAutoAssignmentCourseRow>? courses,
    List<_i3.TermAutoAssignmentUnassigned>? unassigned,
    List<_i4.AutoAssignmentSkippedSection>? skippedSections,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TermAutoAssignmentResult',
      'termId': termId,
      'confirmed': confirmed,
      'totalStudents': totalStudents,
      'assignedEnrollments': assignedEnrollments,
      'alreadyEnrolledEnrollments': alreadyEnrolledEnrollments,
      'unassignedEnrollments': unassignedEnrollments,
      'unassignedStudents': unassignedStudents,
      'courses': courses.toJson(valueToJson: (v) => v.toJson()),
      'unassigned': unassigned.toJson(valueToJson: (v) => v.toJson()),
      'skippedSections': skippedSections.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TermAutoAssignmentResult',
      'termId': termId,
      'confirmed': confirmed,
      'totalStudents': totalStudents,
      'assignedEnrollments': assignedEnrollments,
      'alreadyEnrolledEnrollments': alreadyEnrolledEnrollments,
      'unassignedEnrollments': unassignedEnrollments,
      'unassignedStudents': unassignedStudents,
      'courses': courses.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'unassigned': unassigned.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'skippedSections': skippedSections.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _TermAutoAssignmentResultImpl extends TermAutoAssignmentResult {
  _TermAutoAssignmentResultImpl({
    required int termId,
    required bool confirmed,
    required int totalStudents,
    required int assignedEnrollments,
    required int alreadyEnrolledEnrollments,
    required int unassignedEnrollments,
    required int unassignedStudents,
    required List<_i2.TermAutoAssignmentCourseRow> courses,
    required List<_i3.TermAutoAssignmentUnassigned> unassigned,
    required List<_i4.AutoAssignmentSkippedSection> skippedSections,
  }) : super._(
         termId: termId,
         confirmed: confirmed,
         totalStudents: totalStudents,
         assignedEnrollments: assignedEnrollments,
         alreadyEnrolledEnrollments: alreadyEnrolledEnrollments,
         unassignedEnrollments: unassignedEnrollments,
         unassignedStudents: unassignedStudents,
         courses: courses,
         unassigned: unassigned,
         skippedSections: skippedSections,
       );

  /// Returns a shallow copy of this [TermAutoAssignmentResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TermAutoAssignmentResult copyWith({
    int? termId,
    bool? confirmed,
    int? totalStudents,
    int? assignedEnrollments,
    int? alreadyEnrolledEnrollments,
    int? unassignedEnrollments,
    int? unassignedStudents,
    List<_i2.TermAutoAssignmentCourseRow>? courses,
    List<_i3.TermAutoAssignmentUnassigned>? unassigned,
    List<_i4.AutoAssignmentSkippedSection>? skippedSections,
  }) {
    return TermAutoAssignmentResult(
      termId: termId ?? this.termId,
      confirmed: confirmed ?? this.confirmed,
      totalStudents: totalStudents ?? this.totalStudents,
      assignedEnrollments: assignedEnrollments ?? this.assignedEnrollments,
      alreadyEnrolledEnrollments:
          alreadyEnrolledEnrollments ?? this.alreadyEnrolledEnrollments,
      unassignedEnrollments:
          unassignedEnrollments ?? this.unassignedEnrollments,
      unassignedStudents: unassignedStudents ?? this.unassignedStudents,
      courses: courses ?? this.courses.map((e0) => e0.copyWith()).toList(),
      unassigned:
          unassigned ?? this.unassigned.map((e0) => e0.copyWith()).toList(),
      skippedSections:
          skippedSections ??
          this.skippedSections.map((e0) => e0.copyWith()).toList(),
    );
  }
}
