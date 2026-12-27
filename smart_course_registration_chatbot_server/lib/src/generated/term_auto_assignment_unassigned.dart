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

abstract class TermAutoAssignmentUnassigned
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TermAutoAssignmentUnassigned._({
    required this.studentId,
    required this.studentCode,
    this.studentName,
    required this.courseId,
    required this.courseCode,
    required this.reasonCode,
    required this.reason,
  });

  factory TermAutoAssignmentUnassigned({
    required int studentId,
    required String studentCode,
    String? studentName,
    required int courseId,
    required String courseCode,
    required String reasonCode,
    required String reason,
  }) = _TermAutoAssignmentUnassignedImpl;

  factory TermAutoAssignmentUnassigned.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return TermAutoAssignmentUnassigned(
      studentId: jsonSerialization['studentId'] as int,
      studentCode: jsonSerialization['studentCode'] as String,
      studentName: jsonSerialization['studentName'] as String?,
      courseId: jsonSerialization['courseId'] as int,
      courseCode: jsonSerialization['courseCode'] as String,
      reasonCode: jsonSerialization['reasonCode'] as String,
      reason: jsonSerialization['reason'] as String,
    );
  }

  int studentId;

  String studentCode;

  String? studentName;

  int courseId;

  String courseCode;

  /// PREREQUISITE_NOT_MET, CREDIT_LIMIT, SCHEDULE_CONFLICT, NO_AUTO_SEAT,
  /// NO_SECTION
  String reasonCode;

  String reason;

  /// Returns a shallow copy of this [TermAutoAssignmentUnassigned]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TermAutoAssignmentUnassigned copyWith({
    int? studentId,
    String? studentCode,
    String? studentName,
    int? courseId,
    String? courseCode,
    String? reasonCode,
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TermAutoAssignmentUnassigned',
      'studentId': studentId,
      'studentCode': studentCode,
      if (studentName != null) 'studentName': studentName,
      'courseId': courseId,
      'courseCode': courseCode,
      'reasonCode': reasonCode,
      'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TermAutoAssignmentUnassigned',
      'studentId': studentId,
      'studentCode': studentCode,
      if (studentName != null) 'studentName': studentName,
      'courseId': courseId,
      'courseCode': courseCode,
      'reasonCode': reasonCode,
      'reason': reason,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TermAutoAssignmentUnassignedImpl extends TermAutoAssignmentUnassigned {
  _TermAutoAssignmentUnassignedImpl({
    required int studentId,
    required String studentCode,
    String? studentName,
    required int courseId,
    required String courseCode,
    required String reasonCode,
    required String reason,
  }) : super._(
         studentId: studentId,
         studentCode: studentCode,
         studentName: studentName,
         courseId: courseId,
         courseCode: courseCode,
         reasonCode: reasonCode,
         reason: reason,
       );

  /// Returns a shallow copy of this [TermAutoAssignmentUnassigned]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TermAutoAssignmentUnassigned copyWith({
    int? studentId,
    String? studentCode,
    Object? studentName = _Undefined,
    int? courseId,
    String? courseCode,
    String? reasonCode,
    String? reason,
  }) {
    return TermAutoAssignmentUnassigned(
      studentId: studentId ?? this.studentId,
      studentCode: studentCode ?? this.studentCode,
      studentName: studentName is String? ? studentName : this.studentName,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      reasonCode: reasonCode ?? this.reasonCode,
      reason: reason ?? this.reason,
    );
  }
}
