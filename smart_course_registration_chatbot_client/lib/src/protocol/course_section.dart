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

abstract class CourseSection implements _i1.SerializableModel {
  CourseSection._({
    this.id,
    required this.courseId,
    required this.termId,
    required this.teachingPhase,
    required this.lecturerId,
    required this.sectionCode,
    required this.capacity,
    this.minimumEnrollment,
    int? reservedSeats,
    String? deliveryMode,
    required this.status,
    this.cancelReason,
    required this.createdAt,
    this.updatedAt,
    this.gradeEntryStartAt,
    this.gradeEntryEndAt,
    this.gradeExtensionRequestedAt,
    this.gradeExtensionActivatedAt,
    this.gradeExtensionEndAt,
    this.gradeReopenStartAt,
    this.gradeReopenEndAt,
  }) : reservedSeats = reservedSeats ?? 0,
       deliveryMode = deliveryMode ?? 'ONSITE';

  factory CourseSection({
    int? id,
    required int courseId,
    required int termId,
    required int teachingPhase,
    required int lecturerId,
    required String sectionCode,
    required int capacity,
    int? minimumEnrollment,
    int? reservedSeats,
    String? deliveryMode,
    required String status,
    String? cancelReason,
    required DateTime createdAt,
    DateTime? updatedAt,
    DateTime? gradeEntryStartAt,
    DateTime? gradeEntryEndAt,
    DateTime? gradeExtensionRequestedAt,
    DateTime? gradeExtensionActivatedAt,
    DateTime? gradeExtensionEndAt,
    DateTime? gradeReopenStartAt,
    DateTime? gradeReopenEndAt,
  }) = _CourseSectionImpl;

