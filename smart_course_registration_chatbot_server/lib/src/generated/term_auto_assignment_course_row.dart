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
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

/// expectedStudents = assignedStudents + alreadyEnrolledStudents
///                    + unassignedStudents
abstract class TermAutoAssignmentCourseRow
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TermAutoAssignmentCourseRow._({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.expectedStudents,
    required this.assignedStudents,
    required this.alreadyEnrolledStudents,
    required this.unassignedStudents,
    required this.sections,
  });

  factory TermAutoAssignmentCourseRow({
    required int courseId,
    required String courseCode,
    required String courseName,
    required int expectedStudents,
    required int assignedStudents,
    required int alreadyEnrolledStudents,
    required int unassignedStudents,
    required List<_i2.AutoAssignmentSectionResult> sections,
  }) = _TermAutoAssignmentCourseRowImpl;

  factory TermAutoAssignmentCourseRow.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return TermAutoAssignmentCourseRow(
      courseId: jsonSerialization['courseId'] as int,
      courseCode: jsonSerialization['courseCode'] as String,
      courseName: jsonSerialization['courseName'] as String,
      expectedStudents: jsonSerialization['expectedStudents'] as int,
      assignedStudents: jsonSerialization['assignedStudents'] as int,
      alreadyEnrolledStudents:
          jsonSerialization['alreadyEnrolledStudents'] as int,
      unassignedStudents: jsonSerialization['unassignedStudents'] as int,
      sections: _i3.Protocol()
          .deserialize<List<_i2.AutoAssignmentSectionResult>>(
            jsonSerialization['sections'],
          ),
    );
  }

  int courseId;

  String courseCode;

  String courseName;

  int expectedStudents;

  int assignedStudents;

  int alreadyEnrolledStudents;

  int unassignedStudents;

  List<_i2.AutoAssignmentSectionResult> sections;

  /// Returns a shallow copy of this [TermAutoAssignmentCourseRow]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TermAutoAssignmentCourseRow copyWith({
    int? courseId,
    String? courseCode,
    String? courseName,
    int? expectedStudents,
    int? assignedStudents,
    int? alreadyEnrolledStudents,
    int? unassignedStudents,
    List<_i2.AutoAssignmentSectionResult>? sections,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TermAutoAssignmentCourseRow',
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'expectedStudents': expectedStudents,
      'assignedStudents': assignedStudents,
      'alreadyEnrolledStudents': alreadyEnrolledStudents,
      'unassignedStudents': unassignedStudents,
      'sections': sections.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TermAutoAssignmentCourseRow',
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'expectedStudents': expectedStudents,
      'assignedStudents': assignedStudents,
      'alreadyEnrolledStudents': alreadyEnrolledStudents,
      'unassignedStudents': unassignedStudents,
      'sections': sections.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _TermAutoAssignmentCourseRowImpl extends TermAutoAssignmentCourseRow {
  _TermAutoAssignmentCourseRowImpl({
    required int courseId,
    required String courseCode,
    required String courseName,
    required int expectedStudents,
    required int assignedStudents,
    required int alreadyEnrolledStudents,
    required int unassignedStudents,
    required List<_i2.AutoAssignmentSectionResult> sections,
  }) : super._(
         courseId: courseId,
         courseCode: courseCode,
         courseName: courseName,
         expectedStudents: expectedStudents,
         assignedStudents: assignedStudents,
         alreadyEnrolledStudents: alreadyEnrolledStudents,
         unassignedStudents: unassignedStudents,
         sections: sections,
       );

  /// Returns a shallow copy of this [TermAutoAssignmentCourseRow]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TermAutoAssignmentCourseRow copyWith({
    int? courseId,
    String? courseCode,
    String? courseName,
    int? expectedStudents,
    int? assignedStudents,
    int? alreadyEnrolledStudents,
    int? unassignedStudents,
    List<_i2.AutoAssignmentSectionResult>? sections,
  }) {
    return TermAutoAssignmentCourseRow(
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      expectedStudents: expectedStudents ?? this.expectedStudents,
      assignedStudents: assignedStudents ?? this.assignedStudents,
      alreadyEnrolledStudents:
          alreadyEnrolledStudents ?? this.alreadyEnrolledStudents,
      unassignedStudents: unassignedStudents ?? this.unassignedStudents,
      sections: sections ?? this.sections.map((e0) => e0.copyWith()).toList(),
    );
  }
}
