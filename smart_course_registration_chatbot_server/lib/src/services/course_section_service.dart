import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'db_utils.dart';
import 'department_service.dart';
import 'enrollment_rules.dart';
import 'teaching_schedule_rules.dart';
import 'term_course_service.dart';
import 'app_errors.dart';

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
      // Khoa lop truoc (thu tu chung: lop -> hoc ky) de doc dung hoc ky cu.
      if (input.id != null) await lockSectionRow(session, tx, input.id!);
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
      requireTeachingPhaseRange(term, input.teachingPhase);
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
        gradeExtensionActivatedAt: existing?.gradeExtensionActivatedAt,
        gradeExtensionEndAt: existing?.gradeExtensionEndAt,
        gradeReopenStartAt: existing?.gradeReopenStartAt,
        gradeReopenEndAt: existing?.gradeReopenEndAt,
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

  /// Gioi han so lop trong mot lan tao hang loat.
  static const maxBatchCount = 50;

  /// Tao [CourseSectionBatchInput.count] lop DRAFT, chua co lich, cung mon,
  /// hoc ky, dot va cau hinh si so. Giang vien gan xoay vong theo
  /// `lecturerIds`; de rong thi server tu chon giang vien dung bo mon, it lop
  /// nhat. Moi giang vien phai dung bo mon cua mon. Ma lop `<tien to>-NN` noi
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
      requireTeachingPhaseRange(term, input.teachingPhase);
      final lecturerIds = input.lecturerIds.isEmpty
          ? await _autoLecturers(session, tx, input)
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
      final codes = await _nextSectionCodes(
        session,
        tx,
        termId: input.termId,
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
            status: 'DRAFT',
            createdAt: now,
            updatedAt: now,
          ),
      ];
      return CourseSection.db.insert(session, rows, transaction: tx);
    });
  }

  /// Tu chon giang vien cho tung lop khi Admin khong chi dinh: trong so giang
  /// vien duoc day mon (dung bo mon neu mon co gan bo mon), moi lop giao cho
  /// nguoi dang it lop nhat trong hoc ky; bang nhau thi theo thu tu uu tien.
  static Future<List<int>> _autoLecturers(
    Session session,
    Transaction tx,
    CourseSectionBatchInput input,
  ) async {
    final eligible = await DepartmentService.eligibleLecturers(
      session,
      courseId: input.courseId,
      termId: input.termId,
      transaction: tx,
    );
    if (eligible.isEmpty) {
      throw AppException(
        code: 'NO_ELIGIBLE_LECTURER',
        message: 'Không có giảng viên đang hoạt động thuộc bộ môn của môn này.',
      );
    }
    final load = [for (final l in eligible) l.sectionCountInTerm];
    final picked = <int>[];
    for (var n = 0; n < input.count; n++) {
      var best = 0;
      for (var i = 1; i < eligible.length; i++) {
        if (load[i] < load[best]) best = i;
      }
      picked.add(eligible[best].lecturerId);
      load[best]++;
    }
    return picked;
  }

  /// [count] ma `<prefix>-NN` chua dung trong hoc ky, bat dau sau so thu tu
  /// lon nhat dang co cua cung tien to (ke ca lop da huy).
  static Future<List<String>> _nextSectionCodes(
    Session session,
    Transaction tx, {
    required int termId,
    required String prefix,
    required int count,
  }) async {
    final existing = await CourseSection.db.find(
      session,
      where: (t) => t.termId.equals(termId),
      transaction: tx,
    );
    final used = {for (final s in existing) s.sectionCode};
    final pattern = RegExp('^${RegExp.escape(prefix)}-(\\d+)\$');
    var next = 1;
    for (final code in used) {
      final match = pattern.firstMatch(code);
      if (match == null) continue;
      final number = int.parse(match.group(1)!);
      if (number >= next) next = number + 1;
    }
    final codes = <String>[];
    while (codes.length < count) {
      final code = '$prefix-${next.toString().padLeft(2, '0')}';
      next++;
      if (used.contains(code)) continue;
      codes.add(code);
    }
    return codes;
  }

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
      final section = await requireSection(session, sectionId, transaction: tx);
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

  static Future<void> _validateSchedule(
    Session session, {
    required AcademicTerm term,
    required int teachingPhase,
    required int lecturerId,
    required int? sectionId,
    required List<TimetableSlotDto> slots,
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
    final conflict = await findScheduleConflict(
      session,
      range: requireTeachingPhaseRange(term, teachingPhase),
      slots: slots.map(timetableSlotDto).toList(),
      others: otherSections,
      transaction: transaction,
    );
    if (conflict != null) {
      throw AppException(
        code: 'LECTURER_TIMETABLE_CONFLICT',
        message: 'Giảng viên bị trùng lịch với lớp ${conflict.sectionCode}.',
      );
    }
  }
}
