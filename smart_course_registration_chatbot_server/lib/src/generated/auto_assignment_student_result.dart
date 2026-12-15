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

abstract class AutoAssignmentStudentResult
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AutoAssignmentStudentResult._({
    required this.studentId,
    required this.studentCode,
    this.sectionId,
    this.sectionCode,
    this.reason,
  });

  factory AutoAssignmentStudentResult({
    required int studentId,
    required String studentCode,
    int? sectionId,
    String? sectionCode,
    String? reason,
  }) = _AutoAssignmentStudentResultImpl;

  factory AutoAssignmentStudentResult.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AutoAssignmentStudentResult(
      studentId: jsonSerialization['studentId'] as int,
      studentCode: jsonSerialization['studentCode'] as String,
      sectionId: jsonSerialization['sectionId'] as int?,
      sectionCode: jsonSerialization['sectionCode'] as String?,
      reason: jsonSerialization['reason'] as String?,
    );
  }

  int studentId;

  String studentCode;

  int? sectionId;

  String? sectionCode;

  String? reason;

  /// Returns a shallow copy of this [AutoAssignmentStudentResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AutoAssignmentStudentResult copyWith({
    int? studentId,
    String? studentCode,
    int? sectionId,
    String? sectionCode,
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AutoAssignmentStudentResult',
      'studentId': studentId,
      'studentCode': studentCode,
      if (sectionId != null) 'sectionId': sectionId,
      if (sectionCode != null) 'sectionCode': sectionCode,
      if (reason != null) 'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AutoAssignmentStudentResult',
      'studentId': studentId,
      'studentCode': studentCode,
      if (sectionId != null) 'sectionId': sectionId,
      if (sectionCode != null) 'sectionCode': sectionCode,
      if (reason != null) 'reason': reason,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AutoAssignmentStudentResultImpl extends AutoAssignmentStudentResult {
  _AutoAssignmentStudentResultImpl({
    required int studentId,
    required String studentCode,
    int? sectionId,
    String? sectionCode,
    String? reason,
  }) : super._(
         studentId: studentId,
         studentCode: studentCode,
         sectionId: sectionId,
         sectionCode: sectionCode,
         reason: reason,
       );

  /// Returns a shallow copy of this [AutoAssignmentStudentResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AutoAssignmentStudentResult copyWith({
    int? studentId,
    String? studentCode,
    Object? sectionId = _Undefined,
    Object? sectionCode = _Undefined,
    Object? reason = _Undefined,
  }) {
    return AutoAssignmentStudentResult(
      studentId: studentId ?? this.studentId,
      studentCode: studentCode ?? this.studentCode,
      sectionId: sectionId is int? ? sectionId : this.sectionId,
      sectionCode: sectionCode is String? ? sectionCode : this.sectionCode,
      reason: reason is String? ? reason : this.reason,
    );
  }
}
