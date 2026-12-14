import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/app_errors.dart';
import '../services/audit_service.dart';
import '../services/auto_assignment_service.dart';
import '../services/course_section_service.dart';
import '../services/enrollment_rules.dart';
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
      failWith(
        'INVALID_GRADE_WINDOW',
        'Thời gian bắt đầu phải trước thời gian kết thúc.',
      );
    }
    final section = await requireSection(session, sectionId);
    if (section.gradeExtensionActivatedAt != null) {
      failWith(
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
    await AuditService.log(
      session,
      action: AuditService.gradeWindowSet,
      details:
          'Lớp ${section.sectionCode}: nhập điểm '
          '${_fmt(section.gradeEntryStartAt)} - ${_fmt(section.gradeEntryEndAt)}',
    );
    return CourseSectionService.toDto(session, section);
  }

  /// Giang vien tu kich hoat gia han 3 ngay, chi mot lan, chi khi da het han
  /// ma lop van chua nhap diem. Khong can Admin duyet.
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

    // Lop da co diem thi khong can gia han.
    if (await GradeService.hasGrades(session, sectionId)) {
      failWith(
        'GRADES_ALREADY_ENTERED',
        'Lớp đã nhập điểm nên không cần gia hạn.',
      );
    }
    if (!GradeService.windowStatus(section, now).canExtend) {
      failWith(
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
    await AuditService.log(
      session,
      action: AuditService.gradeExtensionActivated,
      details:
          'Lớp ${section.sectionCode}: gia hạn đến '
          '${_fmt(section.gradeExtensionEndAt)}',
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
      failWith('REASON_REQUIRED', 'Vui lòng nhập lý do.');
    }
    final section = await requireSection(session, sectionId);
    final now = DateTime.now().toUtc();
    final state = GradeService.windowStatus(section, now).state;
    if (state != 'awaitingAdmin' &&
        state != 'reopenScheduled' &&
        state != 'reopened') {
      failWith(
        'REOPEN_UNAVAILABLE',
        'Chỉ mở lại được khi giảng viên đã hết hạn gia hạn.',
      );
    }

    String details = 'Lý do: ${reason.trim()}';
    if (approve) {
      if (startAt == null || endAt == null || !startAt.isBefore(endAt)) {
        failWith('INVALID_REOPEN_WINDOW', 'Thời gian mở lại không hợp lệ.');
      }
      if (!endAt.toUtc().isAfter(now)) {
        failWith(
          'INVALID_REOPEN_WINDOW',
          'Thời gian kết thúc phải sau hiện tại.',
        );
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
    await AuditService.log(
      session,
      action: approve
          ? AuditService.gradeReopenApproved
          : AuditService.gradeReopenDenied,
      details: 'Lớp ${section.sectionCode}: $details',
    );
    return GradeService.windowStatus(section, now);
  }

  /// Trang thai thoi han nhap diem (Admin hoac giang vien cua lop).
  Future<GradeWindowStatusDto> getGradeWindowStatus(
    Session session,
    int sectionId,
  ) async {
    final section = await _findViewableSection(session, sectionId);
    return GradeService.windowStatus(
      section,
      DateTime.now().toUtc(),
      hasGrades: await GradeService.hasGrades(session, sectionId),
    );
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
    final count = await GradeService.importGrades(
      session,
      section,
      account.id!,
      fileBytes,
    );
    await AuditService.log(
      session,
      action: AuditService.gradesUploaded,
      details: 'Lớp ${section.sectionCode}: cập nhật điểm $count sinh viên',
    );
    return count;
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
    await AuditService.log(
      session,
      action: AuditService.sectionCreated,
      details: 'Tạo lớp ${section.sectionCode} (sức chứa ${section.capacity})',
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
    await AuditService.log(
      session,
      action: AuditService.sectionUpdated,
      details:
          'Cập nhật lớp ${section.sectionCode} '
          '(sức chứa ${section.capacity}, trạng thái ${section.status})',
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
    requireValidPage(page, pageSize);
    // Loc, dem va phan trang ngay tai database.
    Expression filter(CourseSectionTable t) {
      Expression where = Constant.bool(true);
      if (termId != null) where &= t.termId.equals(termId);
      if (teachingPhase != null) {
        where &= t.teachingPhase.equals(teachingPhase);
      }
      if (courseId != null) where &= t.courseId.equals(courseId);
      if (lecturerId != null) where &= t.lecturerId.equals(lecturerId);
      if (status != null) where &= t.status.equals(status.toUpperCase());
      return where;
    }

    final total = await CourseSection.db.count(session, where: filter);
    final rows = await CourseSection.db.find(
      session,
      where: filter,
      orderByList: (t) => [
        Order(column: t.termId, orderDescending: true),
        Order(column: t.sectionCode),
      ],
      limit: pageSize,
      offset: (page - 1) * pageSize,
    );
    return CourseSectionPageDto(
      items: await CourseSectionService.toDtos(session, rows),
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
    final section = await requireSection(session, sectionId);
    if (account.role == AccountRole.lecturer) {
      final lecturer = await AccountGuard.findLecturerByAccount(
        session,
        account.id!,
      );
      if (lecturer?.id != section.lecturerId) {
        throw AppException(
          code: 'FORBIDDEN',
          message: 'Bạn không được xem lớp học phần này.',
        );
      }
    } else if (account.role == AccountRole.student) {
      final student = requireStudyingStudent(
        await AccountGuard.findStudentByAccount(session, account.id!),
      );
      await StudentRegistrationService.requireOpenContext(
        session,
        student.id!,
        termId: section.termId,
      );
      final curriculumItem = await CurriculumItem.db.findFirstRow(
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
    final action = switch (status) {
      'OPEN' => AuditService.sectionOpened,
      'CLOSED' => AuditService.sectionClosed,
      _ => AuditService.sectionCancelled,
    };
    await AuditService.log(
      session,
      action: action,
      details: 'Lớp ${section!.sectionCode} chuyển sang $status',
    );
    return CourseSectionService.toDto(session, section);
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
    final result = await AutoAssignmentService.confirm(session, request);
    await AuditService.log(
      session,
      action: AuditService.autoAssignmentConfirmed,
      details:
          'Xác nhận phân lớp tự động: học kỳ #${request.termId}, '
          'môn #${request.courseId}, ${request.sectionIds.length} lớp',
    );
    return result;
  }

  Future<List<CourseSectionDto>> getMyTeachingSections(Session session) async {
    final lecturerId = await AccountGuard.requireLecturerId(session);
    final rows = await CourseSection.db.find(
      session,
      where: (t) =>
          t.lecturerId.equals(lecturerId) & t.status.notEquals('CANCELLED'),
      orderBy: (t) => t.sectionCode,
    );
    return CourseSectionService.toDtos(session, rows);
  }

  Future<List<CourseSectionDto>> getAvailableSections(
    Session session, {
    int? termId,
  }) async {
    final studentId = await AccountGuard.requireStudentId(session);
    final context = await StudentRegistrationService.requireOpenContext(
      session,
      studentId,
      termId: termId,
    );
    final student = requireStudyingStudent(
      await Student.db.findById(session, studentId),
    );
    final items = await CurriculumItem.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(student.curriculumVersionId),
    );
    // Chi mon thuoc CTDT va dang hoat dong.
    final activeCourses = items.isEmpty
        ? <Course>[]
        : await Course.db.find(
            session,
            where: (t) =>
                t.id.inSet(<int>{for (final item in items) item.courseId}) &
                t.isActive.equals(true),
          );
    if (activeCourses.isEmpty) return [];
    final rows = await CourseSection.db.find(
      session,
      where: (t) =>
          t.status.equals('OPEN') &
          t.termId.equals(context.term!.id!) &
          t.teachingPhase.inSet(context.editablePhases!.toSet()) &
          t.courseId.inSet(<int>{for (final c in activeCourses) c.id!}),
      orderBy: (t) => t.sectionCode,
    );
    return CourseSectionService.toDtos(session, rows);
  }

  // ---------------------------------------------------------------------------
  // Helpers cho F19
  // ---------------------------------------------------------------------------

  /// Lop phai do giang vien [account] phu trach.
  Future<CourseSection> _findLecturerSection(
    Session session,
    int sectionId,
    UserAccount account,
  ) async {
    final section = await requireSection(session, sectionId);
    final lecturer = await AccountGuard.findLecturerByAccount(
      session,
      account.id!,
    );
    if (lecturer == null || lecturer.id != section.lecturerId) {
      failWith('FORBIDDEN', 'Bạn không phụ trách lớp học phần này.');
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
      return requireSection(session, sectionId);
    }
    return _findLecturerSection(session, sectionId, account);
  }

  static String _fmt(DateTime? value) =>
      value == null ? '' : value.toUtc().toIso8601String();
}
