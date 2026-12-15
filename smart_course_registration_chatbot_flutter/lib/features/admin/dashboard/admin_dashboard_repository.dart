import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import 'admin_dashboard_model.dart';

/// `getSummary({termId})` is the agreed Backend aggregate contract. Until its
/// generated endpoint exists, this repository uses only official paginated
/// counts. It never downloads every section, course, or account to count them.
abstract interface class AdminDashboardRepository {
  Future<List<AdminDashboardTerm>> getTerms();
  Future<AdminDashboardSummary> getSummary({int? termId});
}

class ServerpodAdminDashboardRepository implements AdminDashboardRepository {
  ServerpodAdminDashboardRepository(Client client)
    : this.fromRpc(
        getTermsRpc: client.academicTerm.getTerms,
        getSectionsRpc: client.courseSection.getSections,
        getLecturersPageRpc: client.lecturer.getLecturersPage,
      );

  ServerpodAdminDashboardRepository.fromRpc({
    required Future<List<AcademicTerm>> Function() getTermsRpc,
    required Future<CourseSectionPageDto> Function({
      int? termId,
      int? teachingPhase,
      int? courseId,
      int? lecturerId,
      String? status,
      required int page,
      required int pageSize,
    })
    getSectionsRpc,
    required Future<LecturerPageDto> Function(
      String? query,
      int page,
      int pageSize,
    )
    getLecturersPageRpc,
  }) : _getTermsRpc = getTermsRpc,
       _getSectionsRpc = getSectionsRpc,
       _getLecturersPageRpc = getLecturersPageRpc;

  final Future<List<AcademicTerm>> Function() _getTermsRpc;
  final Future<CourseSectionPageDto> Function({
    int? termId,
    int? teachingPhase,
    int? courseId,
    int? lecturerId,
    String? status,
    required int page,
    required int pageSize,
  })
  _getSectionsRpc;
  final Future<LecturerPageDto> Function(String?, int, int)
  _getLecturersPageRpc;

  static const sectionStatuses = [
    'DRAFT',
    'OPEN',
    'IN_PROGRESS',
    'CLOSED',
    'COMPLETED',
    'CANCELLED',
  ];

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
    // The catalog has a genuine totalItems field. Other system counts have no
    // equivalent aggregate RPC in the current Generated Client.
    final lecturers = await _getLecturersPageRpc(null, 1, 1);
    if (termId == null) {
      return AdminDashboardSummary(
        termId: null,
        lecturerCount: lecturers.totalItems,
      );
    }
    final pages = await Future.wait([
      for (final status in sectionStatuses)
        _getSectionsRpc(
          termId: termId,
          status: status,
          page: 1,
          pageSize: 1,
        ),
    ]);
    return AdminDashboardSummary(
      termId: termId,
      lecturerCount: lecturers.totalItems,
      sectionCountsByStatus: {
        for (var index = 0; index < sectionStatuses.length; index++)
          sectionStatuses[index]: pages[index].total,
      },
    );
  }
}
