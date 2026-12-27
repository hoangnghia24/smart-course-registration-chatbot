import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import 'admin_dashboard_model.dart';

/// The term catalog supplies the selector and its six registration timestamps.
/// All dashboard counts and ratios come from the official aggregate RPC.
abstract interface class AdminDashboardRepository {
  Future<List<AdminDashboardTerm>> getTerms();
  Future<AdminDashboardSummary> getSummary({int? termId});
}

class ServerpodAdminDashboardRepository implements AdminDashboardRepository {
  ServerpodAdminDashboardRepository(Client client)
    : _client = client,
      _getTermsRpc = client.academicTerm.getTerms,
      _getSummaryRpc = client.adminDashboard.getSummary;

  ServerpodAdminDashboardRepository.fromRpc({
    required Future<List<AcademicTerm>> Function() getTermsRpc,
    required Future<AdminDashboardSummaryDto> Function({int? termId})
    getSummaryRpc,
  }) : _client = null,
       _getTermsRpc = getTermsRpc,
       _getSummaryRpc = getSummaryRpc;

  final Client? _client;
  final Future<List<AcademicTerm>> Function() _getTermsRpc;
  final Future<AdminDashboardSummaryDto> Function({int? termId}) _getSummaryRpc;

  bool sharesClientWith(ServerpodAdminDashboardRepository other) =>
      _client != null && identical(_client, other._client);

  static AdminDashboardTerm mapTerm(AcademicTerm term) => AdminDashboardTerm(
    id: term.id!,
    academicYear: term.academicYear,
    name: term.termName,
    status: term.status,
    round1SeniorStartAt: term.round1SeniorStartAt,
    round1JuniorStartAt: term.round1JuniorStartAt,
    round1EndAt: term.round1EndAt,
    round2SeniorStartAt: term.round2SeniorStartAt,
    round2JuniorStartAt: term.round2JuniorStartAt,
    round2EndAt: term.round2EndAt,
  );

  @override
  Future<List<AdminDashboardTerm>> getTerms() async => (await _getTermsRpc())
      .where((term) => term.id != null)
      .map(mapTerm)
      .toList(growable: false);

  @override
  Future<AdminDashboardSummary> getSummary({int? termId}) async {
    final dto = await _getSummaryRpc(termId: termId);
    final term = dto.termSummary;
    if ((termId == null && term != null) ||
        (termId != null && (term == null || term.termId != termId))) {
      throw StateError('Admin Dashboard term summary mismatch');
    }
    return AdminDashboardSummary(
      termId: term?.termId,
      studentCount: dto.accounts.studentCount,
      lecturerCount: dto.accounts.lecturerCount,
      courseCount: dto.academic.courseCount,
      curriculumCount: dto.academic.curriculumCount,
      totalSectionCount: term?.totalSectionCount,
      sectionCountsByStatus: term == null
          ? null
          : {
              for (final item in term.sectionCountsByStatus)
                item.statusCode: item.count,
            },
      officialEnrollmentCount: term?.officialEnrollmentCount,
      totalCapacity: term?.totalCapacity,
      fillRatePercent: term?.fillRatePercent,
      occupancyBuckets: term == null
          ? null
          : {
              'Dưới 50%': term.occupancyDistribution.under50,
              '50–79%': term.occupancyDistribution.from50To79,
              '80–99%': term.occupancyDistribution.from80To99,
              'Đủ chỗ': term.occupancyDistribution.atCapacity,
              'Vượt sức chứa': term.occupancyDistribution.overCapacity,
              'Không có sức chứa': term.occupancyDistribution.zeroCapacity,
            },
      registrationStatus: term?.registrationWindow.status,
    );
  }
}
