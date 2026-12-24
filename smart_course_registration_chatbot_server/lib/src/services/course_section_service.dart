import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'app_errors.dart';
import 'course_facts_service.dart';
import 'db_utils.dart';
import 'department_service.dart';
import 'enrollment_rules.dart';
import 'lecturer_load_service.dart';
import 'schedule_book.dart';
import 'section_open_rules.dart';
import 'teaching_schedule_rules.dart';
import 'term_course_service.dart';
import 'term_planning_rules.dart';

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
      // Thu tu khoa chung: sinh vien -> lop -> hoc ky. Khoa sinh vien cua lop
      // de ho khong dang ky lop khac trong luc kiem tra trung lich.
      if (input.id != null) {
        await lockStudentRows(session, tx, {
          for (final e in await _activeEnrollments(session, tx, input.id!))
            e.studentId,
        });
        await lockSectionRow(session, tx, input.id!);
      }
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
      // Client cu khong gui hinh thuc hoc: giu nguyen gia tri dang luu.
      final deliveryMode = requireDeliveryMode(
        input.deliveryMode ?? existing?.deliveryMode ?? kDeliveryOnsite,
      );
      final isOnline = deliveryMode == kDeliveryOnline;
      final slots = [
        for (final slot in input.timetable)
          (
            slot: timetableSlotDto(slot),
            room: isOnline ? '' : normalizeRoom(slot.room),
          ),
      ];
      if (!isOnline && slots.any((s) => s.room.isEmpty)) {
        throw AppException(
          code: 'INVALID_ROOM',
          message: 'Phòng học là bắt buộc.',
        );
      }
      // F10/F11: khoa hoc ky dich (va hoc ky cu neu chuyen lop) theo id tang
      // dan, cung quy tac voi saveTermCourses, de "bo mon khoi hoc ky" va
      // "tao lop cho mon do" khong the cung commit.
      final termIdsToLock = {input.termId, ?existing?.termId}.toList()..sort();
      for (final termId in termIdsToLock) {
        await lockTermRow(session, tx, termId);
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
      if (course == null) {
        throw AppException(
          code: 'COURSE_NOT_FOUND',
          message: 'Môn học không tồn tại.',
        );
      }
      if (term == null) {
        throw AppException(
          code: 'TERM_NOT_FOUND',
          message: 'Không tìm thấy học kỳ.',
        );
      }
      // Chi kiem tra mon/hoc ky khi tao lop hoac doi mon/hoc ky; sua thong tin
      // khac cua lop cu (ke ca khi mon da ngung hoat dong) van duoc phep.
      final offeringChanged =
          existing == null ||
          existing.termId != input.termId ||
          existing.courseId != input.courseId;
      if (offeringChanged) {
        if (!course.isActive) {
          throw AppException(
            code: 'COURSE_INACTIVE',
            message: 'Môn học đã ngừng hoạt động.',
          );
        }
        await TermCourseService.requireOffered(
          session,
          input.termId,
          input.courseId,
          transaction: tx,
        );
      }
      final lecturer = await _requireAvailableLecturer(
        session,
        input.lecturerId,
        tx,
      );
      // Chi kiem tra bo mon khi phan cong moi (tao lop, doi giang vien hoac
      // doi mon); lop cu phan cong truoc quy tac van sua duoc thong tin khac.
      if (existing == null ||
          existing.lecturerId != input.lecturerId ||
          existing.courseId != input.courseId) {
        await DepartmentService.requireCanTeach(
          session,
          lecturer: lecturer,
          course: course,
          transaction: tx,
        );
      }
      final range = requireTeachingPhaseRange(term, input.teachingPhase);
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
        deliveryMode: deliveryMode,
        status: input.status.trim().toUpperCase(),
        // Sua lop da huy giu ly do cu; mo lai lop thi xoa ly do (nhu changeStatus).
        cancelReason: input.status.trim().toUpperCase() == 'CANCELLED'
            ? existing?.cancelReason
            : null,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
        gradeEntryStartAt: existing?.gradeEntryStartAt,
        gradeEntryEndAt: existing?.gradeEntryEndAt,
        gradeExtensionRequestedAt: existing?.gradeExtensionRequestedAt,
        gradeExtensionActivatedAt: existing?.gradeExtensionActivatedAt,
        gradeExtensionEndAt: existing?.gradeExtensionEndAt,
        gradeReopenStartAt: existing?.gradeReopenStartAt,
        gradeReopenEndAt: existing?.gradeReopenEndAt,
      );
      if (existing != null) {
        await _requireStatusChange(session, tx, existing, row.status);
      }
      if (existing != null && row.status != 'CANCELLED') {
        await _requireSeatsForEnrolled(session, tx, existing, row);
        await _requireNoStudentConflict(session, tx, existing, row, range, [
          for (final s in slots) s.slot,
        ]);
      }
      final rules = await SectionOpenRules.load(
        session,
        term,
        {input.courseId},
        transaction: tx,
      );
      // Lop truc tuyen cu cua mon vua bi danh dau chi hoc truc tiep van sua
      // duoc khi da qua giai doan dang ky.
      final choosesOnline =
          isOnline &&
          (offeringChanged ||
              existing.deliveryMode != kDeliveryOnline ||
              row.status == 'DRAFT' ||
              row.status == 'OPEN');
      if (choosesOnline) throwIfProblem(rules.onlineProblem(input.courseId));
      _requireNoOverlap(rules.book, row, range, slots);
      if (row.status == 'OPEN') {
        throwIfProblem(rules.openProblem(row, slots));
      }
      CourseSection saved;
      if (isCreate) {
        saved = await CourseSection.db.insertRow(session, row, transaction: tx);
      } else {
        saved = await CourseSection.db.updateRow(session, row, transaction: tx);
        // Huy lop qua form sua cung huy dang ky nhu cancelSection, de sinh
        // vien thay thong bao huy lop va dang ky duoc lop khac cua mon.
        if (saved.status == 'CANCELLED' && existing!.status != 'CANCELLED') {
          await _cancelSectionEnrollments(session, tx, saved.id!);
        }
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
        for (final (:slot, :room) in slots) {
          timetable.add(
            TimetableSlot(
              courseSectionId: saved.id!,
              dayOfWeek: slot.day,
              startPeriod: slot.start,
              endPeriod: slot.end,
              room: room,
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

  /// Gioi han so lop trong mot lan tao hang loat.
  static const maxBatchCount = 50;

  /// Tao [CourseSectionBatchInput.count] lop DRAFT, chua co lich, cung mon,
  /// hoc ky, dot va cau hinh si so. Giang vien gan xoay vong theo
  /// `lecturerIds`; de rong thi server tu chon giang vien dung bo mon, it tiet
  /// day moi tuan nhat o dot cua lop. Moi giang vien phai dung bo mon cua mon. Ma lop `<tien to>-NN` noi
  /// tiep so lon nhat da co trong hoc ky. Mot transaction: loi bat ky thi
  /// khong tao lop nao.
  static Future<List<CourseSection>> createBatch(
    Session session,
    CourseSectionBatchInput input,
  ) async {
    if (input.count < 1 || input.count > maxBatchCount) {
      throw AppException(
        code: 'INVALID_BATCH_COUNT',
        message: 'Số lớp cần tạo phải từ 1 đến $maxBatchCount.',
      );
    }
    if (input.lecturerIds.any((id) => id <= 0)) {
      throw AppException(
        code: 'LECTURER_NOT_AVAILABLE',
        message: 'Giảng viên không tồn tại hoặc không hoạt động.',
      );
    }
    if (input.teachingPhase != 1 && input.teachingPhase != 2) {
      throw AppException(
        code: 'INVALID_TEACHING_PHASE',
        message: 'Đợt giảng dạy chỉ nhận 1 hoặc 2.',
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
    final customPrefix = input.sectionCodePrefix?.trim().toUpperCase() ?? '';
    if (customPrefix.length > 40) {
      throw AppException(
        code: 'INVALID_SECTION_CODE',
        message: 'Tiền tố mã lớp tối đa 40 ký tự.',
      );
    }
    final deliveryMode = requireDeliveryMode(
      input.deliveryMode ?? kDeliveryOnsite,
    );

    return session.db.transaction((tx) async {
      // Cung thu tu khoa voi save/saveTermCourses.
      await lockTermRow(session, tx, input.termId);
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
      if (course == null) {
        throw AppException(
          code: 'COURSE_NOT_FOUND',
          message: 'Môn học không tồn tại.',
        );
      }
      if (term == null) {
        throw AppException(
          code: 'TERM_NOT_FOUND',
          message: 'Không tìm thấy học kỳ.',
        );
      }
      if (!course.isActive) {
        throw AppException(
          code: 'COURSE_INACTIVE',
          message: 'Môn học đã ngừng hoạt động.',
        );
      }
      await TermCourseService.requireOffered(
        session,
        input.termId,
        input.courseId,
        transaction: tx,
      );
      final range = requireTeachingPhaseRange(term, input.teachingPhase);
      final lecturerIds = input.lecturerIds.isEmpty
          ? await _autoLecturers(session, tx, input, term, range)
          : input.lecturerIds;
      for (final lecturerId in lecturerIds.toSet()) {
        final lecturer = await _requireAvailableLecturer(
          session,
          lecturerId,
          tx,
        );
        await DepartmentService.requireCanTeach(
          session,
          lecturer: lecturer,
          course: course,
          transaction: tx,
        );
      }

      final prefix = customPrefix.isEmpty
          ? course.code.trim().toUpperCase()
          : customPrefix;
      final codes = nextSectionCodes(
        await sectionCodesInTerm(session, input.termId, transaction: tx),
        prefix: prefix,
        count: input.count,
      );
      final now = DateTime.now().toUtc();
      final rows = [
        for (var i = 0; i < codes.length; i++)
          CourseSection(
            courseId: input.courseId,
            termId: input.termId,
            teachingPhase: input.teachingPhase,
            lecturerId: lecturerIds[i % lecturerIds.length],
            sectionCode: codes[i],
            capacity: input.capacity,
            minimumEnrollment: input.minimumEnrollment,
            reservedSeats: input.reservedSeats,
            deliveryMode: deliveryMode,
            status: 'DRAFT',
            createdAt: now,
            updatedAt: now,
          ),
      ];
      return CourseSection.db.insert(session, rows, transaction: tx);
    });
  }

  /// Tu chon giang vien cho tung lop khi Admin khong chi dinh: trong so giang
  /// vien duoc day mon, moi lop giao cho nguoi it tiet/tuan nhat o dot cua lop
  /// (R15). Lop chua co lich nen tiet/tuan la so uoc luong.
  static Future<List<int>> _autoLecturers(
    Session session,
    Transaction tx,
    CourseSectionBatchInput input,
    AcademicTerm term,
    TeachingPhaseRange range,
  ) async {
    final facts = (await CourseFactsService.load(
      session,
      {input.courseId},
      transaction: tx,
    ))[input.courseId]!;
    final eligible = [
      for (final l in await loadActiveLecturers(session, transaction: tx))
        if (facts.canTeach(l.departmentId)) l,
    ];
    if (eligible.isEmpty) {
      throw AppException(
        code: 'NO_ELIGIBLE_LECTURER',
        message: 'Không có giảng viên đang hoạt động thuộc bộ môn của môn này.',
      );
    }
    final loads = await LecturerLoads.load(
      session,
      await ScheduleBook.load(session, term, transaction: tx),
      transaction: tx,
    );
    final weekly = facts.estimatedWeeklyPeriods(range);
    final picked = <int>[];
    for (var n = 0; n < input.count; n++) {
      final best = loads.rank(eligible, input.teachingPhase).first;
      loads.of(best.id, input.teachingPhase).add(weekly, isEstimate: true);
      picked.add(best.id);
    }
    return picked;
  }

  /// Moi ma lop da dung trong hoc ky, ke ca lop da huy.
  static Future<Set<String>> sectionCodesInTerm(
    Session session,
    int termId, {
    Transaction? transaction,
  }) async => {
    for (final s in await CourseSection.db.find(
      session,
      where: (t) => t.termId.equals(termId),
      transaction: transaction,
    ))
      s.sectionCode,
  };

  static Future<Lecturer> _requireAvailableLecturer(
    Session session,
    int lecturerId,
    Transaction tx,
  ) async {
    final lecturer = await Lecturer.db.findById(
      session,
      lecturerId,
      transaction: tx,
    );
    final account = lecturer == null
        ? null
        : await UserAccount.db.findById(
            session,
            lecturer.userAccountId,
            transaction: tx,
          );
    if (lecturer == null ||
        lecturer.teachingStatus != LecturerStatus.active ||
        account?.role != AccountRole.lecturer ||
        account?.status != AccountStatus.active) {
      throw AppException(
        code: 'LECTURER_NOT_AVAILABLE',
        message: 'Giảng viên không tồn tại hoặc không hoạt động.',
      );
    }
    return lecturer;
  }

  static Future<List<Enrollment>> _activeEnrollments(
    Session session,
    Transaction tx,
    int sectionId,
  ) => Enrollment.db.find(
    session,
    where: (t) => t.sectionId.equals(sectionId) & t.status.equals('ENROLLED'),
    transaction: tx,
  );

  /// N01: lop da huy co dang ky bi huy theo lop thi khong mo lai duoc, vi cac
  /// sinh vien do da duoc bao huy va co the da chon lop khac. Lop con sinh vien
  /// khong dua ve nhap duoc, vi lop nhap khong hien cho sinh vien.
  static Future<void> _requireStatusChange(
    Session session,
    Transaction tx,
    CourseSection section,
    String target,
  ) async {
    if (section.status == target) return;
    if (section.status == 'CANCELLED') {
      final cancelled = await Enrollment.db.count(
        session,
        where: (t) =>
            t.sectionId.equals(section.id!) &
            t.status.equals('SECTION_CANCELLED'),
        transaction: tx,
      );
      if (cancelled > 0) {
        throw AppException(
          code: 'INVALID_SECTION_STATUS',
          message:
              'Lớp đã hủy cùng $cancelled đăng ký của sinh viên nên không thể '
              'mở lại. Hãy tạo lớp học phần mới.',
        );
      }
    }
    if (target == 'DRAFT') {
      final enrolled = await countEnrolled(
        session,
        section.id!,
        transaction: tx,
      );
      if (enrolled > 0) {
        throw AppException(
          code: 'INVALID_SECTION_STATUS',
          message:
              'Lớp đang có $enrolled sinh viên, không thể chuyển về bản nháp.',
        );
      }
    }
  }

  /// Khong giam si so toi da xuong duoi so sinh vien dang co trong lop. Lop cu
  /// da vuot si so van sua duoc thong tin khac neu khong giam them.
  static Future<void> _requireSeatsForEnrolled(
    Session session,
    Transaction tx,
    CourseSection existing,
    CourseSection updated,
  ) async {
    if (updated.capacity >= existing.capacity) return;
    final enrolled = await countEnrolled(
      session,
      existing.id!,
      transaction: tx,
    );
    if (updated.capacity < enrolled) {
      throw AppException(
        code: 'INVALID_CAPACITY',
        message:
            'Lớp đang có $enrolled sinh viên, không thể giảm sĩ số tối đa '
            'xuống ${updated.capacity}.',
      );
    }
  }

  /// So sinh vien neu ten trong thong bao trung lich.
  static const _listedStudents = 10;

  /// Doi lich, dot hoc hoac hoc ky cua lop khong duoc lam trung lich cua sinh
  /// vien dang hoc lop. Chi xet khi lich that su doi.
  static Future<void> _requireNoStudentConflict(
    Session session,
    Transaction tx,
    CourseSection existing,
    CourseSection updated,
    TeachingPhaseRange range,
    List<WeeklySlot> slots,
  ) async {
    final oldSlots = {
      for (final s in await _roomSlots(session, existing.id!, tx)) s.slot,
    };
    final unchanged =
        existing.termId == updated.termId &&
        existing.teachingPhase == updated.teachingPhase &&
        oldSlots.containsAll(slots);
    if (unchanged) return;
    final studentIds = {
      for (final e in await _activeEnrollments(session, tx, existing.id!))
        e.studentId,
    };
    if (studentIds.isEmpty) return;

    final others = await Enrollment.db.find(
      session,
      where: (t) =>
          t.studentId.inSet(studentIds) &
          t.sectionId.notEquals(existing.id!) &
          t.status.equals('ENROLLED'),
      transaction: tx,
    );
    if (others.isEmpty) return;
    final sections = await CourseSection.db.find(
      session,
      where: (t) => t.id.inSet(<int>{for (final e in others) e.sectionId}),
      transaction: tx,
    );
    final clashing = <int, String>{};
    for (final section in sections) {
      final conflict = await findScheduleConflict(
        session,
        range: range,
        slots: slots,
        others: [section],
        transaction: tx,
      );
      if (conflict != null) clashing[section.id!] = section.sectionCode;
    }
    final byStudent = <int, String>{
      for (final e in others) e.studentId: ?clashing[e.sectionId],
    };
    if (byStudent.isEmpty) return;
    final students = await Student.db.find(
      session,
      where: (t) => t.id.inSet(byStudent.keys.toSet()),
      orderBy: (t) => t.studentCode,
      transaction: tx,
    );
    final more = students.length - _listedStudents;
    final listed = students
        .take(_listedStudents)
        .map((s) => '${s.studentCode} (lớp ${byStudent[s.id]})')
        .join(', ');
    throw AppException(
      code: 'STUDENT_TIMETABLE_CONFLICT',
      message:
          'Lịch mới trùng với lớp khác của ${students.length} sinh viên đang '
          'học lớp này: $listed${more > 0 ? ' và $more sinh viên khác' : ''}.',
    );
  }

  /// Chuyen dang ky con hieu luc (ENROLLED) cua lop sang SECTION_CANCELLED.
  static Future<void> _cancelSectionEnrollments(
    Session session,
    Transaction tx,
    int sectionId,
  ) async {
    final enrollments = await _activeEnrollments(session, tx, sectionId);
    final now = DateTime.now().toUtc();
    for (final enrollment in enrollments) {
      await Enrollment.db.updateRow(
        session,
        enrollment.copyWith(status: 'SECTION_CANCELLED', cancelledAt: now),
        transaction: tx,
      );
    }
  }

  /// Do dai toi da cua ly do huy lop.
  static const maxCancelReasonLength = 500;

  /// [cancelReason] chi dung khi chuyen sang CANCELLED (rong = khong ghi);
  /// chuyen sang trang thai khac thi xoa ly do cu.
  static Future<void> changeStatus(
    Session session,
    int sectionId,
    String status, {
    String? cancelReason,
  }) async {
    final target = status.toUpperCase();
    if (!validStatuses.contains(target)) {
      throw AppException(
        code: 'INVALID_SECTION_STATUS',
        message: 'Trạng thái lớp không hợp lệ.',
      );
    }
    final reason = cancelReason?.trim() ?? '';
    if (reason.runes.length > maxCancelReasonLength) {
      throw AppException(
        code: 'INVALID_CANCEL_REASON',
        message: 'Lý do hủy lớp tối đa $maxCancelReasonLength ký tự.',
      );
    }
    await session.db.transaction((tx) async {
      await lockSectionRow(session, tx, sectionId);
      final section = await requireSection(session, sectionId, transaction: tx);
      await _requireStatusChange(session, tx, section, target);
      if (target == 'OPEN') {
        // Khoa hoc ky de hai Admin khong cung lay mot phong.
        await lockTermRow(session, tx, section.termId);
        final rules = await SectionOpenRules.load(
          session,
          await requireTerm(session, section.termId, transaction: tx),
          {section.courseId},
          transaction: tx,
        );
        throwIfProblem(
          rules.openProblem(
            section,
            await _roomSlots(session, sectionId, tx),
          ),
        );
      }
      if (target == 'CANCELLED') {
        await _cancelSectionEnrollments(session, tx, sectionId);
      }
      await CourseSection.db.updateRow(
        session,
        section.copyWith(
          status: target,
          cancelReason: target == 'CANCELLED' && reason.isNotEmpty
              ? reason
              : null,
          updatedAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );
    });
  }

  /// Mo nhieu lop DRAFT cua hoc ky trong mot lan; [sectionIds] rong = moi lop
  /// DRAFT. Lop chua du dieu kien duoc bo qua kem ly do, cac lop khac van mo.
  static Future<BulkStatusResult> openSections(
    Session session,
    int termId,
    List<int> sectionIds,
  ) => session.db.transaction((tx) async {
    await requireTerm(session, termId, transaction: tx);
    final requested = sectionIds.toSet();
    final targets = await CourseSection.db.find(
      session,
      where: (t) {
        final ofTerm = t.termId.equals(termId);
        return requested.isEmpty
            ? ofTerm & t.status.equals('DRAFT')
            : ofTerm & t.id.inSet(requested);
      },
      transaction: tx,
    );
    if (targets.length < requested.length) {
      failWith(
        'SECTION_NOT_FOUND',
        'Có lớp không tồn tại hoặc không thuộc học kỳ này.',
      );
    }
    final ids = {for (final s in targets) s.id!};
    await lockSectionRows(session, tx, ids);
    await lockTermRow(session, tx, termId);
    final rules = await SectionOpenRules.load(
      session,
      await requireTerm(session, termId, transaction: tx),
      {for (final s in targets) s.courseId},
      transaction: tx,
    );
    final booked = {for (final s in rules.book.ofTerm) s.id: s};
    // Doc lai sau khi khoa: trang thai co the vua doi.
    final sections = ids.isEmpty
        ? <CourseSection>[]
        : await CourseSection.db.find(
            session,
            where: (t) => t.id.inSet(ids),
            orderBy: (t) => t.sectionCode,
            transaction: tx,
          );
    final now = DateTime.now().toUtc();
    final opened = <CourseSection>[];
    final skipped = <BulkStatusSkipped>[];
    for (final section in sections) {
      final entry = booked[section.id];
      final problem = section.status != 'DRAFT'
          ? (
              code: 'INVALID_SECTION_STATUS',
              message: 'Lớp không ở trạng thái nháp.',
            )
          : rules.openProblem(section, entry?.slots ?? const []);
      if (problem != null) {
        skipped.add(
          BulkStatusSkipped(
            sectionId: section.id!,
            sectionCode: section.sectionCode,
            reasonCode: problem.code,
            reason: problem.message,
          ),
        );
        continue;
      }
      final open = section.copyWith(status: 'OPEN', updatedAt: now);
      // Lop vua mo giu phong va giang vien so voi cac lop xet sau.
      entry!.section = open;
      opened.add(open);
    }
    if (opened.isNotEmpty) {
      await CourseSection.db.update(session, opened, transaction: tx);
    }
    return BulkStatusResult(
      opened: [for (final s in opened) s.sectionCode],
      skipped: skipped,
    );
  });

  static Future<List<RoomSlot>> _roomSlots(
    Session session,
    int sectionId,
    Transaction tx,
  ) async => [
    for (final slot in await TimetableSlot.db.find(
      session,
      where: (t) => t.courseSectionId.equals(sectionId),
      transaction: tx,
    ))
      (slot: timetableSlot(slot), room: normalizeRoom(slot.room)),
  ];

  static Future<CourseSectionDto> toDto(
    Session session,
    CourseSection section,
  ) async => (await toDtos(session, [section])).single;

  /// Chuyen nhieu lop sang DTO, giu nguyen thu tu dau vao.
  /// Tai du lieu lien quan theo lo (so truy van khong phu thuoc so lop).
  static Future<List<CourseSectionDto>> toDtos(
    Session session,
    List<CourseSection> sections,
  ) async {
    if (sections.isEmpty) return [];
    if (sections.any((s) => s.id == null)) {
      throw StateError('Lớp học phần tham chiếu dữ liệu không tồn tại.');
    }
    final sectionIds = {for (final s in sections) s.id!};
    final courses = await _byId(
      Course.db.find(
        session,
        where: (t) => t.id.inSet(<int>{for (final s in sections) s.courseId}),
      ),
      (c) => c.id!,
    );
    final terms = await _byId(
      AcademicTerm.db.find(
        session,
        where: (t) => t.id.inSet(<int>{for (final s in sections) s.termId}),
      ),
      (t) => t.id!,
    );
    final lecturers = await _byId(
      Lecturer.db.find(
        session,
        where: (t) => t.id.inSet(<int>{for (final s in sections) s.lecturerId}),
      ),
      (l) => l.id!,
    );
    final accountIds = {for (final l in lecturers.values) l.userAccountId};
    final accounts = await _byId(
      UserAccount.db.find(session, where: (t) => t.id.inSet(accountIds)),
      (a) => a.id!,
    );
    final slotsBySection = <int, List<TimetableSlotDto>>{};
    final slots = await TimetableSlot.db.find(
      session,
      where: (t) => t.courseSectionId.inSet(sectionIds),
      orderByList: (t) => [
        Order(column: t.dayOfWeek),
        Order(column: t.startPeriod),
      ],
    );
    for (final slot in slots) {
      slotsBySection
          .putIfAbsent(slot.courseSectionId, () => [])
          .add(
            TimetableSlotDto(
              id: slot.id,
              dayOfWeek: slot.dayOfWeek,
              startPeriod: slot.startPeriod,
              endPeriod: slot.endPeriod,
              room: slot.room,
            ),
          );
    }
    final enrolledCounts = await countEnrolledBySection(session, sectionIds);

    return [
      for (final section in sections)
        _dto(
          section,
          course: courses[section.courseId],
          term: terms[section.termId],
          lecturer: lecturers[section.lecturerId],
          accounts: accounts,
          timetable: slotsBySection[section.id] ?? [],
          currentEnrollment: enrolledCounts[section.id] ?? 0,
        ),
    ];
  }

  static Future<Map<int, T>> _byId<T>(
    Future<List<T>> rows,
    int Function(T row) id,
  ) async => {for (final row in await rows) id(row): row};

  static CourseSectionDto _dto(
    CourseSection section, {
    required Course? course,
    required AcademicTerm? term,
    required Lecturer? lecturer,
    required Map<int, UserAccount> accounts,
    required List<TimetableSlotDto> timetable,
    required int currentEnrollment,
  }) {
    if (course == null || term == null || lecturer == null) {
      throw StateError('Lớp học phần tham chiếu dữ liệu không tồn tại.');
    }
    final account = accounts[lecturer.userAccountId];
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
      deliveryMode: section.deliveryMode,
      status: section.status,
      cancelReason: section.status == 'CANCELLED' ? section.cancelReason : null,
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
      if (!isValidWeeklySlot(timetableSlotDto(slot))) {
        throw AppException(
          code: 'INVALID_TIMETABLE',
          message: kInvalidTimetableMessage,
        );
      }
    }
    for (var i = 0; i < input.timetable.length; i++) {
      for (var j = i + 1; j < input.timetable.length; j++) {
        if (weeklySlotsOverlap(
          timetableSlotDto(input.timetable[i]),
          timetableSlotDto(input.timetable[j]),
        )) {
          throw AppException(
            code: 'SECTION_TIMETABLE_CONFLICT',
            message: 'Các buổi học trong cùng lớp bị trùng.',
          );
        }
      }
    }
  }

  /// Giang vien va phong khong duoc trung gio voi lop khac, ke ca lop nhap.
  static void _requireNoOverlap(
    ScheduleBook book,
    CourseSection row,
    TeachingPhaseRange range,
    List<RoomSlot> slots,
  ) {
    final busy = book.lecturerConflict(
      lecturerId: row.lecturerId,
      range: range,
      slots: [for (final s in slots) s.slot],
      exceptSectionId: row.id,
    );
    if (busy != null) {
      throwIfProblem(SectionOpenRules.lecturerConflict(busy.sectionCode));
    }
    if (row.status == 'CANCELLED' || row.status == 'COMPLETED') return;
    final taken = book.roomConflict(
      teachingPhase: row.teachingPhase,
      slots: slots,
      exceptSectionId: row.id,
    );
    if (taken != null) {
      throwIfProblem(
        SectionOpenRules.roomConflict(taken.room, taken.section.sectionCode),
      );
    }
  }
}
