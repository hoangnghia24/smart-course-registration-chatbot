import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart';
import 'course_section_service.dart';

/// All student writes lock the student and target section before checking rules.
class StudentRegistrationService {
  static Future<StudentEnrollmentDto> register(
    Session session,
    int studentId,
    int sectionId,
  ) async {
    final enrollment = await session.db.transaction((tx) async {
      await _lockStudent(session, tx, studentId);
      final section = await _lockSection(session, tx, sectionId);
      final term = await _term(session, tx, section.termId);
      final origin = _registrationOrigin(term, DateTime.now().toUtc());
      final course = await _validateTarget(session, tx, studentId, section);
      final enrollments = await _studentEnrollments(session, tx, studentId);
      final sections = await _sectionsFor(session, tx, enrollments);
      await _validateEligibility(
        session,
        tx,
        section,
        term,
        course,
        enrollments,
        sections,
      );
      await _validateCapacity(session, tx, section);
      return Enrollment.db.insertRow(
        session,
        Enrollment(
          studentId: studentId,
          sectionId: sectionId,
          enrollmentType: 'REGULAR',
          status: 'ENROLLED',
          registrationOrigin: origin,
          source: EnrollmentSource.selfRegistered,
          registeredAt: DateTime.now().toUtc(),
          gradeStatus: 'NOT_ENTERED',
          resultStatus: 'PENDING',
        ),
        transaction: tx,
      );
    });
    return _toDto(session, enrollment);
  }

