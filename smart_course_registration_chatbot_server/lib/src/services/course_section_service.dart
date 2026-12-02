import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

class CourseSectionService {
  static const validStatuses = {
    'DRAFT',
    'OPEN',
    'CLOSED',
    'IN_PROGRESS',
    'COMPLETED',
    'CANCELLED',
  };

  static Future<CourseSection> save(
    Session session,
    CourseSectionInput input, {
    required bool isCreate,
  }) async {
    _validateBasic(input, isCreate: isCreate);
    return session.db.transaction((tx) async {
      final existing = input.id == null
          ? null
          : await CourseSection.db.findById(
              session,
              input.id!,
              transaction: tx,
            );
      if (!isCreate && existing == null) {
        throw AppException(
          code: 'SECTION_NOT_FOUND',
          message: 'Không tìm thấy lớp học phần.',
        );
      }
      final course = await Course.db.findById(
        session,
        input.courseId,
        transaction: tx,
      );
      final term = await AcademicTerm.db.findById(
        session,
        input.termId,
        transaction: tx,
      );
      final lecturer = await Lecturer.db.findById(
        session,
        input.lecturerId,
        transaction: tx,
      );
      if (course == null || !course.isActive) {
        throw AppException(
          code: 'COURSE_NOT_FOUND',
          message: 'Môn học không tồn tại hoặc đã ngừng hoạt động.',
        );
      }
      if (term == null) {
        throw AppException(
          code: 'TERM_NOT_FOUND',
          message: 'Không tìm thấy học kỳ.',
        );
      }
      if (lecturer == null ||
          lecturer.teachingStatus != LecturerStatus.active) {
        throw AppException(
          code: 'LECTURER_NOT_AVAILABLE',
          message: 'Giảng viên không tồn tại hoặc không hoạt động.',
        );
      }
      _phaseRange(term, input.teachingPhase);
      final duplicate = await CourseSection.db.findFirstRow(
        session,
        where: (t) =>
            t.termId.equals(input.termId) &
            t.sectionCode.equals(input.sectionCode.trim().toUpperCase()) &
            (input.id == null ? t.id.notEquals(-1) : t.id.notEquals(input.id!)),
        transaction: tx,
      );
      if (duplicate != null) {
        throw AppException(
          code: 'SECTION_CODE_EXISTS',
          message: 'Mã lớp đã tồn tại trong học kỳ.',
        );
      }
      await _validateSchedule(
        session,
        term: term,
        teachingPhase: input.teachingPhase,
        lecturerId: input.lecturerId,
        sectionId: input.id,
        slots: input.timetable,
        transaction: tx,
      );
      final now = DateTime.now().toUtc();
      final row = CourseSection(
        id: input.id,
        courseId: input.courseId,
        termId: input.termId,
        teachingPhase: input.teachingPhase,
        lecturerId: input.lecturerId,
        sectionCode: input.sectionCode.trim().toUpperCase(),
        capacity: input.capacity,
        minimumEnrollment: input.minimumEnrollment,
        reservedSeats: input.reservedSeats,
        status: input.status.trim().toUpperCase(),
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
        gradeEntryStartAt: existing?.gradeEntryStartAt,
        gradeEntryEndAt: existing?.gradeEntryEndAt,
        gradeExtensionRequestedAt: existing?.gradeExtensionRequestedAt,
      );
      CourseSection saved;
      if (isCreate) {
        saved = await CourseSection.db.insertRow(session, row, transaction: tx);
      } else {
        saved = await CourseSection.db.updateRow(session, row, transaction: tx);
      }
      if (!isCreate) {
        await TimetableSlot.db.deleteWhere(
          session,
          where: (t) => t.courseSectionId.equals(saved.id!),
          transaction: tx,
        );
      }
      if (input.timetable.isNotEmpty) {
        final timetable = <TimetableSlot>[];
        for (final slot in input.timetable) {
          timetable.add(
            TimetableSlot(
              courseSectionId: saved.id!,
              dayOfWeek: slot.dayOfWeek,
              startPeriod: slot.startPeriod,
              endPeriod: slot.endPeriod,
              room: slot.room.trim(),
            ),
          );
        }
        await TimetableSlot.db.insert(
          session,
          timetable,
          transaction: tx,
        );
      }
      return saved;
    });
  }

