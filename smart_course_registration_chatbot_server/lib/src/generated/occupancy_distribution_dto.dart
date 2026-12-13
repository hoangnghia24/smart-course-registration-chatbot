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

abstract class OccupancyDistributionDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  OccupancyDistributionDto._({
    required this.under50,
    required this.from50To79,
    required this.from80To99,
    required this.atCapacity,
    required this.overCapacity,
    required this.zeroCapacity,
  });

  factory OccupancyDistributionDto({
    required int under50,
    required int from50To79,
    required int from80To99,
    required int atCapacity,
    required int overCapacity,
    required int zeroCapacity,
  }) = _OccupancyDistributionDtoImpl;

  factory OccupancyDistributionDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return OccupancyDistributionDto(
      under50: jsonSerialization['under50'] as int,
      from50To79: jsonSerialization['from50To79'] as int,
      from80To99: jsonSerialization['from80To99'] as int,
      atCapacity: jsonSerialization['atCapacity'] as int,
      overCapacity: jsonSerialization['overCapacity'] as int,
      zeroCapacity: jsonSerialization['zeroCapacity'] as int,
    );
  }

  int under50;

  int from50To79;

  int from80To99;

  int atCapacity;

  int overCapacity;

  int zeroCapacity;

  /// Returns a shallow copy of this [OccupancyDistributionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  OccupancyDistributionDto copyWith({
    int? under50,
    int? from50To79,
    int? from80To99,
    int? atCapacity,
    int? overCapacity,
    int? zeroCapacity,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OccupancyDistributionDto',
      'under50': under50,
      'from50To79': from50To79,
      'from80To99': from80To99,
      'atCapacity': atCapacity,
      'overCapacity': overCapacity,
      'zeroCapacity': zeroCapacity,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OccupancyDistributionDto',
      'under50': under50,
      'from50To79': from50To79,
      'from80To99': from80To99,
      'atCapacity': atCapacity,
      'overCapacity': overCapacity,
      'zeroCapacity': zeroCapacity,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _OccupancyDistributionDtoImpl extends OccupancyDistributionDto {
  _OccupancyDistributionDtoImpl({
    required int under50,
    required int from50To79,
    required int from80To99,
    required int atCapacity,
    required int overCapacity,
    required int zeroCapacity,
  }) : super._(
         under50: under50,
         from50To79: from50To79,
         from80To99: from80To99,
         atCapacity: atCapacity,
         overCapacity: overCapacity,
         zeroCapacity: zeroCapacity,
       );

  /// Returns a shallow copy of this [OccupancyDistributionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  OccupancyDistributionDto copyWith({
    int? under50,
    int? from50To79,
    int? from80To99,
    int? atCapacity,
    int? overCapacity,
    int? zeroCapacity,
  }) {
    return OccupancyDistributionDto(
      under50: under50 ?? this.under50,
      from50To79: from50To79 ?? this.from50To79,
      from80To99: from80To99 ?? this.from80To99,
      atCapacity: atCapacity ?? this.atCapacity,
      overCapacity: overCapacity ?? this.overCapacity,
      zeroCapacity: zeroCapacity ?? this.zeroCapacity,
    );
  }
}
