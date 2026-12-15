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

abstract class AutoAssignmentSectionResult
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AutoAssignmentSectionResult._({
    required this.sectionId,
    required this.sectionCode,
    required this.assignedCount,
    required this.currentEnrollment,
    required this.autoAssignmentCapacity,
    required this.remainingAutoCapacity,
    required this.availableSeats,
  });

  factory AutoAssignmentSectionResult({
    required int sectionId,
    required String sectionCode,
    required int assignedCount,
    required int currentEnrollment,
    required int autoAssignmentCapacity,
    required int remainingAutoCapacity,
    required int availableSeats,
  }) = _AutoAssignmentSectionResultImpl;

  factory AutoAssignmentSectionResult.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AutoAssignmentSectionResult(
      sectionId: jsonSerialization['sectionId'] as int,
      sectionCode: jsonSerialization['sectionCode'] as String,
      assignedCount: jsonSerialization['assignedCount'] as int,
      currentEnrollment: jsonSerialization['currentEnrollment'] as int,
      autoAssignmentCapacity:
          jsonSerialization['autoAssignmentCapacity'] as int,
      remainingAutoCapacity: jsonSerialization['remainingAutoCapacity'] as int,
      availableSeats: jsonSerialization['availableSeats'] as int,
    );
  }

  int sectionId;

  String sectionCode;

  int assignedCount;

  int currentEnrollment;

  int autoAssignmentCapacity;

  int remainingAutoCapacity;

  int availableSeats;

  /// Returns a shallow copy of this [AutoAssignmentSectionResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AutoAssignmentSectionResult copyWith({
    int? sectionId,
    String? sectionCode,
    int? assignedCount,
    int? currentEnrollment,
    int? autoAssignmentCapacity,
    int? remainingAutoCapacity,
    int? availableSeats,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AutoAssignmentSectionResult',
      'sectionId': sectionId,
      'sectionCode': sectionCode,
      'assignedCount': assignedCount,
      'currentEnrollment': currentEnrollment,
      'autoAssignmentCapacity': autoAssignmentCapacity,
      'remainingAutoCapacity': remainingAutoCapacity,
      'availableSeats': availableSeats,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AutoAssignmentSectionResult',
      'sectionId': sectionId,
      'sectionCode': sectionCode,
      'assignedCount': assignedCount,
      'currentEnrollment': currentEnrollment,
      'autoAssignmentCapacity': autoAssignmentCapacity,
      'remainingAutoCapacity': remainingAutoCapacity,
      'availableSeats': availableSeats,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _AutoAssignmentSectionResultImpl extends AutoAssignmentSectionResult {
  _AutoAssignmentSectionResultImpl({
    required int sectionId,
    required String sectionCode,
    required int assignedCount,
    required int currentEnrollment,
    required int autoAssignmentCapacity,
    required int remainingAutoCapacity,
    required int availableSeats,
  }) : super._(
         sectionId: sectionId,
         sectionCode: sectionCode,
         assignedCount: assignedCount,
         currentEnrollment: currentEnrollment,
         autoAssignmentCapacity: autoAssignmentCapacity,
         remainingAutoCapacity: remainingAutoCapacity,
         availableSeats: availableSeats,
       );

  /// Returns a shallow copy of this [AutoAssignmentSectionResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AutoAssignmentSectionResult copyWith({
    int? sectionId,
    String? sectionCode,
    int? assignedCount,
    int? currentEnrollment,
    int? autoAssignmentCapacity,
    int? remainingAutoCapacity,
    int? availableSeats,
  }) {
    return AutoAssignmentSectionResult(
      sectionId: sectionId ?? this.sectionId,
      sectionCode: sectionCode ?? this.sectionCode,
      assignedCount: assignedCount ?? this.assignedCount,
      currentEnrollment: currentEnrollment ?? this.currentEnrollment,
      autoAssignmentCapacity:
          autoAssignmentCapacity ?? this.autoAssignmentCapacity,
      remainingAutoCapacity:
          remainingAutoCapacity ?? this.remainingAutoCapacity,
      availableSeats: availableSeats ?? this.availableSeats,
    );
  }
}
