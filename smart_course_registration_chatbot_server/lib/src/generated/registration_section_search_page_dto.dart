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
import 'registration_section_search_item_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class RegistrationSectionSearchPageDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RegistrationSectionSearchPageDto._({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.hasMore,
  });

  factory RegistrationSectionSearchPageDto({
    required List<_i2.RegistrationSectionSearchItemDto> items,
    required int page,
    required int pageSize,
    required int totalItems,
    required bool hasMore,
  }) = _RegistrationSectionSearchPageDtoImpl;

  factory RegistrationSectionSearchPageDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return RegistrationSectionSearchPageDto(
      items: _i3.Protocol()
          .deserialize<List<_i2.RegistrationSectionSearchItemDto>>(
            jsonSerialization['items'],
          ),
      page: jsonSerialization['page'] as int,
      pageSize: jsonSerialization['pageSize'] as int,
      totalItems: jsonSerialization['totalItems'] as int,
      hasMore: _i1.BoolJsonExtension.fromJson(jsonSerialization['hasMore']),
    );
  }

  List<_i2.RegistrationSectionSearchItemDto> items;

  int page;

  int pageSize;

  int totalItems;

  bool hasMore;

  /// Returns a shallow copy of this [RegistrationSectionSearchPageDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RegistrationSectionSearchPageDto copyWith({
    List<_i2.RegistrationSectionSearchItemDto>? items,
    int? page,
    int? pageSize,
    int? totalItems,
    bool? hasMore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RegistrationSectionSearchPageDto',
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
      '__className__': 'RegistrationSectionSearchPageDto',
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

class _RegistrationSectionSearchPageDtoImpl
    extends RegistrationSectionSearchPageDto {
  _RegistrationSectionSearchPageDtoImpl({
    required List<_i2.RegistrationSectionSearchItemDto> items,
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

  /// Returns a shallow copy of this [RegistrationSectionSearchPageDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RegistrationSectionSearchPageDto copyWith({
    List<_i2.RegistrationSectionSearchItemDto>? items,
    int? page,
    int? pageSize,
    int? totalItems,
    bool? hasMore,
  }) {
    return RegistrationSectionSearchPageDto(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      totalItems: totalItems ?? this.totalItems,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}
