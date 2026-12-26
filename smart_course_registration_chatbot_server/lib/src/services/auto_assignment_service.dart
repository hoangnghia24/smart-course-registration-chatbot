import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'assignment_groups.dart';
import 'cohort_demand_service.dart';
import 'db_utils.dart';
import 'enrollment_rules.dart';
import 'graduation_thesis_rules.dart';
import 'previous_term_grades.dart';
import 'registration_plan_rules.dart';
import 'prerequisite_rules.dart';
import 'section_open_rules.dart';
import 'teaching_schedule_rules.dart';
import 'term_auto_assignment_service.dart';
import 'term_planning_rules.dart';

/// Phan lop tu dong cho mot mon cua mot khoa, theo nhom ([assignGroups]). Ca hoc
/// ky: xem [TermAutoAssignmentService].
class AutoAssignmentService {
  static Future<AutoAssignmentResult> preview(
    Session session,
    AutoAssignmentRequest request,
  ) => _build(session, request, confirmed: false);

  /// Xếp lớp tự động phải xong trước khi đợt đăng ký 1 mở (giờ của năm 3+).
  static Future<AutoAssignmentResult> confirm(
    Session session,
    AutoAssignmentRequest request,
  ) async {
    final term = await AcademicTerm.db.findById(session, request.termId);
    if (term != null) requireAutoAssignmentOpen(term);
    return session.db.transaction((tx) async {
      // Use the same lock order as student registration so both paths count
      // committed enrollments before assigning the remaining seats.
      final students = await Student.db.find(
        session,
        where: (t) =>
            t.curriculumVersionId.equals(request.curriculumVersionId) &
            t.admissionYear.equals(request.admissionYear),
        transaction: tx,
      );
      final studentIds = students.map((s) => s.id!).toList();
      studentIds.sort();
      for (final id in studentIds) {
        await lockStudentRow(session, tx, id);
      }
      await lockSectionRows(
        session,
        tx,
        request.sectionIds.isEmpty
            ? await _courseSectionIds(session, request, tx)
            : request.sectionIds.toSet(),
      );
      final result = await _build(
        session,
        request,
        confirmed: true,
        transaction: tx,
      );
      for (final assignment in result.assignments) {
        final sectionId = assignment.sectionId;
        if (sectionId == null) continue;
        final duplicate = await Enrollment.db.findFirstRow(
          session,
          where: (t) =>
              t.studentId.equals(assignment.studentId) &
              t.sectionId.equals(sectionId) &
              t.status.equals('ENROLLED'),
          transaction: tx,
        );
        if (duplicate != null) continue;
        await Enrollment.db.insertRow(
          session,
          newEnrollment(
            studentId: assignment.studentId,
            sectionId: sectionId,
            enrollmentType: 'REGULAR',
            registrationOrigin: RegistrationOrigin.initial,
            source: EnrollmentSource.autoAssigned,
          ),
          transaction: tx,
        );
      }
      return result;
    });
  }

