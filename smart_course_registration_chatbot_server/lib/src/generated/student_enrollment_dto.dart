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
import 'course_section_dto.dart' as _i2;
import 'enrollment_source.dart' as _i3;
import 'registration_origin.dart' as _i4;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i5;

abstract class StudentEnrollmentDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StudentEnrollmentDto._({
    required this.enrollmentId,
    required this.section,
    required this.status,
    required this.isOfficial,
    required this.enrollmentType,
    required this.source,
    required this.registrationOrigin,
    required this.registeredAt,
    this.cancelledAt,
    this.cancelReason,
  });

  factory StudentEnrollmentDto({
    required int enrollmentId,
    required _i2.CourseSectionDto section,
    required String status,
    required bool isOfficial,
    required String enrollmentType,
    required _i3.EnrollmentSource source,
    required _i4.RegistrationOrigin registrationOrigin,
    required DateTime registeredAt,
    DateTime? cancelledAt,
    String? cancelReason,
  }) = _StudentEnrollmentDtoImpl;

  factory StudentEnrollmentDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return StudentEnrollmentDto(
      enrollmentId: jsonSerialization['enrollmentId'] as int,
      section: _i5.Protocol().deserialize<_i2.CourseSectionDto>(
        jsonSerialization['section'],
      ),
      status: jsonSerialization['status'] as String,
      isOfficial: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['isOfficial'],
      ),
      enrollmentType: jsonSerialization['enrollmentType'] as String,
      source: _i3.EnrollmentSource.fromJson(
        (jsonSerialization['source'] as String),
      ),
      registrationOrigin: _i4.RegistrationOrigin.fromJson(
        (jsonSerialization['registrationOrigin'] as String),
      ),
      registeredAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['registeredAt'],
      ),
      cancelledAt: jsonSerialization['cancelledAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['cancelledAt'],
            ),
      cancelReason: jsonSerialization['cancelReason'] as String?,
    );
  }

  int enrollmentId;

  _i2.CourseSectionDto section;

  String status;

  bool isOfficial;

  String enrollmentType;

  _i3.EnrollmentSource source;

  _i4.RegistrationOrigin registrationOrigin;

  DateTime registeredAt;

  DateTime? cancelledAt;

  /// Ly do huy lop khi status = SECTION_CANCELLED; null neu khong co
  String? cancelReason;

  /// Returns a shallow copy of this [StudentEnrollmentDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StudentEnrollmentDto copyWith({
    int? enrollmentId,
    _i2.CourseSectionDto? section,
    String? status,
    bool? isOfficial,
    String? enrollmentType,
    _i3.EnrollmentSource? source,
    _i4.RegistrationOrigin? registrationOrigin,
    DateTime? registeredAt,
    DateTime? cancelledAt,
    String? cancelReason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudentEnrollmentDto',
      'enrollmentId': enrollmentId,
      'section': section.toJson(),
      'status': status,
      'isOfficial': isOfficial,
      'enrollmentType': enrollmentType,
      'source': source.toJson(),
      'registrationOrigin': registrationOrigin.toJson(),
      'registeredAt': registeredAt.toJson(),
      if (cancelledAt != null) 'cancelledAt': cancelledAt?.toJson(),
      if (cancelReason != null) 'cancelReason': cancelReason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudentEnrollmentDto',
      'enrollmentId': enrollmentId,
      'section': section.toJsonForProtocol(),
      'status': status,
      'isOfficial': isOfficial,
      'enrollmentType': enrollmentType,
      'source': source.toJson(),
      'registrationOrigin': registrationOrigin.toJson(),
      'registeredAt': registeredAt.toJson(),
      if (cancelledAt != null) 'cancelledAt': cancelledAt?.toJson(),
      if (cancelReason != null) 'cancelReason': cancelReason,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StudentEnrollmentDtoImpl extends StudentEnrollmentDto {
  _StudentEnrollmentDtoImpl({
    required int enrollmentId,
    required _i2.CourseSectionDto section,
    required String status,
    required bool isOfficial,
    required String enrollmentType,
    required _i3.EnrollmentSource source,
    required _i4.RegistrationOrigin registrationOrigin,
    required DateTime registeredAt,
    DateTime? cancelledAt,
    String? cancelReason,
  }) : super._(
         enrollmentId: enrollmentId,
         section: section,
         status: status,
         isOfficial: isOfficial,
         enrollmentType: enrollmentType,
         source: source,
         registrationOrigin: registrationOrigin,
         registeredAt: registeredAt,
         cancelledAt: cancelledAt,
         cancelReason: cancelReason,
       );

  /// Returns a shallow copy of this [StudentEnrollmentDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StudentEnrollmentDto copyWith({
    int? enrollmentId,
    _i2.CourseSectionDto? section,
    String? status,
    bool? isOfficial,
    String? enrollmentType,
    _i3.EnrollmentSource? source,
    _i4.RegistrationOrigin? registrationOrigin,
    DateTime? registeredAt,
    Object? cancelledAt = _Undefined,
    Object? cancelReason = _Undefined,
  }) {
    return StudentEnrollmentDto(
      enrollmentId: enrollmentId ?? this.enrollmentId,
      section: section ?? this.section.copyWith(),
      status: status ?? this.status,
      isOfficial: isOfficial ?? this.isOfficial,
      enrollmentType: enrollmentType ?? this.enrollmentType,
      source: source ?? this.source,
      registrationOrigin: registrationOrigin ?? this.registrationOrigin,
      registeredAt: registeredAt ?? this.registeredAt,
      cancelledAt: cancelledAt is DateTime? ? cancelledAt : this.cancelledAt,
      cancelReason: cancelReason is String? ? cancelReason : this.cancelReason,
    );
  }
}
