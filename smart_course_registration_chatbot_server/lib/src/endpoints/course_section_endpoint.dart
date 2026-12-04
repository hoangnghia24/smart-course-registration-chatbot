import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/auto_assignment_service.dart';
import '../services/course_section_service.dart';
import '../services/grade_service.dart';
import '../services/grade_window_policy.dart';
import '../services/student_registration_service.dart';

class CourseSectionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Admin dat hoac dieu chinh thoi gian nhap diem cua mot lop.
  Future<CourseSectionDto> setGradeEntryWindow(
    Session session,
    int sectionId,
    DateTime startAt,
    DateTime endAt,
  ) async {
    final adminId = await AccountGuard.requireAdminId(session);
    if (!startAt.isBefore(endAt)) {
      throw AppException(
        code: 'INVALID_GRADE_WINDOW',
        message: 'Thoi gian bat dau phai truoc thoi gian ket thuc.',
      );
    }
    await session.db.transaction((tx) async {
      final section = await _lockedSection(session, sectionId, tx);
      if (!GradeWindowPolicy.canChangeInitialWindow(section)) {
        throw AppException(
          code: 'GRADE_WINDOW_LOCKED',
          message:
              'Lớp đã sử dụng gia hạn; hãy quyết định mở lại và ghi lý do.',
        );
      }
      section.gradeEntryStartAt = startAt.toUtc();
      section.gradeEntryEndAt = endAt.toUtc();
      section.gradeExtensionRequestedAt = null;
      section.updatedAt = DateTime.now().toUtc();
      await CourseSection.db.updateRow(session, section, transaction: tx);
      await _event(
        session,
        tx,
        sectionId,
        adminId,
        'WINDOW_SET',
        jsonEncode({
          'startAt': startAt.toUtc().toIso8601String(),
          'endAt': endAt.toUtc().toIso8601String(),
        }),
      );
    });
    return CourseSectionService.toDto(
      session,
      (await CourseSection.db.findById(session, sectionId))!,
    );
  }

  /// Giang vien tu kich hoat mot lan, dung 3 ngay ke tu luc may chu ghi nhan.
  Future<CourseSectionDto> requestGradeExtension(
    Session session,
    int sectionId,
  ) async {
    final lecturerId = await AccountGuard.requireLecturerId(session);
    await session.db.transaction((tx) async {
      final section = await _lockedSection(session, sectionId, tx);
      if (section.lecturerId != lecturerId) {
        throw AppException(
          code: 'FORBIDDEN',
          message: 'Bạn không phụ trách lớp này.',
        );
      }
      final now = DateTime.now().toUtc();
      if (!GradeWindowPolicy.evaluate(section, now).canExtend ||
          section.gradeExtensionActivatedAt != null) {
        throw AppException(
          code: 'EXTENSION_UNAVAILABLE',
          message: 'Không còn lượt gia hạn tự động.',
        );
      }
      section.gradeExtensionActivatedAt = now;
      section.gradeExtensionEndAt = now.add(const Duration(days: 3));
      section.gradeExtensionRequestedAt = null;
      section.updatedAt = now;
      await CourseSection.db.updateRow(session, section, transaction: tx);
      final lecturer = (await Lecturer.db.findById(
        session,
        lecturerId,
        transaction: tx,
      ))!;
      await _event(
        session,
        tx,
        sectionId,
        lecturer.userAccountId,
        'EXTENSION_ACTIVATED',
        jsonEncode({'endAt': section.gradeExtensionEndAt!.toIso8601String()}),
      );
    });
    return CourseSectionService.toDto(
      session,
      (await CourseSection.db.findById(session, sectionId))!,
    );
  }

  /// Legacy RPC: F19 uses automatic extension and decideGradeReopen instead.
  Future<CourseSectionDto> reviewGradeExtension(
    Session session,
    int sectionId,
    bool approve,
  ) async {
    await AccountGuard.requireAdminId(session);
    throw AppException(
      code: 'EXTENSION_AUTO',
      message:
          'Gia hạn F19 do giảng viên tự kích hoạt; dùng quyết định mở lại sau khi hết hạn.',
    );
  }

  /// Tra ve noi dung XLSX; client luu bytes thanh file .xlsx.
  Future<List<int>> downloadGradeTemplate(
    Session session,
    int sectionId,
  ) async {
    final lecturerId = await AccountGuard.requireLecturerId(session);
    final section = await CourseSection.db.findById(session, sectionId);
    if (section == null || section.lecturerId != lecturerId) {
      throw AppException(
        code: 'FORBIDDEN',
        message: 'Ban khong duoc tai danh sach lop nay.',
      );
    }
    return GradeService.downloadTemplate(session, section);
  }

  /// Nhan bytes cua file .xlsx, tra ve so sinh vien da duoc cap nhat diem.
  Future<int> uploadGrades(
    Session session,
    int sectionId,
    List<int> fileBytes,
  ) async {
    final lecturerId = await AccountGuard.requireLecturerId(session);
    return GradeService.importGrades(session, sectionId, lecturerId, fileBytes);
  }

  Future<GradePreviewDto> validateGradeFile(
    Session session,
    int sectionId,
    List<int> fileBytes,
  ) async {
    final lecturerId = await AccountGuard.requireLecturerId(session);
    return GradeService.validateGrades(
      session,
      sectionId,
      lecturerId,
      fileBytes,
    );
  }

  Future<GradeWindowStatusDto> getGradeWindowStatus(
    Session session,
    int sectionId,
  ) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.admin, AccountRole.lecturer},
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
          message: 'Bạn không phụ trách lớp này.',
        );
      }
    }
    return GradeWindowPolicy.evaluate(section, DateTime.now().toUtc());
  }

  Future<List<GradeHistoryDto>> getGradeHistory(
    Session session,
    int sectionId,
  ) async {
    await getGradeWindowStatus(session, sectionId);
    final events = await GradeEntryEvent.db.find(
      session,
      where: (t) => t.sectionId.equals(sectionId),
      orderBy: (t) => t.createdAt,
      orderDescending: true,
    );
    final result = <GradeHistoryDto>[];
    for (final event in events) {
      final actor = await UserAccount.db.findById(
        session,
        event.actorUserAccountId,
      );
      result.add(
        GradeHistoryDto(
          action: event.action,
          createdAt: event.createdAt,
          actorName: actor?.name ?? actor?.schoolEmail,
          details: event.details,
        ),
      );
    }
    return result;
  }

  Future<GradeWindowStatusDto> decideGradeReopen(
    Session session,
    int sectionId,
    bool approve,
    String reason,
    DateTime? startAt,
    DateTime? endAt,
  ) async {
    final adminId = await AccountGuard.requireAdminId(session);
    if (reason.trim().isEmpty) {
      throw AppException(
        code: 'REASON_REQUIRED',
        message: 'Cần ghi lý do quyết định.',
      );
    }
    await session.db.transaction((tx) async {
      final section = await _lockedSection(session, sectionId, tx);
      final now = DateTime.now().toUtc();
      if (section.gradeExtensionActivatedAt == null ||
          section.gradeExtensionEndAt == null ||
          now.isBefore(section.gradeExtensionEndAt!)) {
        throw AppException(
          code: 'REOPEN_UNAVAILABLE',
          message: 'Chỉ quyết định mở lại sau khi hết lượt gia hạn.',
        );
      }
      if (approve) {
        if (startAt == null ||
            endAt == null ||
            !startAt.isBefore(endAt) ||
            !endAt.toUtc().isAfter(now)) {
          throw AppException(
            code: 'INVALID_REOPEN_WINDOW',
            message: 'Khoảng mở lại phải hợp lệ và chưa kết thúc.',
          );
        }
        section.gradeReopenStartAt = startAt.toUtc();
        section.gradeReopenEndAt = endAt.toUtc();
        section.updatedAt = now;
        await CourseSection.db.updateRow(session, section, transaction: tx);
      } else {
        section.gradeReopenStartAt = null;
        section.gradeReopenEndAt = null;
        section.updatedAt = now;
        await CourseSection.db.updateRow(session, section, transaction: tx);
      }
      await _event(
        session,
        tx,
        sectionId,
        adminId,
        approve ? 'REOPEN_APPROVED' : 'REOPEN_DENIED',
        jsonEncode({
          'reason': reason.trim(),
          'startAt': approve ? startAt!.toUtc().toIso8601String() : null,
          'endAt': approve ? endAt!.toUtc().toIso8601String() : null,
        }),
      );
    });
    return getGradeWindowStatus(session, sectionId);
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

  Future<CourseSection> _lockedSection(
    Session session,
    int sectionId,
    Transaction tx,
  ) async {
    final rows = await session.db.unsafeQuery(
      'SELECT id FROM app_course_section WHERE id = @id FOR UPDATE',
      transaction: tx,
      parameters: QueryParameters.named({'id': sectionId}),
    );
    if (rows.isEmpty) {
      throw AppException(
        code: 'SECTION_NOT_FOUND',
        message: 'Không tìm thấy lớp học phần.',
      );
    }
    return (await CourseSection.db.findById(
      session,
      sectionId,
      transaction: tx,
    ))!;
  }

  Future<void> _event(
    Session session,
    Transaction tx,
    int sectionId,
    int actorId,
    String action,
    String details,
  ) async {
    await GradeEntryEvent.db.insertRow(
      session,
      GradeEntryEvent(
        sectionId: sectionId,
        actorUserAccountId: actorId,
        action: action,
        createdAt: DateTime.now().toUtc(),
        details: details,
      ),
      transaction: tx,
    );
  }
}
