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

abstract class AdminDashboardAccountSummaryDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AdminDashboardAccountSummaryDto._({
    required this.studentCount,
    required this.lecturerCount,
    required this.adminCount,
  });

  factory AdminDashboardAccountSummaryDto({
    required int studentCount,
    required int lecturerCount,
    required int adminCount,
  }) = _AdminDashboardAccountSummaryDtoImpl;

  factory AdminDashboardAccountSummaryDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AdminDashboardAccountSummaryDto(
      studentCount: jsonSerialization['studentCount'] as int,
      lecturerCount: jsonSerialization['lecturerCount'] as int,
      adminCount: jsonSerialization['adminCount'] as int,
    );
  }

  int studentCount;

  int lecturerCount;

  int adminCount;

  /// Returns a shallow copy of this [AdminDashboardAccountSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AdminDashboardAccountSummaryDto copyWith({
    int? studentCount,
    int? lecturerCount,
    int? adminCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminDashboardAccountSummaryDto',
      'studentCount': studentCount,
      'lecturerCount': lecturerCount,
      'adminCount': adminCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdminDashboardAccountSummaryDto',
      'studentCount': studentCount,
      'lecturerCount': lecturerCount,
      'adminCount': adminCount,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _AdminDashboardAccountSummaryDtoImpl
    extends AdminDashboardAccountSummaryDto {
  _AdminDashboardAccountSummaryDtoImpl({
    required int studentCount,
    required int lecturerCount,
    required int adminCount,
  }) : super._(
         studentCount: studentCount,
         lecturerCount: lecturerCount,
         adminCount: adminCount,
       );

  /// Returns a shallow copy of this [AdminDashboardAccountSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AdminDashboardAccountSummaryDto copyWith({
    int? studentCount,
    int? lecturerCount,
    int? adminCount,
  }) {
    return AdminDashboardAccountSummaryDto(
      studentCount: studentCount ?? this.studentCount,
      lecturerCount: lecturerCount ?? this.lecturerCount,
      adminCount: adminCount ?? this.adminCount,
    );
  }
}
