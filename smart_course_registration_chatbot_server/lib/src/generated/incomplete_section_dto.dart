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

abstract class IncompleteSectionDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  IncompleteSectionDto._({
    required this.planKey,
    required this.sectionCode,
    required this.courseId,
    required this.missingSchedule,
    required this.missingLecturer,
    required this.reasonCodes,
    required this.message,
  });

  factory IncompleteSectionDto({
    required String planKey,
    required String sectionCode,
    required int courseId,
    required bool missingSchedule,
    required bool missingLecturer,
    required List<String> reasonCodes,
    required String message,
  }) = _IncompleteSectionDtoImpl;

  factory IncompleteSectionDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return IncompleteSectionDto(
      planKey: jsonSerialization['planKey'] as String,
      sectionCode: jsonSerialization['sectionCode'] as String,
      courseId: jsonSerialization['courseId'] as int,
      missingSchedule: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['missingSchedule'],
      ),
      missingLecturer: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['missingLecturer'],
      ),
      reasonCodes: _i2.Protocol().deserialize<List<String>>(
        jsonSerialization['reasonCodes'],
      ),
      message: jsonSerialization['message'] as String,
    );
  }

  String planKey;

  String sectionCode;

  int courseId;

  bool missingSchedule;

  /// true = lop se khong duoc tao
  bool missingLecturer;

  List<String> reasonCodes;

  String message;

  /// Returns a shallow copy of this [IncompleteSectionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  IncompleteSectionDto copyWith({
    String? planKey,
    String? sectionCode,
    int? courseId,
    bool? missingSchedule,
    bool? missingLecturer,
    List<String>? reasonCodes,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IncompleteSectionDto',
      'planKey': planKey,
      'sectionCode': sectionCode,
      'courseId': courseId,
      'missingSchedule': missingSchedule,
      'missingLecturer': missingLecturer,
      'reasonCodes': reasonCodes.toJson(),
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'IncompleteSectionDto',
      'planKey': planKey,
      'sectionCode': sectionCode,
      'courseId': courseId,
      'missingSchedule': missingSchedule,
      'missingLecturer': missingLecturer,
      'reasonCodes': reasonCodes.toJson(),
      'message': message,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _IncompleteSectionDtoImpl extends IncompleteSectionDto {
  _IncompleteSectionDtoImpl({
    required String planKey,
    required String sectionCode,
    required int courseId,
    required bool missingSchedule,
    required bool missingLecturer,
    required List<String> reasonCodes,
    required String message,
  }) : super._(
         planKey: planKey,
         sectionCode: sectionCode,
         courseId: courseId,
         missingSchedule: missingSchedule,
         missingLecturer: missingLecturer,
         reasonCodes: reasonCodes,
         message: message,
       );

  /// Returns a shallow copy of this [IncompleteSectionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  IncompleteSectionDto copyWith({
    String? planKey,
    String? sectionCode,
    int? courseId,
    bool? missingSchedule,
    bool? missingLecturer,
    List<String>? reasonCodes,
    String? message,
  }) {
    return IncompleteSectionDto(
      planKey: planKey ?? this.planKey,
      sectionCode: sectionCode ?? this.sectionCode,
      courseId: courseId ?? this.courseId,
      missingSchedule: missingSchedule ?? this.missingSchedule,
      missingLecturer: missingLecturer ?? this.missingLecturer,
      reasonCodes: reasonCodes ?? this.reasonCodes.map((e0) => e0).toList(),
      message: message ?? this.message,
    );
  }
}
