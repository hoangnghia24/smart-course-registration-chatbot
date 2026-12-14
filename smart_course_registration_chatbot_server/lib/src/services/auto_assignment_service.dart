import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'db_utils.dart';
import 'enrollment_rules.dart';
import 'registration_plan_rules.dart';
import 'teaching_schedule_rules.dart';
import 'prerequisite_rules.dart';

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
    final round1Start = term?.round1SeniorStartAt;
    if (round1Start != null && !DateTime.now().toUtc().isBefore(round1Start)) {
      throw AppException(
        code: 'AUTO_ASSIGNMENT_CLOSED',
        message: 'Chỉ được phân lớp tự động trước khi đợt đăng ký 1 mở.',
      );
    }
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
      final sectionIds = request.sectionIds.toSet().toList();
      sectionIds.sort();
      for (final id in sectionIds) {
        await lockSectionRow(session, tx, id);
      }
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
    if (request.plannedSemester != plannedSemester) {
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
    if (curriculumItem == null || !curriculumItem.isRequired) {
      final reason = curriculumItem == null
          ? 'Môn không thuộc học kỳ CTĐT đã chọn.'
          : 'Không tự động phân lớp môn tự chọn.';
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
      );
    }

    final sections = await _loadSections(session, request, transaction);
    final sectionIds = {for (final s in sections) s.id!};
    final sectionSlots = <int, List<TimetableSlot>>{};
    for (final slot in await TimetableSlot.db.find(
      session,
      where: (t) => t.courseSectionId.inSet(sectionIds),
      transaction: transaction,
    )) {
      sectionSlots.putIfAbsent(slot.courseSectionId, () => []).add(slot);
    }
    for (final section in sections) {
      if (sectionSlots[section.id!] == null) {
        throw AppException(
          code: 'SECTION_INCOMPLETE',
          message: 'Lớp ${section.sectionCode} chưa có lịch học.',
        );
      }
    }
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
            sawCapacity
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
    );
  }

  static void _validateRequest(AutoAssignmentRequest request) {
    if (request.termId <= 0 ||
        request.courseId <= 0 ||
        request.curriculumVersionId <= 0 ||
        request.admissionYear <= 0 ||
        request.plannedSemester < 1 ||
        request.sectionIds.isEmpty ||
        request.sectionIds.toSet().length != request.sectionIds.length) {
      throw AppException(
        code: 'INVALID_AUTO_ASSIGNMENT_REQUEST',
        message: 'Yêu cầu phân lớp không hợp lệ.',
      );
    }
  }

  static Future<List<CourseSection>> _loadSections(
    Session session,
    AutoAssignmentRequest request,
    Transaction? transaction,
  ) async {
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
