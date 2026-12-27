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
import 'term_section_plan_item.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

/// Ke hoach tao lop cho ca hoc ky.
abstract class TermSectionPlanInput
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TermSectionPlanInput._({
    required this.termId,
    bool? autoSchedule,
    required this.items,
  }) : autoSchedule = autoSchedule ?? true;

  factory TermSectionPlanInput({
    required int termId,
    bool? autoSchedule,
    required List<_i2.TermSectionPlanItem> items,
  }) = _TermSectionPlanInputImpl;

  factory TermSectionPlanInput.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return TermSectionPlanInput(
      termId: jsonSerialization['termId'] as int,
      autoSchedule: jsonSerialization['autoSchedule'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['autoSchedule']),
      items: _i3.Protocol().deserialize<List<_i2.TermSectionPlanItem>>(
        jsonSerialization['items'],
      ),
    );
  }

  int termId;

  bool autoSchedule;

  /// Duy nhat theo (courseId, teachingPhase)
  List<_i2.TermSectionPlanItem> items;

  /// Returns a shallow copy of this [TermSectionPlanInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TermSectionPlanInput copyWith({
    int? termId,
    bool? autoSchedule,
    List<_i2.TermSectionPlanItem>? items,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TermSectionPlanInput',
      'termId': termId,
      'autoSchedule': autoSchedule,
      'items': items.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TermSectionPlanInput',
      'termId': termId,
      'autoSchedule': autoSchedule,
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _TermSectionPlanInputImpl extends TermSectionPlanInput {
  _TermSectionPlanInputImpl({
    required int termId,
    bool? autoSchedule,
    required List<_i2.TermSectionPlanItem> items,
  }) : super._(
         termId: termId,
         autoSchedule: autoSchedule,
         items: items,
       );

  /// Returns a shallow copy of this [TermSectionPlanInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TermSectionPlanInput copyWith({
    int? termId,
    bool? autoSchedule,
    List<_i2.TermSectionPlanItem>? items,
  }) {
    return TermSectionPlanInput(
      termId: termId ?? this.termId,
      autoSchedule: autoSchedule ?? this.autoSchedule,
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
    );
  }
}
