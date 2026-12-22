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

abstract class TermPlanIssueDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TermPlanIssueDto._({
    required this.severity,
    required this.code,
    required this.message,
    this.planKey,
    this.courseId,
    this.lecturerId,
  });

  factory TermPlanIssueDto({
    required String severity,
    required String code,
    required String message,
    String? planKey,
    int? courseId,
    int? lecturerId,
  }) = _TermPlanIssueDtoImpl;

  factory TermPlanIssueDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return TermPlanIssueDto(
      severity: jsonSerialization['severity'] as String,
      code: jsonSerialization['code'] as String,
      message: jsonSerialization['message'] as String,
      planKey: jsonSerialization['planKey'] as String?,
      courseId: jsonSerialization['courseId'] as int?,
      lecturerId: jsonSerialization['lecturerId'] as int?,
    );
  }

  /// BLOCKING, WARNING
  String severity;

  String code;

  String message;

  String? planKey;

  int? courseId;

  int? lecturerId;

  /// Returns a shallow copy of this [TermPlanIssueDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TermPlanIssueDto copyWith({
    String? severity,
    String? code,
    String? message,
    String? planKey,
    int? courseId,
    int? lecturerId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TermPlanIssueDto',
      'severity': severity,
      'code': code,
      'message': message,
      if (planKey != null) 'planKey': planKey,
      if (courseId != null) 'courseId': courseId,
      if (lecturerId != null) 'lecturerId': lecturerId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TermPlanIssueDto',
      'severity': severity,
      'code': code,
      'message': message,
      if (planKey != null) 'planKey': planKey,
      if (courseId != null) 'courseId': courseId,
      if (lecturerId != null) 'lecturerId': lecturerId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TermPlanIssueDtoImpl extends TermPlanIssueDto {
  _TermPlanIssueDtoImpl({
    required String severity,
    required String code,
    required String message,
    String? planKey,
    int? courseId,
    int? lecturerId,
  }) : super._(
         severity: severity,
         code: code,
         message: message,
         planKey: planKey,
         courseId: courseId,
         lecturerId: lecturerId,
       );

  /// Returns a shallow copy of this [TermPlanIssueDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TermPlanIssueDto copyWith({
    String? severity,
    String? code,
    String? message,
    Object? planKey = _Undefined,
    Object? courseId = _Undefined,
    Object? lecturerId = _Undefined,
  }) {
    return TermPlanIssueDto(
      severity: severity ?? this.severity,
      code: code ?? this.code,
      message: message ?? this.message,
      planKey: planKey is String? ? planKey : this.planKey,
      courseId: courseId is int? ? courseId : this.courseId,
      lecturerId: lecturerId is int? ? lecturerId : this.lecturerId,
    );
  }
}
