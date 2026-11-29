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

abstract class TimetableSlotInput
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TimetableSlotInput._({
    this.id,
    required this.dayOfWeek,
    required this.startPeriod,
    required this.endPeriod,
    required this.room,
  });

  factory TimetableSlotInput({
    int? id,
    required int dayOfWeek,
    required int startPeriod,
    required int endPeriod,
    required String room,
  }) = _TimetableSlotInputImpl;

  factory TimetableSlotInput.fromJson(Map<String, dynamic> jsonSerialization) {
    return TimetableSlotInput(
      id: jsonSerialization['id'] as int?,
      dayOfWeek: jsonSerialization['dayOfWeek'] as int,
      startPeriod: jsonSerialization['startPeriod'] as int,
      endPeriod: jsonSerialization['endPeriod'] as int,
      room: jsonSerialization['room'] as String,
    );
  }

  int? id;

  int dayOfWeek;

  int startPeriod;

  int endPeriod;

  String room;

  /// Returns a shallow copy of this [TimetableSlotInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TimetableSlotInput copyWith({
    int? id,
    int? dayOfWeek,
    int? startPeriod,
    int? endPeriod,
    String? room,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TimetableSlotInput',
      if (id != null) 'id': id,
      'dayOfWeek': dayOfWeek,
      'startPeriod': startPeriod,
      'endPeriod': endPeriod,
      'room': room,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TimetableSlotInput',
      if (id != null) 'id': id,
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

class _TimetableSlotInputImpl extends TimetableSlotInput {
  _TimetableSlotInputImpl({
    int? id,
    required int dayOfWeek,
    required int startPeriod,
    required int endPeriod,
    required String room,
  }) : super._(
         id: id,
         dayOfWeek: dayOfWeek,
         startPeriod: startPeriod,
         endPeriod: endPeriod,
         room: room,
       );

  /// Returns a shallow copy of this [TimetableSlotInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TimetableSlotInput copyWith({
    Object? id = _Undefined,
    int? dayOfWeek,
    int? startPeriod,
    int? endPeriod,
    String? room,
  }) {
    return TimetableSlotInput(
      id: id is int? ? id : this.id,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startPeriod: startPeriod ?? this.startPeriod,
      endPeriod: endPeriod ?? this.endPeriod,
      room: room ?? this.room,
    );
  }
}
