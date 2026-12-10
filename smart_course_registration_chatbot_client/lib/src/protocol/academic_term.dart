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
    this.registrationStartAt,
    this.registrationEndAt,
    this.adjustmentStartAt,
    this.adjustmentEndAt,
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
    DateTime? registrationStartAt,
    DateTime? registrationEndAt,
    DateTime? adjustmentStartAt,
    DateTime? adjustmentEndAt,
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
      registrationStartAt: jsonSerialization['registrationStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['registrationStartAt'],
            ),
      registrationEndAt: jsonSerialization['registrationEndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['registrationEndAt'],
            ),
      adjustmentStartAt: jsonSerialization['adjustmentStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['adjustmentStartAt'],
            ),
      adjustmentEndAt: jsonSerialization['adjustmentEndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['adjustmentEndAt'],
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

  DateTime? registrationStartAt;

  DateTime? registrationEndAt;

  DateTime? adjustmentStartAt;

  DateTime? adjustmentEndAt;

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
    DateTime? registrationStartAt,
    DateTime? registrationEndAt,
    DateTime? adjustmentStartAt,
    DateTime? adjustmentEndAt,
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
      if (registrationStartAt != null)
        'registrationStartAt': registrationStartAt?.toJson(),
      if (registrationEndAt != null)
        'registrationEndAt': registrationEndAt?.toJson(),
      if (adjustmentStartAt != null)
        'adjustmentStartAt': adjustmentStartAt?.toJson(),
      if (adjustmentEndAt != null) 'adjustmentEndAt': adjustmentEndAt?.toJson(),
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
    DateTime? registrationStartAt,
    DateTime? registrationEndAt,
    DateTime? adjustmentStartAt,
    DateTime? adjustmentEndAt,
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
         registrationStartAt: registrationStartAt,
         registrationEndAt: registrationEndAt,
         adjustmentStartAt: adjustmentStartAt,
         adjustmentEndAt: adjustmentEndAt,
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
    Object? registrationStartAt = _Undefined,
    Object? registrationEndAt = _Undefined,
    Object? adjustmentStartAt = _Undefined,
    Object? adjustmentEndAt = _Undefined,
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
      registrationStartAt: registrationStartAt is DateTime?
          ? registrationStartAt
          : this.registrationStartAt,
      registrationEndAt: registrationEndAt is DateTime?
          ? registrationEndAt
          : this.registrationEndAt,
      adjustmentStartAt: adjustmentStartAt is DateTime?
          ? adjustmentStartAt
          : this.adjustmentStartAt,
      adjustmentEndAt: adjustmentEndAt is DateTime?
          ? adjustmentEndAt
          : this.adjustmentEndAt,
    );
  }
}
