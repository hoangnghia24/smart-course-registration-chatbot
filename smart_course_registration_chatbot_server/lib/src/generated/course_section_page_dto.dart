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
import 'course_section_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class CourseSectionPageDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  CourseSectionPageDto._({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory CourseSectionPageDto({
    required List<_i2.CourseSectionDto> items,
    required int total,
    required int page,
    required int pageSize,
  }) = _CourseSectionPageDtoImpl;

  factory CourseSectionPageDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return CourseSectionPageDto(
      items: _i3.Protocol().deserialize<List<_i2.CourseSectionDto>>(
        jsonSerialization['items'],
      ),
      total: jsonSerialization['total'] as int,
      page: jsonSerialization['page'] as int,
      pageSize: jsonSerialization['pageSize'] as int,
    );
  }

  List<_i2.CourseSectionDto> items;

  int total;

  int page;

  int pageSize;

  /// Returns a shallow copy of this [CourseSectionPageDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CourseSectionPageDto copyWith({
    List<_i2.CourseSectionDto>? items,
    int? total,
    int? page,
    int? pageSize,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CourseSectionPageDto',
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      'total': total,
      'page': page,
      'pageSize': pageSize,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CourseSectionPageDto',
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'total': total,
      'page': page,
      'pageSize': pageSize,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _CourseSectionPageDtoImpl extends CourseSectionPageDto {
  _CourseSectionPageDtoImpl({
    required List<_i2.CourseSectionDto> items,
    required int total,
    required int page,
    required int pageSize,
  }) : super._(
         items: items,
         total: total,
         page: page,
         pageSize: pageSize,
       );

  /// Returns a shallow copy of this [CourseSectionPageDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CourseSectionPageDto copyWith({
    List<_i2.CourseSectionDto>? items,
    int? total,
    int? page,
    int? pageSize,
  }) {
    return CourseSectionPageDto(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      total: total ?? this.total,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }
}
