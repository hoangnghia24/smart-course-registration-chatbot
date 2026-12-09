import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import '../domain/admin_academic_term.dart';
import '../domain/admin_term_course.dart';
import 'term_management_repository.dart';

class ServerpodTermManagementRepository implements TermManagementRepository {
  ServerpodTermManagementRepository(Client client)
    : this.fromRpc(
        getTerms: client.academicTerm.getTerms,
        getTermDetails: client.academicTerm.getTermDetails,
        createTerm: client.academicTerm.createTerm,
        updateTerm: client.academicTerm.updateTerm,
        getTermCourses: client.academicTerm.getTermCourses,
        searchTermCourseCatalog: client.academicTerm.searchTermCourseCatalog,
      );

  ServerpodTermManagementRepository.fromRpc({
    required Future<List<AcademicTerm>> Function() getTerms,
    required Future<AcademicTerm> Function(int) getTermDetails,
    required Future<AcademicTerm> Function(AcademicTermInput) createTerm,
    required Future<AcademicTerm> Function(AcademicTermInput) updateTerm,
    Future<List<AcademicTermCourseDto>> Function(int)? getTermCourses,
    Future<List<CourseDto>> Function(String, int, int)? searchTermCourseCatalog,
  }) : _getTerms = getTerms,
       _getTermDetails = getTermDetails,
       _createTerm = createTerm,
       _updateTerm = updateTerm,
       _getTermCourses = getTermCourses,
       _searchTermCourseCatalog = searchTermCourseCatalog;

  final Future<List<AcademicTerm>> Function() _getTerms;
  final Future<AcademicTerm> Function(int) _getTermDetails;
  final Future<AcademicTerm> Function(AcademicTermInput) _createTerm;
  final Future<AcademicTerm> Function(AcademicTermInput) _updateTerm;
  final Future<List<AcademicTermCourseDto>> Function(int)? _getTermCourses;
  final Future<List<CourseDto>> Function(String, int, int)?
  _searchTermCourseCatalog;

  static AdminAcademicTerm mapFromRpc(AcademicTerm term) => AdminAcademicTerm(
    id: term.id,
    academicYear: term.academicYear,
    termName: term.termName,
    status: term.status,
    maxCreditsPerTerm: term.maxCreditsPerTerm,
    startAt: term.startAt,
    endAt: term.endAt,
    phase1StartAt: term.phase1StartAt,
    phase1EndAt: term.phase1EndAt,
    phase2StartAt: term.phase2StartAt,
    phase2EndAt: term.phase2EndAt,
    registrationStartAt: term.registrationStartAt,
    registrationEndAt: term.registrationEndAt,
    adjustmentStartAt: term.adjustmentStartAt,
    adjustmentEndAt: term.adjustmentEndAt,
  );

  static AcademicTermInput toInput(AdminAcademicTerm term, {required bool create}) {
    if (!create && (term.id == null || term.id! <= 0)) {
      throw ArgumentError.value(term.id, 'termId', 'Cập nhật cần ID hợp lệ');
    }
    if (term.phase1StartAt == null || term.phase1EndAt == null ||
        term.phase2StartAt == null || term.phase2EndAt == null ||
        term.registrationStartAt == null || term.registrationEndAt == null ||
        term.adjustmentStartAt == null || term.adjustmentEndAt == null) {
      throw ArgumentError('Học kỳ cần đủ hai đợt giảng dạy và mốc đăng ký, điều chỉnh.');
    }
    return AcademicTermInput(
      id: create ? null : term.id,
      academicYear: term.academicYear.trim(),
      termName: term.termName.trim(),
      status: term.status,
      maxCreditsPerTerm: term.maxCreditsPerTerm,
      startAt: term.startAt,
      endAt: term.endAt,
      phase1StartAt: term.phase1StartAt!,
      phase1EndAt: term.phase1EndAt!,
      phase2StartAt: term.phase2StartAt!,
      phase2EndAt: term.phase2EndAt!,
      registrationStartAt: term.registrationStartAt!,
      registrationEndAt: term.registrationEndAt!,
      adjustmentStartAt: term.adjustmentStartAt!,
      adjustmentEndAt: term.adjustmentEndAt!,
      courseIds: term.courseIds,
    );
  }

  static AdminTermCourse mapTermCourseFromRpc(AcademicTermCourseDto dto) =>
      AdminTermCourse(
        courseId: dto.courseId,
        code: dto.code,
        name: dto.name,
        credits: dto.credits,
        isActive: dto.isActive,
        hasSections: dto.hasSections,
      );

  static AdminTermCourse mapCatalogCourseFromRpc(CourseDto dto) =>
      AdminTermCourse(
        courseId: dto.id ?? 0,
        code: dto.code,
        name: dto.name,
        credits: dto.credits,
        isActive: dto.isActive,
        hasSections: false,
      );

  @override
  Future<List<AdminAcademicTerm>> getTerms() async => (await _getTerms())
      .map(mapFromRpc)
      .toList(growable: false);

  @override
  Future<AdminAcademicTerm> getTermDetails(int termId) async {
    if (termId <= 0) throw ArgumentError.value(termId, 'termId');
    return mapFromRpc(await _getTermDetails(termId));
  }

  @override
  Future<AdminAcademicTerm> createTerm(AdminAcademicTerm term) async =>
      mapFromRpc(await _createTerm(toInput(term, create: true)));

  @override
  Future<AdminAcademicTerm> updateTerm(AdminAcademicTerm term) async {
    if (term.id == null || term.id! <= 0) {
      throw ArgumentError.value(term.id, 'termId');
    }
    return mapFromRpc(await _updateTerm(toInput(term, create: false)));
  }

  @override
  Future<List<AdminTermCourse>> getTermCourses(int termId) async {
    if (termId <= 0) throw ArgumentError.value(termId, 'termId');
    final rpc = _getTermCourses;
    if (rpc == null) return const [];
    return (await rpc(termId))
        .map(mapTermCourseFromRpc)
        .toList(growable: false);
  }

  @override
  Future<List<AdminTermCourse>> searchTermCourseCatalog({
    String query = '',
    int page = 1,
    int pageSize = 20,
  }) async {
    if (page < 1) throw ArgumentError.value(page, 'page');
    if (pageSize < 1 || pageSize > 50) {
      throw ArgumentError.value(pageSize, 'pageSize');
    }
    final rpc = _searchTermCourseCatalog;
    if (rpc == null) return const [];
    return (await rpc(query, page, pageSize))
        .where((dto) => dto.id != null)
        .map(mapCatalogCourseFromRpc)
        .toList(growable: false);
  }
}