  static Future<AutoAssignmentResult> _build(
    Session session,
    AutoAssignmentRequest request, {
    required bool confirmed,
    Transaction? transaction,
  }) async {
    _validateRequest(request);
    final term = await AcademicTerm.db.findById(
      session,
      request.termId,
      transaction: transaction,
    );
    final course = await Course.db.findById(
      session,
      request.courseId,
      transaction: transaction,
    );
    final version = await CurriculumVersion.db.findById(
      session,
      request.curriculumVersionId,
      transaction: transaction,
    );
    if (term == null ||
        course == null ||
        version == null ||
        version.status != 'PUBLISHED') {
      throw AppException(
        code: 'AUTO_ASSIGNMENT_REFERENCE_NOT_FOUND',
        message: 'Học kỳ, môn học hoặc CTĐT không hợp lệ.',
      );
    }
    await requirePreviousTermGrades(session, term, transaction: transaction);
    final plannedSemester = resolveCohortPlannedSemester(
      request.admissionYear,
      version,
      term,
    );
    if (plannedSemester == null) {
      throw AppException(
        code: 'PLANNED_SEMESTER_UNRESOLVED',
        message:
            'Không xác định được học kỳ kế hoạch của khóa trong kỳ đã chọn.',
      );
    }
    if (request.plannedSemester != null &&
        request.plannedSemester != plannedSemester) {
      throw AppException(
        code: 'INVALID_AUTO_ASSIGNMENT_REQUEST',
        message:
            'Học kỳ kế hoạch không khớp khóa tuyển sinh và kỳ học đã chọn.',
      );
    }
    final curriculumItem = await CurriculumItem.db.findFirstRow(
      session,
      where: (t) =>
          t.curriculumVersionId.equals(request.curriculumVersionId) &
          t.courseId.equals(request.courseId) &
          t.semester.equals(plannedSemester),
      transaction: transaction,
    );
    final students = await Student.db.find(
      session,
      where: (t) =>
          t.curriculumVersionId.equals(request.curriculumVersionId) &
          t.admissionYear.equals(request.admissionYear),
      orderBy: (t) => t.studentCode,
      transaction: transaction,
    );
    final itemProblem = curriculumItem == null
        ? 'Môn không thuộc học kỳ CTĐT đã chọn.'
        : autoAssignmentItemProblem(curriculumItem);
    if (curriculumItem == null || itemProblem != null) {
      final reason = itemProblem!;
      final unassigned = [
        for (final student in students) _unassigned(student, reason),
      ];
      return AutoAssignmentResult(
        totalStudents: students.length,
        eligibleStudents: 0,
        assignedStudents: 0,
        unassignedStudents: students.length,
        sections: const [],
        assignments: const [],
        unassigned: unassigned,
        confirmed: confirmed,
        skippedSections: const [],
      );
    }

    final specializations = await SpecializationFilter.load(
      session,
      [curriculumItem],
      transaction: transaction,
    );
    final loaded = await _loadSections(session, request, transaction);
    final loadedIds = {for (final s in loaded) s.id!};
    final sectionSlots = <int, List<TimetableSlot>>{};
    if (loadedIds.isNotEmpty) {
      for (final slot in await TimetableSlot.db.find(
        session,
        where: (t) => t.courseSectionId.inSet(loadedIds),
        transaction: transaction,
      )) {
        sectionSlots.putIfAbsent(slot.courseSectionId, () => []).add(slot);
      }
    }
    final rules = await SectionOpenRules.load(
      session,
      term,
      {request.courseId},
      transaction: transaction,
    );
    final sections = <CourseSection>[];
    final skippedSections = <AutoAssignmentSkippedSection>[];
    for (final section in loaded) {
      final slots = sectionSlots[section.id!] ?? const <TimetableSlot>[];
      if (slots.isEmpty && request.sectionIds.isNotEmpty) {
        throw AppException(
          code: 'SECTION_INCOMPLETE',
          message: 'Lớp ${section.sectionCode} chưa có lịch học.',
        );
      }
      final problem = rules.assignProblem(section, [
        for (final slot in slots)
          (slot: timetableSlot(slot), room: normalizeRoom(slot.room)),
      ]);
      if (problem == null) {
        sections.add(section);
      } else {
        skippedSections.add(
          AutoAssignmentSkippedSection(
            sectionId: section.id!,
            sectionCode: section.sectionCode,
            reason: problem.message,
          ),
        );
      }
    }
    final enrolled = await countEnrolledBySection(
      session,
      {for (final s in sections) s.id!},
      transaction: transaction,
    );
    // Mon ke hoach khac cua khoa: lop da xep cho biet sinh vien thuoc nhom nao.
    final plannedIds = {
      request.courseId,
      for (final item in await CurriculumItem.db.find(
        session,
        where: (t) =>
            t.curriculumVersionId.equals(request.curriculumVersionId) &
            t.semester.equals(plannedSemester),
        transaction: transaction,
      ))
        item.courseId,
    };
    final booked = {for (final s in rules.book.sections) s.id: s};
    for (final section in sections) {
      // Dot chua cau hinh thi lop khong co trong lich: bao loi ro rang.
      if (!booked.containsKey(section.id)) {
        requireTeachingPhaseRange(term, section.teachingPhase);
      }
    }
    final indexes = streamIndexes(rules.book, plannedIds);
    final pool = {
      for (final MapEntry(key: id, value: index) in indexes.entries)
        id: PoolSection(booked[id]!, index, enrolled[id] ?? 0),
    };
    final usable = [for (final s in sections) pool[s.id]!];
    List<PoolSection> sectionsOf(int courseId) => courseId == request.courseId
        ? usable
        : [
            for (final s in pool.values)
              if (s.row.courseId == courseId) s,
          ];
    final thesis = await GraduationThesisRules.load(
      session,
      versionIds: {request.curriculumVersionId},
      courseIds: {request.courseId},
      transaction: transaction,
    );

    final prerequisites =
        (await prerequisiteRules(
          session,
          courseIds: {request.courseId},
          curriculumVersionId: request.curriculumVersionId,
          transaction: transaction,
        ))[request.courseId] ??
        const [];
    final assignments = <AutoAssignmentStudentResult>[];
    final unassigned = <AutoAssignmentStudentResult>[];
    // Nhom chi gom sinh vien cung chuyen nganh.
    final waiting = <int?, List<GroupMember>>{};
    final busy = <int, List<BusyTime>>{};

    for (final student in students) {
      if (student.academicStatus != 'STUDYING') {
        unassigned.add(
          _unassigned(student, 'Sinh viên không ở trạng thái được đăng ký.'),
        );
        continue;
      }
      if (!specializations.allows(curriculumItem, student)) {
        unassigned.add(
          _unassigned(student, 'Môn không thuộc chuyên ngành của sinh viên.'),
        );
        continue;
      }
      final (
        :enrollments,
        sections: sectionById,
      ) = await loadStudentEnrollments(
        session,
        student.id!,
        transaction: transaction,
      );
      final reason = await _studentIneligibilityReason(
        session,
        request,
        term,
        course,
        prerequisites,
        thesis,
        enrollments,
        sectionById,
        transaction,
      );
      if (reason != null) {
        unassigned.add(_unassigned(student, reason));
        continue;
      }
      final own = [
        for (final e in enrollments)
          if (e.status == 'ENROLLED') ?booked[e.sectionId],
      ];
      busy[student.id!] = [
        for (final s in own) (range: s.range, slots: s.slots),
      ];
      (waiting[student.specializationId] ??= []).add(
        GroupMember(
          studentId: student.id!,
          needs: {request.courseId},
          fixed: {
            for (final s in own) s.section.courseId: ?pool[s.id],
          },
        ),
      );
    }

    // Ca nhom vao cung mot lop, theo dung nhom cua cac mon da xep truoc.
    final seats = {
      for (final members in waiting.values)
        ...assignGroups(
          members,
          sectionsOf: sectionsOf,
          phaseOf: (id) =>
              id == request.courseId ? curriculumItem.teachingPhase : null,
        ),
    };
    for (final student in students) {
      final seat = seats[student.id]?[request.courseId];
      if (seat == null) continue;
      final selected = seat.section;
      if (selected == null) {
        unassigned.add(_unassigned(student, seat.problem!.message));
        continue;
      }
      if (busy[student.id]!.any(selected.overlaps)) {
        selected.assigned--;
        unassigned.add(
          _unassigned(student, 'Trùng lịch với các lớp đang học.'),
        );
        continue;
      }
      assignments.add(
        AutoAssignmentStudentResult(
          studentId: student.id!,
          studentCode: student.studentCode,
          sectionId: selected.id,
          sectionCode: selected.row.sectionCode,
        ),
      );
    }

    final sectionResults = [for (final s in usable) s.toDto()]
      ..sort((a, b) => a.sectionCode.compareTo(b.sectionCode));
    return AutoAssignmentResult(
      totalStudents: students.length,
      eligibleStudents: busy.length,
      assignedStudents: assignments.length,
      unassignedStudents: unassigned.length,
      sections: sectionResults,
      assignments: assignments,
      unassigned: unassigned,
      confirmed: confirmed,
      skippedSections: skippedSections,
    );
  }

