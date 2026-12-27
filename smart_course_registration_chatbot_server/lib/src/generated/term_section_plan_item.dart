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

abstract class TermSectionPlanItem
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TermSectionPlanItem._({
    required this.courseId,
    required this.sectionCount,
    required this.teachingPhase,
    bool? phaseConfirmed,
    required this.sessionPeriods,
    required this.capacity,
    required this.reservedSeats,
    required this.minimumEnrollment,
    int? onlineSectionCount,
    required this.lecturerIds,
  }) : phaseConfirmed = phaseConfirmed ?? false,
       onlineSectionCount = onlineSectionCount ?? 0;

  factory TermSectionPlanItem({
    required int courseId,
    required int sectionCount,
    required int teachingPhase,
    bool? phaseConfirmed,
    required int sessionPeriods,
    required int capacity,
    required int reservedSeats,
    required int minimumEnrollment,
    int? onlineSectionCount,
    required List<int> lecturerIds,
  }) = _TermSectionPlanItemImpl;

  factory TermSectionPlanItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return TermSectionPlanItem(
      courseId: jsonSerialization['courseId'] as int,
      sectionCount: jsonSerialization['sectionCount'] as int,
      teachingPhase: jsonSerialization['teachingPhase'] as int,
      phaseConfirmed: jsonSerialization['phaseConfirmed'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['phaseConfirmed']),
      sessionPeriods: jsonSerialization['sessionPeriods'] as int,
      capacity: jsonSerialization['capacity'] as int,
      reservedSeats: jsonSerialization['reservedSeats'] as int,
      minimumEnrollment: jsonSerialization['minimumEnrollment'] as int,
      onlineSectionCount: jsonSerialization['onlineSectionCount'] as int?,
      lecturerIds: _i2.Protocol().deserialize<List<int>>(
        jsonSerialization['lecturerIds'],
      ),
    );
  }

  int courseId;

  /// So lop can THEM, khong tinh lop da co
  int sectionCount;

  int teachingPhase;

  /// Admin da xu ly viec CTDT ghi dot khac nhau
  bool phaseConfirmed;

  /// So tiet mot buoi: 3 hoac 5
  int sessionPeriods;

  int capacity;

  int reservedSeats;

  int minimumEnrollment;

  /// Trong sectionCount, bao nhieu lop hoc truc tuyen (cac lop cuoi)
  int onlineSectionCount;

  /// Rong = chua chon; Admin phai chon tung lop trong ban nhap
  List<int> lecturerIds;

  /// Returns a shallow copy of this [TermSectionPlanItem]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TermSectionPlanItem copyWith({
    int? courseId,
    int? sectionCount,
    int? teachingPhase,
    bool? phaseConfirmed,
    int? sessionPeriods,
    int? capacity,
    int? reservedSeats,
    int? minimumEnrollment,
    int? onlineSectionCount,
    List<int>? lecturerIds,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TermSectionPlanItem',
      'courseId': courseId,
      'sectionCount': sectionCount,
      'teachingPhase': teachingPhase,
      'phaseConfirmed': phaseConfirmed,
      'sessionPeriods': sessionPeriods,
      'capacity': capacity,
      'reservedSeats': reservedSeats,
      'minimumEnrollment': minimumEnrollment,
      'onlineSectionCount': onlineSectionCount,
      'lecturerIds': lecturerIds.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TermSectionPlanItem',
      'courseId': courseId,
      'sectionCount': sectionCount,
      'teachingPhase': teachingPhase,
      'phaseConfirmed': phaseConfirmed,
      'sessionPeriods': sessionPeriods,
      'capacity': capacity,
      'reservedSeats': reservedSeats,
      'minimumEnrollment': minimumEnrollment,
      'onlineSectionCount': onlineSectionCount,
      'lecturerIds': lecturerIds.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _TermSectionPlanItemImpl extends TermSectionPlanItem {
  _TermSectionPlanItemImpl({
    required int courseId,
    required int sectionCount,
    required int teachingPhase,
    bool? phaseConfirmed,
    required int sessionPeriods,
    required int capacity,
    required int reservedSeats,
    required int minimumEnrollment,
    int? onlineSectionCount,
    required List<int> lecturerIds,
  }) : super._(
         courseId: courseId,
         sectionCount: sectionCount,
         teachingPhase: teachingPhase,
         phaseConfirmed: phaseConfirmed,
         sessionPeriods: sessionPeriods,
         capacity: capacity,
         reservedSeats: reservedSeats,
         minimumEnrollment: minimumEnrollment,
         onlineSectionCount: onlineSectionCount,
         lecturerIds: lecturerIds,
       );

  /// Returns a shallow copy of this [TermSectionPlanItem]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TermSectionPlanItem copyWith({
    int? courseId,
    int? sectionCount,
    int? teachingPhase,
    bool? phaseConfirmed,
    int? sessionPeriods,
    int? capacity,
    int? reservedSeats,
    int? minimumEnrollment,
    int? onlineSectionCount,
    List<int>? lecturerIds,
  }) {
    return TermSectionPlanItem(
      courseId: courseId ?? this.courseId,
      sectionCount: sectionCount ?? this.sectionCount,
      teachingPhase: teachingPhase ?? this.teachingPhase,
      phaseConfirmed: phaseConfirmed ?? this.phaseConfirmed,
      sessionPeriods: sessionPeriods ?? this.sessionPeriods,
      capacity: capacity ?? this.capacity,
      reservedSeats: reservedSeats ?? this.reservedSeats,
      minimumEnrollment: minimumEnrollment ?? this.minimumEnrollment,
      onlineSectionCount: onlineSectionCount ?? this.onlineSectionCount,
      lecturerIds: lecturerIds ?? this.lecturerIds.map((e0) => e0).toList(),
    );
  }
}
