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
import 'auto_assignment_section_result.dart' as _i2;
import 'auto_assignment_student_result.dart' as _i3;
import 'auto_assignment_skipped_section.dart' as _i4;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i5;

abstract class AutoAssignmentResult
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AutoAssignmentResult._({
    required this.totalStudents,
    required this.eligibleStudents,
    required this.assignedStudents,
    required this.unassignedStudents,
    required this.sections,
    required this.assignments,
    required this.unassigned,
    required this.confirmed,
    required this.skippedSections,
  });

  factory AutoAssignmentResult({
    required int totalStudents,
    required int eligibleStudents,
    required int assignedStudents,
    required int unassignedStudents,
    required List<_i2.AutoAssignmentSectionResult> sections,
    required List<_i3.AutoAssignmentStudentResult> assignments,
    required List<_i3.AutoAssignmentStudentResult> unassigned,
    required bool confirmed,
    required List<_i4.AutoAssignmentSkippedSection> skippedSections,
  }) = _AutoAssignmentResultImpl;

  factory AutoAssignmentResult.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AutoAssignmentResult(
      totalStudents: jsonSerialization['totalStudents'] as int,
      eligibleStudents: jsonSerialization['eligibleStudents'] as int,
      assignedStudents: jsonSerialization['assignedStudents'] as int,
      unassignedStudents: jsonSerialization['unassignedStudents'] as int,
      sections: _i5.Protocol()
          .deserialize<List<_i2.AutoAssignmentSectionResult>>(
            jsonSerialization['sections'],
          ),
      assignments: _i5.Protocol()
          .deserialize<List<_i3.AutoAssignmentStudentResult>>(
            jsonSerialization['assignments'],
          ),
      unassigned: _i5.Protocol()
          .deserialize<List<_i3.AutoAssignmentStudentResult>>(
            jsonSerialization['unassigned'],
          ),
      confirmed: _i1.BoolJsonExtension.fromJson(jsonSerialization['confirmed']),
      skippedSections: _i5.Protocol()
          .deserialize<List<_i4.AutoAssignmentSkippedSection>>(
            jsonSerialization['skippedSections'],
          ),
    );
  }

  int totalStudents;

  int eligibleStudents;

  int assignedStudents;

  int unassignedStudents;

  List<_i2.AutoAssignmentSectionResult> sections;

  List<_i3.AutoAssignmentStudentResult> assignments;

  List<_i3.AutoAssignmentStudentResult> unassigned;

  bool confirmed;

  /// Lop bi bo qua vi chua co lich hoac chua du dieu kien phong
  List<_i4.AutoAssignmentSkippedSection> skippedSections;

  /// Returns a shallow copy of this [AutoAssignmentResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AutoAssignmentResult copyWith({
    int? totalStudents,
    int? eligibleStudents,
    int? assignedStudents,
    int? unassignedStudents,
    List<_i2.AutoAssignmentSectionResult>? sections,
    List<_i3.AutoAssignmentStudentResult>? assignments,
    List<_i3.AutoAssignmentStudentResult>? unassigned,
    bool? confirmed,
    List<_i4.AutoAssignmentSkippedSection>? skippedSections,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AutoAssignmentResult',
      'totalStudents': totalStudents,
      'eligibleStudents': eligibleStudents,
      'assignedStudents': assignedStudents,
      'unassignedStudents': unassignedStudents,
      'sections': sections.toJson(valueToJson: (v) => v.toJson()),
      'assignments': assignments.toJson(valueToJson: (v) => v.toJson()),
      'unassigned': unassigned.toJson(valueToJson: (v) => v.toJson()),
      'confirmed': confirmed,
      'skippedSections': skippedSections.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AutoAssignmentResult',
      'totalStudents': totalStudents,
      'eligibleStudents': eligibleStudents,
      'assignedStudents': assignedStudents,
      'unassignedStudents': unassignedStudents,
      'sections': sections.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'assignments': assignments.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'unassigned': unassigned.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'confirmed': confirmed,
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

class _AutoAssignmentResultImpl extends AutoAssignmentResult {
  _AutoAssignmentResultImpl({
    required int totalStudents,
    required int eligibleStudents,
    required int assignedStudents,
    required int unassignedStudents,
    required List<_i2.AutoAssignmentSectionResult> sections,
    required List<_i3.AutoAssignmentStudentResult> assignments,
    required List<_i3.AutoAssignmentStudentResult> unassigned,
    required bool confirmed,
    required List<_i4.AutoAssignmentSkippedSection> skippedSections,
  }) : super._(
         totalStudents: totalStudents,
         eligibleStudents: eligibleStudents,
         assignedStudents: assignedStudents,
         unassignedStudents: unassignedStudents,
         sections: sections,
         assignments: assignments,
         unassigned: unassigned,
         confirmed: confirmed,
         skippedSections: skippedSections,
       );

  /// Returns a shallow copy of this [AutoAssignmentResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AutoAssignmentResult copyWith({
    int? totalStudents,
    int? eligibleStudents,
    int? assignedStudents,
    int? unassignedStudents,
    List<_i2.AutoAssignmentSectionResult>? sections,
    List<_i3.AutoAssignmentStudentResult>? assignments,
    List<_i3.AutoAssignmentStudentResult>? unassigned,
    bool? confirmed,
    List<_i4.AutoAssignmentSkippedSection>? skippedSections,
  }) {
    return AutoAssignmentResult(
      totalStudents: totalStudents ?? this.totalStudents,
      eligibleStudents: eligibleStudents ?? this.eligibleStudents,
      assignedStudents: assignedStudents ?? this.assignedStudents,
      unassignedStudents: unassignedStudents ?? this.unassignedStudents,
      sections: sections ?? this.sections.map((e0) => e0.copyWith()).toList(),
      assignments:
          assignments ?? this.assignments.map((e0) => e0.copyWith()).toList(),
      unassigned:
          unassigned ?? this.unassigned.map((e0) => e0.copyWith()).toList(),
      confirmed: confirmed ?? this.confirmed,
      skippedSections:
          skippedSections ??
          this.skippedSections.map((e0) => e0.copyWith()).toList(),
    );
  }
}
