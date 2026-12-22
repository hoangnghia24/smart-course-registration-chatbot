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

abstract class AcademicTerm implements _i1.SerializableModel {
  AcademicTerm._({
    this.id,
    required this.academicYear,
    required this.termName,
    required this.status,
    required this.maxCreditsPerTerm,
    required this.startAt,
    required this.endAt,
    this.phase1StartAt,
    this.phase1EndAt,
    this.phase2StartAt,
    this.phase2EndAt,
    this.round1SeniorStartAt,
    this.round1JuniorStartAt,
    this.round1EndAt,
    this.round2SeniorStartAt,
    this.round2JuniorStartAt,
    this.round2EndAt,
    this.autoAssignmentConfirmedAt,
  });

  factory AcademicTerm({
    int? id,
    required String academicYear,
    required String termName,
    required String status,
    required double maxCreditsPerTerm,
    required DateTime startAt,
    required DateTime endAt,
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
    DateTime? autoAssignmentConfirmedAt,
  }) = _AcademicTermImpl;

  factory AcademicTerm.fromJson(Map<String, dynamic> jsonSerialization) {
    return AcademicTerm(
      id: jsonSerialization['id'] as int?,
      academicYear: jsonSerialization['academicYear'] as String,
      termName: jsonSerialization['termName'] as String,
      status: jsonSerialization['status'] as String,
      maxCreditsPerTerm: (jsonSerialization['maxCreditsPerTerm'] as num)
          .toDouble(),
      startAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['startAt']),
      endAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['endAt']),
      phase1StartAt: jsonSerialization['phase1StartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['phase1StartAt'],
            ),
      phase1EndAt: jsonSerialization['phase1EndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['phase1EndAt'],
            ),
      phase2StartAt: jsonSerialization['phase2StartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['phase2StartAt'],
            ),
      phase2EndAt: jsonSerialization['phase2EndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['phase2EndAt'],
            ),
      round1SeniorStartAt: jsonSerialization['round1SeniorStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['round1SeniorStartAt'],
            ),
      round1JuniorStartAt: jsonSerialization['round1JuniorStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['round1JuniorStartAt'],
            ),
      round1EndAt: jsonSerialization['round1EndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['round1EndAt'],
            ),
      round2SeniorStartAt: jsonSerialization['round2SeniorStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['round2SeniorStartAt'],
            ),
      round2JuniorStartAt: jsonSerialization['round2JuniorStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['round2JuniorStartAt'],
            ),
      round2EndAt: jsonSerialization['round2EndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['round2EndAt'],
            ),
      autoAssignmentConfirmedAt:
          jsonSerialization['autoAssignmentConfirmedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['autoAssignmentConfirmedAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String academicYear;

  String termName;

  String status;

  double maxCreditsPerTerm;

  /// thời gian bắt đầu và kết thúc học kỳ
  DateTime startAt;

  DateTime endAt;

  DateTime? phase1StartAt;

  DateTime? phase1EndAt;

  DateTime? phase2StartAt;

  DateTime? phase2EndAt;

  DateTime? round1SeniorStartAt;

  DateTime? round1JuniorStartAt;

  DateTime? round1EndAt;

  DateTime? round2SeniorStartAt;

  DateTime? round2JuniorStartAt;

  DateTime? round2EndAt;

  DateTime? autoAssignmentConfirmedAt;

  /// Returns a shallow copy of this [AcademicTerm]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AcademicTerm copyWith({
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
    DateTime? autoAssignmentConfirmedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AcademicTerm',
      if (id != null) 'id': id,
      'academicYear': academicYear,
      'termName': termName,
      'status': status,
      'maxCreditsPerTerm': maxCreditsPerTerm,
      'startAt': startAt.toJson(),
      'endAt': endAt.toJson(),
      if (phase1StartAt != null) 'phase1StartAt': phase1StartAt?.toJson(),
      if (phase1EndAt != null) 'phase1EndAt': phase1EndAt?.toJson(),
      if (phase2StartAt != null) 'phase2StartAt': phase2StartAt?.toJson(),
      if (phase2EndAt != null) 'phase2EndAt': phase2EndAt?.toJson(),
      if (round1SeniorStartAt != null)
        'round1SeniorStartAt': round1SeniorStartAt?.toJson(),
      if (round1JuniorStartAt != null)
        'round1JuniorStartAt': round1JuniorStartAt?.toJson(),
      if (round1EndAt != null) 'round1EndAt': round1EndAt?.toJson(),
      if (round2SeniorStartAt != null)
        'round2SeniorStartAt': round2SeniorStartAt?.toJson(),
      if (round2JuniorStartAt != null)
        'round2JuniorStartAt': round2JuniorStartAt?.toJson(),
      if (round2EndAt != null) 'round2EndAt': round2EndAt?.toJson(),
      if (autoAssignmentConfirmedAt != null)
        'autoAssignmentConfirmedAt': autoAssignmentConfirmedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AcademicTermImpl extends AcademicTerm {
  _AcademicTermImpl({
    int? id,
    required String academicYear,
    required String termName,
    required String status,
    required double maxCreditsPerTerm,
    required DateTime startAt,
    required DateTime endAt,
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
    DateTime? autoAssignmentConfirmedAt,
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
         autoAssignmentConfirmedAt: autoAssignmentConfirmedAt,
       );

  /// Returns a shallow copy of this [AcademicTerm]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AcademicTerm copyWith({
    Object? id = _Undefined,
    String? academicYear,
    String? termName,
    String? status,
    double? maxCreditsPerTerm,
    DateTime? startAt,
    DateTime? endAt,
    Object? phase1StartAt = _Undefined,
    Object? phase1EndAt = _Undefined,
    Object? phase2StartAt = _Undefined,
    Object? phase2EndAt = _Undefined,
    Object? round1SeniorStartAt = _Undefined,
    Object? round1JuniorStartAt = _Undefined,
    Object? round1EndAt = _Undefined,
    Object? round2SeniorStartAt = _Undefined,
    Object? round2JuniorStartAt = _Undefined,
    Object? round2EndAt = _Undefined,
    Object? autoAssignmentConfirmedAt = _Undefined,
  }) {
    return AcademicTerm(
      id: id is int? ? id : this.id,
      academicYear: academicYear ?? this.academicYear,
      termName: termName ?? this.termName,
      status: status ?? this.status,
      maxCreditsPerTerm: maxCreditsPerTerm ?? this.maxCreditsPerTerm,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      phase1StartAt: phase1StartAt is DateTime?
          ? phase1StartAt
          : this.phase1StartAt,
      phase1EndAt: phase1EndAt is DateTime? ? phase1EndAt : this.phase1EndAt,
      phase2StartAt: phase2StartAt is DateTime?
          ? phase2StartAt
          : this.phase2StartAt,
      phase2EndAt: phase2EndAt is DateTime? ? phase2EndAt : this.phase2EndAt,
      round1SeniorStartAt: round1SeniorStartAt is DateTime?
          ? round1SeniorStartAt
          : this.round1SeniorStartAt,
      round1JuniorStartAt: round1JuniorStartAt is DateTime?
          ? round1JuniorStartAt
          : this.round1JuniorStartAt,
      round1EndAt: round1EndAt is DateTime? ? round1EndAt : this.round1EndAt,
      round2SeniorStartAt: round2SeniorStartAt is DateTime?
          ? round2SeniorStartAt
          : this.round2SeniorStartAt,
      round2JuniorStartAt: round2JuniorStartAt is DateTime?
          ? round2JuniorStartAt
          : this.round2JuniorStartAt,
      round2EndAt: round2EndAt is DateTime? ? round2EndAt : this.round2EndAt,
      autoAssignmentConfirmedAt: autoAssignmentConfirmedAt is DateTime?
          ? autoAssignmentConfirmedAt
          : this.autoAssignmentConfirmedAt,
    );
  }
}
