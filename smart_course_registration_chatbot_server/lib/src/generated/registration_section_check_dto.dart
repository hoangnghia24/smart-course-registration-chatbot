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
import 'registration_eligibility_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class RegistrationSectionCheckDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RegistrationSectionCheckDto._({
    required this.sectionId,
    required this.eligibilityStatus,
    required this.result,
  });

  factory RegistrationSectionCheckDto({
    required int sectionId,
    required String eligibilityStatus,
    required _i2.RegistrationEligibilityDto result,
  }) = _RegistrationSectionCheckDtoImpl;

  factory RegistrationSectionCheckDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RegistrationSectionCheckDto(
      sectionId: jsonSerialization['sectionId'] as int,
      eligibilityStatus: jsonSerialization['eligibilityStatus'] as String,
      result: _i3.Protocol().deserialize<_i2.RegistrationEligibilityDto>(
        jsonSerialization['result'],
      ),
    );
  }

  int sectionId;

  /// ELIGIBLE, INELIGIBLE, UNKNOWN (thieu lich hoc/cau hinh dot hoc).
  String eligibilityStatus;

  /// Ket qua kiem tra REGULAR; eligible=false van chan dang ky khi UNKNOWN.
  _i2.RegistrationEligibilityDto result;

  /// Returns a shallow copy of this [RegistrationSectionCheckDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegistrationSectionCheckDto copyWith({
    int? sectionId,
    String? eligibilityStatus,
    _i2.RegistrationEligibilityDto? result,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegistrationSectionCheckDto',
      'sectionId': sectionId,
      'eligibilityStatus': eligibilityStatus,
      'result': result.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RegistrationSectionCheckDto',
      'sectionId': sectionId,
      'eligibilityStatus': eligibilityStatus,
      'result': result.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _RegistrationSectionCheckDtoImpl extends RegistrationSectionCheckDto {
  _RegistrationSectionCheckDtoImpl({
    required int sectionId,
    required String eligibilityStatus,
    required _i2.RegistrationEligibilityDto result,
  }) : super._(
         sectionId: sectionId,
         eligibilityStatus: eligibilityStatus,
         result: result,
       );

  /// Returns a shallow copy of this [RegistrationSectionCheckDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegistrationSectionCheckDto copyWith({
    int? sectionId,
    String? eligibilityStatus,
    _i2.RegistrationEligibilityDto? result,
  }) {
    return RegistrationSectionCheckDto(
      sectionId: sectionId ?? this.sectionId,
      eligibilityStatus: eligibilityStatus ?? this.eligibilityStatus,
      result: result ?? this.result.copyWith(),
    );
  }
}
