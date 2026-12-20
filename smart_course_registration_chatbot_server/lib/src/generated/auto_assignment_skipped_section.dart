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

abstract class AutoAssignmentSkippedSection
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AutoAssignmentSkippedSection._({
    required this.sectionId,
    required this.sectionCode,
    required this.reason,
  });

  factory AutoAssignmentSkippedSection({
    required int sectionId,
    required String sectionCode,
    required String reason,
  }) = _AutoAssignmentSkippedSectionImpl;

  factory AutoAssignmentSkippedSection.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AutoAssignmentSkippedSection(
      sectionId: jsonSerialization['sectionId'] as int,
      sectionCode: jsonSerialization['sectionCode'] as String,
      reason: jsonSerialization['reason'] as String,
    );
  }

  int sectionId;

  String sectionCode;

  String reason;

  /// Returns a shallow copy of this [AutoAssignmentSkippedSection]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AutoAssignmentSkippedSection copyWith({
    int? sectionId,
    String? sectionCode,
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AutoAssignmentSkippedSection',
      'sectionId': sectionId,
      'sectionCode': sectionCode,
      'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AutoAssignmentSkippedSection',
      'sectionId': sectionId,
      'sectionCode': sectionCode,
      'reason': reason,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _AutoAssignmentSkippedSectionImpl extends AutoAssignmentSkippedSection {
  _AutoAssignmentSkippedSectionImpl({
    required int sectionId,
    required String sectionCode,
    required String reason,
  }) : super._(
         sectionId: sectionId,
         sectionCode: sectionCode,
         reason: reason,
       );

  /// Returns a shallow copy of this [AutoAssignmentSkippedSection]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AutoAssignmentSkippedSection copyWith({
    int? sectionId,
    String? sectionCode,
    String? reason,
  }) {
    return AutoAssignmentSkippedSection(
      sectionId: sectionId ?? this.sectionId,
      sectionCode: sectionCode ?? this.sectionCode,
      reason: reason ?? this.reason,
    );
  }
}
