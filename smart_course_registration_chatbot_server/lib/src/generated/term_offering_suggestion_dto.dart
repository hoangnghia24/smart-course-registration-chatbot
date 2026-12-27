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
import 'term_offering_item_dto.dart' as _i2;
import 'term_offering_cohort_dto.dart' as _i3;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i4;

/// Goi y mon mo trong hoc ky theo ke hoach dao tao cua cac khoa.
abstract class TermOfferingSuggestionDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TermOfferingSuggestionDto._({
    required this.termId,
    required this.items,
    required this.unresolvedCohorts,
  });

  factory TermOfferingSuggestionDto({
    required int termId,
    required List<_i2.TermOfferingItemDto> items,
    required List<_i3.TermOfferingCohortDto> unresolvedCohorts,
  }) = _TermOfferingSuggestionDtoImpl;

  factory TermOfferingSuggestionDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return TermOfferingSuggestionDto(
      termId: jsonSerialization['termId'] as int,
      items: _i4.Protocol().deserialize<List<_i2.TermOfferingItemDto>>(
        jsonSerialization['items'],
      ),
      unresolvedCohorts: _i4.Protocol()
          .deserialize<List<_i3.TermOfferingCohortDto>>(
            jsonSerialization['unresolvedCohorts'],
          ),
    );
  }

  int termId;

  List<_i2.TermOfferingItemDto> items;

  /// Khoa khong xac dinh duoc hoc ky ke hoach
  List<_i3.TermOfferingCohortDto> unresolvedCohorts;

  /// Returns a shallow copy of this [TermOfferingSuggestionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TermOfferingSuggestionDto copyWith({
    int? termId,
    List<_i2.TermOfferingItemDto>? items,
    List<_i3.TermOfferingCohortDto>? unresolvedCohorts,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TermOfferingSuggestionDto',
      'termId': termId,
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      'unresolvedCohorts': unresolvedCohorts.toJson(
        valueToJson: (v) => v.toJson(),
      ),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TermOfferingSuggestionDto',
      'termId': termId,
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'unresolvedCohorts': unresolvedCohorts.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _TermOfferingSuggestionDtoImpl extends TermOfferingSuggestionDto {
  _TermOfferingSuggestionDtoImpl({
    required int termId,
    required List<_i2.TermOfferingItemDto> items,
    required List<_i3.TermOfferingCohortDto> unresolvedCohorts,
  }) : super._(
         termId: termId,
         items: items,
         unresolvedCohorts: unresolvedCohorts,
       );

  /// Returns a shallow copy of this [TermOfferingSuggestionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TermOfferingSuggestionDto copyWith({
    int? termId,
    List<_i2.TermOfferingItemDto>? items,
    List<_i3.TermOfferingCohortDto>? unresolvedCohorts,
  }) {
    return TermOfferingSuggestionDto(
      termId: termId ?? this.termId,
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      unresolvedCohorts:
          unresolvedCohorts ??
          this.unresolvedCohorts.map((e0) => e0.copyWith()).toList(),
    );
  }
}
