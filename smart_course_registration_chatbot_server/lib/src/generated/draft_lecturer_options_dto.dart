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
import 'draft_lecturer_option_dto.dart' as _i2;
import 'busy_lecturer_dto.dart' as _i3;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i4;

abstract class DraftLecturerOptionsDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  DraftLecturerOptionsDto._({
    required this.planKey,
    required this.scheduleKnown,
    required this.options,
    required this.busyLecturers,
  });

  factory DraftLecturerOptionsDto({
    required String planKey,
    required bool scheduleKnown,
    required List<_i2.DraftLecturerOptionDto> options,
    required List<_i3.BusyLecturerDto> busyLecturers,
  }) = _DraftLecturerOptionsDtoImpl;

  factory DraftLecturerOptionsDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return DraftLecturerOptionsDto(
      planKey: jsonSerialization['planKey'] as String,
      scheduleKnown: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['scheduleKnown'],
      ),
      options: _i4.Protocol().deserialize<List<_i2.DraftLecturerOptionDto>>(
        jsonSerialization['options'],
      ),
      busyLecturers: _i4.Protocol().deserialize<List<_i3.BusyLecturerDto>>(
        jsonSerialization['busyLecturers'],
      ),
    );
  }

  String planKey;

  /// false = lop chua co lich, chua kiem tra duoc trung gio
  bool scheduleKnown;

  List<_i2.DraftLecturerOptionDto> options;

  List<_i3.BusyLecturerDto> busyLecturers;

  /// Returns a shallow copy of this [DraftLecturerOptionsDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  DraftLecturerOptionsDto copyWith({
    String? planKey,
    bool? scheduleKnown,
    List<_i2.DraftLecturerOptionDto>? options,
    List<_i3.BusyLecturerDto>? busyLecturers,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DraftLecturerOptionsDto',
      'planKey': planKey,
      'scheduleKnown': scheduleKnown,
      'options': options.toJson(valueToJson: (v) => v.toJson()),
      'busyLecturers': busyLecturers.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DraftLecturerOptionsDto',
      'planKey': planKey,
      'scheduleKnown': scheduleKnown,
      'options': options.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'busyLecturers': busyLecturers.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _DraftLecturerOptionsDtoImpl extends DraftLecturerOptionsDto {
  _DraftLecturerOptionsDtoImpl({
    required String planKey,
    required bool scheduleKnown,
    required List<_i2.DraftLecturerOptionDto> options,
    required List<_i3.BusyLecturerDto> busyLecturers,
  }) : super._(
         planKey: planKey,
         scheduleKnown: scheduleKnown,
         options: options,
         busyLecturers: busyLecturers,
       );

  /// Returns a shallow copy of this [DraftLecturerOptionsDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  DraftLecturerOptionsDto copyWith({
    String? planKey,
    bool? scheduleKnown,
    List<_i2.DraftLecturerOptionDto>? options,
    List<_i3.BusyLecturerDto>? busyLecturers,
  }) {
    return DraftLecturerOptionsDto(
      planKey: planKey ?? this.planKey,
      scheduleKnown: scheduleKnown ?? this.scheduleKnown,
      options: options ?? this.options.map((e0) => e0.copyWith()).toList(),
      busyLecturers:
          busyLecturers ??
          this.busyLecturers.map((e0) => e0.copyWith()).toList(),
    );
  }
}
