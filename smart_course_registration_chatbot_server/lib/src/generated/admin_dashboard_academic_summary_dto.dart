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

abstract class AdminDashboardAcademicSummaryDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AdminDashboardAcademicSummaryDto._({
    required this.courseCount,
    required this.curriculumCount,
  });

  factory AdminDashboardAcademicSummaryDto({
    required int courseCount,
    required int curriculumCount,
  }) = _AdminDashboardAcademicSummaryDtoImpl;

  factory AdminDashboardAcademicSummaryDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AdminDashboardAcademicSummaryDto(
      courseCount: jsonSerialization['courseCount'] as int,
      curriculumCount: jsonSerialization['curriculumCount'] as int,
    );
  }

  int courseCount;

  int curriculumCount;

  /// Returns a shallow copy of this [AdminDashboardAcademicSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AdminDashboardAcademicSummaryDto copyWith({
    int? courseCount,
    int? curriculumCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminDashboardAcademicSummaryDto',
      'courseCount': courseCount,
      'curriculumCount': curriculumCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdminDashboardAcademicSummaryDto',
      'courseCount': courseCount,
      'curriculumCount': curriculumCount,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _AdminDashboardAcademicSummaryDtoImpl
    extends AdminDashboardAcademicSummaryDto {
  _AdminDashboardAcademicSummaryDtoImpl({
    required int courseCount,
    required int curriculumCount,
  }) : super._(
         courseCount: courseCount,
         curriculumCount: curriculumCount,
       );

  /// Returns a shallow copy of this [AdminDashboardAcademicSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AdminDashboardAcademicSummaryDto copyWith({
    int? courseCount,
    int? curriculumCount,
  }) {
    return AdminDashboardAcademicSummaryDto(
      courseCount: courseCount ?? this.courseCount,
      curriculumCount: curriculumCount ?? this.curriculumCount,
    );
  }
}
