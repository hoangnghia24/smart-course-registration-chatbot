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
import 'lecturer_section_grade_summary_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class LecturerGradeSummaryDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LecturerGradeSummaryDto._({
    required this.notStartedCount,
    required this.inProgressCount,
    required this.completedCount,
    required this.sections,
  });

  factory LecturerGradeSummaryDto({
    required int notStartedCount,
    required int inProgressCount,
    required int completedCount,
    required List<_i2.LecturerSectionGradeSummaryDto> sections,
  }) = _LecturerGradeSummaryDtoImpl;

  factory LecturerGradeSummaryDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return LecturerGradeSummaryDto(
      notStartedCount: jsonSerialization['notStartedCount'] as int,
      inProgressCount: jsonSerialization['inProgressCount'] as int,
      completedCount: jsonSerialization['completedCount'] as int,
      sections: _i3.Protocol()
          .deserialize<List<_i2.LecturerSectionGradeSummaryDto>>(
            jsonSerialization['sections'],
          ),
    );
  }

  int notStartedCount;

  int inProgressCount;

  int completedCount;

  List<_i2.LecturerSectionGradeSummaryDto> sections;

  /// Returns a shallow copy of this [LecturerGradeSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LecturerGradeSummaryDto copyWith({
    int? notStartedCount,
    int? inProgressCount,
    int? completedCount,
    List<_i2.LecturerSectionGradeSummaryDto>? sections,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LecturerGradeSummaryDto',
      'notStartedCount': notStartedCount,
      'inProgressCount': inProgressCount,
      'completedCount': completedCount,
      'sections': sections.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LecturerGradeSummaryDto',
      'notStartedCount': notStartedCount,
      'inProgressCount': inProgressCount,
      'completedCount': completedCount,
      'sections': sections.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _LecturerGradeSummaryDtoImpl extends LecturerGradeSummaryDto {
  _LecturerGradeSummaryDtoImpl({
    required int notStartedCount,
    required int inProgressCount,
    required int completedCount,
    required List<_i2.LecturerSectionGradeSummaryDto> sections,
  }) : super._(
         notStartedCount: notStartedCount,
         inProgressCount: inProgressCount,
         completedCount: completedCount,
         sections: sections,
       );

  /// Returns a shallow copy of this [LecturerGradeSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LecturerGradeSummaryDto copyWith({
    int? notStartedCount,
    int? inProgressCount,
    int? completedCount,
    List<_i2.LecturerSectionGradeSummaryDto>? sections,
  }) {
    return LecturerGradeSummaryDto(
      notStartedCount: notStartedCount ?? this.notStartedCount,
      inProgressCount: inProgressCount ?? this.inProgressCount,
      completedCount: completedCount ?? this.completedCount,
      sections: sections ?? this.sections.map((e0) => e0.copyWith()).toList(),
    );
  }
}