  static Future<void> changeStatus(
    Session session,
    int sectionId,
    String status,
  ) async {
    final target = status.toUpperCase();
    if (!validStatuses.contains(target)) {
      throw AppException(
        code: 'INVALID_SECTION_STATUS',
        message: 'Trạng thái lớp không hợp lệ.',
      );
    }
    await session.db.transaction((tx) async {
      final section = await CourseSection.db.findById(
        session,
        sectionId,
        transaction: tx,
      );
      if (section == null) {
        throw AppException(
          code: 'SECTION_NOT_FOUND',
          message: 'Không tìm thấy lớp học phần.',
        );
      }
      if (target == 'OPEN') {
        final slots = await TimetableSlot.db.find(
          session,
          where: (t) => t.courseSectionId.equals(sectionId),
          transaction: tx,
        );
        if (slots.isEmpty) {
          throw AppException(
            code: 'SECTION_INCOMPLETE',
            message: 'Lớp phải có lịch học trước khi mở.',
          );
        }
      }
      if (target == 'CANCELLED') {
        final enrollments = await Enrollment.db.find(
          session,
          where: (t) =>
              t.sectionId.equals(sectionId) & t.status.equals('ENROLLED'),
          transaction: tx,
        );
        for (final enrollment in enrollments) {
          await Enrollment.db.updateRow(
            session,
            enrollment.copyWith(
              status: 'SECTION_CANCELLED',
              cancelledAt: DateTime.now().toUtc(),
            ),
            transaction: tx,
          );
        }
      }
      await CourseSection.db.updateRow(
        session,
        section.copyWith(status: target, updatedAt: DateTime.now().toUtc()),
        transaction: tx,
      );
    });
  }

  static Future<CourseSectionDto> toDto(
    Session session,
    CourseSection section,
  ) async {
    final course = await Course.db.findById(session, section.courseId);
    final term = await AcademicTerm.db.findById(session, section.termId);
    final lecturer = await Lecturer.db.findById(session, section.lecturerId);
    if (course == null ||
        term == null ||
        lecturer == null ||
        section.id == null) {
      throw StateError('Lớp học phần tham chiếu dữ liệu không tồn tại.');
    }
    final account = await UserAccount.db.findById(
      session,
      lecturer.userAccountId,
    );
    final slots = await TimetableSlot.db.find(
      session,
      where: (t) => t.courseSectionId.equals(section.id!),
      orderByList: (t) => [
        Order(column: t.dayOfWeek),
        Order(column: t.startPeriod),
      ],
    );
    final currentEnrollment = await Enrollment.db.count(
      session,
      where: (t) =>
          t.sectionId.equals(section.id!) & t.status.equals('ENROLLED'),
    );
    final timetable = <TimetableSlotDto>[];
    for (final slot in slots) {
      timetable.add(
        TimetableSlotDto(
          id: slot.id,
          dayOfWeek: slot.dayOfWeek,
          startPeriod: slot.startPeriod,
          endPeriod: slot.endPeriod,
          room: slot.room,
        ),
      );
    }
    return CourseSectionDto(
      id: section.id!,
      sectionCode: section.sectionCode,
      courseId: course.id!,
      courseCode: course.code,
      courseName: course.name,
      credits: course.credits,
      termId: term.id!,
      academicYear: term.academicYear,
      termName: term.termName,
      teachingPhase: section.teachingPhase,
      lecturerId: lecturer.id!,
      lecturerCode: lecturer.lecturerCode,
      lecturerName: account?.name ?? account?.schoolEmail,
      capacity: section.capacity,
      minimumEnrollment: section.minimumEnrollment ?? 0,
      reservedSeats: section.reservedSeats,
      currentEnrollment: currentEnrollment,
      availableSeats: section.capacity > currentEnrollment
          ? section.capacity - currentEnrollment
          : 0,
      autoAssignmentCapacity: section.capacity - section.reservedSeats,
      status: section.status,
      gradeEntryStartAt: section.gradeEntryStartAt,
      gradeEntryEndAt: section.gradeEntryEndAt,
      gradeExtensionRequestedAt: section.gradeExtensionRequestedAt,
      timetable: timetable,
    );
  }

