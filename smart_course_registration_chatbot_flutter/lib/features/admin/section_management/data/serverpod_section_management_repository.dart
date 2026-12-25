import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../course_management/domain/admin_course.dart';
import '../domain/admin_course_section.dart';
import 'section_management_repository.dart';

class ServerpodSectionManagementRepository
    implements
        SectionManagementRepository,
        LecturerDepartmentRepository,
        TermSectionPlanningRepository {
  ServerpodSectionManagementRepository(Client client)
    : this.fromRpc(
        getSections: client.courseSection.getSections,
        getSectionDetails: client.courseSection.getSectionDetails,
        createSection: client.courseSection.createSection,
        createSectionsBatch: client.courseSection.createSectionsBatch,
        updateSection: client.courseSection.updateSection,
        openSection: client.courseSection.openSection,
        openSections: client.courseSection.openSections,
        closeSection: client.courseSection.closeSection,
        cancelSection: client.courseSection.cancelSection,
        getTerms: client.academicTerm.getTerms,
        getTermCourses: client.academicTerm.getTermCourses,
        getEligibleLecturers: client.department.getEligibleLecturers,
        getLecturersPage: client.lecturer.getLecturersPage,
        getDepartments: client.department.getDepartments,
        setLecturerDepartment: client.department.setLecturerDepartment,
        getCoursesPage: client.course.getCoursesPage,
        searchCourses: client.course.searchCourses,
        getRooms: client.courseSection.getRooms,
        getRegisteredStudents: client.courseSection.getRegisteredStudents,
        previewTermSections: client.courseSection.previewTermSections,
        validateTermSections: client.courseSection.validateTermSections,
        getDraftLecturerOptions: client.courseSection.getDraftLecturerOptions,
        createTermSections: client.courseSection.createTermSections,
      );

  ServerpodSectionManagementRepository.fromRpc({
    required Future<CourseSectionPageDto> Function({
      int? termId,
      int? teachingPhase,
      int? courseId,
      int? lecturerId,
      String? status,
      String? query,
      required int page,
      required int pageSize,
    })
    getSections,
    required Future<CourseSectionDto> Function(int sectionId) getSectionDetails,
    required Future<CourseSectionDto> Function(CourseSectionInput input)
    createSection,
    Future<List<CourseSectionDto>> Function(CourseSectionBatchInput input)?
    createSectionsBatch,
    required Future<CourseSectionDto> Function(CourseSectionInput input)
    updateSection,
    required Future<CourseSectionDto> Function(int sectionId) openSection,
    Future<BulkStatusResult> Function(int termId, List<int> sectionIds)?
    openSections,
    required Future<CourseSectionDto> Function(int sectionId) closeSection,
    required Future<CourseSectionDto> Function(int sectionId, {String? reason})
    cancelSection,
    required Future<List<AcademicTerm>> Function() getTerms,
    Future<List<AcademicTermCourseDto>> Function(int termId)? getTermCourses,
    Future<List<EligibleLecturerDto>> Function(int courseId, int termId)?
    getEligibleLecturers,
    Future<LecturerPageDto> Function(String? query, int page, int pageSize)?
    getLecturersPage,
    Future<List<DepartmentDto>> Function()? getDepartments,
    Future<LecturerDto> Function(int lecturerId, int? departmentId)?
    setLecturerDepartment,
    required Future<List<CourseDto>> Function(int page, int pageSize)
    getCoursesPage,
    required Future<List<CourseDto>> Function(
      String query,
      int page,
      int pageSize,
    )
    searchCourses,
    Future<List<Room>> Function()? getRooms,
    Future<List<RegisteredStudentDto>> Function(int sectionId)?
    getRegisteredStudents,
    Future<TermSectionPlanResult> Function(TermSectionPlanInput input)?
    previewTermSections,
    Future<TermSectionPlanResult> Function(TermSectionDraftInput draft)?
    validateTermSections,
    Future<DraftLecturerOptionsDto> Function(
      TermSectionDraftInput draft,
      String planKey,
    )?
    getDraftLecturerOptions,
    Future<TermSectionPlanResult> Function(TermSectionDraftInput draft)?
    createTermSections,
  }) : _getSections = getSections,
       _getSectionDetails = getSectionDetails,
       _createSection = createSection,
       _createSectionsBatch = createSectionsBatch,
       _updateSection = updateSection,
       _openSection = openSection,
       _openSections = openSections,
       _closeSection = closeSection,
       _cancelSection = cancelSection,
       _getTerms = getTerms,
       _getTermCourses = getTermCourses,
       _getEligibleLecturers = getEligibleLecturers,
       _getLecturersPage = getLecturersPage,
       _getDepartments = getDepartments,
       _setLecturerDepartment = setLecturerDepartment,
       _getCoursesPage = getCoursesPage,
       _searchCourses = searchCourses,
       _getRooms = getRooms,
       _getRegisteredStudents = getRegisteredStudents,
       _previewTermSections = previewTermSections,
       _validateTermSections = validateTermSections,
       _getDraftLecturerOptions = getDraftLecturerOptions,
       _createTermSections = createTermSections;

  final Future<CourseSectionPageDto> Function({
    int? termId,
    int? teachingPhase,
    int? courseId,
    int? lecturerId,
    String? status,
    String? query,
    required int page,
    required int pageSize,
  })
  _getSections;
  final Future<CourseSectionDto> Function(int sectionId) _getSectionDetails;
  final Future<CourseSectionDto> Function(CourseSectionInput input)
  _createSection;
  final Future<List<CourseSectionDto>> Function(CourseSectionBatchInput input)?
  _createSectionsBatch;
  final Future<CourseSectionDto> Function(CourseSectionInput input)
  _updateSection;
  final Future<CourseSectionDto> Function(int sectionId) _openSection;
  final Future<BulkStatusResult> Function(int termId, List<int> sectionIds)?
  _openSections;
  final Future<CourseSectionDto> Function(int sectionId) _closeSection;
  final Future<CourseSectionDto> Function(int sectionId, {String? reason})
  _cancelSection;
  final Future<List<AcademicTerm>> Function() _getTerms;
  final Future<List<AcademicTermCourseDto>> Function(int termId)?
  _getTermCourses;
  final Future<List<EligibleLecturerDto>> Function(int courseId, int termId)?
  _getEligibleLecturers;
  final Future<TermSectionPlanResult> Function(TermSectionPlanInput input)?
  _previewTermSections;
  final Future<TermSectionPlanResult> Function(TermSectionDraftInput draft)?
  _validateTermSections;
  final Future<DraftLecturerOptionsDto> Function(
    TermSectionDraftInput draft,
    String planKey,
  )?
  _getDraftLecturerOptions;
  final Future<TermSectionPlanResult> Function(TermSectionDraftInput draft)?
  _createTermSections;
  final Future<LecturerPageDto> Function(String? query, int page, int pageSize)?
  _getLecturersPage;
  final Future<List<DepartmentDto>> Function()? _getDepartments;
  final Future<LecturerDto> Function(int lecturerId, int? departmentId)?
  _setLecturerDepartment;
  final Future<List<CourseDto>> Function(int page, int pageSize)
  _getCoursesPage;
  final Future<List<CourseDto>> Function(String query, int page, int pageSize)
  _searchCourses;
  final Future<List<Room>> Function()? _getRooms;
  final Future<List<RegisteredStudentDto>> Function(int sectionId)?
  _getRegisteredStudents;

  @override
  bool get supportsLecturerCatalog => _getEligibleLecturers != null;

  @override
  bool get supportsRoomCatalog => _getRooms != null;

  @override
  bool get supportsBatchCreation => _createSectionsBatch != null;

  @override
  bool get supportsLecturerDepartmentManagement =>
      _getLecturersPage != null &&
      _getDepartments != null &&
      _setLecturerDepartment != null;

  @override
  bool get supportsAdminStudentList => _getRegisteredStudents != null;

  static AdminCourseSection mapFromRpc(CourseSectionDto dto) =>
      AdminCourseSection(
        id: dto.id,
        sectionCode: dto.sectionCode,
        courseId: dto.courseId,
        courseCode: dto.courseCode,
        courseName: dto.courseName,
        credits: dto.credits,
        termId: dto.termId,
        academicYear: dto.academicYear,
        termName: dto.termName,
        teachingPhase: dto.teachingPhase,
        lecturerId: dto.lecturerId,
        lecturerCode: dto.lecturerCode,
        lecturerName: dto.lecturerName,
        capacity: dto.capacity,
        minimumEnrollment: dto.minimumEnrollment,
        reservedSeats: dto.reservedSeats,
        currentEnrollment: dto.currentEnrollment,
        availableSeats: dto.availableSeats,
        autoAssignmentCapacity: dto.autoAssignmentCapacity,
        status: dto.status,
        deliveryMode: dto.deliveryMode,
        cancelReason: dto.cancelReason,
        timetable: dto.timetable
            .map(
              (slot) => AdminTimetableSlot(
                id: slot.id,
                dayOfWeek: slot.dayOfWeek,
                startPeriod: slot.startPeriod,
                endPeriod: slot.endPeriod,
                room: slot.room,
              ),
            )
            .toList(growable: false),
      );

  static CourseSectionInput toInput(
    AdminCourseSection section, {
    required bool create,
  }) {
    if (!create && (section.id == null || section.id! <= 0)) {
      throw ArgumentError.value(
        section.id,
        'sectionId',
        'Cập nhật lớp học phần cần ID hợp lệ.',
      );
    }
    if (section.courseId <= 0 ||
        section.termId <= 0 ||
        section.lecturerId <= 0) {
      throw ArgumentError('Cần chọn đầy đủ môn học, học kỳ và giảng viên.');
    }
    return CourseSectionInput(
      id: create ? null : section.id,
      courseId: section.courseId,
      termId: section.termId,
      teachingPhase: section.teachingPhase,
      lecturerId: section.lecturerId,
      sectionCode: section.sectionCode.trim().toUpperCase(),
      capacity: section.capacity,
      minimumEnrollment: section.minimumEnrollment,
      reservedSeats: section.reservedSeats,
      status: section.status.trim().toUpperCase(),
      deliveryMode: section.deliveryMode.trim().toUpperCase(),
      cancelReason: section.cancelReason,
      timetable: section.timetable
          .map(
            (slot) => TimetableSlotDto(
              id: slot.id,
              dayOfWeek: slot.dayOfWeek,
              startPeriod: slot.startPeriod,
              endPeriod: slot.endPeriod,
              room: section.isOnline ? '' : slot.room.trim(),
            ),
          )
          .toList(growable: false),
    );
  }

  static AdminSectionTermOption mapTerm(AcademicTerm term) =>
      AdminSectionTermOption(
        id: term.id!,
        academicYear: term.academicYear,
        termName: term.termName,
        status: term.status,
      );

  static AdminSectionCourseOption mapCourse(CourseDto course) =>
      AdminSectionCourseOption(
        id: course.id!,
        code: course.code,
        name: course.name,
        credits: course.credits,
        isActive: course.isActive,
      );

  static AdminSectionCourseOption mapTermCourse(AcademicTermCourseDto dto) =>
      AdminSectionCourseOption(
        id: dto.courseId,
        code: dto.code,
        name: dto.name,
        credits: dto.credits,
        isActive: dto.isActive,
        hasSections: dto.hasSections,
        canOpenOnline: dto.canOpenOnline,
      );

  static AdminRoomOption mapRoom(Room room) => AdminRoomOption(
    id: room.id,
    code: room.code,
    building: room.building,
    capacity: room.capacity,
    isActive: room.isActive,
  );

  static AdminRegisteredStudent mapRegisteredStudent(
    RegisteredStudentDto dto,
  ) => AdminRegisteredStudent(
    studentId: dto.studentId,
    studentCode: dto.studentCode,
    studentName: dto.studentName,
    schoolEmail: dto.schoolEmail,
    enrollmentId: dto.enrollmentId,
    registeredAt: dto.registeredAt,
    status: dto.status,
  );

  static AdminSectionLecturerOption mapEligibleLecturer(
    EligibleLecturerDto dto,
  ) => AdminSectionLecturerOption(
    id: dto.lecturerId,
    code: dto.lecturerCode,
    name: dto.fullName,
    departmentCode: dto.departmentCode,
    departmentName: dto.departmentName,
    matchesCourseDepartment: dto.matchesCourseDepartment,
    sectionCountInTerm: dto.sectionCountInTerm,
    weeklyPeriodsPhase1: dto.weeklyPeriodsPhase1,
    weeklyPeriodsPhase2: dto.weeklyPeriodsPhase2,
  );

  static CourseSectionBatchInput toBatchInput(AdminSectionBatchInput input) {
    if (input.termId <= 0 || input.courseId <= 0) {
      throw ArgumentError('Cần chọn đầy đủ học kỳ và môn học.');
    }
    if (input.teachingPhase != 1 && input.teachingPhase != 2) {
      throw ArgumentError.value(
        input.teachingPhase,
        'teachingPhase',
        'Đợt giảng dạy chỉ nhận 1 hoặc 2.',
      );
    }
    if (input.count < 1 || input.count > 50) {
      throw ArgumentError.value(
        input.count,
        'count',
        'Số lớp cần tạo phải từ 1 đến 50.',
      );
    }
    if (input.capacity <= 0 ||
        input.minimumEnrollment < 0 ||
        input.minimumEnrollment > input.capacity ||
        input.reservedSeats < 0 ||
        input.reservedSeats > input.capacity) {
      throw ArgumentError('Cấu hình sĩ số hoặc chỗ dự phòng không hợp lệ.');
    }
    if (input.lecturerIds.any((id) => id <= 0)) {
      throw ArgumentError.value(
        input.lecturerIds,
        'lecturerIds',
        'Danh sách giảng viên chứa ID không hợp lệ.',
      );
    }
    final rawPrefix = input.sectionCodePrefix?.trim() ?? '';
    if (rawPrefix.length > 40) {
      throw ArgumentError.value(
        input.sectionCodePrefix,
        'sectionCodePrefix',
        'Tiền tố mã lớp tối đa 40 ký tự.',
      );
    }
    final normalizedDelivery = input.deliveryMode.trim().toUpperCase();
    if (normalizedDelivery != 'ONSITE' && normalizedDelivery != 'ONLINE') {
      throw ArgumentError.value(
        input.deliveryMode,
        'deliveryMode',
        'Hình thức giảng dạy chỉ nhận ONSITE hoặc ONLINE.',
      );
    }
    return CourseSectionBatchInput(
      termId: input.termId,
      courseId: input.courseId,
      teachingPhase: input.teachingPhase,
      count: input.count,
      lecturerIds: List<int>.unmodifiable(input.lecturerIds),
      capacity: input.capacity,
      minimumEnrollment: input.minimumEnrollment,
      reservedSeats: input.reservedSeats,
      sectionCodePrefix: rawPrefix.isEmpty ? null : rawPrefix.toUpperCase(),
      deliveryMode: normalizedDelivery,
    );
  }

  @override
  bool get supportsBulkOpen => _openSections != null;

  @override
  Future<AdminSectionPage> getSections({
    int? termId,
    int? teachingPhase,
    int? courseId,
    int? lecturerId,
    String? status,
    String? query,
    int page = 1,
    int pageSize = 20,
  }) async {
    if (page < 1 || pageSize < 1 || pageSize > 100) {
      throw ArgumentError('Phân trang không hợp lệ.');
    }
    final cleanQuery = query?.trim();
    final dto = await _getSections(
      termId: termId,
      teachingPhase: teachingPhase,
      courseId: courseId,
      lecturerId: lecturerId,
      status: status == null || status.trim().isEmpty
          ? null
          : status.trim().toUpperCase(),
      query: cleanQuery == null || cleanQuery.isEmpty ? null : cleanQuery,
      page: page,
      pageSize: pageSize,
    );
    return AdminSectionPage(
      items: dto.items.map(mapFromRpc).toList(growable: false),
      total: dto.total,
      page: dto.page,
      pageSize: dto.pageSize,
    );
  }

  @override
  Future<AdminCourseSection> getSectionDetails(int sectionId) async {
    if (sectionId <= 0) throw ArgumentError.value(sectionId, 'sectionId');
    return mapFromRpc(await _getSectionDetails(sectionId));
  }

  @override
  Future<AdminCourseSection> createSection(AdminCourseSection section) async =>
      mapFromRpc(await _createSection(toInput(section, create: true)));

  @override
  Future<List<AdminCourseSection>> createSectionsBatch(
    AdminSectionBatchInput input,
  ) async {
    final rpc = _createSectionsBatch;
    if (rpc == null) {
      throw UnsupportedError('createSectionsBatch RPC chưa được cấu hình.');
    }
    final batchDto = toBatchInput(input);
    final created = await rpc(batchDto);
    return created.map(mapFromRpc).toList(growable: false);
  }

  @override
  Future<AdminCourseSection> updateSection(AdminCourseSection section) async {
    if (section.id == null || section.id! <= 0) {
      throw ArgumentError.value(section.id, 'sectionId');
    }
    return mapFromRpc(await _updateSection(toInput(section, create: false)));
  }

  @override
  Future<AdminCourseSection> openSection(int sectionId) async {
    if (sectionId <= 0) throw ArgumentError.value(sectionId, 'sectionId');
    return mapFromRpc(await _openSection(sectionId));
  }

  @override
  Future<BulkStatusResult> openSections(int termId, List<int> sectionIds) {
    if (termId <= 0) throw ArgumentError.value(termId, 'termId', 'Phải > 0');
    final rpc = _openSections;
    if (rpc == null) {
      throw UnsupportedError('openSections RPC chưa được cấu hình.');
    }
    final normalized = <int>[];
    for (final id in sectionIds) {
      if (id <= 0) throw ArgumentError.value(id, 'sectionIds', 'Phải > 0');
      if (!normalized.contains(id)) normalized.add(id);
    }
    return rpc(termId, normalized);
  }

  @override
  Future<AdminCourseSection> closeSection(int sectionId) async {
    if (sectionId <= 0) throw ArgumentError.value(sectionId, 'sectionId');
    return mapFromRpc(await _closeSection(sectionId));
  }

  @override
  Future<AdminCourseSection> cancelSection(
    int sectionId, {
    String? reason,
  }) async {
    if (sectionId <= 0) throw ArgumentError.value(sectionId, 'sectionId');
    final trimmed = reason?.trim();
    if (trimmed != null && trimmed.length > 500) {
      throw ArgumentError.value(
        reason,
        'reason',
        'Lý do hủy lớp không được vượt quá 500 ký tự.',
      );
    }
    return mapFromRpc(
      await _cancelSection(
        sectionId,
        reason: trimmed == null || trimmed.isEmpty ? null : trimmed,
      ),
    );
  }

  @override
  Future<List<AdminSectionTermOption>> getTerms() async => (await _getTerms())
      .where((term) => term.id != null)
      .map(mapTerm)
      .toList(growable: false);

  @override
  Future<List<AdminSectionCourseOption>> getTermCourses(int termId) async {
    if (termId <= 0) throw ArgumentError.value(termId, 'termId');
    final rpc = _getTermCourses;
    if (rpc == null) return const [];
    return (await rpc(termId)).map(mapTermCourse).toList(growable: false);
  }

  @override
  Future<List<AdminSectionCourseOption>> getCoursesPage({
    int page = 1,
    int pageSize = 50,
  }) async => (await _getCoursesPage(page, pageSize))
      .where((course) => course.id != null)
      .map(mapCourse)
      .toList(growable: false);

  @override
  Future<List<AdminSectionCourseOption>> searchCourses({
    required String query,
    int page = 1,
    int pageSize = 50,
  }) async => (await _searchCourses(query.trim(), page, pageSize))
      .where((course) => course.id != null)
      .map(mapCourse)
      .toList(growable: false);

  @override
  Future<List<AdminSectionLecturerOption>> getEligibleLecturers({
    required int courseId,
    required int termId,
  }) async {
    if (courseId <= 0) throw ArgumentError.value(courseId, 'courseId');
    if (termId <= 0) throw ArgumentError.value(termId, 'termId');
    final rpc = _getEligibleLecturers;
    if (rpc == null) return const [];
    final items = await rpc(courseId, termId);
    return items.map(mapEligibleLecturer).toList(growable: false);
  }

  @override
  Future<List<AdminSectionLecturerOption>> getLecturers() async => const [];

  @override
  Future<List<AdminRoomOption>> getRooms() async {
    final rpc = _getRooms;
    if (rpc == null) return const [];
    final items = await rpc();
    return items.map(mapRoom).toList(growable: false);
  }

  @override
  Future<List<AdminRegisteredStudent>> getRegisteredStudents(
    int sectionId,
  ) async {
    if (sectionId <= 0) {
      throw ArgumentError.value(sectionId, 'sectionId', 'Phải > 0');
    }
    final rpc = _getRegisteredStudents;
    if (rpc == null) {
      throw UnsupportedError('getRegisteredStudents RPC chưa được cấu hình.');
    }
    final items = await rpc(sectionId);
    return items.map(mapRegisteredStudent).toList(growable: false);
  }

  static AdminDepartment mapDepartment(DepartmentDto dto) => AdminDepartment(
    id: dto.id,
    code: dto.code,
    name: dto.name,
    lecturerCount: dto.lecturerCount,
    courseCount: dto.courseCount,
  );

  static AdminManagedLecturer mapManagedLecturer(LecturerDto dto) =>
      AdminManagedLecturer(
        lecturerId: dto.lecturerId,
        lecturerCode: dto.lecturerCode,
        fullName: dto.fullName,
        email: dto.email,
        isActive: dto.isActive,
        departmentCode: dto.departmentCode,
        departmentName: dto.departmentName,
      );

  @override
  Future<AdminLecturerPage> getLecturersPage({
    String? query,
    int page = 1,
    int pageSize = 20,
  }) async {
    if (page < 1 || pageSize < 1 || pageSize > 100) {
      throw ArgumentError('Phân trang danh sách giảng viên không hợp lệ.');
    }
    final rpc = _getLecturersPage;
    if (rpc == null) {
      throw UnsupportedError('getLecturersPage RPC chưa được cấu hình.');
    }
    final cleanQuery = query?.trim();
    final dto = await rpc(
      cleanQuery == null || cleanQuery.isEmpty ? null : cleanQuery,
      page,
      pageSize,
    );
    return AdminLecturerPage(
      items: dto.items.map(mapManagedLecturer).toList(growable: false),
      page: dto.page,
      pageSize: dto.pageSize,
      totalItems: dto.totalItems,
      hasMore: dto.hasMore,
    );
  }

  @override
  Future<List<AdminDepartment>> getDepartments() async {
    final rpc = _getDepartments;
    if (rpc == null) {
      throw UnsupportedError('getDepartments RPC chưa được cấu hình.');
    }
    final dtos = await rpc();
    return dtos.map(mapDepartment).toList(growable: false);
  }

  @override
  Future<AdminManagedLecturer> setLecturerDepartment({
    required int lecturerId,
    required int? departmentId,
  }) async {
    if (lecturerId <= 0) {
      throw ArgumentError.value(lecturerId, 'lecturerId', 'Phải > 0');
    }
    if (departmentId != null && departmentId <= 0) {
      throw ArgumentError.value(departmentId, 'departmentId', 'Phải > 0');
    }
    final rpc = _setLecturerDepartment;
    if (rpc == null) {
      throw UnsupportedError('setLecturerDepartment RPC chưa được cấu hình.');
    }
    final updated = await rpc(lecturerId, departmentId);
    return mapManagedLecturer(updated);
  }

  @override
  bool get supportsTermSectionPlanning => _previewTermSections != null;

  @override
  Future<TermSectionPlanResult> previewTermSections(
    TermSectionPlanInput input,
  ) {
    if (input.termId <= 0) {
      throw ArgumentError.value(input.termId, 'termId', 'Phải > 0');
    }
    final rpc = _previewTermSections;
    if (rpc == null) {
      throw UnsupportedError('previewTermSections RPC chưa được cấu hình.');
    }
    return rpc(input);
  }

  @override
  Future<TermSectionPlanResult> validateTermSections(
    TermSectionDraftInput draft,
  ) {
    if (draft.termId <= 0) {
      throw ArgumentError.value(draft.termId, 'termId', 'Phải > 0');
    }
    final rpc = _validateTermSections;
    if (rpc == null) {
      throw UnsupportedError('validateTermSections RPC chưa được cấu hình.');
    }
    return rpc(draft);
  }

  @override
  Future<DraftLecturerOptionsDto> getDraftLecturerOptions(
    TermSectionDraftInput draft,
    String planKey,
  ) {
    if (draft.termId <= 0) {
      throw ArgumentError.value(draft.termId, 'termId', 'Phải > 0');
    }
    final cleanKey = planKey.trim();
    if (cleanKey.isEmpty) {
      throw ArgumentError.value(planKey, 'planKey', 'Không được rỗng');
    }
    final rpc = _getDraftLecturerOptions;
    if (rpc == null) {
      throw UnsupportedError('getDraftLecturerOptions RPC chưa được cấu hình.');
    }
    return rpc(draft, cleanKey);
  }

  @override
  Future<TermSectionPlanResult> createTermSections(
    TermSectionDraftInput draft,
  ) {
    if (draft.termId <= 0) {
      throw ArgumentError.value(draft.termId, 'termId', 'Phải > 0');
    }
    final rpc = _createTermSections;
    if (rpc == null) {
      throw UnsupportedError('createTermSections RPC chưa được cấu hình.');
    }
    return rpc(draft);
  }
}
