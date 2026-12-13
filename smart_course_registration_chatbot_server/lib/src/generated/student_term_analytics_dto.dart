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
  });

  factory StudentTermAnalyticsDto({
    required List<_i2.AcademicTerm> terms,
    int? selectedTermId,
    required List<_i3.StudentTermResultDto> results,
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
    );
  }

  List<_i2.AcademicTerm> terms;

  int? selectedTermId;

  List<_i3.StudentTermResultDto> results;

  /// Returns a shallow copy of this [StudentTermAnalyticsDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StudentTermAnalyticsDto copyWith({
    List<_i2.AcademicTerm>? terms,
    int? selectedTermId,
    List<_i3.StudentTermResultDto>? results,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudentTermAnalyticsDto',
      'terms': terms.toJson(valueToJson: (v) => v.toJson()),
      if (selectedTermId != null) 'selectedTermId': selectedTermId,
      'results': results.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudentTermAnalyticsDto',
      'terms': terms.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (selectedTermId != null) 'selectedTermId': selectedTermId,
      'results': results.toJson(valueToJson: (v) => v.toJsonForProtocol()),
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
  }) : super._(
         terms: terms,
         selectedTermId: selectedTermId,
         results: results,
       );

  /// Returns a shallow copy of this [StudentTermAnalyticsDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StudentTermAnalyticsDto copyWith({
    List<_i2.AcademicTerm>? terms,
    Object? selectedTermId = _Undefined,
    List<_i3.StudentTermResultDto>? results,
  }) {
    return StudentTermAnalyticsDto(
      terms: terms ?? this.terms.map((e0) => e0.copyWith()).toList(),
      selectedTermId: selectedTermId is int?
          ? selectedTermId
          : this.selectedTermId,
      results: results ?? this.results.map((e0) => e0.copyWith()).toList(),
    );
  }
}
