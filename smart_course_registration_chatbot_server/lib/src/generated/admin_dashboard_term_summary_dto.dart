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
import 'section_status_count_dto.dart' as _i2;
import 'occupancy_distribution_dto.dart' as _i3;
import 'registration_window_summary_dto.dart' as _i4;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i5;

abstract class AdminDashboardTermSummaryDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AdminDashboardTermSummaryDto._({
    required this.termId,
    required this.termName,
    required this.totalSectionCount,
    required this.sectionCountsByStatus,
    required this.officialEnrollmentCount,
    required this.totalCapacity,
    this.fillRatePercent,
    required this.occupancyDistribution,
    required this.registrationWindow,
    required this.gradeNotStartedCount,
    required this.gradeInProgressCount,
    required this.gradeCompletedCount,
  });

  factory AdminDashboardTermSummaryDto({
    required int termId,
    required String termName,
    required int totalSectionCount,
    required List<_i2.SectionStatusCountDto> sectionCountsByStatus,
    required int officialEnrollmentCount,
    required int totalCapacity,
    double? fillRatePercent,
    required _i3.OccupancyDistributionDto occupancyDistribution,
    required _i4.RegistrationWindowSummaryDto registrationWindow,
    required int gradeNotStartedCount,
    required int gradeInProgressCount,
    required int gradeCompletedCount,
  }) = _AdminDashboardTermSummaryDtoImpl;

  factory AdminDashboardTermSummaryDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AdminDashboardTermSummaryDto(
      termId: jsonSerialization['termId'] as int,
      termName: jsonSerialization['termName'] as String,
      totalSectionCount: jsonSerialization['totalSectionCount'] as int,
      sectionCountsByStatus: _i5.Protocol()
          .deserialize<List<_i2.SectionStatusCountDto>>(
            jsonSerialization['sectionCountsByStatus'],
          ),
      officialEnrollmentCount:
          jsonSerialization['officialEnrollmentCount'] as int,
      totalCapacity: jsonSerialization['totalCapacity'] as int,
      fillRatePercent: (jsonSerialization['fillRatePercent'] as num?)
          ?.toDouble(),
      occupancyDistribution: _i5.Protocol()
          .deserialize<_i3.OccupancyDistributionDto>(
            jsonSerialization['occupancyDistribution'],
          ),
      registrationWindow: _i5.Protocol()
          .deserialize<_i4.RegistrationWindowSummaryDto>(
            jsonSerialization['registrationWindow'],
          ),
      gradeNotStartedCount: jsonSerialization['gradeNotStartedCount'] as int,
      gradeInProgressCount: jsonSerialization['gradeInProgressCount'] as int,
      gradeCompletedCount: jsonSerialization['gradeCompletedCount'] as int,
    );
  }

  int termId;

  String termName;

  int totalSectionCount;

  List<_i2.SectionStatusCountDto> sectionCountsByStatus;

  int officialEnrollmentCount;

  int totalCapacity;

  double? fillRatePercent;

  _i3.OccupancyDistributionDto occupancyDistribution;

  _i4.RegistrationWindowSummaryDto registrationWindow;

  int gradeNotStartedCount;

  int gradeInProgressCount;

  int gradeCompletedCount;

  /// Returns a shallow copy of this [AdminDashboardTermSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AdminDashboardTermSummaryDto copyWith({
    int? termId,
    String? termName,
    int? totalSectionCount,
    List<_i2.SectionStatusCountDto>? sectionCountsByStatus,
    int? officialEnrollmentCount,
    int? totalCapacity,
    double? fillRatePercent,
    _i3.OccupancyDistributionDto? occupancyDistribution,
    _i4.RegistrationWindowSummaryDto? registrationWindow,
    int? gradeNotStartedCount,
    int? gradeInProgressCount,
    int? gradeCompletedCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminDashboardTermSummaryDto',
      'termId': termId,
      'termName': termName,
      'totalSectionCount': totalSectionCount,
      'sectionCountsByStatus': sectionCountsByStatus.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'officialEnrollmentCount': officialEnrollmentCount,
      'totalCapacity': totalCapacity,
      if (fillRatePercent != null) 'fillRatePercent': fillRatePercent,
      'occupancyDistribution': occupancyDistribution.toJson(),
      'registrationWindow': registrationWindow.toJson(),
      'gradeNotStartedCount': gradeNotStartedCount,
      'gradeInProgressCount': gradeInProgressCount,
      'gradeCompletedCount': gradeCompletedCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdminDashboardTermSummaryDto',
      'termId': termId,
      'termName': termName,
      'totalSectionCount': totalSectionCount,
      'sectionCountsByStatus': sectionCountsByStatus.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'officialEnrollmentCount': officialEnrollmentCount,
      'totalCapacity': totalCapacity,
      if (fillRatePercent != null) 'fillRatePercent': fillRatePercent,
      'occupancyDistribution': occupancyDistribution.toJsonForProtocol(),
      'registrationWindow': registrationWindow.toJsonForProtocol(),
      'gradeNotStartedCount': gradeNotStartedCount,
      'gradeInProgressCount': gradeInProgressCount,
      'gradeCompletedCount': gradeCompletedCount,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AdminDashboardTermSummaryDtoImpl extends AdminDashboardTermSummaryDto {
  _AdminDashboardTermSummaryDtoImpl({
    required int termId,
    required String termName,
    required int totalSectionCount,
    required List<_i2.SectionStatusCountDto> sectionCountsByStatus,
    required int officialEnrollmentCount,
    required int totalCapacity,
    double? fillRatePercent,
    required _i3.OccupancyDistributionDto occupancyDistribution,
    required _i4.RegistrationWindowSummaryDto registrationWindow,
    required int gradeNotStartedCount,
    required int gradeInProgressCount,
    required int gradeCompletedCount,
  }) : super._(
         termId: termId,
         termName: termName,
         totalSectionCount: totalSectionCount,
         sectionCountsByStatus: sectionCountsByStatus,
         officialEnrollmentCount: officialEnrollmentCount,
         totalCapacity: totalCapacity,
         fillRatePercent: fillRatePercent,
         occupancyDistribution: occupancyDistribution,
         registrationWindow: registrationWindow,
         gradeNotStartedCount: gradeNotStartedCount,
         gradeInProgressCount: gradeInProgressCount,
         gradeCompletedCount: gradeCompletedCount,
       );

  /// Returns a shallow copy of this [AdminDashboardTermSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AdminDashboardTermSummaryDto copyWith({
    int? termId,
    String? termName,
    int? totalSectionCount,
    List<_i2.SectionStatusCountDto>? sectionCountsByStatus,
    int? officialEnrollmentCount,
    int? totalCapacity,
    Object? fillRatePercent = _Undefined,
    _i3.OccupancyDistributionDto? occupancyDistribution,
    _i4.RegistrationWindowSummaryDto? registrationWindow,
    int? gradeNotStartedCount,
    int? gradeInProgressCount,
    int? gradeCompletedCount,
  }) {
    return AdminDashboardTermSummaryDto(
      termId: termId ?? this.termId,
      termName: termName ?? this.termName,
      totalSectionCount: totalSectionCount ?? this.totalSectionCount,
      sectionCountsByStatus:
          sectionCountsByStatus ??
          this.sectionCountsByStatus.map((e0) => e0.copyWith()).toList(),
      officialEnrollmentCount:
          officialEnrollmentCount ?? this.officialEnrollmentCount,
      totalCapacity: totalCapacity ?? this.totalCapacity,
      fillRatePercent: fillRatePercent is double?
          ? fillRatePercent
          : this.fillRatePercent,
      occupancyDistribution:
          occupancyDistribution ?? this.occupancyDistribution.copyWith(),
      registrationWindow:
          registrationWindow ?? this.registrationWindow.copyWith(),
      gradeNotStartedCount: gradeNotStartedCount ?? this.gradeNotStartedCount,
      gradeInProgressCount: gradeInProgressCount ?? this.gradeInProgressCount,
      gradeCompletedCount: gradeCompletedCount ?? this.gradeCompletedCount,
    );
  }
}
