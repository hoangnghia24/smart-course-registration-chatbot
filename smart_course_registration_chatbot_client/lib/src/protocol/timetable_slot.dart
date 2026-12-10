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

abstract class TimetableSlot implements _i1.SerializableModel {
  TimetableSlot._({
    this.id,
    required this.courseSectionId,
    required this.dayOfWeek,
    required this.startPeriod,
    required this.endPeriod,
    required this.room,
  });

  factory TimetableSlot({
    int? id,
    required int courseSectionId,
    required int dayOfWeek,
    required int startPeriod,
    required int endPeriod,
    required String room,
  }) = _TimetableSlotImpl;

  factory TimetableSlot.fromJson(Map<String, dynamic> jsonSerialization) {
    return TimetableSlot(
      id: jsonSerialization['id'] as int?,
      courseSectionId: jsonSerialization['courseSectionId'] as int,
      dayOfWeek: jsonSerialization['dayOfWeek'] as int,
      startPeriod: jsonSerialization['startPeriod'] as int,
      endPeriod: jsonSerialization['endPeriod'] as int,
      room: jsonSerialization['room'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int courseSectionId;

  int dayOfWeek;

  int startPeriod;

  int endPeriod;

  String room;

  /// Returns a shallow copy of this [TimetableSlot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TimetableSlot copyWith({
    int? id,
    int? courseSectionId,
    int? dayOfWeek,
    int? startPeriod,
    int? endPeriod,
    String? room,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TimetableSlot',
      if (id != null) 'id': id,
      'courseSectionId': courseSectionId,
      'dayOfWeek': dayOfWeek,
      'startPeriod': startPeriod,
      'endPeriod': endPeriod,
      'room': room,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TimetableSlotImpl extends TimetableSlot {
  _TimetableSlotImpl({
    int? id,
    required int courseSectionId,
    required int dayOfWeek,
    required int startPeriod,
    required int endPeriod,
    required String room,
  }) : super._(
         id: id,
         courseSectionId: courseSectionId,
         dayOfWeek: dayOfWeek,
         startPeriod: startPeriod,
         endPeriod: endPeriod,
         room: room,
       );

  /// Returns a shallow copy of this [TimetableSlot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TimetableSlot copyWith({
    Object? id = _Undefined,
    int? courseSectionId,
    int? dayOfWeek,
    int? startPeriod,
    int? endPeriod,
    String? room,
  }) {
    return TimetableSlot(
      id: id is int? ? id : this.id,
      courseSectionId: courseSectionId ?? this.courseSectionId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startPeriod: startPeriod ?? this.startPeriod,
      endPeriod: endPeriod ?? this.endPeriod,
      room: room ?? this.room,
    );
  }
}