  static void _validateRequest(AutoAssignmentRequest request) {
    if (request.termId <= 0 ||
        request.courseId <= 0 ||
        request.curriculumVersionId <= 0 ||
        request.admissionYear <= 0 ||
        (request.plannedSemester ?? 1) < 1 ||
        request.sectionIds.toSet().length != request.sectionIds.length) {
      throw AppException(
        code: 'INVALID_AUTO_ASSIGNMENT_REQUEST',
        message: 'Yêu cầu phân lớp không hợp lệ.',
      );
    }
  }

  /// Moi lop con nhan sinh vien cua mon trong hoc ky.
  static Future<Set<int>> _courseSectionIds(
    Session session,
    AutoAssignmentRequest request,
    Transaction? transaction,
  ) async => {
    for (final s in await CourseSection.db.find(
      session,
      where: (t) =>
          t.termId.equals(request.termId) &
          t.courseId.equals(request.courseId) &
          t.status.inSet({'DRAFT', 'OPEN', 'CLOSED'}),
      transaction: transaction,
    ))
      s.id!,
  };

  static Future<List<CourseSection>> _loadSections(
    Session session,
    AutoAssignmentRequest request,
    Transaction? transaction,
  ) async {
    if (request.sectionIds.isEmpty) {
      final ids = await _courseSectionIds(session, request, transaction);
      return ids.isEmpty
          ? []
          : CourseSection.db.find(
              session,
              where: (t) => t.id.inSet(ids),
              transaction: transaction,
            );
    }
    final sections = await CourseSection.db.find(
      session,
      where: (t) => t.id.inSet(request.sectionIds.toSet()),
      transaction: transaction,
    );
    if (sections.length != request.sectionIds.length ||
        sections.any(
          (s) =>
              s.termId != request.termId ||
              s.courseId != request.courseId ||
              s.status == 'CANCELLED' ||
              s.status == 'COMPLETED',
        )) {
      throw AppException(
        code: 'INVALID_AUTO_ASSIGNMENT_SECTIONS',
        message: 'Các lớp phải cùng môn, cùng học kỳ và còn sử dụng được.',
      );
    }
    return sections;
  }

