import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import '../domain/admin_academic_term.dart';
import '../domain/admin_term_course.dart';
import 'term_management_repository.dart';

class ServerpodTermManagementRepository
    implements TermManagementRepository, TermOfferingSuggestionRepository {
  ServerpodTermManagementRepository(Client client)
    : this.fromRpc(
        getTerms: client.academicTerm.getTerms,
        getTermDetails: client.academicTerm.getTermDetails,
        createTerm: client.academicTerm.createTerm,
        updateTerm: client.academicTerm.updateTerm,
        getTermCourses: client.academicTerm.getTermCourses,
        saveTermCourses: client.academicTerm.saveTermCourses,
        suggestTermOffering: client.academicTerm.suggestTermOffering,
        getCoursesPage: client.course.getCoursesPage,
        searchCourses: client.course.searchCourses,
      );

  ServerpodTermManagementRepository.fromRpc({
    required Future<List<AcademicTerm>> Function() getTerms,
    required Future<AcademicTerm> Function(int) getTermDetails,
    required Future<AcademicTerm> Function(AcademicTermInput) createTerm,
    required Future<AcademicTerm> Function(AcademicTermInput) updateTerm,
    Future<List<AcademicTermCourseDto>> Function(int)? getTermCourses,
    Future<List<AcademicTermCourseDto>> Function(int, List<int>)?
    saveTermCourses,
    Future<TermOfferingSuggestionDto> Function(int)? suggestTermOffering,
    Future<List<CourseDto>> Function(int, int)? getCoursesPage,
    Future<List<CourseDto>> Function(String, int, int)? searchCourses,
  }) : _getTerms = getTerms,
       _getTermDetails = getTermDetails,
       _createTerm = createTerm,
       _updateTerm = updateTerm,
       _getTermCourses = getTermCourses,
       _saveTermCourses = saveTermCourses,
       _suggestTermOffering = suggestTermOffering,
       _getCoursesPage = getCoursesPage,
       _searchCourses = searchCourses;

  final Future<List<AcademicTerm>> Function() _getTerms;
  final Future<AcademicTerm> Function(int) _getTermDetails;
  final Future<AcademicTerm> Function(AcademicTermInput) _createTerm;
  final Future<AcademicTerm> Function(AcademicTermInput) _updateTerm;
  final Future<List<AcademicTermCourseDto>> Function(int)? _getTermCourses;
  final Future<List<AcademicTermCourseDto>> Function(int, List<int>)?
  _saveTermCourses;
  final Future<TermOfferingSuggestionDto> Function(int)? _suggestTermOffering;
  final Future<List<CourseDto>> Function(int, int)? _getCoursesPage;
  final Future<List<CourseDto>> Function(String, int, int)? _searchCourses;

  @override
  bool get supportsTermCoursePersistence => true;

  @override
  bool get supportsTermOfferingSuggestion => _suggestTermOffering != null;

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
    round1SeniorStartAt: term.round1SeniorStartAt,
    round1JuniorStartAt: term.round1JuniorStartAt,
    round1EndAt: term.round1EndAt,
    round2SeniorStartAt: term.round2SeniorStartAt,
    round2JuniorStartAt: term.round2JuniorStartAt,
    round2EndAt: term.round2EndAt,
    autoAssignmentConfirmedAt: term.autoAssignmentConfirmedAt,
  );

  static AcademicTermInput toInput(
    AdminAcademicTerm term, {
    required bool create,
  }) {
    if (!create && (term.id == null || term.id! <= 0)) {
      throw ArgumentError.value(term.id, 'termId', 'Cập nhật cần ID hợp lệ');
    }
    if (term.phase1StartAt == null ||
        term.phase1EndAt == null ||
        term.phase2StartAt == null ||
        term.phase2EndAt == null ||
        term.round1SeniorStartAt == null ||
        term.round1JuniorStartAt == null ||
        term.round1EndAt == null ||
        term.round2SeniorStartAt == null ||
        term.round2JuniorStartAt == null ||
        term.round2EndAt == null) {
      throw ArgumentError(
        'Học kỳ cần đủ hai đợt giảng dạy và sáu mốc đăng ký.',
      );
    }
    List<int>? normalizedCourseIds;
    if (term.courseIds != null) {
      final ids = term.courseIds!;
      if (ids.any((id) => id <= 0)) {
        throw ArgumentError.value(ids, 'courseIds', 'ID môn học không hợp lệ');
      }
      normalizedCourseIds = ids.toSet().toList(growable: false);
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
      round1SeniorStartAt: term.round1SeniorStartAt!.toUtc(),
      round1JuniorStartAt: term.round1JuniorStartAt!.toUtc(),
      round1EndAt: term.round1EndAt!.toUtc(),
      round2SeniorStartAt: term.round2SeniorStartAt!.toUtc(),
      round2JuniorStartAt: term.round2JuniorStartAt!.toUtc(),
      round2EndAt: term.round2EndAt!.toUtc(),
      courseIds: normalizedCourseIds,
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
        canOpenOnline: dto.canOpenOnline,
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
  Future<List<AdminAcademicTerm>> getTerms() async =>
      (await _getTerms()).map(mapFromRpc).toList(growable: false);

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
    return (await rpc(
      termId,
    )).map(mapTermCourseFromRpc).toList(growable: false);
  }

  @override
  Future<List<AdminTermCourse>> saveTermCourses(
    int termId,
    List<int> courseIds,
  ) async {
    if (termId <= 0) throw ArgumentError.value(termId, 'termId');
    if (courseIds.any((id) => id <= 0)) {
      throw ArgumentError.value(courseIds, 'courseIds');
    }
    final rpc = _saveTermCourses;
    if (rpc == null) {
      throw UnsupportedError('saveTermCourses RPC chưa được cấu hình.');
    }
    final uniqueIds = courseIds.toSet().toList(growable: false);
    return (await rpc(
      termId,
      uniqueIds,
    )).map(mapTermCourseFromRpc).toList(growable: false);
  }

  @override
  Future<TermOfferingSuggestionDto> suggestTermOffering(int termId) {
    if (termId <= 0) throw ArgumentError.value(termId, 'termId');
    final rpc = _suggestTermOffering;
    if (rpc == null) {
      throw UnsupportedError('suggestTermOffering RPC chưa được cấu hình.');
    }
    return rpc(termId);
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
    final keyword = query.trim();
    final List<CourseDto> raw;
    if (keyword.isEmpty) {
      final rpc = _getCoursesPage;
      if (rpc == null) return const [];
      raw = await rpc(page, pageSize);
    } else {
      final rpc = _searchCourses;
      if (rpc == null) return const [];
      raw = await rpc(keyword, page, pageSize);
    }
    return raw
        .where((dto) => dto.id != null && dto.isActive)
        .map(mapCatalogCourseFromRpc)
        .toList(growable: false);
  }
}
