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
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class RegistrationSectionSearchItemDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RegistrationSectionSearchItemDto._({
    required this.section,
    required this.isInCurriculum,
    required this.canAttemptRegistration,
    this.reasonCode,
    this.reason,
  });

  factory RegistrationSectionSearchItemDto({
    required _i2.CourseSectionDto section,
    required bool isInCurriculum,
    required bool canAttemptRegistration,
    String? reasonCode,
    String? reason,
  }) = _RegistrationSectionSearchItemDtoImpl;

  factory RegistrationSectionSearchItemDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RegistrationSectionSearchItemDto(
      section: _i3.Protocol().deserialize<_i2.CourseSectionDto>(
        jsonSerialization['section'],
      ),
      isInCurriculum: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['isInCurriculum'],
      ),
      canAttemptRegistration: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['canAttemptRegistration'],
      ),
      reasonCode: jsonSerialization['reasonCode'] as String?,
      reason: jsonSerialization['reason'] as String?,
    );
  }

  _i2.CourseSectionDto section;

  bool isInCurriculum;

  bool canAttemptRegistration;

  String? reasonCode;

  String? reason;

  /// Returns a shallow copy of this [RegistrationSectionSearchItemDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegistrationSectionSearchItemDto copyWith({
    _i2.CourseSectionDto? section,
    bool? isInCurriculum,
    bool? canAttemptRegistration,
    String? reasonCode,
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegistrationSectionSearchItemDto',
      'section': section.toJson(),
      'isInCurriculum': isInCurriculum,
      'canAttemptRegistration': canAttemptRegistration,
      if (reasonCode != null) 'reasonCode': reasonCode,
      if (reason != null) 'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RegistrationSectionSearchItemDto',
      'section': section.toJsonForProtocol(),
      'isInCurriculum': isInCurriculum,
      'canAttemptRegistration': canAttemptRegistration,
      if (reasonCode != null) 'reasonCode': reasonCode,
      if (reason != null) 'reason': reason,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RegistrationSectionSearchItemDtoImpl
    extends RegistrationSectionSearchItemDto {
  _RegistrationSectionSearchItemDtoImpl({
    required _i2.CourseSectionDto section,
    required bool isInCurriculum,
    required bool canAttemptRegistration,
    String? reasonCode,
    String? reason,
  }) : super._(
         section: section,
         isInCurriculum: isInCurriculum,
         canAttemptRegistration: canAttemptRegistration,
         reasonCode: reasonCode,
         reason: reason,
       );

  /// Returns a shallow copy of this [RegistrationSectionSearchItemDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegistrationSectionSearchItemDto copyWith({
    _i2.CourseSectionDto? section,
    bool? isInCurriculum,
    bool? canAttemptRegistration,
    Object? reasonCode = _Undefined,
    Object? reason = _Undefined,
  }) {
    return RegistrationSectionSearchItemDto(
      section: section ?? this.section.copyWith(),
      isInCurriculum: isInCurriculum ?? this.isInCurriculum,
      canAttemptRegistration:
          canAttemptRegistration ?? this.canAttemptRegistration,
      reasonCode: reasonCode is String? ? reasonCode : this.reasonCode,
      reason: reason is String? ? reason : this.reason,
    );
  }
}
