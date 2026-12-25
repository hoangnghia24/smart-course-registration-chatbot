import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/academic_progress_service.dart';
import '../services/app_errors.dart';
import '../services/audit_service.dart';
import '../services/auto_assignment_service.dart';
import '../services/course_section_service.dart';
import '../services/db_utils.dart';
import '../services/enrollment_rules.dart';
import '../services/grade_service.dart';
import '../services/local_time.dart';
import '../services/section_open_rules.dart';
import '../services/student_registration_service.dart';
import '../services/term_auto_assignment_service.dart';
import '../services/term_section_plan_service.dart';
import '../services/text_search.dart';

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
    final term = await requireTerm(session, section.termId);
    if (vietnamDay(startAt).isBefore(vietnamDay(term.startAt))) {
      failWith(
        'INVALID_GRADE_WINDOW',
        'Thời gian nhập điểm không được trước ngày bắt đầu học kỳ '
            '(${formatVietnamDate(term.startAt)}).',
      );
    }
    if (section.gradeLockedAt != null) {
      failWith(
        'GRADE_WINDOW_LOCKED',
        'Giảng viên đã khóa điểm. Hãy dùng chức năng mở lại nhập điểm.',
      );
    }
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
          '${formatVietnamDateTime(section.gradeEntryStartAt)} - '
          '${formatVietnamDateTime(section.gradeEntryEndAt)}',
    );
    return CourseSectionService.toDto(session, section);
  }

  /// Giang vien tu kich hoat gia han 3 ngay, chi mot lan, khi da het han nhap
  /// diem hoac da khoa diem; lop dang khoa duoc mo khoa de sua tiep. Khong can
  /// Admin duyet. Chi ap dung cho hoc ky gan nhat; lop cua ky cu hon phai cho
  /// Admin mo lai.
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
    final window = await _windowStatus(session, section, now);
    if (!window.canExtend) {
      final closed =
          window.state == 'awaitingAdmin' || window.state == 'locked';
      if (closed &&
          section.gradeExtensionActivatedAt == null &&
          section.gradeReopenEndAt == null) {
        failWith(
          'EXTENSION_UNAVAILABLE',
          'Chỉ được tự gia hạn ở học kỳ gần nhất. '
              'Vui lòng liên hệ Quản trị để mở lại nhập điểm.',
        );
      }
      failWith(
        'EXTENSION_UNAVAILABLE',
        closed
            ? 'Lớp đã dùng lượt gia hạn. '
                  'Vui lòng liên hệ Quản trị để mở lại nhập điểm.'
            : 'Chỉ được gia hạn một lần, sau khi đã hết hạn nhập điểm '
                  'hoặc đã khóa điểm.',
      );
    }
    section.gradeExtensionActivatedAt = now;
    section.gradeExtensionEndAt = GradeService.extendedUntil(section, now);
    section.gradeLockedAt = null;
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
          '${formatVietnamDateTime(section.gradeExtensionEndAt)}',
    );
    return CourseSectionService.toDto(session, section);
  }

  /// Admin cho phep (approve=true, can startAt/endAt) hoac khong cho phep
  /// mo lai nhap diem khi lop da khoa diem, giang vien da het gia han, hoac lop
  /// thuoc ky cu nen giang vien khong tu gia han duoc. Bat buoc co ly do.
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
    final state = (await _windowStatus(session, section, now)).state;
    const reopenable = {
      'awaitingAdmin',
      'reopenScheduled',
      'reopened',
      'locked',
    };
    if (!reopenable.contains(state)) {
      failWith(
        'REOPEN_UNAVAILABLE',
        'Chỉ mở lại được khi điểm đã khóa hoặc giảng viên đã hết hạn gia hạn.',
      );
    }

    // Lich su nhap diem giu moc ISO UTC vi client tu doi sang gio Viet Nam;
    // nhat ky quan tri hien nguyen van nen ghi san gio Viet Nam.
    String details = 'Lý do: ${reason.trim()}';
    var auditDetails = details;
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
      section.gradeLockedAt = null;
      details +=
          ' · ${_fmt(section.gradeReopenStartAt)} - ${_fmt(section.gradeReopenEndAt)}';
      auditDetails +=
          ' · ${formatVietnamDateTime(section.gradeReopenStartAt)} - '
          '${formatVietnamDateTime(section.gradeReopenEndAt)}';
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
      details: 'Lớp ${section.sectionCode}: $auditDetails',
    );
    return _windowStatus(session, section, now);
  }

  /// Trang thai thoi han nhap diem (Admin hoac giang vien cua lop).
  Future<GradeWindowStatusDto> getGradeWindowStatus(
    Session session,
    int sectionId,
  ) async {
    final section = await _findViewableSection(session, sectionId);
    return _windowStatus(session, section, DateTime.now().toUtc());
  }

  Future<GradeWindowStatusDto> _windowStatus(
    Session session,
    CourseSection section,
    DateTime now,
  ) async =>
      (await GradeService.windowStatuses(session, [section], now)).single;

  /// Trang thai thoi han nhap diem cua moi lop trong hoc ky (chi Admin), sap
  /// theo id lop. Thay cho viec goi [getGradeWindowStatus] tung lop.
  Future<List<GradeWindowStatusDto>> getTermGradeWindowStatuses(
    Session session,
    int termId,
  ) async {
    await AccountGuard.requireAdminId(session);
    await requireTerm(session, termId);
    final sections = await CourseSection.db.find(
      session,
      where: (t) => t.termId.equals(termId),
      orderBy: (t) => t.id,
    );
    return GradeService.windowStatuses(
      session,
      sections,
      DateTime.now().toUtc(),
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

  /// F19 - Nhan bytes cua file .xlsx, moi lop chi mot lan. Diem chi luu tam:
  /// giang vien sua tiep bang [saveGradeDrafts] roi cong bo bang [lockGrades].
  /// Tra ve so sinh vien trong file.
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
      sectionId,
      account.id!,
      fileBytes,
    );
    await AuditService.log(
      session,
      action: AuditService.gradesUploaded,
      details:
          'Lớp ${section.sectionCode}: tải file điểm $count sinh viên, '
          'lưu tạm',
    );
    return count;
  }

  /// F19 - Luu tam diem giang vien sua tren ung dung; sinh vien chua thay.
  /// Tra ve bang diem moi nhat.
  Future<SectionGradeSheetDto> saveGradeDrafts(
    Session session,
    int sectionId,
    List<GradeDraftInput> rows,
  ) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.lecturer},
    );
    final section = await _findLecturerSection(session, sectionId, account);
    await GradeService.saveDrafts(session, sectionId, account.id!, rows);
    return GradeService.gradeSheet(session, section, withDrafts: true);
  }

  /// F19 - Luu chinh thuc: cong bo diem cho sinh vien va khoa diem cua lop.
  /// Tra ve so sinh vien cua lop.
  Future<int> lockGrades(Session session, int sectionId) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.lecturer},
    );
    final section = await _findLecturerSection(session, sectionId, account);
    final count = await GradeService.lockGrades(
      session,
      sectionId,
      account.id!,
    );
    await AuditService.log(
      session,
      action: AuditService.gradesLocked,
      details:
          'Lớp ${section.sectionCode}: lưu chính thức và khóa điểm '
          '$count sinh viên',
    );
    return count;
  }

  /// F21 - Bang diem cua lop (Admin hoac giang vien phu trach). Admin khong
  /// thay diem giang vien dang luu tam.
  Future<SectionGradeSheetDto> getSectionGrades(
    Session session,
    int sectionId,
  ) async {
    final section = await _findViewableSection(session, sectionId);
    final account = await AccountGuard.requireAuthenticatedAccount(session);
    return GradeService.gradeSheet(
      session,
      section,
      withDrafts: account.role == AccountRole.lecturer,
    );
  }

  /// Danh sach sinh vien cua lop, gom ca sinh vien da co diem cong bo
  /// (Admin hoac giang vien phu trach).
  Future<List<RegisteredStudentDto>> getRegisteredStudents(
    Session session,
    int sectionId,
  ) async {
    await _findViewableSection(session, sectionId);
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

  /// Tao nhieu lop DRAFT (chua co lich) cung mon/hoc ky/dot trong mot lan.
  /// Ma lop tu sinh `<tien to>-NN`; giang vien do Admin chon, gan xoay vong.
  /// Sau do sua tung lop bang [updateSection] (them lich, doi giang vien...) roi mo lop.
  Future<List<CourseSectionDto>> createSectionsBatch(
    Session session,
    CourseSectionBatchInput input,
  ) async {
    await AccountGuard.requireAdminId(session);
    final sections = await CourseSectionService.createBatch(session, input);
    await AuditService.log(
      session,
      action: AuditService.sectionCreated,
      details:
          'Tạo hàng loạt ${sections.length} lớp '
          '${sections.first.sectionCode} - ${sections.last.sectionCode} '
          '(sức chứa ${input.capacity})',
    );
    return CourseSectionService.toDtos(session, sections);
  }

  Future<CourseSectionDto> updateSection(
    Session session,
    CourseSectionInput input,
  ) async {
    await AccountGuard.requireAdminId(session);
    final before = input.id == null
        ? null
        : await CourseSection.db.findById(session, input.id!);
    final section = await CourseSectionService.save(
      session,
      input,
      isCreate: false,
    );
    final cancelled =
        section.status == 'CANCELLED' && before?.status != 'CANCELLED';
    await AuditService.log(
      session,
      action: cancelled
          ? AuditService.sectionCancelled
          : AuditService.sectionUpdated,
      details:
          'Cập nhật lớp ${section.sectionCode} '
          '(sức chứa ${section.capacity}, trạng thái '
          '${AuditService.sectionStatusLabel(section.status)})'
          '${cancelled && section.cancelReason != null ? ' (lý do: ${section.cancelReason})' : ''}',
    );
    return CourseSectionService.toDto(session, section);
  }

  /// [query] tim theo ma lop, ma mon hoac ten mon; khong phan biet hoa thuong
  /// va dau tieng Viet. Rong = khong loc.
  Future<CourseSectionPageDto> getSections(
    Session session, {
    int? termId,
    int? teachingPhase,
    int? courseId,
    int? lecturerId,
    String? status,
    String? query,
    int page = 1,
    int pageSize = 20,
  }) async {
    await AccountGuard.requireAdminId(session);
    requireValidPage(page, pageSize);
    final keyword = foldText(query ?? '');
    if (keyword.length > 64) {
      failWith('INVALID_SEARCH_QUERY', 'Từ khóa tìm kiếm quá dài.');
    }
    // Danh muc mon nho nen so khop khong dau trong bo nho.
    final matchedCourseIds = keyword.isEmpty
        ? const <int>{}
        : {
            for (final course in await Course.db.find(session))
              if (matchesText(keyword, [course.code, course.name])) course.id!,
          };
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
      if (keyword.isNotEmpty) {
        Expression matched = t.sectionCode.ilike(
          '%${escapeLikePattern(keyword)}%',
        );
        if (matchedCourseIds.isNotEmpty) {
          matched |= t.courseId.inSet(matchedCourseIds);
        }
        where &= matched;
      }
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
    if (account.role == AccountRole.admin) {
      return CourseSectionService.toDto(session, section);
    }
    // F05: Student/Lecturer xem si so va lich cua lop da cong khai, khong phu
    // thuoc dot dang ky. Lop nhap/da huy chi giang vien phu trach xem duoc.
    var visible = _publicSectionStatuses.contains(section.status);
    if (account.role == AccountRole.lecturer) {
      final lecturer = await AccountGuard.findLecturerByAccount(
        session,
        account.id!,
      );
      visible = visible || lecturer?.id == section.lecturerId;
    } else {
      final courseIds = await _studentCurriculumCourseIds(session, account);
      visible = visible && courseIds.contains(section.courseId);
    }
    if (!visible) {
      throw AppException(
        code: 'FORBIDDEN',
        message: 'Bạn không được xem lớp học phần này.',
      );
    }
    return CourseSectionService.toDto(session, section);
  }

  Future<CourseSectionDto> openSection(Session session, int sectionId) =>
      _changeStatus(session, sectionId, 'OPEN');

  Future<CourseSectionDto> closeSection(Session session, int sectionId) =>
      _changeStatus(session, sectionId, 'CLOSED');

  /// Huy lop; [reason] (tuy chon, toi da 500 ky tu) duoc luu va hien thi cho
  /// sinh vien co dang ky bi huy theo lop (SECTION_CANCELLED).
  Future<CourseSectionDto> cancelSection(
    Session session,
    int sectionId, {
    String? reason,
  }) => _changeStatus(session, sectionId, 'CANCELLED', cancelReason: reason);

  Future<CourseSectionDto> _changeStatus(
    Session session,
    int sectionId,
    String status, {
    String? cancelReason,
  }) async {
    await AccountGuard.requireAdminId(session);
    await CourseSectionService.changeStatus(
      session,
      sectionId,
      status,
      cancelReason: cancelReason,
    );
    final section = await CourseSection.db.findById(session, sectionId);
    final action = switch (status) {
      'OPEN' => AuditService.sectionOpened,
      'CLOSED' => AuditService.sectionClosed,
      _ => AuditService.sectionCancelled,
    };
    await AuditService.log(
      session,
      action: action,
      details:
          'Lớp ${section!.sectionCode} chuyển sang '
          '${AuditService.sectionStatusLabel(status)}'
          '${section.cancelReason == null ? '' : ' (lý do: ${section.cancelReason})'}',
    );
    return CourseSectionService.toDto(session, section);
  }

  /// Mo nhieu lop nhap cua hoc ky; [sectionIds] rong = moi lop DRAFT. Lop chua
  /// du dieu kien (lich, phong, giang vien) duoc bo qua kem ly do.
  Future<BulkStatusResult> openSections(
    Session session,
    int termId,
    List<int> sectionIds,
  ) async {
    await AccountGuard.requireAdminId(session);
    final result = await CourseSectionService.openSections(
      session,
      termId,
      sectionIds,
    );
    if (result.opened.isNotEmpty) {
      await AuditService.log(
        session,
        action: AuditService.sectionOpened,
        details:
            'Mở hàng loạt ${result.opened.length} lớp '
            '${await _termName(session, termId)} '
            '(bỏ qua ${result.skipped.length})',
      );
    }
    return result;
  }

  /// Phong hoc dang su dung, de chon khi nhap lich (chi doc).
  Future<List<Room>> getRooms(Session session) async {
    await AccountGuard.requireAdminId(session);
    return loadActiveRooms(session);
  }

  // ===========================================================================
  // Tao lop cho ca hoc ky: xem truoc -> sua ban nhap -> tao
  // ===========================================================================

  /// Xep lich, phong va giang vien cho ke hoach; khong ghi DB.
  Future<TermSectionPlanResult> previewTermSections(
    Session session,
    TermSectionPlanInput input,
  ) async {
    await AccountGuard.requireAdminId(session);
    return TermSectionPlanService.preview(session, input);
  }

  /// Kiem tra lai ban nhap da sua; khong ghi DB.
  Future<TermSectionPlanResult> validateTermSections(
    Session session,
    TermSectionDraftInput draft,
  ) async {
    await AccountGuard.requireAdminId(session);
    return TermSectionPlanService.validate(session, draft);
  }

  /// Giang vien co the thay cho lop [planKey] cua ban nhap, va nguoi dang ban.
  Future<DraftLecturerOptionsDto> getDraftLecturerOptions(
    Session session,
    TermSectionDraftInput draft,
    String planKey,
  ) async {
    await AccountGuard.requireAdminId(session);
    return TermSectionPlanService.lecturerOptions(session, draft, planKey);
  }

  /// Tao cac lop DRAFT dung nhu ban nhap. Xem `committed` va `issues`: con loi
  /// chan hoac canh bao chua chap nhan thi khong ghi gi.
  Future<TermSectionPlanResult> createTermSections(
    Session session,
    TermSectionDraftInput draft,
  ) async {
    await AccountGuard.requireAdminId(session);
    final result = await TermSectionPlanService.create(session, draft);
    if (result.committed) {
      final unscheduled = result.incompleteSections
          .where((s) => s.missingSchedule && !s.missingLecturer)
          .length;
      await AuditService.log(
        session,
        action: AuditService.sectionCreated,
        details:
            'Tạo ${result.createdSectionIds.length} lớp cho '
            '${await _termName(session, draft.termId)} '
            '($unscheduled lớp chưa có lịch, bỏ qua '
            '${result.skippedPlanKeys.length} lớp chưa có giảng viên)',
      );
    }
    return result;
  }

  /// Xem truoc phan lop tu dong cho moi khoa va moi mon ke hoach cua hoc ky.
  Future<TermAutoAssignmentResult> previewTermAutoAssignment(
    Session session,
    int termId,
  ) async {
    await AccountGuard.requireAdminId(session);
    return TermAutoAssignmentService.preview(session, termId);
  }

  /// Xac nhan phan lop tu dong ca ky; chi truoc khi dot dang ky 1 mo.
  Future<TermAutoAssignmentResult> confirmTermAutoAssignment(
    Session session,
    int termId,
  ) async {
    await AccountGuard.requireAdminId(session);
    final result = await TermAutoAssignmentService.confirm(session, termId);
    await AuditService.log(
      session,
      action: AuditService.autoAssignmentConfirmed,
      details:
          'Phân lớp tự động ${await _termName(session, termId)}: '
          'xếp ${result.assignedEnrollments} lượt; '
          'chưa xếp ${result.unassignedEnrollments} lượt của '
          '${result.unassignedStudents} sinh viên',
    );
    return result;
  }

  static Future<String> _termName(Session session, int termId) async {
    final term = await requireTerm(session, termId);
    return '${term.termName} ${term.academicYear}';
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
    final course = await Course.db.findById(session, request.courseId);
    await AuditService.log(
      session,
      action: AuditService.autoAssignmentConfirmed,
      details:
          'Phân lớp tự động ${await _termName(session, request.termId)}: '
          'môn ${course?.code}, ${result.sections.length} lớp',
    );
    return result;
  }

  /// F18 - Lop giang vien duoc phan cong (kem lich day); loc theo [termId]
  /// neu co. Khong truyen [termId] thi tra ve moi hoc ky nhu truoc.
  Future<List<CourseSectionDto>> getMyTeachingSections(
    Session session, {
    int? termId,
  }) async {
    final lecturerId = await AccountGuard.requireLecturerId(session);
    if (termId != null) await requireTerm(session, termId);
    final rows = await CourseSection.db.find(
      session,
      where: (t) {
        Expression where =
            t.lecturerId.equals(lecturerId) & t.status.notEquals('CANCELLED');
        if (termId != null) where &= t.termId.equals(termId);
        return where;
      },
      orderBy: (t) => t.sectionCode,
    );
    return CourseSectionService.toDtos(session, rows);
  }

  /// Lop da cong khai cho Student/Lecturer tra cuu (khong gom nhap, da huy).
  static const _publicSectionStatuses = {
    'OPEN',
    'CLOSED',
    'IN_PROGRESS',
    'COMPLETED',
  };

  /// F05 - Tra cuu lop hoc phan cua mot hoc ky: si so, cho trong, lich hoc,
  /// giang vien. Khong phu thuoc dot dang ky va khong tra danh sach sinh vien.
  /// Student chi thay lop cua mon thuoc CTDT chinh thuc cua minh (F37);
  /// Lecturer thay moi lop da cong khai.
  Future<List<CourseSectionDto>> browseSections(
    Session session,
    int termId, {
    int? courseId,
  }) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.student, AccountRole.lecturer},
    );
    await requireTerm(session, termId);
    Set<int>? allowedCourseIds;
    if (account.role == AccountRole.student) {
      allowedCourseIds = await _studentCurriculumCourseIds(session, account);
      if (allowedCourseIds.isEmpty) return [];
    }
    final rows = await CourseSection.db.find(
      session,
      where: (t) {
        Expression where =
            t.termId.equals(termId) & t.status.inSet(_publicSectionStatuses);
        if (courseId != null) where &= t.courseId.equals(courseId);
        if (allowedCourseIds != null) {
          where &= t.courseId.inSet(allowedCourseIds);
        }
        return where;
      },
      orderBy: (t) => t.sectionCode,
    );
    return CourseSectionService.toDtos(session, rows);
  }

  /// Mon thuoc phien ban CTDT chinh thuc (PUBLISHED) cua sinh vien dang nhap;
  /// rong neu chua duoc gan CTDT.
  static Future<Set<int>> _studentCurriculumCourseIds(
    Session session,
    UserAccount account,
  ) async {
    final student = await AccountGuard.findStudentByAccount(
      session,
      account.id!,
    );
    final versionId = student?.curriculumVersionId;
    if (versionId == null) return {};
    final version = await CurriculumVersion.db.findById(session, versionId);
    if (version?.status != 'PUBLISHED') return {};
    final items = await CurriculumItem.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(versionId),
    );
    return {for (final item in items) item.courseId};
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
    return StudentRegistrationService.sectionsForStudent(
      session,
      student,
      context.term!,
      rows,
    );
  }

  /// Tìm lớp đang mở đăng ký của học kỳ [termId] theo mã/tên học phần hoặc
  /// mã lớp, không phân biệt dấu. [scope]: IN_CURRICULUM, OUTSIDE_CURRICULUM
  /// (mặc định) hoặc ALL. "Trong CTĐT" là học phần chung và học phần của
  /// chuyên ngành sinh viên đã chọn, đúng với kế hoạch đăng ký; học phần của
  /// chuyên ngành khác nằm ở OUTSIDE_CURRICULUM.
  /// Chỉ trả lớp OPEN, thuộc đợt giảng dạy được sửa trong đợt đăng ký hiện
  /// tại. Lớp đầy vẫn trả để tham khảo nhưng canAttemptRegistration = false.
  Future<RegistrationSectionSearchPageDto> searchAvailableSections(
    Session session, {
    required int termId,
    required String query,
    String scope = 'OUTSIDE_CURRICULUM',
    int page = 1,
    int pageSize = 20,
  }) async {
    if (!{'IN_CURRICULUM', 'OUTSIDE_CURRICULUM', 'ALL'}.contains(scope)) {
      failWith('INVALID_SCOPE', 'Phạm vi tìm kiếm không hợp lệ.');
    }
    if (page < 1 || pageSize < 1 || pageSize > 100) {
      failWith('INVALID_PAGE', 'Thông tin phân trang không hợp lệ.');
    }
    final studentId = await AccountGuard.requireStudentId(session);
    final context = await StudentRegistrationService.requireOpenContext(
      session,
      studentId,
      termId: termId,
    );
    final student = requireStudyingStudent(
      await Student.db.findById(session, studentId),
    );
    final curriculumIds = await _publishedPlanCourseIds(session, student);

    final sections = await CourseSection.db.find(
      session,
      where: (t) =>
          t.status.equals('OPEN') &
          t.termId.equals(context.term!.id!) &
          t.teachingPhase.inSet(context.editablePhases!.toSet()),
    );
    final courses = sections.isEmpty
        ? <Course>[]
        : await Course.db.find(
            session,
            where: (t) =>
                t.id.inSet(<int>{for (final s in sections) s.courseId}) &
                t.isActive.equals(true),
          );
    final courseById = {for (final c in courses) c.id!: c};

    final keyword = foldText(query);
    final matched = sections.where((s) {
      final course = courseById[s.courseId];
      if (course == null) return false;
      final inCurriculum = curriculumIds.contains(s.courseId);
      if (scope == 'IN_CURRICULUM' && !inCurriculum) return false;
      if (scope == 'OUTSIDE_CURRICULUM' && inCurriculum) return false;
      return matchesText(keyword, [course.code, course.name, s.sectionCode]);
    }).toList();
    // Thứ tự ổn định cho phân trang: mã môn, mã lớp, id.
    matched.sort((a, b) {
      final byCourse = courseById[a.courseId]!.code.compareTo(
        courseById[b.courseId]!.code,
      );
      if (byCourse != 0) return byCourse;
      final bySection = a.sectionCode.compareTo(b.sectionCode);
      return bySection != 0 ? bySection : a.id!.compareTo(b.id!);
    });

    final start = (page - 1) * pageSize;
    final pageRows = matched.skip(start).take(pageSize).toList();
    final dtos = await StudentRegistrationService.sectionsForStudent(
      session,
      student,
      context.term!,
      pageRows,
    );
    return RegistrationSectionSearchPageDto(
      items: [for (final dto in dtos) _searchItem(dto, curriculumIds)],
      page: page,
      pageSize: pageSize,
      totalItems: matched.length,
      hasMore: start + pageRows.length < matched.length,
    );
  }

  static RegistrationSectionSearchItemDto _searchItem(
    CourseSectionDto dto,
    Set<int> curriculumIds,
  ) {
    final inCurriculum = curriculumIds.contains(dto.courseId);
    String? code;
    String? reason;
    if (curriculumIds.isEmpty) {
      code = 'COURSE_NOT_IN_CURRICULUM';
      reason = 'Sinh viên chưa được gán CTĐT chính thức.';
    } else if (!inCurriculum &&
        !StudentRegistrationService.outsideCurriculumAllowed) {
      code = 'COURSE_NOT_IN_CURRICULUM';
      reason = 'Môn học không thuộc CTĐT chính thức.';
    } else if (dto.availableSeats <= 0) {
      code = 'SECTION_FULL';
      reason = 'Lớp học phần đã hết chỗ.';
    }
    return RegistrationSectionSearchItemDto(
      section: dto,
      isInCurriculum: inCurriculum,
      canAttemptRegistration: code == null,
      reasonCode: code,
      reason: reason,
    );
  }

  /// Môn trong kế hoạch của [student] theo phiên bản CTĐT PUBLISHED; rỗng nếu
  /// chưa có.
  static Future<Set<int>> _publishedPlanCourseIds(
    Session session,
    Student student,
  ) async {
    final versionId = student.curriculumVersionId;
    if (versionId == null) return {};
    final version = await CurriculumVersion.db.findById(session, versionId);
    if (version?.status != 'PUBLISHED') return {};
    final items = await studentPlanItems(session, student);
    return {for (final item in items) item.courseId};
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