  // Trả về lý do không thể phân lớp; null nghĩa là sinh viên đủ điều kiện.
  static Future<String?> _studentIneligibilityReason(
    Session session,
    AutoAssignmentRequest request,
    AcademicTerm term,
    Course course,
    List<PrerequisiteRule> prerequisites,
    GraduationThesisRules thesis,
    List<Enrollment> enrollments,
    Map<int, CourseSection> sectionById,
    Transaction? transaction,
  ) async {
    final passed = passedCourseIds(enrollments, sectionById);
    if (passed.contains(request.courseId)) {
      return 'Sinh viên đã học đạt môn này.';
    }

    if (hasActiveEnrollmentForCourse(
      enrollments,
      sectionById,
      courseId: request.courseId,
      termId: request.termId,
    )) {
      return 'Sinh viên đã có đăng ký môn này trong học kỳ.';
    }
    if (retakeCourseIds(enrollments, sectionById).contains(request.courseId)) {
      return 'Sinh viên thuộc diện học lại môn này, cần tự đăng ký.';
    }
    final missing = missingPrerequisites(
      prerequisites,
      passed: passed,
      current: currentCourseIds(enrollments, sectionById, request.termId),
    );
    if (missing.isNotEmpty) {
      return missing.every((r) => r.parallel)
          ? 'Chưa đáp ứng điều kiện tiên quyết: cần xếp lớp môn học trước '
                'cùng học kỳ trước.'
          : 'Chưa đáp ứng điều kiện tiên quyết.';
    }
    final thesisProblem = thesis.problem(
      request.courseId,
      request.curriculumVersionId,
      passed,
    );
    if (thesisProblem != null) return thesisProblem;

    final registeredCredits = await registeredCreditsForTerm(
      session,
      transaction,
      enrollments,
      sectionById,
      request.termId,
    );
    if (registeredCredits + course.credits > kMaxCreditsPerTerm) {
      return 'Vượt giới hạn ${kMaxCreditsPerTerm.toInt()} tín chỉ học kỳ.';
    }
    return null;
  }

  static AutoAssignmentStudentResult _unassigned(
    Student student,
    String reason,
  ) => AutoAssignmentStudentResult(
    studentId: student.id!,
    studentCode: student.studentCode,
    reason: reason,
  );
}
