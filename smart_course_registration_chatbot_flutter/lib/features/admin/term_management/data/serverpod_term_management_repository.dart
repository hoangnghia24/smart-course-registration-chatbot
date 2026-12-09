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
        getCoursesPage: client.course.getCoursesPage,
        searchCourses: client.course.searchCourses,
      );

  ServerpodTermManagementRepository.fromRpc({
    required Future<List<AcademicTerm>> Function() getTerms,
    required Future<AcademicTerm> Function(int) getTermDetails,
    required Future<AcademicTerm> Function(AcademicTermInput) createTerm,
    required Future<AcademicTerm> Function(AcademicTermInput) updateTerm,
    Future<List<CourseDto>> Function(int, int)? getCoursesPage,
    Future<List<CourseDto>> Function(String, int, int)? searchCourses,
  }) : _getTerms = getTerms,
       _getTermDetails = getTermDetails,
       _createTerm = createTerm,
       _updateTerm = updateTerm,
       _getCoursesPage = getCoursesPage,
       _searchCourses = searchCourses;

  final Future<List<AcademicTerm>> Function() _getTerms;
  final Future<AcademicTerm> Function(int) _getTermDetails;
  final Future<AcademicTerm> Function(AcademicTermInput) _createTerm;
  final Future<AcademicTerm> Function(AcademicTermInput) _updateTerm;
  final Future<List<CourseDto>> Function(int, int)? _getCoursesPage;
  final Future<List<CourseDto>> Function(String, int, int)? _searchCourses;

  @override
  bool get supportsTermCoursePersistence => false;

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
    );
  }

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

  /// Backend hiện chưa hỗ trợ API lưu/tải danh sách môn học theo học kỳ.
  @override
  Future<List<AdminTermCourse>> getTermCourses(int termId) async {
    if (termId <= 0) throw ArgumentError.value(termId, 'termId');
    return const [];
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
