import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'cohort_demand_service.dart';
import 'db_utils.dart';
import 'enrollment_rules.dart';
import 'previous_term_grades.dart';
import 'registration_plan_rules.dart';
import 'teaching_schedule_rules.dart';
import 'prerequisite_rules.dart';
import 'section_open_rules.dart';
import 'term_auto_assignment_service.dart';
import 'term_planning_rules.dart';

/// Phan lop tu dong cho mot mon cua mot khoa. Ca hoc ky: xem
/// [TermAutoAssignmentService].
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
    final sectionIds = {for (final s in sections) s.id!};
    final enrolled = await countEnrolledBySection(
      session,
      sectionIds,
      transaction: transaction,
    );
    final baseCounts = {for (final id in sectionIds) id: enrolled[id] ?? 0};

    final prerequisites = await blockingPrerequisites(
      session,
      courseIds: {request.courseId},
      curriculumVersionId: request.curriculumVersionId,
      transaction: transaction,
    );
    final assignedBySection = <int, int>{for (final s in sections) s.id!: 0};
    final assignments = <AutoAssignmentStudentResult>[];
    final unassigned = <AutoAssignmentStudentResult>[];
    var eligibleStudents = 0;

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
        enrollments,
        sectionById,
        transaction,
      );
      if (reason != null) {
        unassigned.add(_unassigned(student, reason));
        continue;
      }
      eligibleStudents++;
      final candidates = List<CourseSection>.from(sections);
      candidates.sort((a, b) {
        final aCount = baseCounts[a.id!]! + assignedBySection[a.id!]!;
        final bCount = baseCounts[b.id!]! + assignedBySection[b.id!]!;
        final byCount = aCount.compareTo(bCount);
        if (byCount != 0) return byCount;
        return a.sectionCode.compareTo(b.sectionCode);
      });
      CourseSection? selected;
      var sawCapacity = false;
      for (final candidate in candidates) {
        final current =
            baseCounts[candidate.id!]! + assignedBySection[candidate.id!]!;
        if (current >= candidate.capacity - candidate.reservedSeats) continue;
        sawCapacity = true;
        if (await _hasScheduleConflict(
          session,
          term,
          candidate,
          sectionSlots[candidate.id!]!,
          enrollments,
          sectionById,
          transaction,
        )) {
          continue;
        }
        selected = candidate;
        break;
      }
      if (selected == null) {
        unassigned.add(
          _unassigned(
            student,
            sections.isEmpty
                ? 'Môn chưa có lớp đủ điều kiện phân lớp.'
                : sawCapacity
                ? 'Trùng lịch với các lớp đang học.'
                : 'Không còn chỗ phân lớp tự động.',
          ),
        );
        continue;
      }
      assignedBySection[selected.id!] = assignedBySection[selected.id!]! + 1;
      assignments.add(
        AutoAssignmentStudentResult(
          studentId: student.id!,
          studentCode: student.studentCode,
          sectionId: selected.id!,
          sectionCode: selected.sectionCode,
        ),
      );
    }

    final sectionResults = <AutoAssignmentSectionResult>[];
    for (final section in sections) {
      final current = baseCounts[section.id!]!;
      final assigned = assignedBySection[section.id!]!;
      final autoCapacity = section.capacity - section.reservedSeats;
      final remainingAutoCapacity = max(0, autoCapacity - current - assigned);
      final availableSeats = max(0, section.capacity - current - assigned);
      sectionResults.add(
        AutoAssignmentSectionResult(
          sectionId: section.id!,
          sectionCode: section.sectionCode,
          assignedCount: assigned,
          currentEnrollment: current,
          autoAssignmentCapacity: autoCapacity,
          remainingAutoCapacity: remainingAutoCapacity,
          availableSeats: availableSeats,
        ),
      );
    }
    sectionResults.sort((a, b) => a.sectionCode.compareTo(b.sectionCode));
    return AutoAssignmentResult(
      totalStudents: students.length,
      eligibleStudents: eligibleStudents,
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
    List<Prerequisite> prerequisites,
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
    for (final prerequisite in prerequisites) {
      if (!passed.contains(prerequisite.prerequisiteCourseId)) {
        return 'Chưa đáp ứng điều kiện tiên quyết.';
      }
    }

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

  /// [term] la hoc ky cua moi lop ung vien (_loadSections da kiem tra).
  static Future<bool> _hasScheduleConflict(
    Session session,
    AcademicTerm term,
    CourseSection candidate,
    List<TimetableSlot> candidateSlots,
    List<Enrollment> enrollments,
    Map<int, CourseSection> sectionById,
    Transaction? transaction,
  ) async {
    final conflict = await findScheduleConflict(
      session,
      range: requireTeachingPhaseRange(term, candidate.teachingPhase),
      slots: candidateSlots.map(timetableSlot).toList(),
      others: enrollments
          .where((e) => e.status == 'ENROLLED')
          .map((e) => sectionById[e.sectionId])
          .nonNulls,
      transaction: transaction,
    );
    return conflict != null;
  }
}
