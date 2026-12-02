import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart';
import 'course_section_service.dart';
import 'registration_plan_rules.dart';

/// All student writes lock the student and target section before checking rules.
class StudentRegistrationService {
  // Enrollment already supports IMPROVEMENT. Grade selection remains the
  // responsibility of academic progress (POLICY_PENDING for multiple results).
  static const improvementAllowed = true;

  /// Uses the same inclusive UTC windows as the write path. Term status alone
  /// never selects the registration term.
  static Future<RegistrationContextDto> getRegistrationContext(
    Session session, {
    Transaction? transaction,
  }) async {
    final now = DateTime.now().toUtc();
    final terms = await AcademicTerm.db.find(session, transaction: transaction);
    final open = <(AcademicTerm, RegistrationOrigin)>[];
    for (final term in terms) {
      try {
        open.add((term, _registrationOrigin(term, now)));
      } on AppException catch (error) {
        if (error.code != 'REGISTRATION_CLOSED') rethrow;
      }
    }
    if (open.length != 1) {
      return RegistrationContextDto(
        status: open.isEmpty ? 'CLOSED' : 'MULTIPLE_OPEN_TERMS',
        serverTime: now,
      );
    }
    final (term, origin) = open.single;
    final initial = origin == RegistrationOrigin.initial;
    return RegistrationContextDto(
      status: 'OPEN',
      term: term,
      serverTime: now,
      windowType: initial ? 'INITIAL' : 'ADJUSTMENT',
      windowStartAt: initial
          ? term.registrationStartAt
          : term.adjustmentStartAt,
      windowEndAt: initial ? term.registrationEndAt : term.adjustmentEndAt,
    );
  }

  static Future<void> _requireCurrentTerm(
    Session session,
    Transaction? tx,
    AcademicTerm term,
  ) async {
    await requireOpenTermId(session, transaction: tx, termId: term.id);
  }

  static Future<int> requireOpenTermId(
    Session session, {
    Transaction? transaction,
    int? termId,
  }) async {
    final context = await getRegistrationContext(
      session,
      transaction: transaction,
    );
    if (context.status == 'MULTIPLE_OPEN_TERMS') {
      _fail('MULTIPLE_OPEN_TERMS', 'Có nhiều học kỳ cùng mở đăng ký.');
    }
    final openTermId = context.term?.id;
    if (context.status != 'OPEN' ||
        openTermId == null ||
        (termId != null && termId != openTermId)) {
      _fail(
        'REGISTRATION_CLOSED',
        'Học kỳ không nằm trong đợt đăng ký hiện tại.',
      );
    }
    return openTermId;
  }

  static const requiredConditionCodes = [
    'REGISTRATION_PERIOD',
    'STUDENT_STATUS',
    'CURRICULUM_MEMBERSHIP',
    'COURSE_STATUS',
    'SECTION_STATUS',
    'ACADEMIC_RESULT',
    'PREREQUISITE',
    'DUPLICATE_ENROLLMENT',
    'CREDIT_LIMIT',
    'TIMETABLE_CONFLICT',
    'SECTION_CAPACITY',
  ];

  static bool isEligible(List<RegistrationConditionDto> checks) {
    bool passed(RegistrationConditionDto check) =>
        check.status == 'PASSED' || check.status == 'NOT_APPLICABLE';
    return requiredConditionCodes.every(
          (code) => checks.any((check) => check.code == code && passed(check)),
        ) &&
        checks.every((check) => !check.isBlocking || passed(check));
  }

  static double _maxCredits(AcademicTerm term) =>
      term.maxCreditsPerTerm < 28 ? term.maxCreditsPerTerm : 28.0;

  static void _checkEnrollmentType(String type) {
    if (type != 'REGULAR' && type != 'IMPROVEMENT') {
      _fail('INVALID_ENROLLMENT_TYPE', 'Loại đăng ký không hợp lệ.');
    }
  }

  static void _requireEligible(RegistrationEligibilityDto result) {
    for (final check in result.checks) {
      if (check.isBlocking && check.status == 'FAILED') {
        _fail(check.errorCode!, check.message);
      }
    }
    if (!result.eligible) {
      _fail(
        'REGISTRATION_NOT_ELIGIBLE',
        'Chưa đánh giá đầy đủ điều kiện đăng ký.',
      );
    }
  }