  static Future<StudentEnrollmentDto> cancel(
    Session session,
    int studentId,
    int enrollmentId,
  ) async {
    final enrollment = await session.db.transaction((tx) async {
      await _lockStudent(session, tx, studentId);
      final current = await Enrollment.db.findById(
        session,
        enrollmentId,
        transaction: tx,
      );
      if (current == null ||
          current.studentId != studentId ||
          current.status != 'ENROLLED') {
        _fail('ENROLLMENT_NOT_FOUND', 'Không tìm thấy đăng ký hiệu lực.');
      }
      final section = await _lockSection(session, tx, current.sectionId);
      final term = await _term(session, tx, section.termId);
      _registrationOrigin(term, DateTime.now().toUtc());
      return Enrollment.db.updateRow(
        session,
        current.copyWith(
          status: 'CANCELLED',
          cancelledAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );
    });
    return _toDto(session, enrollment);
  }

  static Future<StudentEnrollmentDto> switchSection(
    Session session,
    int studentId,
    int enrollmentId,
    int targetSectionId,
  ) async {
    final enrollment = await session.db.transaction((tx) async {
      await _lockStudent(session, tx, studentId);
      final current = await Enrollment.db.findById(
        session,
        enrollmentId,
        transaction: tx,
      );
      if (current == null ||
          current.studentId != studentId ||
          current.status != 'ENROLLED') {
        _fail('ENROLLMENT_NOT_FOUND', 'Không tìm thấy đăng ký hiệu lực.');
      }
      if (current.sectionId == targetSectionId) {
        _fail('ALREADY_ENROLLED', 'Sinh viên đã đăng ký lớp học phần này.');
      }
      // Lock in id order to avoid cycles between concurrent section switches.
      final ids = [current.sectionId, targetSectionId]..sort();
      final locked = <int, CourseSection>{};
      for (final id in ids) {
        locked[id] = await _lockSection(session, tx, id);
      }
      final oldSection = locked[current.sectionId]!;
      final target = locked[targetSectionId]!;
      if (oldSection.courseId != target.courseId ||
          oldSection.termId != target.termId) {
        _fail(
          'INVALID_SECTION_SWITCH',
          'Chỉ được chuyển sang lớp cùng môn và học kỳ.',
        );
      }
      final term = await _term(session, tx, target.termId);
      final origin = _registrationOrigin(term, DateTime.now().toUtc());
      final course = await _validateTarget(session, tx, studentId, target);
      final enrollments = await _studentEnrollments(session, tx, studentId);
      final sections = await _sectionsFor(session, tx, enrollments);
      await _validateEligibility(
        session,
        tx,
        target,
        term,
        course,
        enrollments,
        sections,
        excludedEnrollmentId: enrollmentId,
      );
      await _validateCapacity(session, tx, target);
      await Enrollment.db.updateRow(
        session,
        current.copyWith(
          status: 'CANCELLED',
          cancelledAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );
      return Enrollment.db.insertRow(
        session,
        Enrollment(
          studentId: studentId,
          sectionId: targetSectionId,
          enrollmentType: current.enrollmentType,
          status: 'ENROLLED',
          registrationOrigin: origin,
          source: EnrollmentSource.selfRegistered,
          registeredAt: DateTime.now().toUtc(),
          gradeStatus: 'NOT_ENTERED',
          resultStatus: 'PENDING',
        ),
        transaction: tx,
      );
    });
    return _toDto(session, enrollment);
  }

  static Future<List<StudentEnrollmentDto>> list(
    Session session,
    int studentId, {
    int? termId,
  }) async {
    final enrollments = await Enrollment.db.find(
      session,
      where: (t) => t.studentId.equals(studentId),
      orderBy: (t) => t.registeredAt,
      orderDescending: true,
    );
    final result = <StudentEnrollmentDto>[];
    for (final enrollment in enrollments) {
      final section = await CourseSection.db.findById(
        session,
        enrollment.sectionId,
      );
      if (section != null && (termId == null || section.termId == termId)) {
        result.add(await _toDto(session, enrollment, section: section));
      }
    }
    return result;
  }

  static Future<List<StudentEnrollmentDto>> timetable(
    Session session,
    int studentId,
    int termId,
  ) async {
    final all = await list(session, studentId, termId: termId);
    return all
        .where((e) => e.status == 'ENROLLED' && e.section.status != 'CANCELLED')
        .toList();
  }

  /// Suggestions are a snapshot; register() rechecks everything under locks.
  static Future<List<RegistrationRecommendationDto>> recommendCourses(
    Session session,
    int studentId,
    int termId,
  ) async {
    final student = await Student.db.findById(session, studentId);
    if (student == null || student.academicStatus != 'ACTIVE') {
      _fail('STUDENT_INACTIVE', 'Sinh viên không ở trạng thái được đăng ký.');
    }
    final term = await _term(session, null, termId);
    _registrationOrigin(term, DateTime.now().toUtc());
    final version = await CurriculumVersion.db.findById(
      session,
      student.curriculumVersionId,
    );
    if (version?.status != 'PUBLISHED') {
      _fail('CURRICULUM_NOT_PUBLISHED', 'CTĐT chưa được công bố.');
    }
    final progress = await AcademicProgressService.getProgress(
      session,
      student,
    );
    if (progress == null) return [];
    final candidates = progress.courses
        .where(
          (item) => item.status != 'PASSED' && item.status != 'IN_PROGRESS',
        )
        .toList();
    if (candidates.isEmpty) return [];
    final courseIds = candidates.map((item) => item.courseId).toSet();
    final openSections = await CourseSection.db.find(
      session,
      where: (t) =>
          t.termId.equals(termId) &
          t.courseId.inSet(courseIds) &
          t.status.equals('OPEN'),
      orderBy: (t) => t.sectionCode,
    );
    if (openSections.isEmpty) return [];
    final byCourse = <int, List<CourseSection>>{};
    for (final section in openSections) {
      byCourse.putIfAbsent(section.courseId, () => []).add(section);
    }
    final enrollments = await _studentEnrollments(session, null, studentId);
    final enrolledSections = await _sectionsFor(session, null, enrollments);
    final result = <RegistrationRecommendationDto>[];
    for (final item in candidates) {
      final sections = byCourse[item.courseId];
      if (sections == null) continue;
      final valid = <CourseSectionDto>[];
      for (final section in sections) {
        try {
          final course = await _validateTarget(
            session,
            null,
            studentId,
            section,
          );
          await _validateEligibility(
            session,
            null,
            section,
            term,
            course,
            enrollments,
            enrolledSections,
          );
          await _validateCapacity(session, null, section);
          valid.add(await CourseSectionService.toDto(session, section));
        } on AppException {
          // An ineligible section is not presented as a registration option.
        }
      }
      if (valid.isEmpty) continue;
      final reason = _recommendationReason(item);
      result.add(
        RegistrationRecommendationDto(
          courseId: item.courseId,
          courseCode: valid.first.courseCode,
          courseName: valid.first.courseName,
          credits: valid.first.credits,
          curriculumSemester: item.semester,
          isRequired: item.isRequired,
          reasonCode: reason.$1,
          reason: reason.$2,
          sections: valid,
        ),
      );
    }
    result.sort((a, b) {
      final priority = _recommendationPriority(a).compareTo(
        _recommendationPriority(b),
      );
      if (priority != 0) return priority;
      final semester = a.curriculumSemester.compareTo(b.curriculumSemester);
      return semester != 0 ? semester : a.courseCode.compareTo(b.courseCode);
    });
    return result;
  }

  static (String, String) _recommendationReason(
    AcademicCourseProgressDto item,
  ) {
    if (item.status == 'FAILED' && item.isRequired) {
      return ('RETAKE_REQUIRED', 'Môn chưa đạt, nên ưu tiên đăng ký học lại.');
    }
    if (item.isRequired) {
      return (
        'REQUIRED_CURRICULUM',
        'Môn bắt buộc trong chương trình đào tạo.',
      );
    }
    if (item.status == 'FAILED') {
      return (
        'ELECTIVE_RETAKE_OPTION',
        'Môn tự chọn chưa đạt; có thể đăng ký học lại.',
      );
    }
    return ('ELECTIVE_CURRICULUM', 'Môn tự chọn trong chương trình đào tạo.');
  }

  static int _recommendationPriority(RegistrationRecommendationDto item) {
    if (item.reasonCode == 'RETAKE_REQUIRED') return 0;
    return item.isRequired ? 1 : 2;
  }

  static Future<List<RegisteredStudentDto>> studentsInSection(
    Session session,
    int sectionId,
  ) async {
    final enrollments = await Enrollment.db.find(
      session,
      where: (t) => t.sectionId.equals(sectionId) & t.status.equals('ENROLLED'),
      orderBy: (t) => t.registeredAt,
    );
    final result = <RegisteredStudentDto>[];
    for (final enrollment in enrollments) {
      final student = await Student.db.findById(session, enrollment.studentId);
      if (student == null) continue;
      final account = await UserAccount.db.findById(
        session,
        student.userAccountId,
      );
      result.add(
        RegisteredStudentDto(
          studentId: student.id!,
          studentCode: student.studentCode,
          schoolEmail: account?.schoolEmail ?? '',
          enrollmentId: enrollment.id!,
          registeredAt: enrollment.registeredAt,
          status: enrollment.status,
        ),
      );
    }
    return result;
  }

  static Future<void> _lockStudent(
    Session session,
    Transaction tx,
    int id,
  ) async {
    final rows = await session.db.unsafeQuery(
      'SELECT id FROM app_student WHERE id = @id FOR UPDATE',
      transaction: tx,
      parameters: QueryParameters.named({'id': id}),
    );
    if (rows.isEmpty) {
      _fail('STUDENT_NOT_FOUND', 'Không tìm thấy hồ sơ sinh viên.');
    }
  }

  static Future<CourseSection> _lockSection(
    Session session,
    Transaction tx,
    int id,
  ) async {
    final rows = await session.db.unsafeQuery(
      'SELECT id FROM app_course_section WHERE id = @id FOR UPDATE',
      transaction: tx,
      parameters: QueryParameters.named({'id': id}),
    );
    if (rows.isEmpty) {
      _fail('SECTION_NOT_FOUND', 'Không tìm thấy lớp học phần.');
    }
    return (await CourseSection.db.findById(session, id, transaction: tx))!;
  }

  static Future<AcademicTerm> _term(
    Session session,
    Transaction? tx,
    int id,
  ) async {
    final term = await AcademicTerm.db.findById(session, id, transaction: tx);
    if (term == null) _fail('TERM_NOT_FOUND', 'Không tìm thấy học kỳ.');
    return term;
  }

  static RegistrationOrigin _registrationOrigin(
    AcademicTerm term,
    DateTime now,
  ) {
    if (term.status == 'CLOSED' || term.status == 'COMPLETED') {
      _fail('REGISTRATION_CLOSED', 'Học kỳ đã đóng đăng ký.');
    }
    final start = term.registrationStartAt;
    final end = term.registrationEndAt;
    if (start != null &&
        end != null &&
        !now.isBefore(start) &&
        !now.isAfter(end)) {
      return RegistrationOrigin.initial;
    }
    final adjustmentStart = term.adjustmentStartAt;
    final adjustmentEnd = term.adjustmentEndAt;
    if (adjustmentStart != null &&
        adjustmentEnd != null &&
        !now.isBefore(adjustmentStart) &&
        !now.isAfter(adjustmentEnd)) {
      return RegistrationOrigin.adjust_1;
    }
    _fail(
      'REGISTRATION_CLOSED',
      'Không nằm trong thời hạn đăng ký hoặc điều chỉnh.',
    );
  }

  static Future<Course> _validateTarget(
    Session session,
    Transaction? tx,
    int studentId,
    CourseSection section,
  ) async {
    if (section.status != 'OPEN') {
      _fail('SECTION_NOT_OPEN', 'Lớp học phần chưa được mở đăng ký.');
    }
    final course = await Course.db.findById(
      session,
      section.courseId,
      transaction: tx,
    );
    if (course == null || !course.isActive) {
      _fail('COURSE_NOT_OPEN', 'Môn học chưa được admin mở.');
    }
    final student = await Student.db.findById(
      session,
      studentId,
      transaction: tx,
    );
    if (student == null || student.academicStatus != 'ACTIVE') {
      _fail('STUDENT_INACTIVE', 'Sinh viên không ở trạng thái được đăng ký.');
    }
    final version = await CurriculumVersion.db.findById(
      session,
      student.curriculumVersionId,
      transaction: tx,
    );
    final item = await CurriculumItem.db.findFirstRow(
      session,
      where: (t) =>
          t.curriculumVersionId.equals(student.curriculumVersionId) &
          t.courseId.equals(section.courseId),
      transaction: tx,
    );
    if (version?.status != 'PUBLISHED' || item == null) {
      _fail('COURSE_NOT_IN_CURRICULUM', 'Môn học không thuộc CTĐT chính thức.');
    }
    return course;
  }

  static Future<List<Enrollment>> _studentEnrollments(
    Session session,
    Transaction? tx,
    int studentId,
  ) => Enrollment.db.find(
    session,
    where: (t) => t.studentId.equals(studentId),
    transaction: tx,
  );

  static Future<Map<int, CourseSection>> _sectionsFor(
    Session session,
    Transaction? tx,
    List<Enrollment> enrollments,
  ) async {
    final ids = enrollments.map((e) => e.sectionId).toSet();
    if (ids.isEmpty) return {};
    final rows = await CourseSection.db.find(
      session,
      where: (t) => t.id.inSet(ids),
      transaction: tx,
    );
    return {for (final row in rows) row.id!: row};
  }

  static Future<void> _validateEligibility(
    Session session,
    Transaction? tx,
    CourseSection target,
    AcademicTerm term,
    Course course,
    List<Enrollment> enrollments,
    Map<int, CourseSection> sections, {
    int? excludedEnrollmentId,
  }) async {
    final active = enrollments
        .where((e) => e.status == 'ENROLLED' && e.id != excludedEnrollmentId)
        .toList();
    if (active.any((e) => e.sectionId == target.id)) {
      _fail('ALREADY_ENROLLED', 'Sinh viên đã đăng ký lớp học phần này.');
    }
    if (active.any(
      (e) =>
          sections[e.sectionId]?.courseId == course.id &&
          sections[e.sectionId]?.termId == term.id,
    )) {
      _fail(
        'COURSE_ALREADY_ENROLLED',
        'Sinh viên đã đăng ký môn trong học kỳ này.',
      );
    }
    final passed = <int>{};
    for (final e in enrollments) {
      if (e.gradeStatus == 'PUBLISHED' &&
          e.publishedAt != null &&
          e.resultStatus == 'PASSED') {
        final id = sections[e.sectionId]?.courseId;
        if (id != null) passed.add(id);
      }
    }
    if (passed.contains(course.id)) {
      _fail('COURSE_ALREADY_PASSED', 'Sinh viên đã học đạt môn này.');
    }
    final prerequisites = await Prerequisite.db.find(
      session,
      where: (t) => t.courseId.equals(course.id!),
      transaction: tx,
    );
    if (prerequisites.any((p) => !passed.contains(p.prerequisiteCourseId))) {
      _fail('PREREQUISITE_NOT_MET', 'Chưa đạt điều kiện tiên quyết.');
    }
    var credits = course.credits;
    for (final e in active) {
      final section = sections[e.sectionId];
      if (section?.termId != term.id) continue;
      final enrolledCourse = await Course.db.findById(
        session,
        section!.courseId,
        transaction: tx,
      );
      credits += enrolledCourse?.credits ?? 0;
    }
    if (credits > 28 || credits > term.maxCreditsPerTerm) {
      _fail('CREDIT_LIMIT_EXCEEDED', 'Vượt giới hạn 28 tín chỉ của học kỳ.');
    }
    final targetSlots = await TimetableSlot.db.find(
      session,
      where: (t) => t.courseSectionId.equals(target.id!),
      transaction: tx,
    );
    if (targetSlots.isEmpty) {
      _fail('SECTION_INCOMPLETE', 'Lớp chưa có lịch học.');
    }
    final targetRange = _phaseRange(term, target.teachingPhase);
    for (final e in active) {
      final other = sections[e.sectionId];
      if (other == null || other.status == 'CANCELLED') continue;
      final otherTerm = await _term(session, tx, other.termId);
      if (!_overlaps(
        targetRange,
        _phaseRange(otherTerm, other.teachingPhase),
      )) {
        continue;
      }
      final slots = await TimetableSlot.db.find(
        session,
        where: (t) => t.courseSectionId.equals(other.id!),
        transaction: tx,
      );
      for (final a in targetSlots) {
        for (final b in slots) {
          if (a.dayOfWeek == b.dayOfWeek &&
              a.startPeriod <= b.endPeriod &&
              b.startPeriod <= a.endPeriod) {
            _fail(
              'TIMETABLE_CONFLICT',
              'Trùng thời khóa biểu với lớp đã đăng ký.',
            );
          }
        }
      }
    }
  }

  static Future<void> _validateCapacity(
    Session session,
    Transaction? tx,
    CourseSection section,
  ) async {
    final count = await Enrollment.db.count(
      session,
      where: (t) =>
          t.sectionId.equals(section.id!) & t.status.equals('ENROLLED'),
      transaction: tx,
    );
    if (count >= section.capacity) {
      _fail('SECTION_FULL', 'Lớp học phần đã hết chỗ.');
    }
  }

  static ({DateTime start, DateTime end}) _phaseRange(
    AcademicTerm term,
    int phase,
  ) {
    final start = phase == 1 ? term.phase1StartAt : term.phase2StartAt;
    final end = phase == 1 ? term.phase1EndAt : term.phase2EndAt;
    if (start == null || end == null) {
      _fail('TERM_PHASE_NOT_CONFIGURED', 'Học kỳ chưa cấu hình đợt học.');
    }
    return (start: start, end: end);
  }

  static bool _overlaps(
    ({DateTime start, DateTime end}) a,
    ({DateTime start, DateTime end}) b,
  ) => !a.end.isBefore(b.start) && !b.end.isBefore(a.start);

  static Future<StudentEnrollmentDto> _toDto(
    Session session,
    Enrollment enrollment, {
    CourseSection? section,
  }) async {
    section ??= await CourseSection.db.findById(session, enrollment.sectionId);
    return StudentEnrollmentDto(
      enrollmentId: enrollment.id!,
      section: await CourseSectionService.toDto(session, section!),
      status: enrollment.status,
      isOfficial:
          enrollment.status == 'ENROLLED' && section.status != 'CANCELLED',
      enrollmentType: enrollment.enrollmentType,
      source: enrollment.source,
      registrationOrigin: enrollment.registrationOrigin,
      registeredAt: enrollment.registeredAt,
      cancelledAt: enrollment.cancelledAt,
    );
  }

  static Never _fail(String code, String message) =>
      throw AppException(code: code, message: message);
}
