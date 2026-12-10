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
import 'lecturer_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class LecturerPageDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LecturerPageDto._({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.hasMore,
  });

  factory LecturerPageDto({
    required List<_i2.LecturerDto> items,
    required int page,
    required int pageSize,
    required int totalItems,
    required bool hasMore,
  }) = _LecturerPageDtoImpl;

  factory LecturerPageDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return LecturerPageDto(
      items: _i3.Protocol().deserialize<List<_i2.LecturerDto>>(
        jsonSerialization['items'],
      ),
      page: jsonSerialization['page'] as int,
      pageSize: jsonSerialization['pageSize'] as int,
      totalItems: jsonSerialization['totalItems'] as int,
      hasMore: _i1.BoolJsonExtension.fromJson(jsonSerialization['hasMore']),
    );
  }

  List<_i2.LecturerDto> items;

  int page;

  int pageSize;

  int totalItems;

  bool hasMore;

  /// Returns a shallow copy of this [LecturerPageDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LecturerPageDto copyWith({
    List<_i2.LecturerDto>? items,
    int? page,
    int? pageSize,
    int? totalItems,
    bool? hasMore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LecturerPageDto',
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      'page': page,
      'pageSize': pageSize,
      'totalItems': totalItems,
      'hasMore': hasMore,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LecturerPageDto',
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'page': page,
      'pageSize': pageSize,
      'totalItems': totalItems,
      'hasMore': hasMore,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _LecturerPageDtoImpl extends LecturerPageDto {
  _LecturerPageDtoImpl({
    required List<_i2.LecturerDto> items,
    required int page,
    required int pageSize,
    required int totalItems,
    required bool hasMore,
  }) : super._(
         items: items,
         page: page,
         pageSize: pageSize,
         totalItems: totalItems,
         hasMore: hasMore,
       );

  /// Returns a shallow copy of this [LecturerPageDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LecturerPageDto copyWith({
    List<_i2.LecturerDto>? items,
    int? page,
    int? pageSize,
    int? totalItems,
    bool? hasMore,
  }) {
    return LecturerPageDto(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      totalItems: totalItems ?? this.totalItems,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}
