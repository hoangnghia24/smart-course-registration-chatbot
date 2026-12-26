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
import 'academic_term.dart' as _i2;
import 'student_term_result_dto.dart' as _i3;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i4;

abstract class StudentTermAnalyticsDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StudentTermAnalyticsDto._({
    required this.terms,
    this.selectedTermId,
    required this.results,
    this.termGpa,
    this.termGpa4,
    this.termClassification,
    String? termGpaStatus,
    this.academicStatus,
    this.academicStatusLabel,
  }) : termGpaStatus = termGpaStatus ?? 'NO_DATA';

  factory StudentTermAnalyticsDto({
    required List<_i2.AcademicTerm> terms,
    int? selectedTermId,
    required List<_i3.StudentTermResultDto> results,
    double? termGpa,
    double? termGpa4,
    String? termClassification,
    String? termGpaStatus,
    String? academicStatus,
    String? academicStatusLabel,
  }) = _StudentTermAnalyticsDtoImpl;

  factory StudentTermAnalyticsDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return StudentTermAnalyticsDto(
      terms: _i4.Protocol().deserialize<List<_i2.AcademicTerm>>(
        jsonSerialization['terms'],
      ),
      selectedTermId: jsonSerialization['selectedTermId'] as int?,
      results: _i4.Protocol().deserialize<List<_i3.StudentTermResultDto>>(
        jsonSerialization['results'],
      ),
      termGpa: (jsonSerialization['termGpa'] as num?)?.toDouble(),
      termGpa4: (jsonSerialization['termGpa4'] as num?)?.toDouble(),
      termClassification: jsonSerialization['termClassification'] as String?,
      termGpaStatus: jsonSerialization['termGpaStatus'] as String?,
      academicStatus: jsonSerialization['academicStatus'] as String?,
      academicStatusLabel: jsonSerialization['academicStatusLabel'] as String?,
    );
  }

  List<_i2.AcademicTerm> terms;

  int? selectedTermId;

  List<_i3.StudentTermResultDto> results;

  /// GPA hoc ky dang chon, thang 10 (trong so tin chi); null khi chua co diem
  /// cong bo. Chi tinh mon tinh vao tot nghiep; hoc ky he gop vao hoc ky chinh.
  double? termGpa;

  /// GPA hoc ky thang 4 (quy doi HCMUTE tung mon), cung tap mon voi termGpa
  double? termGpa4;

  /// Xep loai hoc luc hoc ky theo thang 4; null khi chua co diem cong bo
  String? termClassification;

  /// AVAILABLE: moi ket qua tinh GPA da cong bo
  /// PARTIAL: mot phan da cong bo, GPA tam tinh tren phan da cong bo
  /// PENDING: co ket qua nhung chua cong bo chinh thuc
  /// NO_DATA: hoc ky khong co ket qua tinh GPA
  String termGpaStatus;

  /// Trang thai hoc tap cua sinh vien: STUDYING, SUSPENDED, ...
  String? academicStatus;

  /// Nhan tieng Viet cua academicStatus
  String? academicStatusLabel;

  /// Returns a shallow copy of this [StudentTermAnalyticsDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StudentTermAnalyticsDto copyWith({
    List<_i2.AcademicTerm>? terms,
    int? selectedTermId,
    List<_i3.StudentTermResultDto>? results,
    double? termGpa,
    double? termGpa4,
    String? termClassification,
    String? termGpaStatus,
    String? academicStatus,
    String? academicStatusLabel,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudentTermAnalyticsDto',
      'terms': terms.toJson(valueToJson: (v) => v.toJson()),
      if (selectedTermId != null) 'selectedTermId': selectedTermId,
      'results': results.toJson(valueToJson: (v) => v.toJson()),
      if (termGpa != null) 'termGpa': termGpa,
      if (termGpa4 != null) 'termGpa4': termGpa4,
      if (termClassification != null) 'termClassification': termClassification,
      'termGpaStatus': termGpaStatus,
      if (academicStatus != null) 'academicStatus': academicStatus,
      if (academicStatusLabel != null)
        'academicStatusLabel': academicStatusLabel,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudentTermAnalyticsDto',
      'terms': terms.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (selectedTermId != null) 'selectedTermId': selectedTermId,
      'results': results.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (termGpa != null) 'termGpa': termGpa,
      if (termGpa4 != null) 'termGpa4': termGpa4,
      if (termClassification != null) 'termClassification': termClassification,
      'termGpaStatus': termGpaStatus,
      if (academicStatus != null) 'academicStatus': academicStatus,
      if (academicStatusLabel != null)
        'academicStatusLabel': academicStatusLabel,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StudentTermAnalyticsDtoImpl extends StudentTermAnalyticsDto {
  _StudentTermAnalyticsDtoImpl({
    required List<_i2.AcademicTerm> terms,
    int? selectedTermId,
    required List<_i3.StudentTermResultDto> results,
    double? termGpa,
    double? termGpa4,
    String? termClassification,
    String? termGpaStatus,
    String? academicStatus,
    String? academicStatusLabel,
  }) : super._(
         terms: terms,
         selectedTermId: selectedTermId,
         results: results,
         termGpa: termGpa,
         termGpa4: termGpa4,
         termClassification: termClassification,
         termGpaStatus: termGpaStatus,
         academicStatus: academicStatus,
         academicStatusLabel: academicStatusLabel,
       );

  /// Returns a shallow copy of this [StudentTermAnalyticsDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StudentTermAnalyticsDto copyWith({
    List<_i2.AcademicTerm>? terms,
    Object? selectedTermId = _Undefined,
    List<_i3.StudentTermResultDto>? results,
    Object? termGpa = _Undefined,
    Object? termGpa4 = _Undefined,
    Object? termClassification = _Undefined,
    String? termGpaStatus,
    Object? academicStatus = _Undefined,
    Object? academicStatusLabel = _Undefined,
  }) {
    return StudentTermAnalyticsDto(
      terms: terms ?? this.terms.map((e0) => e0.copyWith()).toList(),
      selectedTermId: selectedTermId is int?
          ? selectedTermId
          : this.selectedTermId,
      results: results ?? this.results.map((e0) => e0.copyWith()).toList(),
      termGpa: termGpa is double? ? termGpa : this.termGpa,
      termGpa4: termGpa4 is double? ? termGpa4 : this.termGpa4,
      termClassification: termClassification is String?
          ? termClassification
          : this.termClassification,
      termGpaStatus: termGpaStatus ?? this.termGpaStatus,
      academicStatus: academicStatus is String?
          ? academicStatus
          : this.academicStatus,
      academicStatusLabel: academicStatusLabel is String?
          ? academicStatusLabel
          : this.academicStatusLabel,
    );
  }
}
