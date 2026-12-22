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
import 'incomplete_section_dto.dart' as _i3;
import 'lecturer_workload_dto.dart' as _i4;
import 'term_plan_issue_dto.dart' as _i5;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i6;

abstract class TermSectionPlanResult
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TermSectionPlanResult._({
    required this.committed,
    required this.sections,
    required this.createdSectionIds,
    required this.skippedPlanKeys,
    required this.incompleteSections,
    required this.lecturerWorkloads,
    required this.issues,
  });

  factory TermSectionPlanResult({
    required bool committed,
    required List<_i2.PlannedSectionDto> sections,
    required List<int> createdSectionIds,
    required List<String> skippedPlanKeys,
    required List<_i3.IncompleteSectionDto> incompleteSections,
    required List<_i4.LecturerWorkloadDto> lecturerWorkloads,
    required List<_i5.TermPlanIssueDto> issues,
  }) = _TermSectionPlanResultImpl;

  factory TermSectionPlanResult.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return TermSectionPlanResult(
      committed: _i1.BoolJsonExtension.fromJson(jsonSerialization['committed']),
      sections: _i6.Protocol().deserialize<List<_i2.PlannedSectionDto>>(
        jsonSerialization['sections'],
      ),
      createdSectionIds: _i6.Protocol().deserialize<List<int>>(
        jsonSerialization['createdSectionIds'],
      ),
      skippedPlanKeys: _i6.Protocol().deserialize<List<String>>(
        jsonSerialization['skippedPlanKeys'],
      ),
      incompleteSections: _i6.Protocol()
          .deserialize<List<_i3.IncompleteSectionDto>>(
            jsonSerialization['incompleteSections'],
          ),
      lecturerWorkloads: _i6.Protocol()
          .deserialize<List<_i4.LecturerWorkloadDto>>(
            jsonSerialization['lecturerWorkloads'],
          ),
      issues: _i6.Protocol().deserialize<List<_i5.TermPlanIssueDto>>(
        jsonSerialization['issues'],
      ),
    );
  }

  /// true = da ghi DB
  bool committed;

  List<_i2.PlannedSectionDto> sections;

  List<int> createdSectionIds;

  /// Lop khong duoc tao vi chua co giang vien
  List<String> skippedPlanKeys;

  List<_i3.IncompleteSectionDto> incompleteSections;

  List<_i4.LecturerWorkloadDto> lecturerWorkloads;

  List<_i5.TermPlanIssueDto> issues;

  /// Returns a shallow copy of this [TermSectionPlanResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TermSectionPlanResult copyWith({
    bool? committed,
    List<_i2.PlannedSectionDto>? sections,
    List<int>? createdSectionIds,
    List<String>? skippedPlanKeys,
    List<_i3.IncompleteSectionDto>? incompleteSections,
    List<_i4.LecturerWorkloadDto>? lecturerWorkloads,
    List<_i5.TermPlanIssueDto>? issues,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TermSectionPlanResult',
      'committed': committed,
      'sections': sections.toJson(valueToJson: (v) => v.toJson()),
      'createdSectionIds': createdSectionIds.toJson(),
      'skippedPlanKeys': skippedPlanKeys.toJson(),
      'incompleteSections': incompleteSections.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'lecturerWorkloads': lecturerWorkloads.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'issues': issues.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TermSectionPlanResult',
      'committed': committed,
      'sections': sections.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'createdSectionIds': createdSectionIds.toJson(),
      'skippedPlanKeys': skippedPlanKeys.toJson(),
      'incompleteSections': incompleteSections.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'lecturerWorkloads': lecturerWorkloads.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'issues': issues.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _TermSectionPlanResultImpl extends TermSectionPlanResult {
  _TermSectionPlanResultImpl({
    required bool committed,
    required List<_i2.PlannedSectionDto> sections,
    required List<int> createdSectionIds,
    required List<String> skippedPlanKeys,
    required List<_i3.IncompleteSectionDto> incompleteSections,
    required List<_i4.LecturerWorkloadDto> lecturerWorkloads,
    required List<_i5.TermPlanIssueDto> issues,
  }) : super._(
         committed: committed,
         sections: sections,
         createdSectionIds: createdSectionIds,
         skippedPlanKeys: skippedPlanKeys,
         incompleteSections: incompleteSections,
         lecturerWorkloads: lecturerWorkloads,
         issues: issues,
       );

  /// Returns a shallow copy of this [TermSectionPlanResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TermSectionPlanResult copyWith({
    bool? committed,
    List<_i2.PlannedSectionDto>? sections,
    List<int>? createdSectionIds,
    List<String>? skippedPlanKeys,
    List<_i3.IncompleteSectionDto>? incompleteSections,
    List<_i4.LecturerWorkloadDto>? lecturerWorkloads,
    List<_i5.TermPlanIssueDto>? issues,
  }) {
    return TermSectionPlanResult(
      committed: committed ?? this.committed,
      sections: sections ?? this.sections.map((e0) => e0.copyWith()).toList(),
      createdSectionIds:
          createdSectionIds ?? this.createdSectionIds.map((e0) => e0).toList(),
      skippedPlanKeys:
          skippedPlanKeys ?? this.skippedPlanKeys.map((e0) => e0).toList(),
      incompleteSections:
          incompleteSections ??
          this.incompleteSections.map((e0) => e0.copyWith()).toList(),
      lecturerWorkloads:
          lecturerWorkloads ??
          this.lecturerWorkloads.map((e0) => e0.copyWith()).toList(),
      issues: issues ?? this.issues.map((e0) => e0.copyWith()).toList(),
    );
  }
}
