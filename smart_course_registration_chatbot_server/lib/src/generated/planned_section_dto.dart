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

/// Mot lop trong ban nhap ke hoach, chua luu vao DB.
abstract class PlannedSectionDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  PlannedSectionDto._({
    required this.planKey,
    required this.sectionCode,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.teachingPhase,
    required this.sessionPeriods,
    required this.capacity,
    required this.reservedSeats,
    required this.minimumEnrollment,
    required this.deliveryMode,
    this.lecturerId,
    this.lecturerCode,
    this.lecturerName,
    required this.lecturerSource,
    required this.weeklyPeriods,
    required this.timetable,
    this.scheduleReasonCode,
  });

  factory PlannedSectionDto({
    required String planKey,
    required String sectionCode,
    required int courseId,
    required String courseCode,
    required String courseName,
    required int teachingPhase,
    required int sessionPeriods,
    required int capacity,
    required int reservedSeats,
    required int minimumEnrollment,
    required String deliveryMode,
    int? lecturerId,
    String? lecturerCode,
    String? lecturerName,
    required String lecturerSource,
    required int weeklyPeriods,
    required List<_i2.TimetableSlotDto> timetable,
    String? scheduleReasonCode,
  }) = _PlannedSectionDtoImpl;

  factory PlannedSectionDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlannedSectionDto(
      planKey: jsonSerialization['planKey'] as String,
      sectionCode: jsonSerialization['sectionCode'] as String,
      courseId: jsonSerialization['courseId'] as int,
      courseCode: jsonSerialization['courseCode'] as String,
      courseName: jsonSerialization['courseName'] as String,
      teachingPhase: jsonSerialization['teachingPhase'] as int,
      sessionPeriods: jsonSerialization['sessionPeriods'] as int,
      capacity: jsonSerialization['capacity'] as int,
      reservedSeats: jsonSerialization['reservedSeats'] as int,
      minimumEnrollment: jsonSerialization['minimumEnrollment'] as int,
      deliveryMode: jsonSerialization['deliveryMode'] as String,
      lecturerId: jsonSerialization['lecturerId'] as int?,
      lecturerCode: jsonSerialization['lecturerCode'] as String?,
      lecturerName: jsonSerialization['lecturerName'] as String?,
      lecturerSource: jsonSerialization['lecturerSource'] as String,
      weeklyPeriods: jsonSerialization['weeklyPeriods'] as int,
      timetable: _i3.Protocol().deserialize<List<_i2.TimetableSlotDto>>(
        jsonSerialization['timetable'],
      ),
      scheduleReasonCode: jsonSerialization['scheduleReasonCode'] as String?,
    );
  }

  /// On dinh trong ban nhap: <courseId>-<dot>-<so thu tu>
  String planKey;

  String sectionCode;

  int courseId;

  String courseCode;

  String courseName;

  int teachingPhase;

  int sessionPeriods;

  int capacity;

  int reservedSeats;

  int minimumEnrollment;

  /// ONSITE, ONLINE
  String deliveryMode;

  /// null = chua co giang vien; lop nay se khong duoc tao
  int? lecturerId;

  String? lecturerCode;

  String? lecturerName;

  /// MANUAL = Admin da chon, NONE = chua chon
  String lecturerSource;

  /// Tu lich; chua co lich thi la so uoc luong
  int weeklyPeriods;

  /// Rong = chua co lich. room rong = lop truc tuyen hoac lop truc tiep
  /// chua tim duoc phong.
  List<_i2.TimetableSlotDto> timetable;

  /// Vi sao chua co lich: NO_FREE_SLOT_COHORT, NO_FREE_LECTURER,
  /// SCHEDULE_SKIPPED. Client gui lai nguyen gia tri.
  String? scheduleReasonCode;

  /// Returns a shallow copy of this [PlannedSectionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PlannedSectionDto copyWith({
    String? planKey,
    String? sectionCode,
    int? courseId,
    String? courseCode,
    String? courseName,
    int? teachingPhase,
    int? sessionPeriods,
    int? capacity,
    int? reservedSeats,
    int? minimumEnrollment,
    String? deliveryMode,
    int? lecturerId,
    String? lecturerCode,
    String? lecturerName,
    String? lecturerSource,
    int? weeklyPeriods,
    List<_i2.TimetableSlotDto>? timetable,
    String? scheduleReasonCode,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlannedSectionDto',
      'planKey': planKey,
      'sectionCode': sectionCode,
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'teachingPhase': teachingPhase,
      'sessionPeriods': sessionPeriods,
      'capacity': capacity,
      'reservedSeats': reservedSeats,
      'minimumEnrollment': minimumEnrollment,
      'deliveryMode': deliveryMode,
      if (lecturerId != null) 'lecturerId': lecturerId,
      if (lecturerCode != null) 'lecturerCode': lecturerCode,
      if (lecturerName != null) 'lecturerName': lecturerName,
      'lecturerSource': lecturerSource,
      'weeklyPeriods': weeklyPeriods,
      'timetable': timetable.toJson(valueToJson: (v) => v.toJson()),
      if (scheduleReasonCode != null) 'scheduleReasonCode': scheduleReasonCode,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PlannedSectionDto',
      'planKey': planKey,
      'sectionCode': sectionCode,
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'teachingPhase': teachingPhase,
      'sessionPeriods': sessionPeriods,
      'capacity': capacity,
      'reservedSeats': reservedSeats,
      'minimumEnrollment': minimumEnrollment,
      'deliveryMode': deliveryMode,
      if (lecturerId != null) 'lecturerId': lecturerId,
      if (lecturerCode != null) 'lecturerCode': lecturerCode,
      if (lecturerName != null) 'lecturerName': lecturerName,
      'lecturerSource': lecturerSource,
      'weeklyPeriods': weeklyPeriods,
      'timetable': timetable.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (scheduleReasonCode != null) 'scheduleReasonCode': scheduleReasonCode,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PlannedSectionDtoImpl extends PlannedSectionDto {
  _PlannedSectionDtoImpl({
    required String planKey,
    required String sectionCode,
    required int courseId,
    required String courseCode,
    required String courseName,
    required int teachingPhase,
    required int sessionPeriods,
    required int capacity,
    required int reservedSeats,
    required int minimumEnrollment,
    required String deliveryMode,
    int? lecturerId,
    String? lecturerCode,
    String? lecturerName,
    required String lecturerSource,
    required int weeklyPeriods,
    required List<_i2.TimetableSlotDto> timetable,
    String? scheduleReasonCode,
  }) : super._(
         planKey: planKey,
         sectionCode: sectionCode,
         courseId: courseId,
         courseCode: courseCode,
         courseName: courseName,
         teachingPhase: teachingPhase,
         sessionPeriods: sessionPeriods,
         capacity: capacity,
         reservedSeats: reservedSeats,
         minimumEnrollment: minimumEnrollment,
         deliveryMode: deliveryMode,
         lecturerId: lecturerId,
         lecturerCode: lecturerCode,
         lecturerName: lecturerName,
         lecturerSource: lecturerSource,
         weeklyPeriods: weeklyPeriods,
         timetable: timetable,
         scheduleReasonCode: scheduleReasonCode,
       );

  /// Returns a shallow copy of this [PlannedSectionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PlannedSectionDto copyWith({
    String? planKey,
    String? sectionCode,
    int? courseId,
    String? courseCode,
    String? courseName,
    int? teachingPhase,
    int? sessionPeriods,
    int? capacity,
    int? reservedSeats,
    int? minimumEnrollment,
    String? deliveryMode,
    Object? lecturerId = _Undefined,
    Object? lecturerCode = _Undefined,
    Object? lecturerName = _Undefined,
    String? lecturerSource,
    int? weeklyPeriods,
    List<_i2.TimetableSlotDto>? timetable,
    Object? scheduleReasonCode = _Undefined,
  }) {
    return PlannedSectionDto(
      planKey: planKey ?? this.planKey,
      sectionCode: sectionCode ?? this.sectionCode,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      teachingPhase: teachingPhase ?? this.teachingPhase,
      sessionPeriods: sessionPeriods ?? this.sessionPeriods,
      capacity: capacity ?? this.capacity,
      reservedSeats: reservedSeats ?? this.reservedSeats,
      minimumEnrollment: minimumEnrollment ?? this.minimumEnrollment,
      deliveryMode: deliveryMode ?? this.deliveryMode,
      lecturerId: lecturerId is int? ? lecturerId : this.lecturerId,
      lecturerCode: lecturerCode is String? ? lecturerCode : this.lecturerCode,
      lecturerName: lecturerName is String? ? lecturerName : this.lecturerName,
      lecturerSource: lecturerSource ?? this.lecturerSource,
      weeklyPeriods: weeklyPeriods ?? this.weeklyPeriods,
      timetable:
          timetable ?? this.timetable.map((e0) => e0.copyWith()).toList(),
      scheduleReasonCode: scheduleReasonCode is String?
          ? scheduleReasonCode
          : this.scheduleReasonCode,
    );
  }
}
