import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

class AutoAssignmentService {
  static Future<AutoAssignmentResult> preview(
    Session session,
    AutoAssignmentRequest request,
  ) => _build(session, request, confirmed: false);

  static Future<AutoAssignmentResult> confirm(
    Session session,
    AutoAssignmentRequest request,
  ) {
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
      final studentIds = students.map((s) => s.id!).toList()..sort();
      for (final id in studentIds) {
        await session.db.unsafeQuery(
          'SELECT id FROM app_student WHERE id = @id FOR UPDATE',
          transaction: tx,
          parameters: QueryParameters.named({'id': id}),
        );
      }
      final sectionIds = request.sectionIds.toSet().toList()..sort();
      for (final id in sectionIds) {
        await session.db.unsafeQuery(
          'SELECT id FROM app_course_section WHERE id = @id FOR UPDATE',
          transaction: tx,
          parameters: QueryParameters.named({'id': id}),
        );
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
          Enrollment(
            studentId: assignment.studentId,
            sectionId: sectionId,
            enrollmentType: 'REGULAR',
            status: 'ENROLLED',
            registrationOrigin: RegistrationOrigin.initial,
            source: EnrollmentSource.autoAssigned,
            registeredAt: DateTime.now().toUtc(),
            gradeStatus: 'NOT_ENTERED',
            resultStatus: 'PENDING',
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
    final curriculumItem = await CurriculumItem.db.findFirstRow(
      session,
      where: (t) =>
          t.curriculumVersionId.equals(request.curriculumVersionId) &
          t.courseId.equals(request.courseId) &
          t.semester.equals(request.plannedSemester),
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
      return AutoAssignmentResult(
        totalStudents: students.length,
        eligibleStudents: 0,
        assignedStudents: 0,
        unassignedStudents: students.length,
        sections: const [],
        assignments: const [],
        unassigned: students
            .map(
              (student) => AutoAssignmentStudentResult(
                studentId: student.id!,
                studentCode: student.studentCode,
                reason: curriculumItem == null
                    ? 'Môn không thuộc học kỳ CTĐT đã chọn.'
                    : 'Không tự động phân lớp môn tự chọn.',
              ),
            )
            .toList(),
        confirmed: confirmed,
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
    final sectionSlots = <int, List<TimetableSlot>>{};
    final baseCounts = <int, int>{};
    for (final section in sections) {
      final slots = await TimetableSlot.db.find(
        session,
        where: (t) => t.courseSectionId.equals(section.id!),
        transaction: transaction,
      );
      if (slots.isEmpty) {
        throw AppException(
          code: 'SECTION_INCOMPLETE',
          message: 'Lớp ${section.sectionCode} chưa có lịch học.',
        );
      }
      sectionSlots[section.id!] = slots;
      baseCounts[section.id!] = await Enrollment.db.count(
        session,
        where: (t) =>
            t.sectionId.equals(section.id!) & t.status.equals('ENROLLED'),
        transaction: transaction,
      );
    }

    final prerequisites = await Prerequisite.db.find(
      session,
      where: (t) => t.courseId.equals(request.courseId),
      transaction: transaction,
    );
    final assignedBySection = <int, int>{for (final s in sections) s.id!: 0};
    final assignments = <AutoAssignmentStudentResult>[];
    final unassigned = <AutoAssignmentStudentResult>[];
    var eligibleStudents = 0;

    for (final student in students) {
      final enrollments = await Enrollment.db.find(
        session,
        where: (t) => t.studentId.equals(student.id!),
        transaction: transaction,
      );
      final enrollmentSectionIds = enrollments.map((e) => e.sectionId).toSet();
      final enrolledSections = enrollmentSectionIds.isEmpty
          ? <CourseSection>[]
          : await CourseSection.db.find(
              session,
              where: (t) => t.id.inSet(enrollmentSectionIds),
              transaction: transaction,
            );
      final sectionById = {for (final s in enrolledSections) s.id!: s};
      final passedCourseIds = <int>{};
      for (final enrollment in enrollments) {
        final enrolledSection = sectionById[enrollment.sectionId];
        if (enrolledSection != null &&
            enrollment.resultStatus == 'PASSED' &&
            enrollment.gradeStatus == 'PUBLISHED') {
          passedCourseIds.add(enrolledSection.courseId);
        }
      }
      if (passedCourseIds.contains(request.courseId)) {
        unassigned.add(_unassigned(student, 'Sinh viên đã học đạt môn này.'));
        continue;
      }
      final hasActiveSameCourse = enrollments.any((enrollment) {
        final enrolledSection = sectionById[enrollment.sectionId];
        return enrollment.status == 'ENROLLED' &&
            enrolledSection?.courseId == request.courseId &&
            enrolledSection?.termId == request.termId;
      });
      if (hasActiveSameCourse) {
        unassigned.add(
          _unassigned(student, 'Sinh viên đã có đăng ký môn này trong học kỳ.'),
        );
        continue;
      }
      if (prerequisites.any(
        (p) => !passedCourseIds.contains(p.prerequisiteCourseId),
      )) {
        unassigned.add(
          _unassigned(student, 'Chưa đáp ứng điều kiện tiên quyết.'),
        );
        continue;
      }
      var registeredCredits = 0;
      for (final enrollment in enrollments.where(
        (e) => e.status == 'ENROLLED',
      )) {
        final enrolledSection = sectionById[enrollment.sectionId];
        if (enrolledSection?.termId != request.termId) continue;
        final enrolledCourse = await Course.db.findById(
          session,
          enrolledSection!.courseId,
          transaction: transaction,
        );
        registeredCredits += enrolledCourse?.credits ?? 0;
      }
      if (registeredCredits + course.credits > 28 ||
          registeredCredits + course.credits > term.maxCreditsPerTerm) {
        unassigned.add(_unassigned(student, 'Vượt giới hạn tín chỉ học kỳ.'));
        continue;
      }
      eligibleStudents++;
      final candidates = [...sections]
        ..sort((a, b) {
          final aCount = baseCounts[a.id!]! + assignedBySection[a.id!]!;
          final bCount = baseCounts[b.id!]! + assignedBySection[b.id!]!;
          final byCount = aCount.compareTo(bCount);
          return byCount != 0
              ? byCount
              : a.sectionCode.compareTo(b.sectionCode);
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

    final sectionResults = sections.map((section) {
      final current = baseCounts[section.id!]!;
      final assigned = assignedBySection[section.id!]!;
      final autoCapacity = section.capacity - section.reservedSeats;
      return AutoAssignmentSectionResult(
        sectionId: section.id!,
        sectionCode: section.sectionCode,
        assignedCount: assigned,
        currentEnrollment: current,
        autoAssignmentCapacity: autoCapacity,
        remainingAutoCapacity: autoCapacity > current + assigned
            ? autoCapacity - current - assigned
            : 0,
        availableSeats: section.capacity > current + assigned
            ? section.capacity - current - assigned
            : 0,
      );
    }).toList()..sort((a, b) => a.sectionCode.compareTo(b.sectionCode));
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

  static AutoAssignmentStudentResult _unassigned(
    Student student,
    String reason,
  ) => AutoAssignmentStudentResult(
    studentId: student.id!,
    studentCode: student.studentCode,
    reason: reason,
  );

  static Future<bool> _hasScheduleConflict(
    Session session,
    CourseSection candidate,
    List<TimetableSlot> candidateSlots,
    List<Enrollment> enrollments,
    Map<int, CourseSection> sectionById,
    Transaction? transaction,
  ) async {
    final candidateTerm = await AcademicTerm.db.findById(
      session,
      candidate.termId,
      transaction: transaction,
    );
    if (candidateTerm == null) return true;
    final candidateRange = _phaseRange(candidateTerm, candidate.teachingPhase);
    for (final enrollment in enrollments.where((e) => e.status == 'ENROLLED')) {
      final other = sectionById[enrollment.sectionId];
      if (other == null || other.status == 'CANCELLED') continue;
      final otherTerm = await AcademicTerm.db.findById(
        session,
        other.termId,
        transaction: transaction,
      );
      if (otherTerm == null ||
          !_overlaps(
            candidateRange,
            _phaseRange(otherTerm, other.teachingPhase),
          )) {
        continue;
      }
      final otherSlots = await TimetableSlot.db.find(
        session,
        where: (t) => t.courseSectionId.equals(other.id!),
        transaction: transaction,
      );
      for (final a in candidateSlots) {
        for (final b in otherSlots) {
          if (a.dayOfWeek == b.dayOfWeek &&
              a.startPeriod <= b.endPeriod &&
              b.startPeriod <= a.endPeriod) {
            return true;
          }
        }
      }
    }
    return false;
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
        message: 'Học kỳ chưa cấu hình đủ hai đợt.',
      );
    }
    return (start: start, end: end);
  }

  static bool _overlaps(
    ({DateTime start, DateTime end}) a,
    ({DateTime start, DateTime end}) b,
  ) => !a.end.isBefore(b.start) && !b.end.isBefore(a.start);
}