  /// Snapshot only: no locks, writes or reserved seats. register() evaluates
  /// the same rules again after locking both student and section.
  static Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    Session session,
    int studentId,
    int sectionId, {
    String enrollmentType = 'REGULAR',
  }) async {
    _checkEnrollmentType(enrollmentType);
    final section = await CourseSection.db.findById(session, sectionId);
    if (section == null) {
      _fail('SECTION_NOT_FOUND', 'Không tìm thấy lớp học phần.');
    }
    return _evaluate(
      session,
      null,
      studentId,
      section,
      await _term(session, null, section.termId),
      enrollmentType: enrollmentType,
    );
  }

  static Future<RegistrationEligibilityDto> _evaluate(
    Session session,
    Transaction? tx,
    int studentId,
    CourseSection section,
    AcademicTerm term, {
    String enrollmentType = 'REGULAR',
    int? excludedEnrollmentId,
  }) async {
    final checks = <RegistrationConditionDto>[];
    Future<void> check(
      String code,
      String title,
      Future<void> Function() validate, {
      bool applicable = true,
    }) async {
      String? errorCode;
      var message = applicable ? 'Đủ điều kiện.' : 'Không áp dụng.';
      var status = applicable ? 'PASSED' : 'NOT_APPLICABLE';
      if (applicable) {
        try {
          await validate();
        } on AppException catch (e) {
          status = 'FAILED';
          errorCode = e.code;
          message = e.message;
        }
      }
      checks.add(
        RegistrationConditionDto(
          code: code,
          title: title,
          status: status,
          isBlocking: true,
          message: message,
          errorCode: errorCode,
        ),
      );
    }

    final student = await Student.db.findById(
      session,
      studentId,
      transaction: tx,
    );
    final course = await Course.db.findById(
      session,
      section.courseId,
      transaction: tx,
    );
    final enrollments = await _studentEnrollments(session, tx, studentId);
    final sections = await _sectionsFor(session, tx, enrollments);
    final active = enrollments
        .where((e) => e.status == 'ENROLLED' && e.id != excludedEnrollmentId)
        .toList();
    final passed = _passedCourses(enrollments, sections);
    final credits = await _registeredCredits(
      session,
      tx,
      active,
      sections,
      term,
    );
    final requested = course?.credits.toDouble() ?? 0;

    await check('REGISTRATION_PERIOD', 'Thời hạn đăng ký', () async {
      await _requireCurrentTerm(session, tx, term);
      _registrationOrigin(term, DateTime.now().toUtc());
    });
    await check('STUDENT_STATUS', 'Trạng thái học vụ', () async {
      if (student == null || student.academicStatus != 'STUDYING') {
        _fail('STUDENT_INACTIVE', 'Sinh viên không ở trạng thái được đăng ký.');
      }
    });
    await check('CURRICULUM_MEMBERSHIP', 'Thuộc CTĐT', () async {
      final version = await CurriculumVersion.db.findById(
        session,
        student!.curriculumVersionId,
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
        _fail(
          'COURSE_NOT_IN_CURRICULUM',
          'Môn học không thuộc CTĐT chính thức.',
        );
      }
    }, applicable: student != null);
    await check('COURSE_STATUS', 'Trạng thái môn học', () async {
      if (course == null || !course.isActive) {
        _fail('COURSE_NOT_OPEN', 'Môn học chưa được admin mở.');
      }
    });
    await check('SECTION_STATUS', 'Trạng thái lớp', () async {
      if (section.status != 'OPEN') {
        _fail('SECTION_NOT_OPEN', 'Lớp học phần chưa được mở đăng ký.');
      }
    });
    await check('ACADEMIC_RESULT', 'Kết quả học tập', () async {
      if (enrollments.any(
        (e) =>
            e.id != excludedEnrollmentId &&
            sections[e.sectionId]?.courseId == section.courseId &&
            sections[e.sectionId]?.status != 'CANCELLED' &&
            (e.status == 'ENROLLED' ||
                (e.status == 'COMPLETED' &&
                    (e.gradeStatus != 'PUBLISHED' || e.publishedAt == null))),
      )) {
        _fail('COURSE_IN_PROGRESS', 'Môn đang học hoặc chờ công bố điểm.');
      }
      if (enrollmentType == 'IMPROVEMENT') {
        if (!improvementAllowed) {
          _fail('IMPROVEMENT_NOT_ALLOWED', 'Chưa cho phép học cải thiện.');
        }
        if (!passed.contains(course!.id)) {
          _fail(
            'IMPROVEMENT_REQUIRES_PASSED_COURSE',
            'Học cải thiện yêu cầu môn đã đạt được công nhận.',
          );
        }
      } else if (passed.contains(course!.id)) {
        _fail('COURSE_ALREADY_PASSED', 'Sinh viên đã học đạt môn này.');
      }
    }, applicable: course != null);
    await check('PREREQUISITE', 'Môn tiên quyết', () async {
      final prerequisites = await Prerequisite.db.find(
        session,
        where: (t) => t.courseId.equals(section.courseId),
        transaction: tx,
      );
      if (prerequisites.any((p) => !passed.contains(p.prerequisiteCourseId))) {
        _fail('PREREQUISITE_NOT_MET', 'Chưa đạt điều kiện tiên quyết.');
      }
    }, applicable: course != null);
    await check('DUPLICATE_ENROLLMENT', 'Đăng ký trùng', () async {
      _checkExistingRegistrations(active, sections, section, term, course!);
    }, applicable: course != null);
    await check('CREDIT_LIMIT', 'Giới hạn tín chỉ', () async {
      if (credits + requested > _maxCredits(term)) {
        _fail('CREDIT_LIMIT_EXCEEDED', 'Vượt giới hạn 28 tín chỉ của học kỳ.');
      }
    }, applicable: course != null);
    await check(
      'TIMETABLE_CONFLICT',
      'Thời khóa biểu',
      () => _checkTimetable(session, tx, active, sections, section, term),
    );
    await check(
      'SECTION_CAPACITY',
      'Sĩ số lớp',
      () => _validateCapacity(session, tx, section),
    );
    return RegistrationEligibilityDto(
      eligible: isEligible(checks),
      registeredCredits: credits,
      requestedCredits: requested,
      projectedCredits: credits + requested,
      maxAllowedCredits: _maxCredits(term),
      checks: checks,
    );
  }

  static Future<StudentRegistrationPlanDto> getRegistrationPlan(
    Session session,
    int studentId,
    int termId,
  ) async {
    final student = await Student.db.findById(session, studentId);
    if (student == null) {
      _fail('STUDENT_NOT_FOUND', 'Không tìm thấy hồ sơ sinh viên.');
    }
    if (student.academicStatus != 'STUDYING') {
      _fail('STUDENT_INACTIVE', 'Sinh viên không ở trạng thái được đăng ký.');
    }
    final term = await _term(session, null, termId);
    await _requireCurrentTerm(session, null, term);
    final version = await CurriculumVersion.db.findById(
      session,
      student.curriculumVersionId,
    );
    final planned = resolvePlannedSemester(student, version, term);
    final progress = await AcademicProgressService.getProgress(
      session,
      student,
    );
    final enrollments = await _studentEnrollments(session, null, studentId);
    final sections = await _sectionsFor(session, null, enrollments);
    final active = enrollments.where((e) => e.status == 'ENROLLED').toList();
    final open = await CourseSection.db.find(
      session,
      where: (t) => t.termId.equals(termId) & t.status.equals('OPEN'),
      orderBy: (t) => t.sectionCode,
    );
    final courses = <RegistrationPlanCourseDto>[];
    for (final item in progress?.courses ?? <AcademicCourseProgressDto>[]) {
      // A passed course may also have an improvement enrollment in progress.
      final inProgress = enrollments.any(
        (e) =>
            sections[e.sectionId]?.courseId == item.courseId &&
            sections[e.sectionId]?.status != 'CANCELLED' &&
            (e.status == 'ENROLLED' ||
                (e.status == 'COMPLETED' &&
                    (e.gradeStatus != 'PUBLISHED' || e.publishedAt == null))),
      );
      final status = inProgress ? 'IN_PROGRESS' : item.status;
      final category = registrationCategory(
        status,
        item.semester,
        planned,
        improvementAllowed: improvementAllowed,
      );
      final unresolved =
          category == null && status == 'NOT_STARTED' && planned == null;
      final available = <CourseSectionDto>[];
      for (final section in open.where((s) => s.courseId == item.courseId)) {
        available.add(await CourseSectionService.toDto(session, section));
      }
      courses.add(
        RegistrationPlanCourseDto(
          courseId: item.courseId,
          courseCode: item.course.code,
          courseName: item.course.name,
          credits: item.course.credits,
          curriculumSemester: item.semester,
          isInCurrentPlan: planned == null ? null : item.semester == planned,
          isRequired: item.isRequired,
          status: status,
          registrationCategory: category,
          reasonCode: unresolved
              ? 'PLANNED_SEMESTER_UNRESOLVED'
              : status == 'IN_PROGRESS'
              ? 'COURSE_IN_PROGRESS'
              : status == 'PASSED' && !improvementAllowed
              ? 'IMPROVEMENT_NOT_ALLOWED'
              : null,
          reason: unresolved
              ? 'Chưa đủ dữ liệu xác định học kỳ kế hoạch.'
              : status == 'IN_PROGRESS'
              ? 'Môn đang học hoặc đang chờ công bố điểm.'
              : null,
          sections: available,
        ),
      );
    }
    return StudentRegistrationPlanDto(
      term: term,
      plannedSemester: planned,
      planResolutionStatus: planned == null ? 'UNRESOLVED' : 'RESOLVED',
      planResolutionMessage: planned == null
          ? 'Cần năm nhập học, phiên bản CTĐT công bố phù hợp và kỳ HK1/HK2 của năm học YYYY-YYYY.'
          : null,
      registrationOpen: true,
      maxAllowedCredits: _maxCredits(term),
      registeredCredits: await _registeredCredits(
        session,
        null,
        active,
        sections,
        term,
      ),
      courses: courses,
    );
  }

  static Future<StudentEnrollmentDto> register(
    Session session,
    int studentId,
    int sectionId, {
    String enrollmentType = 'REGULAR',
  }) async {
    _checkEnrollmentType(enrollmentType);
    final enrollment = await session.db.transaction((tx) async {
      await _lockStudent(session, tx, studentId);
      final section = await _lockSection(session, tx, sectionId);
      final term = await _term(session, tx, section.termId);
      await _requireCurrentTerm(session, tx, term);
      final origin = _registrationOrigin(term, DateTime.now().toUtc());
      _requireEligible(
        await _evaluate(
          session,
          tx,
          studentId,
          section,
          term,
          enrollmentType: enrollmentType,
        ),
      );
      return Enrollment.db.insertRow(
        session,
        Enrollment(
          studentId: studentId,
          sectionId: sectionId,
          enrollmentType: enrollmentType,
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
      await _requireCurrentTerm(session, tx, term);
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
      await _requireCurrentTerm(session, tx, term);
      final origin = _registrationOrigin(term, DateTime.now().toUtc());
      _checkEnrollmentType(current.enrollmentType);
      _requireEligible(
        await _evaluate(
          session,
          tx,
          studentId,
          target,
          term,
          enrollmentType: current.enrollmentType,
          excludedEnrollmentId: enrollmentId,
        ),
      );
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

  /// F17 is scoped to the sole open term; historical reads use list() directly.
  static Future<List<StudentEnrollmentDto>> listRegistrations(
    Session session,
    int studentId, {
    int? termId,
  }) async {
    final openTermId = await requireOpenTermId(session, termId: termId);
    return list(session, studentId, termId: openTermId);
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
    if (student == null || student.academicStatus != 'STUDYING') {
      _fail('STUDENT_INACTIVE', 'Sinh viên không ở trạng thái được đăng ký.');
    }
    final term = await _term(session, null, termId);
    await _requireCurrentTerm(session, null, term);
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
      if (!byCourse.containsKey(section.courseId)) {
        byCourse[section.courseId] = [];
      }
      byCourse[section.courseId]!.add(section);
    }
    final result = <RegistrationRecommendationDto>[];
    for (final item in candidates) {
      final sections = byCourse[item.courseId];
      if (sections == null) continue;
      final valid = <CourseSectionDto>[];
      for (final section in sections) {
        try {
          _requireEligible(
            await _evaluate(session, null, studentId, section, term),
          );
          valid.add(await CourseSectionService.toDto(session, section));
        } on AppException {
          // An ineligible section is not presented as a registration option.
        }
      }
      if (valid.isEmpty) continue;
      result.add(_toRecommendation(item, valid));
    }
    result.sort((a, b) {
      final priority = _recommendationPriority(a).compareTo(
        _recommendationPriority(b),
      );
      if (priority != 0) return priority;
      final semester = a.curriculumSemester.compareTo(b.curriculumSemester);
      if (semester != 0) return semester;
      return a.courseCode.compareTo(b.courseCode);
    });
    return result;
  }

  static RegistrationRecommendationDto _toRecommendation(
    AcademicCourseProgressDto item,
    List<CourseSectionDto> sections,
  ) {
    String reasonCode;
    String reason;
    if (item.status == 'FAILED' && item.isRequired) {
      reasonCode = 'RETAKE_REQUIRED';
      reason = 'Môn chưa đạt, nên ưu tiên đăng ký học lại.';
    } else if (item.isRequired) {
      reasonCode = 'REQUIRED_CURRICULUM';
      reason = 'Môn bắt buộc trong chương trình đào tạo.';
    } else if (item.status == 'FAILED') {
      reasonCode = 'ELECTIVE_RETAKE_OPTION';
      reason = 'Môn tự chọn chưa đạt; có thể đăng ký học lại.';
    } else {
      reasonCode = 'ELECTIVE_CURRICULUM';
      reason = 'Môn tự chọn trong chương trình đào tạo.';
    }
    return RegistrationRecommendationDto(
      courseId: item.courseId,
      courseCode: sections.first.courseCode,
      courseName: sections.first.courseName,
      credits: sections.first.credits,
      curriculumSemester: item.semester,
      isRequired: item.isRequired,
      reasonCode: reasonCode,
      reason: reason,
      sections: sections,
    );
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

  static void _checkExistingRegistrations(
    List<Enrollment> active,
    Map<int, CourseSection> sections,
    CourseSection target,
    AcademicTerm term,
    Course course,
  ) {
    var hasSameCourse = false;
    for (final enrollment in active) {
      if (enrollment.sectionId == target.id) {
        _fail('ALREADY_ENROLLED', 'Sinh viên đã đăng ký lớp học phần này.');
      }
      final section = sections[enrollment.sectionId];
      if (section?.courseId == course.id && section?.termId == term.id) {
        hasSameCourse = true;
      }
    }
    if (hasSameCourse) {
      _fail(
        'COURSE_ALREADY_ENROLLED',
        'Sinh viên đã đăng ký môn trong học kỳ này.',
      );
    }
  }

  static Set<int> _passedCourses(
    List<Enrollment> enrollments,
    Map<int, CourseSection> sections,
  ) {
    final passed = <int>{};
    for (final e in enrollments) {
      if (e.status != 'CANCELLED' &&
          e.status != 'SECTION_CANCELLED' &&
          sections[e.sectionId]?.status != 'CANCELLED' &&
          e.gradeStatus == 'PUBLISHED' &&
          e.publishedAt != null &&
          e.resultStatus == 'PASSED') {
        final id = sections[e.sectionId]?.courseId;
        if (id != null) passed.add(id);
      }
    }
    return passed;
  }

  static Future<double> _registeredCredits(
    Session session,
    Transaction? tx,
    List<Enrollment> active,
    Map<int, CourseSection> sections,
    AcademicTerm term,
  ) async {
    var credits = 0.0;
    for (final e in active) {
      final section = sections[e.sectionId];
      if (section?.termId != term.id || section?.status == 'CANCELLED') {
        continue;
      }
      final enrolledCourse = await Course.db.findById(
        session,
        section!.courseId,
        transaction: tx,
      );
      credits += enrolledCourse?.credits ?? 0;
    }
    return credits;
  }

  static Future<void> _checkTimetable(
    Session session,
    Transaction? tx,
    List<Enrollment> active,
    Map<int, CourseSection> sections,
    CourseSection target,
    AcademicTerm term,
  ) async {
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
