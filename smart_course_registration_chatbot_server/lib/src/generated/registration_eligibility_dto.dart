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
import 'registration_condition_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class RegistrationEligibilityDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RegistrationEligibilityDto._({
    required this.eligible,
    required this.registeredCredits,
    required this.requestedCredits,
    required this.projectedCredits,
    required this.maxAllowedCredits,
    required this.checks,
  });

  factory RegistrationEligibilityDto({
    required bool eligible,
    required double registeredCredits,
    required double requestedCredits,
    required double projectedCredits,
    required double maxAllowedCredits,
    required List<_i2.RegistrationConditionDto> checks,
  }) = _RegistrationEligibilityDtoImpl;

  factory RegistrationEligibilityDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RegistrationEligibilityDto(
      eligible: _i1.BoolJsonExtension.fromJson(jsonSerialization['eligible']),
      registeredCredits: (jsonSerialization['registeredCredits'] as num)
          .toDouble(),
      requestedCredits: (jsonSerialization['requestedCredits'] as num)
          .toDouble(),
      projectedCredits: (jsonSerialization['projectedCredits'] as num)
          .toDouble(),
      maxAllowedCredits: (jsonSerialization['maxAllowedCredits'] as num)
          .toDouble(),
      checks: _i3.Protocol().deserialize<List<_i2.RegistrationConditionDto>>(
        jsonSerialization['checks'],
      ),
    );
  }

  bool eligible;

  double registeredCredits;

  double requestedCredits;

  double projectedCredits;

  double maxAllowedCredits;

  List<_i2.RegistrationConditionDto> checks;

  /// Returns a shallow copy of this [RegistrationEligibilityDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegistrationEligibilityDto copyWith({
    bool? eligible,
    double? registeredCredits,
    double? requestedCredits,
    double? projectedCredits,
    double? maxAllowedCredits,
    List<_i2.RegistrationConditionDto>? checks,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegistrationEligibilityDto',
      'eligible': eligible,
      'registeredCredits': registeredCredits,
      'requestedCredits': requestedCredits,
      'projectedCredits': projectedCredits,
      'maxAllowedCredits': maxAllowedCredits,
      'checks': checks.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RegistrationEligibilityDto',
      'eligible': eligible,
      'registeredCredits': registeredCredits,
      'requestedCredits': requestedCredits,
      'projectedCredits': projectedCredits,
      'maxAllowedCredits': maxAllowedCredits,
      'checks': checks.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _RegistrationEligibilityDtoImpl extends RegistrationEligibilityDto {
  _RegistrationEligibilityDtoImpl({
    required bool eligible,
    required double registeredCredits,
    required double requestedCredits,
    required double projectedCredits,
    required double maxAllowedCredits,
    required List<_i2.RegistrationConditionDto> checks,
  }) : super._(
         eligible: eligible,
         registeredCredits: registeredCredits,
         requestedCredits: requestedCredits,
         projectedCredits: projectedCredits,
         maxAllowedCredits: maxAllowedCredits,
         checks: checks,
       );

  /// Returns a shallow copy of this [RegistrationEligibilityDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegistrationEligibilityDto copyWith({
    bool? eligible,
    double? registeredCredits,
    double? requestedCredits,
    double? projectedCredits,
    double? maxAllowedCredits,
    List<_i2.RegistrationConditionDto>? checks,
  }) {
    return RegistrationEligibilityDto(
      eligible: eligible ?? this.eligible,
      registeredCredits: registeredCredits ?? this.registeredCredits,
      requestedCredits: requestedCredits ?? this.requestedCredits,
      projectedCredits: projectedCredits ?? this.projectedCredits,
      maxAllowedCredits: maxAllowedCredits ?? this.maxAllowedCredits,
      checks: checks ?? this.checks.map((e0) => e0.copyWith()).toList(),
    );
  }
}
