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

abstract class SectionStatusCountDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  SectionStatusCountDto._({
    required this.statusCode,
    required this.statusName,
    required this.count,
  });

  factory SectionStatusCountDto({
    required String statusCode,
    required String statusName,
    required int count,
  }) = _SectionStatusCountDtoImpl;

  factory SectionStatusCountDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return SectionStatusCountDto(
      statusCode: jsonSerialization['statusCode'] as String,
      statusName: jsonSerialization['statusName'] as String,
      count: jsonSerialization['count'] as int,
    );
  }

  String statusCode;

  String statusName;

  int count;

  /// Returns a shallow copy of this [SectionStatusCountDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SectionStatusCountDto copyWith({
    String? statusCode,
    String? statusName,
    int? count,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SectionStatusCountDto',
      'statusCode': statusCode,
      'statusName': statusName,
      'count': count,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SectionStatusCountDto',
      'statusCode': statusCode,
      'statusName': statusName,
      'count': count,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _SectionStatusCountDtoImpl extends SectionStatusCountDto {
  _SectionStatusCountDtoImpl({
    required String statusCode,
    required String statusName,
    required int count,
  }) : super._(
         statusCode: statusCode,
         statusName: statusName,
         count: count,
       );

  /// Returns a shallow copy of this [SectionStatusCountDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SectionStatusCountDto copyWith({
    String? statusCode,
    String? statusName,
    int? count,
  }) {
    return SectionStatusCountDto(
      statusCode: statusCode ?? this.statusCode,
      statusName: statusName ?? this.statusName,
      count: count ?? this.count,
    );
  }
}
