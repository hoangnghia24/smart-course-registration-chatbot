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

abstract class AcademicTermInput
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AcademicTermInput._({
    this.id,
    required this.academicYear,
    required this.termName,
    required this.status,
    double? maxCreditsPerTerm,
    required this.startAt,
    required this.endAt,
    required this.phase1StartAt,
    required this.phase1EndAt,
    required this.phase2StartAt,
    required this.phase2EndAt,
    required this.round1SeniorStartAt,
    required this.round1JuniorStartAt,
    required this.round1EndAt,
    required this.round2SeniorStartAt,
    required this.round2JuniorStartAt,
    required this.round2EndAt,
    this.courseIds,
  }) : maxCreditsPerTerm = maxCreditsPerTerm ?? 28.0;

  factory AcademicTermInput({
    int? id,
    required String academicYear,
    required String termName,
    required String status,
    double? maxCreditsPerTerm,
    required DateTime startAt,
    required DateTime endAt,
    required DateTime phase1StartAt,
    required DateTime phase1EndAt,
    required DateTime phase2StartAt,
    required DateTime phase2EndAt,
    required DateTime round1SeniorStartAt,
    required DateTime round1JuniorStartAt,
    required DateTime round1EndAt,
    required DateTime round2SeniorStartAt,
    required DateTime round2JuniorStartAt,
    required DateTime round2EndAt,
    List<int>? courseIds,
  }) = _AcademicTermInputImpl;

  factory AcademicTermInput.fromJson(Map<String, dynamic> jsonSerialization) {
    return AcademicTermInput(
      id: jsonSerialization['id'] as int?,
      academicYear: jsonSerialization['academicYear'] as String,
      termName: jsonSerialization['termName'] as String,
      status: jsonSerialization['status'] as String,
      maxCreditsPerTerm: (jsonSerialization['maxCreditsPerTerm'] as num?)
          ?.toDouble(),
      startAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['startAt']),
      endAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['endAt']),
      phase1StartAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['phase1StartAt'],
      ),
      phase1EndAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['phase1EndAt'],
      ),
      phase2StartAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['phase2StartAt'],
      ),
      phase2EndAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['phase2EndAt'],
      ),
      round1SeniorStartAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['round1SeniorStartAt'],
      ),
      round1JuniorStartAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['round1JuniorStartAt'],
      ),
      round1EndAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['round1EndAt'],
      ),
      round2SeniorStartAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['round2SeniorStartAt'],
      ),
      round2JuniorStartAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['round2JuniorStartAt'],
      ),
      round2EndAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['round2EndAt'],
      ),
      courseIds: jsonSerialization['courseIds'] == null
          ? null
          : _i2.Protocol().deserialize<List<int>>(
              jsonSerialization['courseIds'],
            ),
    );
  }

  int? id;

  String academicYear;

  String termName;

  String status;

  double maxCreditsPerTerm;

  DateTime startAt;

  DateTime endAt;

  DateTime phase1StartAt;

  DateTime phase1EndAt;

  DateTime phase2StartAt;

  DateTime phase2EndAt;

  DateTime round1SeniorStartAt;

  DateTime round1JuniorStartAt;

  DateTime round1EndAt;

  DateTime round2SeniorStartAt;

  DateTime round2JuniorStartAt;

  DateTime round2EndAt;

  /// F10: null = giu nguyen danh sach mon (client cu); [] = bo chon tat ca.
  List<int>? courseIds;

  /// Returns a shallow copy of this [AcademicTermInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AcademicTermInput copyWith({
    int? id,
    String? academicYear,
    String? termName,
    String? status,
    double? maxCreditsPerTerm,
    DateTime? startAt,
    DateTime? endAt,
    DateTime? phase1StartAt,
    DateTime? phase1EndAt,
    DateTime? phase2StartAt,
    DateTime? phase2EndAt,
    DateTime? round1SeniorStartAt,
    DateTime? round1JuniorStartAt,
    DateTime? round1EndAt,
    DateTime? round2SeniorStartAt,
    DateTime? round2JuniorStartAt,
    DateTime? round2EndAt,
    List<int>? courseIds,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AcademicTermInput',
      if (id != null) 'id': id,
      'academicYear': academicYear,
      'termName': termName,
      'status': status,
      'maxCreditsPerTerm': maxCreditsPerTerm,
      'startAt': startAt.toJson(),
      'endAt': endAt.toJson(),
      'phase1StartAt': phase1StartAt.toJson(),
      'phase1EndAt': phase1EndAt.toJson(),
      'phase2StartAt': phase2StartAt.toJson(),
      'phase2EndAt': phase2EndAt.toJson(),
      'round1SeniorStartAt': round1SeniorStartAt.toJson(),
      'round1JuniorStartAt': round1JuniorStartAt.toJson(),
      'round1EndAt': round1EndAt.toJson(),
      'round2SeniorStartAt': round2SeniorStartAt.toJson(),
      'round2JuniorStartAt': round2JuniorStartAt.toJson(),
      'round2EndAt': round2EndAt.toJson(),
      if (courseIds != null) 'courseIds': courseIds?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AcademicTermInput',
      if (id != null) 'id': id,
      'academicYear': academicYear,
      'termName': termName,
      'status': status,
      'maxCreditsPerTerm': maxCreditsPerTerm,
      'startAt': startAt.toJson(),
      'endAt': endAt.toJson(),
      'phase1StartAt': phase1StartAt.toJson(),
      'phase1EndAt': phase1EndAt.toJson(),
      'phase2StartAt': phase2StartAt.toJson(),
      'phase2EndAt': phase2EndAt.toJson(),
      'round1SeniorStartAt': round1SeniorStartAt.toJson(),
      'round1JuniorStartAt': round1JuniorStartAt.toJson(),
      'round1EndAt': round1EndAt.toJson(),
      'round2SeniorStartAt': round2SeniorStartAt.toJson(),
      'round2JuniorStartAt': round2JuniorStartAt.toJson(),
      'round2EndAt': round2EndAt.toJson(),
      if (courseIds != null) 'courseIds': courseIds?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AcademicTermInputImpl extends AcademicTermInput {
  _AcademicTermInputImpl({
    int? id,
    required String academicYear,
    required String termName,
    required String status,
    double? maxCreditsPerTerm,
    required DateTime startAt,
    required DateTime endAt,
    required DateTime phase1StartAt,
    required DateTime phase1EndAt,
    required DateTime phase2StartAt,
    required DateTime phase2EndAt,
    required DateTime round1SeniorStartAt,
    required DateTime round1JuniorStartAt,
    required DateTime round1EndAt,
    required DateTime round2SeniorStartAt,
    required DateTime round2JuniorStartAt,
    required DateTime round2EndAt,
    List<int>? courseIds,
  }) : super._(
         id: id,
         academicYear: academicYear,
         termName: termName,
         status: status,
         maxCreditsPerTerm: maxCreditsPerTerm,
         startAt: startAt,
         endAt: endAt,
         phase1StartAt: phase1StartAt,
         phase1EndAt: phase1EndAt,
         phase2StartAt: phase2StartAt,
         phase2EndAt: phase2EndAt,
         round1SeniorStartAt: round1SeniorStartAt,
         round1JuniorStartAt: round1JuniorStartAt,
         round1EndAt: round1EndAt,
         round2SeniorStartAt: round2SeniorStartAt,
         round2JuniorStartAt: round2JuniorStartAt,
         round2EndAt: round2EndAt,
         courseIds: courseIds,
       );

  /// Returns a shallow copy of this [AcademicTermInput]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AcademicTermInput copyWith({
    Object? id = _Undefined,
    String? academicYear,
    String? termName,
    String? status,
    double? maxCreditsPerTerm,
    DateTime? startAt,
    DateTime? endAt,
    DateTime? phase1StartAt,
    DateTime? phase1EndAt,
    DateTime? phase2StartAt,
    DateTime? phase2EndAt,
    DateTime? round1SeniorStartAt,
    DateTime? round1JuniorStartAt,
    DateTime? round1EndAt,
    DateTime? round2SeniorStartAt,
    DateTime? round2JuniorStartAt,
    DateTime? round2EndAt,
    Object? courseIds = _Undefined,
  }) {
    return AcademicTermInput(
      id: id is int? ? id : this.id,
      academicYear: academicYear ?? this.academicYear,
      termName: termName ?? this.termName,
      status: status ?? this.status,
      maxCreditsPerTerm: maxCreditsPerTerm ?? this.maxCreditsPerTerm,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      phase1StartAt: phase1StartAt ?? this.phase1StartAt,
      phase1EndAt: phase1EndAt ?? this.phase1EndAt,
      phase2StartAt: phase2StartAt ?? this.phase2StartAt,
      phase2EndAt: phase2EndAt ?? this.phase2EndAt,
      round1SeniorStartAt: round1SeniorStartAt ?? this.round1SeniorStartAt,
      round1JuniorStartAt: round1JuniorStartAt ?? this.round1JuniorStartAt,
      round1EndAt: round1EndAt ?? this.round1EndAt,
      round2SeniorStartAt: round2SeniorStartAt ?? this.round2SeniorStartAt,
      round2JuniorStartAt: round2JuniorStartAt ?? this.round2JuniorStartAt,
      round2EndAt: round2EndAt ?? this.round2EndAt,
      courseIds: courseIds is List<int>?
          ? courseIds
          : this.courseIds?.map((e0) => e0).toList(),
    );
  }
}
