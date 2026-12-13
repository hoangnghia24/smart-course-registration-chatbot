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
import 'admin_dashboard_account_summary_dto.dart' as _i2;
import 'admin_dashboard_academic_summary_dto.dart' as _i3;
import 'admin_dashboard_term_summary_dto.dart' as _i4;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i5;

abstract class AdminDashboardSummaryDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AdminDashboardSummaryDto._({
    required this.generatedAt,
    required this.accounts,
    required this.academic,
    this.termSummary,
  });

  factory AdminDashboardSummaryDto({
    required DateTime generatedAt,
    required _i2.AdminDashboardAccountSummaryDto accounts,
    required _i3.AdminDashboardAcademicSummaryDto academic,
    _i4.AdminDashboardTermSummaryDto? termSummary,
  }) = _AdminDashboardSummaryDtoImpl;

  factory AdminDashboardSummaryDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AdminDashboardSummaryDto(
      generatedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['generatedAt'],
      ),
      accounts: _i5.Protocol().deserialize<_i2.AdminDashboardAccountSummaryDto>(
        jsonSerialization['accounts'],
      ),
      academic: _i5.Protocol()
          .deserialize<_i3.AdminDashboardAcademicSummaryDto>(
            jsonSerialization['academic'],
          ),
      termSummary: jsonSerialization['termSummary'] == null
          ? null
          : _i5.Protocol().deserialize<_i4.AdminDashboardTermSummaryDto>(
              jsonSerialization['termSummary'],
            ),
    );
  }

  DateTime generatedAt;

  _i2.AdminDashboardAccountSummaryDto accounts;

  _i3.AdminDashboardAcademicSummaryDto academic;

  _i4.AdminDashboardTermSummaryDto? termSummary;

  /// Returns a shallow copy of this [AdminDashboardSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AdminDashboardSummaryDto copyWith({
    DateTime? generatedAt,
    _i2.AdminDashboardAccountSummaryDto? accounts,
    _i3.AdminDashboardAcademicSummaryDto? academic,
    _i4.AdminDashboardTermSummaryDto? termSummary,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminDashboardSummaryDto',
      'generatedAt': generatedAt.toJson(),
      'accounts': accounts.toJson(),
      'academic': academic.toJson(),
      if (termSummary != null) 'termSummary': termSummary?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdminDashboardSummaryDto',
      'generatedAt': generatedAt.toJson(),
      'accounts': accounts.toJsonForProtocol(),
      'academic': academic.toJsonForProtocol(),
      if (termSummary != null) 'termSummary': termSummary?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AdminDashboardSummaryDtoImpl extends AdminDashboardSummaryDto {
  _AdminDashboardSummaryDtoImpl({
    required DateTime generatedAt,
    required _i2.AdminDashboardAccountSummaryDto accounts,
    required _i3.AdminDashboardAcademicSummaryDto academic,
    _i4.AdminDashboardTermSummaryDto? termSummary,
  }) : super._(
         generatedAt: generatedAt,
         accounts: accounts,
         academic: academic,
         termSummary: termSummary,
       );

  /// Returns a shallow copy of this [AdminDashboardSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AdminDashboardSummaryDto copyWith({
    DateTime? generatedAt,
    _i2.AdminDashboardAccountSummaryDto? accounts,
    _i3.AdminDashboardAcademicSummaryDto? academic,
    Object? termSummary = _Undefined,
  }) {
    return AdminDashboardSummaryDto(
      generatedAt: generatedAt ?? this.generatedAt,
      accounts: accounts ?? this.accounts.copyWith(),
      academic: academic ?? this.academic.copyWith(),
      termSummary: termSummary is _i4.AdminDashboardTermSummaryDto?
          ? termSummary
          : this.termSummary?.copyWith(),
    );
  }
}
