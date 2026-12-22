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
import 'planned_section_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

/// Ban nhap (co the da sua giang vien/hinh thuc hoc) gui lai de kiem tra/tao.
abstract class TermSectionDraftInput
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TermSectionDraftInput._({
    required this.termId,
    required this.sections,
    bool? acceptWarnings,
  }) : acceptWarnings = acceptWarnings ?? false;

  factory TermSectionDraftInput({
    required int termId,
    required List<_i2.PlannedSectionDto> sections,
    bool? acceptWarnings,
  }) = _TermSectionDraftInputImpl;

  factory TermSectionDraftInput.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return TermSectionDraftInput(
      termId: jsonSerialization['termId'] as int,
      sections: _i3.Protocol().deserialize<List<_i2.PlannedSectionDto>>(
        jsonSerialization['sections'],
      ),
      acceptWarnings: jsonSerialization['acceptWarnings'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['acceptWarnings']),
    );
  }

  int termId;

  List<_i2.PlannedSectionDto> sections;

  /// Chap nhan cac canh bao; chi dung khi tao lop
  bool acceptWarnings;

  /// Returns a shallow copy of this [TermSectionDraftInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TermSectionDraftInput copyWith({
    int? termId,
    List<_i2.PlannedSectionDto>? sections,
    bool? acceptWarnings,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TermSectionDraftInput',
      'termId': termId,
      'sections': sections.toJson(valueToJson: (v) => v.toJson()),
      'acceptWarnings': acceptWarnings,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TermSectionDraftInput',
      'termId': termId,
      'sections': sections.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'acceptWarnings': acceptWarnings,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _TermSectionDraftInputImpl extends TermSectionDraftInput {
  _TermSectionDraftInputImpl({
    required int termId,
    required List<_i2.PlannedSectionDto> sections,
    bool? acceptWarnings,
  }) : super._(
         termId: termId,
         sections: sections,
         acceptWarnings: acceptWarnings,
       );

  /// Returns a shallow copy of this [TermSectionDraftInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TermSectionDraftInput copyWith({
    int? termId,
    List<_i2.PlannedSectionDto>? sections,
    bool? acceptWarnings,
  }) {
    return TermSectionDraftInput(
      termId: termId ?? this.termId,
      sections: sections ?? this.sections.map((e0) => e0.copyWith()).toList(),
      acceptWarnings: acceptWarnings ?? this.acceptWarnings,
    );
  }
}
