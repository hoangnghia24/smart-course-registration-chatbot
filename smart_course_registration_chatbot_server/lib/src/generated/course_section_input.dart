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
import 'timetable_slot_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

abstract class CourseSectionInput
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  CourseSectionInput._({
    this.id,
    required this.courseId,
    required this.termId,
    required this.teachingPhase,
    required this.lecturerId,
    required this.sectionCode,
    required this.capacity,
    required this.minimumEnrollment,
    int? reservedSeats,
    String? status,
    this.deliveryMode,
    this.cancelReason,
    required this.timetable,
  }) : reservedSeats = reservedSeats ?? 0,
       status = status ?? 'DRAFT';

  factory CourseSectionInput({
    int? id,
    required int courseId,
    required int termId,
    required int teachingPhase,
    required int lecturerId,
    required String sectionCode,
    required int capacity,
    required int minimumEnrollment,
    int? reservedSeats,
    String? status,
    String? deliveryMode,
    String? cancelReason,
    required List<_i2.TimetableSlotDto> timetable,
  }) = _CourseSectionInputImpl;

  factory CourseSectionInput.fromJson(Map<String, dynamic> jsonSerialization) {
    return CourseSectionInput(
      id: jsonSerialization['id'] as int?,
      courseId: jsonSerialization['courseId'] as int,
      termId: jsonSerialization['termId'] as int,
      teachingPhase: jsonSerialization['teachingPhase'] as int,
      lecturerId: jsonSerialization['lecturerId'] as int,
      sectionCode: jsonSerialization['sectionCode'] as String,
      capacity: jsonSerialization['capacity'] as int,
      minimumEnrollment: jsonSerialization['minimumEnrollment'] as int,
      reservedSeats: jsonSerialization['reservedSeats'] as int?,
      status: jsonSerialization['status'] as String?,
      deliveryMode: jsonSerialization['deliveryMode'] as String?,
      cancelReason: jsonSerialization['cancelReason'] as String?,
      timetable: _i3.Protocol().deserialize<List<_i2.TimetableSlotDto>>(
        jsonSerialization['timetable'],
      ),
    );
  }

  int? id;

  int courseId;

  int termId;

  int teachingPhase;

  int lecturerId;

  String sectionCode;

  int capacity;

  int minimumEnrollment;

  int reservedSeats;

  String status;

  /// ONSITE/ONLINE; null = giu nguyen khi sua, ONSITE khi tao
  String? deliveryMode;

  /// Ly do huy; chi dung khi sua lop sang CANCELLED
  String? cancelReason;

  List<_i2.TimetableSlotDto> timetable;

  /// Returns a shallow copy of this [CourseSectionInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CourseSectionInput copyWith({
    int? id,
    int? courseId,
    int? termId,
    int? teachingPhase,
    int? lecturerId,
    String? sectionCode,
    int? capacity,
    int? minimumEnrollment,
    int? reservedSeats,
    String? status,
    String? deliveryMode,
    String? cancelReason,
    List<_i2.TimetableSlotDto>? timetable,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CourseSectionInput',
      if (id != null) 'id': id,
      'courseId': courseId,
      'termId': termId,
      'teachingPhase': teachingPhase,
      'lecturerId': lecturerId,
      'sectionCode': sectionCode,
      'capacity': capacity,
      'minimumEnrollment': minimumEnrollment,
      'reservedSeats': reservedSeats,
      'status': status,
      if (deliveryMode != null) 'deliveryMode': deliveryMode,
      if (cancelReason != null) 'cancelReason': cancelReason,
      'timetable': timetable.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CourseSectionInput',
      if (id != null) 'id': id,
      'courseId': courseId,
      'termId': termId,
      'teachingPhase': teachingPhase,
      'lecturerId': lecturerId,
      'sectionCode': sectionCode,
      'capacity': capacity,
      'minimumEnrollment': minimumEnrollment,
      'reservedSeats': reservedSeats,
      'status': status,
      if (deliveryMode != null) 'deliveryMode': deliveryMode,
      if (cancelReason != null) 'cancelReason': cancelReason,
      'timetable': timetable.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CourseSectionInputImpl extends CourseSectionInput {
  _CourseSectionInputImpl({
    int? id,
    required int courseId,
    required int termId,
    required int teachingPhase,
    required int lecturerId,
    required String sectionCode,
    required int capacity,
    required int minimumEnrollment,
    int? reservedSeats,
    String? status,
    String? deliveryMode,
    String? cancelReason,
    required List<_i2.TimetableSlotDto> timetable,
  }) : super._(
         id: id,
         courseId: courseId,
         termId: termId,
         teachingPhase: teachingPhase,
         lecturerId: lecturerId,
         sectionCode: sectionCode,
         capacity: capacity,
         minimumEnrollment: minimumEnrollment,
         reservedSeats: reservedSeats,
         status: status,
         deliveryMode: deliveryMode,
         cancelReason: cancelReason,
         timetable: timetable,
       );

  /// Returns a shallow copy of this [CourseSectionInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CourseSectionInput copyWith({
    Object? id = _Undefined,
    int? courseId,
    int? termId,
    int? teachingPhase,
    int? lecturerId,
    String? sectionCode,
    int? capacity,
    int? minimumEnrollment,
    int? reservedSeats,
    String? status,
    Object? deliveryMode = _Undefined,
    Object? cancelReason = _Undefined,
    List<_i2.TimetableSlotDto>? timetable,
  }) {
    return CourseSectionInput(
      id: id is int? ? id : this.id,
      courseId: courseId ?? this.courseId,
      termId: termId ?? this.termId,
      teachingPhase: teachingPhase ?? this.teachingPhase,
      lecturerId: lecturerId ?? this.lecturerId,
      sectionCode: sectionCode ?? this.sectionCode,
      capacity: capacity ?? this.capacity,
      minimumEnrollment: minimumEnrollment ?? this.minimumEnrollment,
      reservedSeats: reservedSeats ?? this.reservedSeats,
      status: status ?? this.status,
      deliveryMode: deliveryMode is String? ? deliveryMode : this.deliveryMode,
      cancelReason: cancelReason is String? ? cancelReason : this.cancelReason,
      timetable:
          timetable ?? this.timetable.map((e0) => e0.copyWith()).toList(),
    );
  }
}