  static void _validateBasic(
    CourseSectionInput input, {
    required bool isCreate,
  }) {
    final hasInvalidId =
        (isCreate && input.id != null) || (!isCreate && input.id == null);
    if (hasInvalidId) {
      throw AppException(
        code: 'INVALID_ID',
        message: 'ID lớp học phần không hợp lệ.',
      );
    }
    if (input.teachingPhase != 1 && input.teachingPhase != 2) {
      throw AppException(
        code: 'INVALID_TEACHING_PHASE',
        message: 'Đợt giảng dạy chỉ nhận 1 hoặc 2.',
      );
    }
    if (input.sectionCode.trim().isEmpty ||
        input.sectionCode.trim().length > 50) {
      throw AppException(
        code: 'INVALID_SECTION_CODE',
        message: 'Mã lớp học phần không hợp lệ.',
      );
    }
    if (input.capacity <= 0 ||
        input.minimumEnrollment < 0 ||
        input.minimumEnrollment > input.capacity ||
        input.reservedSeats < 0 ||
        input.reservedSeats > input.capacity) {
      throw AppException(
        code: 'INVALID_CAPACITY',
        message: 'Cấu hình sĩ số hoặc chỗ dự phòng không hợp lệ.',
      );
    }
    if (!validStatuses.contains(input.status.trim().toUpperCase())) {
      throw AppException(
        code: 'INVALID_SECTION_STATUS',
        message: 'Trạng thái lớp không hợp lệ.',
      );
    }
    if (input.status.trim().toUpperCase() == 'OPEN' &&
        input.timetable.isEmpty) {
      throw AppException(
        code: 'SECTION_INCOMPLETE',
        message: 'Lớp phải có lịch học trước khi mở.',
      );
    }
    for (final slot in input.timetable) {
      if (slot.dayOfWeek < 1 ||
          slot.dayOfWeek > 7 ||
          slot.startPeriod < 1 ||
          slot.endPeriod < slot.startPeriod) {
        throw AppException(
          code: 'INVALID_TIMETABLE',
          message: 'Ngày hoặc tiết học không hợp lệ.',
        );
      }
      if (slot.room.trim().isEmpty) {
        throw AppException(
          code: 'INVALID_ROOM',
          message: 'Phòng học là bắt buộc.',
        );
      }
    }
    for (var i = 0; i < input.timetable.length; i++) {
      for (var j = i + 1; j < input.timetable.length; j++) {
        if (_slotOverlap(input.timetable[i], input.timetable[j])) {
          throw AppException(
            code: 'SECTION_TIMETABLE_CONFLICT',
            message: 'Các buổi học trong cùng lớp bị trùng.',
          );
        }
      }
    }
  }

  static Future<void> _validateSchedule(
    Session session, {
    required AcademicTerm term,
    required int teachingPhase,
    required int lecturerId,
    required int? sectionId,
    required List<TimetableSlotInput> slots,
    required Transaction transaction,
  }) async {
    if (slots.isEmpty) return;
    final otherSections = await CourseSection.db.find(
      session,
      where: (t) =>
          t.lecturerId.equals(lecturerId) &
          t.status.notEquals('CANCELLED') &
          (sectionId == null ? t.id.notEquals(-1) : t.id.notEquals(sectionId)),
      transaction: transaction,
    );
    for (final other in otherSections) {
      final otherTerm = await AcademicTerm.db.findById(
        session,
        other.termId,
        transaction: transaction,
      );
      if (otherTerm == null ||
          !_rangesOverlap(
            _phaseRange(term, teachingPhase),
            _phaseRange(otherTerm, other.teachingPhase),
          )) {
        continue;
      }
      final otherSlots = await TimetableSlot.db.find(
        session,
        where: (t) => t.courseSectionId.equals(other.id!),
        transaction: transaction,
      );
      for (final slot in slots) {
        for (final otherSlot in otherSlots) {
          if (slot.dayOfWeek == otherSlot.dayOfWeek &&
              slot.startPeriod <= otherSlot.endPeriod &&
              otherSlot.startPeriod <= slot.endPeriod) {
            throw AppException(
              code: 'LECTURER_TIMETABLE_CONFLICT',
              message: 'Giảng viên bị trùng lịch với lớp ${other.sectionCode}.',
            );
          }
        }
      }
    }
  }

  static ({DateTime start, DateTime end}) _phaseRange(
    AcademicTerm term,
    int phase,
  ) {
    final start = phase == 1 ? term.phase1StartAt : term.phase2StartAt;
    final end = phase == 1 ? term.phase1EndAt : term.phase2EndAt;
    if (start == null || end == null) {
      throw AppException(
        code: 'TERM_PHASE_NOT_CONFIGURED',
        message: 'Học kỳ chưa cấu hình đầy đủ hai đợt giảng dạy.',
      );
    }
    return (start: start, end: end);
  }

  static bool _rangesOverlap(
    ({DateTime start, DateTime end}) a,
    ({DateTime start, DateTime end}) b,
  ) => !a.end.isBefore(b.start) && !b.end.isBefore(a.start);

  static bool _slotOverlap(TimetableSlotInput a, TimetableSlotInput b) =>
      a.dayOfWeek == b.dayOfWeek &&
      a.startPeriod <= b.endPeriod &&
      b.startPeriod <= a.endPeriod;
}
