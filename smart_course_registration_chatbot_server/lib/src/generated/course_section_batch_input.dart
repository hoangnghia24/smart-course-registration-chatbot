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
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i2;

/// Tao nhieu lop hoc phan cung mon/hoc ky/dot trong mot lan (trang thai DRAFT,
/// chua co lich). Sau do Admin sua tung lop bang updateSection de them lich,
/// doi giang vien, suc chua... roi mo lop.
abstract class CourseSectionBatchInput
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  CourseSectionBatchInput._({
    required this.termId,
    required this.courseId,
    required this.teachingPhase,
    required this.count,
    required this.lecturerIds,
    required this.capacity,
    required this.minimumEnrollment,
    int? reservedSeats,
    this.sectionCodePrefix,
    this.deliveryMode,
  }) : reservedSeats = reservedSeats ?? 0;

  factory CourseSectionBatchInput({
    required int termId,
    required int courseId,
    required int teachingPhase,
    required int count,
    required List<int> lecturerIds,
    required int capacity,
    required int minimumEnrollment,
    int? reservedSeats,
    String? sectionCodePrefix,
    String? deliveryMode,
  }) = _CourseSectionBatchInputImpl;

  factory CourseSectionBatchInput.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return CourseSectionBatchInput(
      termId: jsonSerialization['termId'] as int,
      courseId: jsonSerialization['courseId'] as int,
      teachingPhase: jsonSerialization['teachingPhase'] as int,
      count: jsonSerialization['count'] as int,
      lecturerIds: _i2.Protocol().deserialize<List<int>>(
        jsonSerialization['lecturerIds'],
      ),
      capacity: jsonSerialization['capacity'] as int,
      minimumEnrollment: jsonSerialization['minimumEnrollment'] as int,
      reservedSeats: jsonSerialization['reservedSeats'] as int?,
      sectionCodePrefix: jsonSerialization['sectionCodePrefix'] as String?,
      deliveryMode: jsonSerialization['deliveryMode'] as String?,
    );
  }

  int termId;

  int courseId;

  /// Dot hoc: 1 hoac 2
  int teachingPhase;

  /// So lop can tao, tu 1 den 50
  int count;

  /// Giang vien phan cong xoay vong theo thu tu: lop 1 -> lecturerIds[0],
  /// lop 2 -> lecturerIds[1], ... Mot phan tu = moi lop cung giang vien.
  /// De rong: server tu chon giang vien dung bo mon cua mon, it lop nhat
  /// trong hoc ky truoc. Moi giang vien deu phai dung bo mon cua mon.
  List<int> lecturerIds;

  /// Cau hinh si so ap dung cho moi lop
  int capacity;

  int minimumEnrollment;

  int reservedSeats;

  /// Tien to ma lop, mac dinh la ma mon. Ma lop = <tien to>-<so thu tu 2 chu so>,
  /// so thu tu noi tiep ma lon nhat da co trong hoc ky (vd CS101-03, CS101-04).
  String? sectionCodePrefix;

  /// Hinh thuc hoc ap dung cho moi lop: ONSITE (mac dinh) hoac ONLINE.
  /// Lop ONLINE khong can phong khi them lich va mo lop.
  String? deliveryMode;

  /// Returns a shallow copy of this [CourseSectionBatchInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CourseSectionBatchInput copyWith({
    int? termId,
    int? courseId,
    int? teachingPhase,
    int? count,
    List<int>? lecturerIds,
    int? capacity,
    int? minimumEnrollment,
    int? reservedSeats,
    String? sectionCodePrefix,
    String? deliveryMode,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CourseSectionBatchInput',
      'termId': termId,
      'courseId': courseId,
      'teachingPhase': teachingPhase,
      'count': count,
      'lecturerIds': lecturerIds.toJson(),
      'capacity': capacity,
      'minimumEnrollment': minimumEnrollment,
      'reservedSeats': reservedSeats,
      if (sectionCodePrefix != null) 'sectionCodePrefix': sectionCodePrefix,
      if (deliveryMode != null) 'deliveryMode': deliveryMode,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CourseSectionBatchInput',
      'termId': termId,
      'courseId': courseId,
      'teachingPhase': teachingPhase,
      'count': count,
      'lecturerIds': lecturerIds.toJson(),
      'capacity': capacity,
      'minimumEnrollment': minimumEnrollment,
      'reservedSeats': reservedSeats,
      if (sectionCodePrefix != null) 'sectionCodePrefix': sectionCodePrefix,
      if (deliveryMode != null) 'deliveryMode': deliveryMode,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CourseSectionBatchInputImpl extends CourseSectionBatchInput {
  _CourseSectionBatchInputImpl({
    required int termId,
    required int courseId,
    required int teachingPhase,
    required int count,
    required List<int> lecturerIds,
    required int capacity,
    required int minimumEnrollment,
    int? reservedSeats,
    String? sectionCodePrefix,
    String? deliveryMode,
  }) : super._(
         termId: termId,
         courseId: courseId,
         teachingPhase: teachingPhase,
         count: count,
         lecturerIds: lecturerIds,
         capacity: capacity,
         minimumEnrollment: minimumEnrollment,
         reservedSeats: reservedSeats,
         sectionCodePrefix: sectionCodePrefix,
         deliveryMode: deliveryMode,
       );

  /// Returns a shallow copy of this [CourseSectionBatchInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CourseSectionBatchInput copyWith({
    int? termId,
    int? courseId,
    int? teachingPhase,
    int? count,
    List<int>? lecturerIds,
    int? capacity,
    int? minimumEnrollment,
    int? reservedSeats,
    Object? sectionCodePrefix = _Undefined,
    Object? deliveryMode = _Undefined,
  }) {
    return CourseSectionBatchInput(
      termId: termId ?? this.termId,
      courseId: courseId ?? this.courseId,
      teachingPhase: teachingPhase ?? this.teachingPhase,
      count: count ?? this.count,
      lecturerIds: lecturerIds ?? this.lecturerIds.map((e0) => e0).toList(),
      capacity: capacity ?? this.capacity,
      minimumEnrollment: minimumEnrollment ?? this.minimumEnrollment,
      reservedSeats: reservedSeats ?? this.reservedSeats,
      sectionCodePrefix: sectionCodePrefix is String?
          ? sectionCodePrefix
          : this.sectionCodePrefix,
      deliveryMode: deliveryMode is String? ? deliveryMode : this.deliveryMode,
    );
  }
}
