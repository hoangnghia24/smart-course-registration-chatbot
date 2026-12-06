import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/auto_assignment_service.dart';
import '../services/course_section_service.dart';
import '../services/grade_service.dart';
import '../services/student_registration_service.dart';

class CourseSectionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  // ===========================================================================
  // F19 - Nhap diem
  // ===========================================================================

  /// Admin dat hoac dieu chinh thoi gian nhap diem cua mot lop.
  /// Sau khi giang vien da dung luot gia han, Admin phai dung [decideGradeReopen].
  Future<CourseSectionDto> setGradeEntryWindow(
    Session session,
    int sectionId,
    DateTime startAt,
    DateTime endAt,
  ) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.admin},
    );
    if (!startAt.isBefore(endAt)) {
      _fail(
        'INVALID_GRADE_WINDOW',
        'Thời gian bắt đầu phải trước thời gian kết thúc.',
      );
    }
    final section = await _findSection(session, sectionId);
    if (section.gradeExtensionActivatedAt != null) {
      _fail(
        'GRADE_WINDOW_LOCKED',
        'Lớp đã dùng lượt gia hạn. Hãy dùng chức năng mở lại nhập điểm.',
      );
    }
    section.gradeEntryStartAt = startAt.toUtc();
    section.gradeEntryEndAt = endAt.toUtc();
    section.gradeExtensionRequestedAt = null;
    section.updatedAt = DateTime.now().toUtc();
    await CourseSection.db.updateRow(session, section);
    await GradeService.addEvent(
      session,
      sectionId: sectionId,
      actorUserAccountId: account.id!,
      action: 'WINDOW_SET',
      details:
          '${_fmt(section.gradeEntryStartAt)} - ${_fmt(section.gradeEntryEndAt)}',
    );
    return CourseSectionService.toDto(session, section);
  }

  /// Giang vien tu kich hoat gia han 3 ngay, chi mot lan va chi sau khi het han.
  /// Khong can Admin duyet.
  Future<CourseSectionDto> requestGradeExtension(
    Session session,
    int sectionId,
  ) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.lecturer},
    );
    final section = await _findLecturerSection(session, sectionId, account);
    final now = DateTime.now().toUtc();
    if (!GradeService.windowStatus(section, now).canExtend) {
      _fail(
        'EXTENSION_UNAVAILABLE',
        'Chỉ được gia hạn một lần, sau khi đã hết hạn nhập điểm.',
      );
    }
    section.gradeExtensionActivatedAt = now;
    section.gradeExtensionEndAt = now.add(GradeService.extensionDuration);
    section.updatedAt = now;
    await CourseSection.db.updateRow(session, section);
    await GradeService.addEvent(
      session,
      sectionId: sectionId,
      actorUserAccountId: account.id!,
      action: 'EXTENSION_ACTIVATED',
      details: 'Gia hạn đến ${_fmt(section.gradeExtensionEndAt)}',
    );
    return CourseSectionService.toDto(session, section);
  }

  /// Admin cho phep (approve=true, can startAt/endAt) hoac khong cho phep
  /// mo lai nhap diem sau khi giang vien da het gia han. Bat buoc co ly do.
  Future<GradeWindowStatusDto> decideGradeReopen(
    Session session,
    int sectionId,
    bool approve,
    String reason,
    DateTime? startAt,
    DateTime? endAt,
  ) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.admin},
    );
    if (reason.trim().isEmpty) {
      _fail('REASON_REQUIRED', 'Vui lòng nhập lý do.');
    }
    final section = await _findSection(session, sectionId);
    final now = DateTime.now().toUtc();
    final state = GradeService.windowStatus(section, now).state;
    if (state != 'awaitingAdmin' &&
        state != 'reopenScheduled' &&
        state != 'reopened') {
      _fail(
        'REOPEN_UNAVAILABLE',
        'Chỉ mở lại được khi giảng viên đã hết hạn gia hạn.',
      );
    }

    String details = 'Lý do: ${reason.trim()}';
    if (approve) {
      if (startAt == null || endAt == null || !startAt.isBefore(endAt)) {
        _fail('INVALID_REOPEN_WINDOW', 'Thời gian mở lại không hợp lệ.');
      }
      if (!endAt.toUtc().isAfter(now)) {
        _fail('INVALID_REOPEN_WINDOW', 'Thời gian kết thúc phải sau hiện tại.');
      }
      section.gradeReopenStartAt = startAt.toUtc();
      section.gradeReopenEndAt = endAt.toUtc();
      details +=
          ' · ${_fmt(section.gradeReopenStartAt)} - ${_fmt(section.gradeReopenEndAt)}';
    } else {
      section.gradeReopenStartAt = null;
      section.gradeReopenEndAt = null;
    }
    section.updatedAt = now;
    await CourseSection.db.updateRow(session, section);
    await GradeService.addEvent(
      session,
      sectionId: sectionId,
      actorUserAccountId: account.id!,
      action: approve ? 'REOPEN_APPROVED' : 'REOPEN_DENIED',
      details: details,
    );
    return GradeService.windowStatus(section, now);
  }

  /// Trang thai thoi han nhap diem (Admin hoac giang vien cua lop).
  Future<GradeWindowStatusDto> getGradeWindowStatus(
    Session session,
    int sectionId,
  ) async {
    final section = await _findViewableSection(session, sectionId);
    return GradeService.windowStatus(section, DateTime.now().toUtc());
  }

  /// Lich su nhap diem cua lop (Admin hoac giang vien cua lop).
  Future<List<GradeHistoryDto>> getGradeHistory(
    Session session,
    int sectionId,
  ) async {
    await _findViewableSection(session, sectionId);
    return GradeService.history(session, sectionId);
  }

  /// Tra ve noi dung XLSX; client luu bytes thanh file .xlsx.
  Future<List<int>> downloadGradeTemplate(
    Session session,
    int sectionId,
  ) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.lecturer},
    );
    final section = await _findLecturerSection(session, sectionId, account);
    return GradeService.downloadTemplate(session, section);
  }

  /// Kiem tra file diem truoc khi tai len, khong luu du lieu.
  Future<GradePreviewDto> validateGradeFile(
    Session session,
    int sectionId,
    List<int> fileBytes,
  ) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.lecturer},
    );
    final section = await _findLecturerSection(session, sectionId, account);
    return GradeService.validateFile(session, section, fileBytes);
  }

  /// Nhan bytes cua file .xlsx, tra ve so sinh vien da duoc cap nhat diem.
  Future<int> uploadGrades(
    Session session,
    int sectionId,
    List<int> fileBytes,
  ) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.lecturer},
    );
    final section = await _findLecturerSection(session, sectionId, account);
    return GradeService.importGrades(session, section, account.id!, fileBytes);
  }

  Future<List<RegisteredStudentDto>> getRegisteredStudents(
    Session session,
    int sectionId,
  ) async {
    final lecturerId = await AccountGuard.requireLecturerId(session);
    final section = await CourseSection.db.findById(session, sectionId);
    if (section == null || section.lecturerId != lecturerId) {
      throw AppException(
        code: 'FORBIDDEN',
        message: 'Bạn không được xem danh sách sinh viên của lớp này.',
      );
    }
    return StudentRegistrationService.studentsInSection(session, sectionId);
  }

  Future<CourseSectionDto> createSection(
    Session session,
    CourseSectionInput input,
  ) async {
    await AccountGuard.requireAdminId(session);
    final section = await CourseSectionService.save(
      session,
      input,
      isCreate: true,
    );
    return CourseSectionService.toDto(session, section);
  }

  Future<CourseSectionDto> updateSection(
    Session session,
    CourseSectionInput input,
  ) async {
    await AccountGuard.requireAdminId(session);
    final section = await CourseSectionService.save(
      session,
      input,
      isCreate: false,
    );
    return CourseSectionService.toDto(session, section);
  }

  Future<CourseSectionPageDto> getSections(
    Session session, {
    int? termId,
    int? teachingPhase,
    int? courseId,
    int? lecturerId,
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    await AccountGuard.requireAdminId(session);
    if (page < 1 || pageSize < 1 || pageSize > 100) {
      throw AppException(
        code: 'INVALID_PAGINATION',
        message: 'Phân trang không hợp lệ.',
      );
    }
    var rows = await CourseSection.db.find(
      session,
      orderByList: (t) => [
        Order(column: t.termId, orderDescending: true),
        Order(column: t.sectionCode),
      ],
    );
    rows = rows
        .where(
          (row) =>
              (termId == null || row.termId == termId) &&
              (teachingPhase == null || row.teachingPhase == teachingPhase) &&
              (courseId == null || row.courseId == courseId) &&
              (lecturerId == null || row.lecturerId == lecturerId) &&
              (status == null || row.status == status.toUpperCase()),
        )
        .toList();
    final total = rows.length;
    final start = (page - 1) * pageSize;
    final pageRows = start >= total
        ? <CourseSection>[]
        : rows.skip(start).take(pageSize).toList();
    final items = <CourseSectionDto>[];
    for (final row in pageRows) {
      items.add(await CourseSectionService.toDto(session, row));
    }
    return CourseSectionPageDto(
      items: items,
      total: total,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<CourseSectionDto> getSectionDetails(
    Session session,
    int sectionId,
  ) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {
        AccountRole.admin,
        AccountRole.lecturer,
        AccountRole.student,
      },
    );
    final section = await CourseSection.db.findById(session, sectionId);
    if (section == null) {
      throw AppException(
        code: 'SECTION_NOT_FOUND',
        message: 'Không tìm thấy lớp học phần.',
      );
    }
    if (account.role == AccountRole.lecturer) {
      final lecturer = await Lecturer.db.findFirstRow(
        session,
        where: (t) => t.userAccountId.equals(account.id!),
      );
      if (lecturer?.id != section.lecturerId) {
        throw AppException(
          code: 'FORBIDDEN',
          message: 'Bạn không được xem lớp học phần này.',
        );
      }
    } else if (account.role == AccountRole.student) {
      await StudentRegistrationService.requireOpenTermId(
        session,
        termId: section.termId,
      );
      final student = await Student.db.findFirstRow(
        session,
        where: (t) => t.userAccountId.equals(account.id!),
      );
      if (student?.academicStatus != 'STUDYING') {
        throw AppException(
          code: 'STUDENT_INACTIVE',
          message: 'Sinh viên không ở trạng thái được đăng ký.',
        );
      }
      final curriculumItem = student == null
          ? null
          : await CurriculumItem.db.findFirstRow(
              session,
              where: (t) =>
                  t.curriculumVersionId.equals(student.curriculumVersionId) &
                  t.courseId.equals(section.courseId),
            );
      if (section.status != 'OPEN' || curriculumItem == null) {
        throw AppException(
          code: 'FORBIDDEN',
          message: 'Bạn không được xem lớp học phần này.',
        );
      }
    }
    return CourseSectionService.toDto(session, section);
  }

  Future<CourseSectionDto> openSection(Session session, int sectionId) =>
      _changeStatus(session, sectionId, 'OPEN');

  Future<CourseSectionDto> closeSection(Session session, int sectionId) =>
      _changeStatus(session, sectionId, 'CLOSED');

  Future<CourseSectionDto> cancelSection(Session session, int sectionId) =>
      _changeStatus(session, sectionId, 'CANCELLED');

  Future<CourseSectionDto> _changeStatus(
    Session session,
    int sectionId,
    String status,
  ) async {
    await AccountGuard.requireAdminId(session);
    await CourseSectionService.changeStatus(session, sectionId, status);
    final section = await CourseSection.db.findById(session, sectionId);
    return CourseSectionService.toDto(session, section!);
  }

  Future<AutoAssignmentResult> previewAutoAssignment(
    Session session,
    AutoAssignmentRequest request,
  ) async {
    await AccountGuard.requireAdminId(session);
    return AutoAssignmentService.preview(session, request);
  }

  Future<AutoAssignmentResult> confirmAutoAssignment(
    Session session,
    AutoAssignmentRequest request,
  ) async {
    await AccountGuard.requireAdminId(session);
    return AutoAssignmentService.confirm(session, request);
  }

  Future<List<CourseSectionDto>> getMyTeachingSections(Session session) async {
    final lecturerId = await AccountGuard.requireLecturerId(session);
    final rows = await CourseSection.db.find(
      session,
      where: (t) =>
          t.lecturerId.equals(lecturerId) & t.status.notEquals('CANCELLED'),
      orderBy: (t) => t.sectionCode,
    );
    final result = <CourseSectionDto>[];
    for (final row in rows) {
      result.add(await CourseSectionService.toDto(session, row));
    }
    return result;
  }

  Future<List<CourseSectionDto>> getAvailableSections(
    Session session, {
    int? termId,
  }) async {
    final studentId = await AccountGuard.requireStudentId(session);
    final openTermId = await StudentRegistrationService.requireOpenTermId(
      session,
      termId: termId,
    );
    final student = await Student.db.findById(session, studentId);
    if (student?.academicStatus != 'STUDYING') {
      throw AppException(
        code: 'STUDENT_INACTIVE',
        message: 'Sinh viên không ở trạng thái được đăng ký.',
      );
    }
    final items = await CurriculumItem.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(student!.curriculumVersionId),
    );
    final allowedCourseIds = items.map((item) => item.courseId).toSet();
    if (allowedCourseIds.isEmpty) return [];
    var rows = await CourseSection.db.find(
      session,
      where: (t) =>
          t.status.equals('OPEN') & t.courseId.inSet(allowedCourseIds),
      orderBy: (t) => t.sectionCode,
    );
    rows = rows.where((row) => row.termId == openTermId).toList();
    final result = <CourseSectionDto>[];
    for (final row in rows) {
      final course = await Course.db.findById(session, row.courseId);
      if (course?.isActive != true) continue;
      result.add(await CourseSectionService.toDto(session, row));
    }
    return result;
  }

  // ---------------------------------------------------------------------------
  // Helpers cho F19
  // ---------------------------------------------------------------------------

  Future<CourseSection> _findSection(Session session, int sectionId) async {
    final section = await CourseSection.db.findById(session, sectionId);
    if (section == null) {
      _fail('SECTION_NOT_FOUND', 'Không tìm thấy lớp học phần.');
    }
    return section;
  }

  /// Lop phai do giang vien [account] phu trach.
  Future<CourseSection> _findLecturerSection(
    Session session,
    int sectionId,
    UserAccount account,
  ) async {
    final section = await _findSection(session, sectionId);
    final lecturer = await Lecturer.db.findFirstRow(
      session,
      where: (t) => t.userAccountId.equals(account.id!),
    );
    if (lecturer == null || lecturer.id != section.lecturerId) {
      _fail('FORBIDDEN', 'Bạn không phụ trách lớp học phần này.');
    }
    return section;
  }

  /// Admin xem moi lop; giang vien chi xem lop minh phu trach.
  Future<CourseSection> _findViewableSection(
    Session session,
    int sectionId,
  ) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.admin, AccountRole.lecturer},
    );
    if (account.role == AccountRole.admin) {
      return _findSection(session, sectionId);
    }
    return _findLecturerSection(session, sectionId, account);
  }

  static String _fmt(DateTime? value) =>
      value == null ? '' : value.toUtc().toIso8601String();

  static Never _fail(String code, String message) =>
      throw AppException(code: code, message: message);
}
