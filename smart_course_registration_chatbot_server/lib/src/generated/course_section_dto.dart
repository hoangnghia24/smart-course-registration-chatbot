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

abstract class CourseSectionDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  CourseSectionDto._({
    required this.id,
    required this.sectionCode,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.termId,
    required this.academicYear,
    required this.termName,
    required this.teachingPhase,
    required this.lecturerId,
    required this.lecturerCode,
    this.lecturerName,
    required this.capacity,
    required this.minimumEnrollment,
    required this.reservedSeats,
    required this.currentEnrollment,
    required this.availableSeats,
    required this.autoAssignmentCapacity,
    String? deliveryMode,
    required this.status,
    this.cancelReason,
    this.gradeEntryStartAt,
    this.gradeEntryEndAt,
    this.gradeExtensionRequestedAt,
    required this.timetable,
  }) : deliveryMode = deliveryMode ?? 'ONSITE';

  factory CourseSectionDto({
    required int id,
    required String sectionCode,
    required int courseId,
    required String courseCode,
    required String courseName,
    required int credits,
    required int termId,
    required String academicYear,
    required String termName,
    required int teachingPhase,
    required int lecturerId,
    required String lecturerCode,
    String? lecturerName,
    required int capacity,
    required int minimumEnrollment,
    required int reservedSeats,
    required int currentEnrollment,
    required int availableSeats,
    required int autoAssignmentCapacity,
    String? deliveryMode,
    required String status,
    String? cancelReason,
    DateTime? gradeEntryStartAt,
    DateTime? gradeEntryEndAt,
    DateTime? gradeExtensionRequestedAt,
    required List<_i2.TimetableSlotDto> timetable,
  }) = _CourseSectionDtoImpl;

  factory CourseSectionDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return CourseSectionDto(
      id: jsonSerialization['id'] as int,
      sectionCode: jsonSerialization['sectionCode'] as String,
      courseId: jsonSerialization['courseId'] as int,
      courseCode: jsonSerialization['courseCode'] as String,
      courseName: jsonSerialization['courseName'] as String,
      credits: jsonSerialization['credits'] as int,
      termId: jsonSerialization['termId'] as int,
      academicYear: jsonSerialization['academicYear'] as String,
      termName: jsonSerialization['termName'] as String,
      teachingPhase: jsonSerialization['teachingPhase'] as int,
      lecturerId: jsonSerialization['lecturerId'] as int,
      lecturerCode: jsonSerialization['lecturerCode'] as String,
      lecturerName: jsonSerialization['lecturerName'] as String?,
      capacity: jsonSerialization['capacity'] as int,
      minimumEnrollment: jsonSerialization['minimumEnrollment'] as int,
      reservedSeats: jsonSerialization['reservedSeats'] as int,
      currentEnrollment: jsonSerialization['currentEnrollment'] as int,
      availableSeats: jsonSerialization['availableSeats'] as int,
      autoAssignmentCapacity:
          jsonSerialization['autoAssignmentCapacity'] as int,
      deliveryMode: jsonSerialization['deliveryMode'] as String?,
      status: jsonSerialization['status'] as String,
      cancelReason: jsonSerialization['cancelReason'] as String?,
      gradeEntryStartAt: jsonSerialization['gradeEntryStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeEntryStartAt'],
            ),
      gradeEntryEndAt: jsonSerialization['gradeEntryEndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeEntryEndAt'],
            ),
      gradeExtensionRequestedAt:
          jsonSerialization['gradeExtensionRequestedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeExtensionRequestedAt'],
            ),
      timetable: _i3.Protocol().deserialize<List<_i2.TimetableSlotDto>>(
        jsonSerialization['timetable'],
      ),
    );
  }

  int id;

  String sectionCode;

  int courseId;

  String courseCode;

  String courseName;

  int credits;

  int termId;

  String academicYear;

  String termName;

  int teachingPhase;

  int lecturerId;

  String lecturerCode;

  String? lecturerName;

  int capacity;

  int minimumEnrollment;

  int reservedSeats;

  int currentEnrollment;

  int availableSeats;

  int autoAssignmentCapacity;

  String deliveryMode;

  String status;

  /// Ly do huy lop; null neu lop chua bi huy hoac Admin khong ghi ly do
  String? cancelReason;

  DateTime? gradeEntryStartAt;

  DateTime? gradeEntryEndAt;

  DateTime? gradeExtensionRequestedAt;

  List<_i2.TimetableSlotDto> timetable;

  /// Returns a shallow copy of this [CourseSectionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CourseSectionDto copyWith({
    int? id,
    String? sectionCode,
    int? courseId,
    String? courseCode,
    String? courseName,
    int? credits,
    int? termId,
    String? academicYear,
    String? termName,
    int? teachingPhase,
    int? lecturerId,
    String? lecturerCode,
    String? lecturerName,
    int? capacity,
    int? minimumEnrollment,
    int? reservedSeats,
    int? currentEnrollment,
    int? availableSeats,
    int? autoAssignmentCapacity,
    String? deliveryMode,
    String? status,
    String? cancelReason,
    DateTime? gradeEntryStartAt,
    DateTime? gradeEntryEndAt,
    DateTime? gradeExtensionRequestedAt,
    List<_i2.TimetableSlotDto>? timetable,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CourseSectionDto',
      'id': id,
      'sectionCode': sectionCode,
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'credits': credits,
      'termId': termId,
      'academicYear': academicYear,
      'termName': termName,
      'teachingPhase': teachingPhase,
      'lecturerId': lecturerId,
      'lecturerCode': lecturerCode,
      if (lecturerName != null) 'lecturerName': lecturerName,
      'capacity': capacity,
      'minimumEnrollment': minimumEnrollment,
      'reservedSeats': reservedSeats,
      'currentEnrollment': currentEnrollment,
      'availableSeats': availableSeats,
      'autoAssignmentCapacity': autoAssignmentCapacity,
      'deliveryMode': deliveryMode,
      'status': status,
      if (cancelReason != null) 'cancelReason': cancelReason,
      if (gradeEntryStartAt != null)
        'gradeEntryStartAt': gradeEntryStartAt?.toJson(),
      if (gradeEntryEndAt != null) 'gradeEntryEndAt': gradeEntryEndAt?.toJson(),
      if (gradeExtensionRequestedAt != null)
        'gradeExtensionRequestedAt': gradeExtensionRequestedAt?.toJson(),
      'timetable': timetable.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CourseSectionDto',
      'id': id,
      'sectionCode': sectionCode,
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'credits': credits,
      'termId': termId,
      'academicYear': academicYear,
      'termName': termName,
      'teachingPhase': teachingPhase,
      'lecturerId': lecturerId,
      'lecturerCode': lecturerCode,
      if (lecturerName != null) 'lecturerName': lecturerName,
      'capacity': capacity,
      'minimumEnrollment': minimumEnrollment,
      'reservedSeats': reservedSeats,
      'currentEnrollment': currentEnrollment,
      'availableSeats': availableSeats,
      'autoAssignmentCapacity': autoAssignmentCapacity,
      'deliveryMode': deliveryMode,
      'status': status,
      if (cancelReason != null) 'cancelReason': cancelReason,
      if (gradeEntryStartAt != null)
        'gradeEntryStartAt': gradeEntryStartAt?.toJson(),
      if (gradeEntryEndAt != null) 'gradeEntryEndAt': gradeEntryEndAt?.toJson(),
      if (gradeExtensionRequestedAt != null)
        'gradeExtensionRequestedAt': gradeExtensionRequestedAt?.toJson(),
      'timetable': timetable.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CourseSectionDtoImpl extends CourseSectionDto {
  _CourseSectionDtoImpl({
    required int id,
    required String sectionCode,
    required int courseId,
    required String courseCode,
    required String courseName,
    required int credits,
    required int termId,
    required String academicYear,
    required String termName,
    required int teachingPhase,
    required int lecturerId,
    required String lecturerCode,
    String? lecturerName,
    required int capacity,
    required int minimumEnrollment,
    required int reservedSeats,
    required int currentEnrollment,
    required int availableSeats,
    required int autoAssignmentCapacity,
    String? deliveryMode,
    required String status,
    String? cancelReason,
    DateTime? gradeEntryStartAt,
    DateTime? gradeEntryEndAt,
    DateTime? gradeExtensionRequestedAt,
    required List<_i2.TimetableSlotDto> timetable,
  }) : super._(
         id: id,
         sectionCode: sectionCode,
         courseId: courseId,
         courseCode: courseCode,
         courseName: courseName,
         credits: credits,
         termId: termId,
         academicYear: academicYear,
         termName: termName,
         teachingPhase: teachingPhase,
         lecturerId: lecturerId,
         lecturerCode: lecturerCode,
         lecturerName: lecturerName,
         capacity: capacity,
         minimumEnrollment: minimumEnrollment,
         reservedSeats: reservedSeats,
         currentEnrollment: currentEnrollment,
         availableSeats: availableSeats,
         autoAssignmentCapacity: autoAssignmentCapacity,
         deliveryMode: deliveryMode,
         status: status,
         cancelReason: cancelReason,
         gradeEntryStartAt: gradeEntryStartAt,
         gradeEntryEndAt: gradeEntryEndAt,
         gradeExtensionRequestedAt: gradeExtensionRequestedAt,
         timetable: timetable,
       );

  /// Returns a shallow copy of this [CourseSectionDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CourseSectionDto copyWith({
    int? id,
    String? sectionCode,
    int? courseId,
    String? courseCode,
    String? courseName,
    int? credits,
    int? termId,
    String? academicYear,
    String? termName,
    int? teachingPhase,
    int? lecturerId,
    String? lecturerCode,
    Object? lecturerName = _Undefined,
    int? capacity,
    int? minimumEnrollment,
    int? reservedSeats,
    int? currentEnrollment,
    int? availableSeats,
    int? autoAssignmentCapacity,
    String? deliveryMode,
    String? status,
    Object? cancelReason = _Undefined,
    Object? gradeEntryStartAt = _Undefined,
    Object? gradeEntryEndAt = _Undefined,
    Object? gradeExtensionRequestedAt = _Undefined,
    List<_i2.TimetableSlotDto>? timetable,
  }) {
    return CourseSectionDto(
      id: id ?? this.id,
      sectionCode: sectionCode ?? this.sectionCode,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      credits: credits ?? this.credits,
      termId: termId ?? this.termId,
      academicYear: academicYear ?? this.academicYear,
      termName: termName ?? this.termName,
      teachingPhase: teachingPhase ?? this.teachingPhase,
      lecturerId: lecturerId ?? this.lecturerId,
      lecturerCode: lecturerCode ?? this.lecturerCode,
      lecturerName: lecturerName is String? ? lecturerName : this.lecturerName,
      capacity: capacity ?? this.capacity,
      minimumEnrollment: minimumEnrollment ?? this.minimumEnrollment,
      reservedSeats: reservedSeats ?? this.reservedSeats,
      currentEnrollment: currentEnrollment ?? this.currentEnrollment,
      availableSeats: availableSeats ?? this.availableSeats,
      autoAssignmentCapacity:
          autoAssignmentCapacity ?? this.autoAssignmentCapacity,
      deliveryMode: deliveryMode ?? this.deliveryMode,
      status: status ?? this.status,
      cancelReason: cancelReason is String? ? cancelReason : this.cancelReason,
      gradeEntryStartAt: gradeEntryStartAt is DateTime?
          ? gradeEntryStartAt
          : this.gradeEntryStartAt,
      gradeEntryEndAt: gradeEntryEndAt is DateTime?
          ? gradeEntryEndAt
          : this.gradeEntryEndAt,
      gradeExtensionRequestedAt: gradeExtensionRequestedAt is DateTime?
          ? gradeExtensionRequestedAt
          : this.gradeExtensionRequestedAt,
      timetable:
          timetable ?? this.timetable.map((e0) => e0.copyWith()).toList(),
    );
  }
}
