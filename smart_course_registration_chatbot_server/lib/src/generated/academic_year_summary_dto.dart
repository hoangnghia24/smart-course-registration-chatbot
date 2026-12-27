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
import 'academic_term_summary_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

/// Diem trung binh va xep loai cua mot nam hoc, kem tung hoc ky.
abstract class AcademicYearSummaryDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AcademicYearSummaryDto._({
    required this.academicYear,
    this.gpa,
    this.gpa4,
    this.classification,
    required this.status,
    required this.registeredCredits,
    required this.passedCredits,
    required this.terms,
  });

  factory AcademicYearSummaryDto({
    required String academicYear,
    double? gpa,
    double? gpa4,
    String? classification,
    required String status,
    required int registeredCredits,
    required int passedCredits,
    required List<_i2.AcademicTermSummaryDto> terms,
  }) = _AcademicYearSummaryDtoImpl;

  factory AcademicYearSummaryDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AcademicYearSummaryDto(
      academicYear: jsonSerialization['academicYear'] as String,
      gpa: (jsonSerialization['gpa'] as num?)?.toDouble(),
      gpa4: (jsonSerialization['gpa4'] as num?)?.toDouble(),
      classification: jsonSerialization['classification'] as String?,
      status: jsonSerialization['status'] as String,
      registeredCredits: jsonSerialization['registeredCredits'] as int,
      passedCredits: jsonSerialization['passedCredits'] as int,
      terms: _i3.Protocol().deserialize<List<_i2.AcademicTermSummaryDto>>(
        jsonSerialization['terms'],
      ),
    );
  }

  String academicYear;

  /// Diem trung binh nam hoc thang 10 va thang 4, tinh ca mon chua dat
  double? gpa;

  double? gpa4;

  /// Xep loai hoc luc theo thang 4; null khi chua co diem cong bo
  String? classification;

  /// AVAILABLE, PARTIAL (tam tinh: con mon chua cong bo hoac nam hoc chua
  /// ket thuc), PENDING, NO_DATA
  String status;

  int registeredCredits;

  int passedCredits;

  /// Hoc ky som truoc
  List<_i2.AcademicTermSummaryDto> terms;

  /// Returns a shallow copy of this [AcademicYearSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AcademicYearSummaryDto copyWith({
    String? academicYear,
    double? gpa,
    double? gpa4,
    String? classification,
    String? status,
    int? registeredCredits,
    int? passedCredits,
    List<_i2.AcademicTermSummaryDto>? terms,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AcademicYearSummaryDto',
      'academicYear': academicYear,
      if (gpa != null) 'gpa': gpa,
      if (gpa4 != null) 'gpa4': gpa4,
      if (classification != null) 'classification': classification,
      'status': status,
      'registeredCredits': registeredCredits,
      'passedCredits': passedCredits,
      'terms': terms.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AcademicYearSummaryDto',
      'academicYear': academicYear,
      if (gpa != null) 'gpa': gpa,
      if (gpa4 != null) 'gpa4': gpa4,
      if (classification != null) 'classification': classification,
      'status': status,
      'registeredCredits': registeredCredits,
      'passedCredits': passedCredits,
      'terms': terms.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AcademicYearSummaryDtoImpl extends AcademicYearSummaryDto {
  _AcademicYearSummaryDtoImpl({
    required String academicYear,
    double? gpa,
    double? gpa4,
    String? classification,
    required String status,
    required int registeredCredits,
    required int passedCredits,
    required List<_i2.AcademicTermSummaryDto> terms,
  }) : super._(
         academicYear: academicYear,
         gpa: gpa,
         gpa4: gpa4,
         classification: classification,
         status: status,
         registeredCredits: registeredCredits,
         passedCredits: passedCredits,
         terms: terms,
       );

  /// Returns a shallow copy of this [AcademicYearSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AcademicYearSummaryDto copyWith({
    String? academicYear,
    Object? gpa = _Undefined,
    Object? gpa4 = _Undefined,
    Object? classification = _Undefined,
    String? status,
    int? registeredCredits,
    int? passedCredits,
    List<_i2.AcademicTermSummaryDto>? terms,
  }) {
    return AcademicYearSummaryDto(
      academicYear: academicYear ?? this.academicYear,
      gpa: gpa is double? ? gpa : this.gpa,
      gpa4: gpa4 is double? ? gpa4 : this.gpa4,
      classification: classification is String?
          ? classification
          : this.classification,
      status: status ?? this.status,
      registeredCredits: registeredCredits ?? this.registeredCredits,
      passedCredits: passedCredits ?? this.passedCredits,
      terms: terms ?? this.terms.map((e0) => e0.copyWith()).toList(),
    );
  }
}
