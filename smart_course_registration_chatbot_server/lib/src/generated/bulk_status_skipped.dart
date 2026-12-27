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

abstract class BulkStatusSkipped
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  BulkStatusSkipped._({
    required this.sectionId,
    required this.sectionCode,
    required this.reasonCode,
    required this.reason,
  });

  factory BulkStatusSkipped({
    required int sectionId,
    required String sectionCode,
    required String reasonCode,
    required String reason,
  }) = _BulkStatusSkippedImpl;

  factory BulkStatusSkipped.fromJson(Map<String, dynamic> jsonSerialization) {
    return BulkStatusSkipped(
      sectionId: jsonSerialization['sectionId'] as int,
      sectionCode: jsonSerialization['sectionCode'] as String,
      reasonCode: jsonSerialization['reasonCode'] as String,
      reason: jsonSerialization['reason'] as String,
    );
  }

  int sectionId;

  String sectionCode;

  String reasonCode;

  String reason;

  /// Returns a shallow copy of this [BulkStatusSkipped]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BulkStatusSkipped copyWith({
    int? sectionId,
    String? sectionCode,
    String? reasonCode,
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BulkStatusSkipped',
      'sectionId': sectionId,
      'sectionCode': sectionCode,
      'reasonCode': reasonCode,
      'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BulkStatusSkipped',
      'sectionId': sectionId,
      'sectionCode': sectionCode,
      'reasonCode': reasonCode,
      'reason': reason,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _BulkStatusSkippedImpl extends BulkStatusSkipped {
  _BulkStatusSkippedImpl({
    required int sectionId,
    required String sectionCode,
    required String reasonCode,
    required String reason,
  }) : super._(
         sectionId: sectionId,
         sectionCode: sectionCode,
         reasonCode: reasonCode,
         reason: reason,
       );

  /// Returns a shallow copy of this [BulkStatusSkipped]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BulkStatusSkipped copyWith({
    int? sectionId,
    String? sectionCode,
    String? reasonCode,
    String? reason,
  }) {
    return BulkStatusSkipped(
      sectionId: sectionId ?? this.sectionId,
      sectionCode: sectionCode ?? this.sectionCode,
      reasonCode: reasonCode ?? this.reasonCode,
      reason: reason ?? this.reason,
    );
  }
}
