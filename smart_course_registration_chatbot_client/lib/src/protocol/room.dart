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

import 'package:serverpod_client/serverpod_client.dart' as _i1;

/// Phong hoc cua truong (ke ca san bai, nha thi dau). Du lieu nap san bang
/// seed tu data/rooms.json; du an khong co chuc nang them/sua phong.
abstract class Room implements _i1.SerializableModel {
  Room._({
    this.id,
    required this.code,
    this.building,
    required this.capacity,
    bool? isActive,
  }) : isActive = isActive ?? true;

  factory Room({
    int? id,
    required String code,
    String? building,
    required int capacity,
    bool? isActive,
  }) = _RoomImpl;

  factory Room.fromJson(Map<String, dynamic> jsonSerialization) {
    return Room(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      building: jsonSerialization['building'] as String?,
      capacity: jsonSerialization['capacity'] as int,
      isActive: jsonSerialization['isActive'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Ma phong da chuan hoa: in hoa, khong khoang trang (vd A3-305)
  String code;

  String? building;

  int capacity;

  bool isActive;

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Room copyWith({
    int? id,
    String? code,
    String? building,
    int? capacity,
    bool? isActive,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Room',
      if (id != null) 'id': id,
      'code': code,
      if (building != null) 'building': building,
      'capacity': capacity,
      'isActive': isActive,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomImpl extends Room {
  _RoomImpl({
    int? id,
    required String code,
    String? building,
    required int capacity,
    bool? isActive,
  }) : super._(
         id: id,
         code: code,
         building: building,
         capacity: capacity,
         isActive: isActive,
       );

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Room copyWith({
    Object? id = _Undefined,
    String? code,
    Object? building = _Undefined,
    int? capacity,
    bool? isActive,
  }) {
    return Room(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      building: building is String? ? building : this.building,
      capacity: capacity ?? this.capacity,
      isActive: isActive ?? this.isActive,
    );
  }
}
