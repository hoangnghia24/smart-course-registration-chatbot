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

/// Diem trung binh va xep loai cua mot hoc ky chinh. Hoc ky he gop vao hoc ky
/// chinh ngay truoc no trong cung nam hoc.
abstract class AcademicTermSummaryDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AcademicTermSummaryDto._({
    required this.termIds,
    required this.termName,
    this.gpa,
    this.gpa4,
    this.classification,
    required this.status,
    required this.registeredCredits,
    required this.passedCredits,
  });

  factory AcademicTermSummaryDto({
    required List<int> termIds,
    required String termName,
    double? gpa,
    double? gpa4,
    String? classification,
    required String status,
    required int registeredCredits,
    required int passedCredits,
  }) = _AcademicTermSummaryDtoImpl;

  factory AcademicTermSummaryDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AcademicTermSummaryDto(
      termIds: _i2.Protocol().deserialize<List<int>>(
        jsonSerialization['termIds'],
      ),
      termName: jsonSerialization['termName'] as String,
      gpa: (jsonSerialization['gpa'] as num?)?.toDouble(),
      gpa4: (jsonSerialization['gpa4'] as num?)?.toDouble(),
      classification: jsonSerialization['classification'] as String?,
      status: jsonSerialization['status'] as String,
      registeredCredits: jsonSerialization['registeredCredits'] as int,
      passedCredits: jsonSerialization['passedCredits'] as int,
    );
  }

  /// Hoc ky chinh, kem hoc ky he da gop (neu co)
  List<int> termIds;

  /// Vi du: HK1, "HK2 (gồm HK hè)"
  String termName;

  /// Diem trung binh hoc ky thang 10 va thang 4, tinh ca mon chua dat
  double? gpa;

  double? gpa4;

  /// Xep loai hoc luc theo thang 4: Xuất sắc, Giỏi, Khá, Trung bình, Yếu, Kém
  String? classification;

  /// AVAILABLE, PARTIAL (tam tinh), PENDING, NO_DATA
  String status;

  /// Tin chi tinh diem trung binh: da dang ky va da dat
  int registeredCredits;

  int passedCredits;

  /// Returns a shallow copy of this [AcademicTermSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AcademicTermSummaryDto copyWith({
    List<int>? termIds,
    String? termName,
    double? gpa,
    double? gpa4,
    String? classification,
    String? status,
    int? registeredCredits,
    int? passedCredits,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AcademicTermSummaryDto',
      'termIds': termIds.toJson(),
      'termName': termName,
      if (gpa != null) 'gpa': gpa,
      if (gpa4 != null) 'gpa4': gpa4,
      if (classification != null) 'classification': classification,
      'status': status,
      'registeredCredits': registeredCredits,
      'passedCredits': passedCredits,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AcademicTermSummaryDto',
      'termIds': termIds.toJson(),
      'termName': termName,
      if (gpa != null) 'gpa': gpa,
      if (gpa4 != null) 'gpa4': gpa4,
      if (classification != null) 'classification': classification,
      'status': status,
      'registeredCredits': registeredCredits,
      'passedCredits': passedCredits,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AcademicTermSummaryDtoImpl extends AcademicTermSummaryDto {
  _AcademicTermSummaryDtoImpl({
    required List<int> termIds,
    required String termName,
    double? gpa,
    double? gpa4,
    String? classification,
    required String status,
    required int registeredCredits,
    required int passedCredits,
  }) : super._(
         termIds: termIds,
         termName: termName,
         gpa: gpa,
         gpa4: gpa4,
         classification: classification,
         status: status,
         registeredCredits: registeredCredits,
         passedCredits: passedCredits,
       );

  /// Returns a shallow copy of this [AcademicTermSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AcademicTermSummaryDto copyWith({
    List<int>? termIds,
    String? termName,
    Object? gpa = _Undefined,
    Object? gpa4 = _Undefined,
    Object? classification = _Undefined,
    String? status,
    int? registeredCredits,
    int? passedCredits,
  }) {
    return AcademicTermSummaryDto(
      termIds: termIds ?? this.termIds.map((e0) => e0).toList(),
      termName: termName ?? this.termName,
      gpa: gpa is double? ? gpa : this.gpa,
      gpa4: gpa4 is double? ? gpa4 : this.gpa4,
      classification: classification is String?
          ? classification
          : this.classification,
      status: status ?? this.status,
      registeredCredits: registeredCredits ?? this.registeredCredits,
      passedCredits: passedCredits ?? this.passedCredits,
    );
  }
}