  factory CourseSection.fromJson(Map<String, dynamic> jsonSerialization) {
    return CourseSection(
      id: jsonSerialization['id'] as int?,
      courseId: jsonSerialization['courseId'] as int,
      termId: jsonSerialization['termId'] as int,
      teachingPhase: jsonSerialization['teachingPhase'] as int,
      lecturerId: jsonSerialization['lecturerId'] as int,
      sectionCode: jsonSerialization['sectionCode'] as String,
      capacity: jsonSerialization['capacity'] as int,
      minimumEnrollment: jsonSerialization['minimumEnrollment'] as int?,
      reservedSeats: jsonSerialization['reservedSeats'] as int?,
      deliveryMode: jsonSerialization['deliveryMode'] as String?,
      status: jsonSerialization['status'] as String,
      cancelReason: jsonSerialization['cancelReason'] as String?,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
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
      gradeExtensionActivatedAt:
          jsonSerialization['gradeExtensionActivatedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeExtensionActivatedAt'],
            ),
      gradeExtensionEndAt: jsonSerialization['gradeExtensionEndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeExtensionEndAt'],
            ),
      gradeReopenStartAt: jsonSerialization['gradeReopenStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeReopenStartAt'],
            ),
      gradeReopenEndAt: jsonSerialization['gradeReopenEndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeReopenEndAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Mon hoc duoc mo lop
  int courseId;

  /// Hoc ky mo lop
  int termId;

  /// đợt học chỉ nhận 1 hoặc 2
  int teachingPhase;

  /// Giang vien duoc phan cong
  int lecturerId;

  /// Ma lop hoc phan
  String sectionCode;

  /// Si so toi da
  int capacity;

  /// Si so toi thieu de mo lop
  int? minimumEnrollment;

  /// Cho giu lai cho dang ky bo sung. Phan lop tu dong chi dung
  /// capacity - reservedSeats.
  int reservedSeats;

  /// Hinh thuc hoc: ONSITE (truc tiep, can phong) hoac ONLINE
  String deliveryMode;

  /// Trang thai lop hoc phan
  /// DRAFT, OPEN, CLOSED, IN_PROGRESS, COMPLETED, CANCELLED
  String status;

  /// Ly do Admin huy lop (chi co khi status = CANCELLED), hien thi cho sinh vien
  String? cancelReason;

  /// Thoi gian tao lop
  DateTime createdAt;

  /// Thoi gian cap nhat gan nhat
  DateTime? updatedAt;

  /// Khoang thoi gian giang vien duoc tai len bang diem (UTC)
  DateTime? gradeEntryStartAt;

  DateTime? gradeEntryEndAt;

  /// Khac null khi giang vien dang cho admin duyet gia han
  DateTime? gradeExtensionRequestedAt;

  /// Gia han tu dong mot lan (3 ngay), tinh tu luc giang vien kich hoat (UTC)
  DateTime? gradeExtensionActivatedAt;

  DateTime? gradeExtensionEndAt;

  /// Khoang mo lai do Admin quyet dinh (UTC)
  DateTime? gradeReopenStartAt;

  DateTime? gradeReopenEndAt;

  /// Returns a shallow copy of this [CourseSection]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CourseSection copyWith({
    int? id,
    int? courseId,
    int? termId,
    int? teachingPhase,
    int? lecturerId,
    String? sectionCode,
    int? capacity,
    int? minimumEnrollment,
    int? reservedSeats,
    String? deliveryMode,
    String? status,
    String? cancelReason,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? gradeEntryStartAt,
    DateTime? gradeEntryEndAt,
    DateTime? gradeExtensionRequestedAt,
    DateTime? gradeExtensionActivatedAt,
    DateTime? gradeExtensionEndAt,
    DateTime? gradeReopenStartAt,
    DateTime? gradeReopenEndAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CourseSection',
      if (id != null) 'id': id,
      'courseId': courseId,
      'termId': termId,
      'teachingPhase': teachingPhase,
      'lecturerId': lecturerId,
      'sectionCode': sectionCode,
      'capacity': capacity,
      if (minimumEnrollment != null) 'minimumEnrollment': minimumEnrollment,
      'reservedSeats': reservedSeats,
      'deliveryMode': deliveryMode,
      'status': status,
      if (cancelReason != null) 'cancelReason': cancelReason,
      'createdAt': createdAt.toJson(),
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
      if (gradeEntryStartAt != null)
        'gradeEntryStartAt': gradeEntryStartAt?.toJson(),
      if (gradeEntryEndAt != null) 'gradeEntryEndAt': gradeEntryEndAt?.toJson(),
      if (gradeExtensionRequestedAt != null)
        'gradeExtensionRequestedAt': gradeExtensionRequestedAt?.toJson(),
      if (gradeExtensionActivatedAt != null)
        'gradeExtensionActivatedAt': gradeExtensionActivatedAt?.toJson(),
      if (gradeExtensionEndAt != null)
        'gradeExtensionEndAt': gradeExtensionEndAt?.toJson(),
      if (gradeReopenStartAt != null)
        'gradeReopenStartAt': gradeReopenStartAt?.toJson(),
      if (gradeReopenEndAt != null)
        'gradeReopenEndAt': gradeReopenEndAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CourseSectionImpl extends CourseSection {
  _CourseSectionImpl({
    int? id,
    required int courseId,
    required int termId,
    required int teachingPhase,
    required int lecturerId,
    required String sectionCode,
    required int capacity,
    int? minimumEnrollment,
    int? reservedSeats,
    String? deliveryMode,
    required String status,
    String? cancelReason,
    required DateTime createdAt,
    DateTime? updatedAt,
    DateTime? gradeEntryStartAt,
    DateTime? gradeEntryEndAt,
    DateTime? gradeExtensionRequestedAt,
    DateTime? gradeExtensionActivatedAt,
    DateTime? gradeExtensionEndAt,
    DateTime? gradeReopenStartAt,
    DateTime? gradeReopenEndAt,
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
         deliveryMode: deliveryMode,
         status: status,
         cancelReason: cancelReason,
         createdAt: createdAt,
         updatedAt: updatedAt,
         gradeEntryStartAt: gradeEntryStartAt,
         gradeEntryEndAt: gradeEntryEndAt,
         gradeExtensionRequestedAt: gradeExtensionRequestedAt,
         gradeExtensionActivatedAt: gradeExtensionActivatedAt,
         gradeExtensionEndAt: gradeExtensionEndAt,
         gradeReopenStartAt: gradeReopenStartAt,
         gradeReopenEndAt: gradeReopenEndAt,
       );

  /// Returns a shallow copy of this [CourseSection]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CourseSection copyWith({
    Object? id = _Undefined,
    int? courseId,
    int? termId,
    int? teachingPhase,
    int? lecturerId,
    String? sectionCode,
    int? capacity,
    Object? minimumEnrollment = _Undefined,
    int? reservedSeats,
    String? deliveryMode,
    String? status,
    Object? cancelReason = _Undefined,
    DateTime? createdAt,
    Object? updatedAt = _Undefined,
    Object? gradeEntryStartAt = _Undefined,
    Object? gradeEntryEndAt = _Undefined,
    Object? gradeExtensionRequestedAt = _Undefined,
    Object? gradeExtensionActivatedAt = _Undefined,
    Object? gradeExtensionEndAt = _Undefined,
    Object? gradeReopenStartAt = _Undefined,
    Object? gradeReopenEndAt = _Undefined,
  }) {
    return CourseSection(
      id: id is int? ? id : this.id,
      courseId: courseId ?? this.courseId,
      termId: termId ?? this.termId,
      teachingPhase: teachingPhase ?? this.teachingPhase,
      lecturerId: lecturerId ?? this.lecturerId,
      sectionCode: sectionCode ?? this.sectionCode,
      capacity: capacity ?? this.capacity,
      minimumEnrollment: minimumEnrollment is int?
          ? minimumEnrollment
          : this.minimumEnrollment,
      reservedSeats: reservedSeats ?? this.reservedSeats,
      deliveryMode: deliveryMode ?? this.deliveryMode,
      status: status ?? this.status,
      cancelReason: cancelReason is String? ? cancelReason : this.cancelReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt is DateTime? ? updatedAt : this.updatedAt,
      gradeEntryStartAt: gradeEntryStartAt is DateTime?
          ? gradeEntryStartAt
          : this.gradeEntryStartAt,
      gradeEntryEndAt: gradeEntryEndAt is DateTime?
          ? gradeEntryEndAt
          : this.gradeEntryEndAt,
      gradeExtensionRequestedAt: gradeExtensionRequestedAt is DateTime?
          ? gradeExtensionRequestedAt
          : this.gradeExtensionRequestedAt,
      gradeExtensionActivatedAt: gradeExtensionActivatedAt is DateTime?
          ? gradeExtensionActivatedAt
          : this.gradeExtensionActivatedAt,
      gradeExtensionEndAt: gradeExtensionEndAt is DateTime?
          ? gradeExtensionEndAt
          : this.gradeExtensionEndAt,
      gradeReopenStartAt: gradeReopenStartAt is DateTime?
          ? gradeReopenStartAt
          : this.gradeReopenStartAt,
      gradeReopenEndAt: gradeReopenEndAt is DateTime?
          ? gradeReopenEndAt
          : this.gradeReopenEndAt,
    );
  }
}
