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

abstract class RegisteredStudentDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RegisteredStudentDto._({
    required this.studentId,
    required this.studentCode,
    this.studentName,
    required this.schoolEmail,
    required this.enrollmentId,
    required this.registeredAt,
    required this.status,
  });

  factory RegisteredStudentDto({
    required int studentId,
    required String studentCode,
    String? studentName,
    required String schoolEmail,
    required int enrollmentId,
    required DateTime registeredAt,
    required String status,
  }) = _RegisteredStudentDtoImpl;

  factory RegisteredStudentDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RegisteredStudentDto(
      studentId: jsonSerialization['studentId'] as int,
      studentCode: jsonSerialization['studentCode'] as String,
      studentName: jsonSerialization['studentName'] as String?,
      schoolEmail: jsonSerialization['schoolEmail'] as String,
      enrollmentId: jsonSerialization['enrollmentId'] as int,
      registeredAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['registeredAt'],
      ),
      status: jsonSerialization['status'] as String,
    );
  }

  int studentId;

  String studentCode;

  String? studentName;

  String schoolEmail;

  int enrollmentId;

  DateTime registeredAt;

  String status;

  /// Returns a shallow copy of this [RegisteredStudentDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegisteredStudentDto copyWith({
    int? studentId,
    String? studentCode,
    String? studentName,
    String? schoolEmail,
    int? enrollmentId,
    DateTime? registeredAt,
    String? status,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegisteredStudentDto',
      'studentId': studentId,
      'studentCode': studentCode,
      if (studentName != null) 'studentName': studentName,
      'schoolEmail': schoolEmail,
      'enrollmentId': enrollmentId,
      'registeredAt': registeredAt.toJson(),
      'status': status,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RegisteredStudentDto',
      'studentId': studentId,
      'studentCode': studentCode,
      if (studentName != null) 'studentName': studentName,
      'schoolEmail': schoolEmail,
      'enrollmentId': enrollmentId,
      'registeredAt': registeredAt.toJson(),
      'status': status,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RegisteredStudentDtoImpl extends RegisteredStudentDto {
  _RegisteredStudentDtoImpl({
    required int studentId,
    required String studentCode,
    String? studentName,
    required String schoolEmail,
    required int enrollmentId,
    required DateTime registeredAt,
    required String status,
  }) : super._(
         studentId: studentId,
         studentCode: studentCode,
         studentName: studentName,
         schoolEmail: schoolEmail,
         enrollmentId: enrollmentId,
         registeredAt: registeredAt,
         status: status,
       );

  /// Returns a shallow copy of this [RegisteredStudentDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegisteredStudentDto copyWith({
    int? studentId,
    String? studentCode,
    Object? studentName = _Undefined,
    String? schoolEmail,
    int? enrollmentId,
    DateTime? registeredAt,
    String? status,
  }) {
    return RegisteredStudentDto(
      studentId: studentId ?? this.studentId,
      studentCode: studentCode ?? this.studentCode,
      studentName: studentName is String? ? studentName : this.studentName,
      schoolEmail: schoolEmail ?? this.schoolEmail,
      enrollmentId: enrollmentId ?? this.enrollmentId,
      registeredAt: registeredAt ?? this.registeredAt,
      status: status ?? this.status,
    );
  }
}
