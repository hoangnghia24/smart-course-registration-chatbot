import 'dart:math' as math;

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart';
import 'app_errors.dart';
import 'course_section_service.dart';
import 'db_utils.dart';
import 'enrollment_rules.dart';
import 'graduation_thesis_rules.dart';
import 'registration_plan_rules.dart';
import 'registration_round_rules.dart';
import 'teaching_schedule_rules.dart';
import 'prerequisite_rules.dart';

/// All student writes lock the student and target section before checking rules.
class StudentRegistrationService {
  // Enrollment already supports IMPROVEMENT. Grade selection remains the
  // responsibility of academic progress (POLICY_PENDING for multiple results).
  static const improvementAllowed = true;

  /// Chính sách đăng ký ngoài CTĐT: sinh viên đã có CTĐT chính thức được đăng
  /// ký môn ngoài CTĐT, vẫn qua đủ các điều kiện còn lại (tiên quyết, trùng
  /// lịch, giới hạn tín chỉ, sĩ số...). Tín chỉ ngoài CTĐT tính vào giới hạn
  /// học kỳ nhưng không cộng vào tín chỉ tốt nghiệp. Đặt false để chặn lại.
  static const outsideCurriculumAllowed = true;

  /// Đợt đăng ký của học kỳ đang mở cho sinh viên [studentId]. Giờ mở phụ
  /// thuộc năm học của sinh viên; term status alone never selects the term.
  static Future<RegistrationContextDto> getRegistrationContext(
    Session session,
    int studentId, {
    Transaction? transaction,
  }) async {
    final now = DateTime.now().toUtc();
    final student = await Student.db.findById(
      session,
      studentId,
      transaction: transaction,
    );
    if (student == null) {
      failWith('STUDENT_NOT_FOUND', 'Không tìm thấy hồ sơ sinh viên.');
    }
    final terms = await AcademicTerm.db.find(session, transaction: transaction);
    return resolveRegistrationContext(student, terms, now);
  }

  /// Phần thuần của [getRegistrationContext]: chọn đợt đăng ký đang mở (hoặc
  /// sắp mở cho năm 1, 2) từ danh sách học kỳ đã tải.
  static RegistrationContextDto resolveRegistrationContext(
    Student student,
    List<AcademicTerm> terms,
    DateTime now,
  ) {
    final open = <(AcademicTerm, RegistrationRoundWindow)>[];
    (AcademicTerm, RegistrationRoundWindow)? waiting;
    for (final term in terms) {
      final senior = isSeniorGroup(studyYear(student.admissionYear, term));
      final window = openRound(term, now, senior: senior);
      if (window != null) {
        open.add((term, window));
        continue;
      }
      // Năm 1, 2 đang chờ trong lúc năm 3 trở lên đã được đăng ký.
      final seniorWindow = senior ? null : openRound(term, now, senior: true);
      if (seniorWindow != null) {
        final own = roundWindow(term, seniorWindow.round, senior: false);
        if (own != null) waiting = (term, own);
      }
    }
    if (open.length > 1) {
      return RegistrationContextDto(
        status: 'MULTIPLE_OPEN_TERMS',
        serverTime: now,
      );
    }
    final picked = open.isNotEmpty ? open.single : waiting;
    if (picked == null) {
      return RegistrationContextDto(status: 'CLOSED', serverTime: now);
    }
    final (term, window) = picked;
    return RegistrationContextDto(
      status: open.isNotEmpty ? 'OPEN' : 'NOT_YET_OPEN',
      term: term,
      serverTime: now,
      roundNumber: window.round,
      windowStartAt: window.startAt,
      windowEndAt: window.endAt,
      editablePhases: window.editablePhases,
      studyYear: studyYear(student.admissionYear, term),
    );
  }

  /// Ngữ cảnh OPEN của sinh viên; [termId] (nếu có) phải là học kỳ đang mở.
  static Future<RegistrationContextDto> requireOpenContext(
    Session session,
    int studentId, {
    Transaction? transaction,
    int? termId,
  }) async {
    final context = await getRegistrationContext(
      session,
      studentId,
      transaction: transaction,
    );
    if (context.status == 'MULTIPLE_OPEN_TERMS') {
      failWith('MULTIPLE_OPEN_TERMS', 'Có nhiều học kỳ cùng mở đăng ký.');
    }
    final contextTermId = context.term?.id;
    final sameTerm = termId == null || termId == contextTermId;
    if (context.status == 'NOT_YET_OPEN' && sameTerm) {
      failWith(
        'REGISTRATION_NOT_YET_OPEN',
        'Chưa đến giờ đăng ký đợt ${context.roundNumber} của bạn.',
      );
    }
    if (context.status != 'OPEN' || contextTermId == null || !sameTerm) {
      failWith(
        'REGISTRATION_CLOSED',
        'Học kỳ không nằm trong đợt đăng ký hiện tại.',
      );
    }
    return context;
  }

  /// Đợt 2 không được đăng ký, hủy hay đổi lớp môn học đợt 1.
  static void _requireEditablePhase(
    RegistrationContextDto context,
    int teachingPhase,
  ) {
    if (!context.editablePhases!.contains(teachingPhase)) {
      failWith(
        'PHASE_LOCKED',
        'Đợt đăng ký ${context.roundNumber} không được thay đổi môn học '
            'đợt giảng dạy $teachingPhase.',
      );
    }
  }

  static RegistrationOrigin _origin(RegistrationContextDto context) =>
      context.roundNumber == 1
      ? RegistrationOrigin.round_1
      : RegistrationOrigin.round_2;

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

  static void _checkEnrollmentType(String type) {
    if (type != 'REGULAR' && type != 'IMPROVEMENT') {
      failWith('INVALID_ENROLLMENT_TYPE', 'Loại đăng ký không hợp lệ.');
    }
  }

  static void _requireEligible(RegistrationEligibilityDto result) {
    for (final check in result.checks) {
      if (check.isBlocking && check.status == 'FAILED') {
        failWith(check.errorCode!, check.message);
      }
    }
    if (!result.eligible) {
      failWith(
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
    final section = await requireSection(session, sectionId);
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
    final (:enrollments, :sections) = await loadStudentEnrollments(
      session,
      studentId,
      transaction: tx,
    );
    final active = enrollments
        .where((e) => e.status == 'ENROLLED' && e.id != excludedEnrollmentId)
        .toList();
    final passed = passedCourseIds(enrollments, sections);
    final credits = await registeredCreditsForTerm(
      session,
      tx,
      active,
      sections,
      term.id!,
    );
    final requested = course?.credits.toDouble() ?? 0;

    await check('REGISTRATION_PERIOD', 'Thời hạn đăng ký', () async {
      final context = await requireOpenContext(
        session,
        studentId,
        transaction: tx,
        termId: term.id,
      );
      _requireEditablePhase(context, section.teachingPhase);
    });
    await check('STUDENT_STATUS', 'Trạng thái học vụ', () async {
      requireStudyingStudent(student);
    });
    await check('CURRICULUM_MEMBERSHIP', 'Thuộc CTĐT', () async {
      final version = await _curriculumVersion(session, student!, tx);
      final item = await CurriculumItem.db.findFirstRow(
        session,
        where: (t) =>
            t.curriculumVersionId.equals(student.curriculumVersionId) &
            t.courseId.equals(section.courseId),
        transaction: tx,
      );
      // Sinh viên phải có CTĐT chính thức; môn ngoài CTĐT chỉ được đăng ký
      // khi chính sách [outsideCurriculumAllowed] bật.
      if (version?.status != 'PUBLISHED' ||
          (item == null && !outsideCurriculumAllowed)) {
        failWith(
          'COURSE_NOT_IN_CURRICULUM',
          'Môn học không thuộc CTĐT chính thức.',
        );
      }
    }, applicable: student != null);
    await check('COURSE_STATUS', 'Trạng thái môn học', () async {
      if (course == null || !course.isActive) {
        failWith('COURSE_NOT_OPEN', 'Môn học chưa được admin mở.');
      }
    });
    await check('SECTION_STATUS', 'Trạng thái lớp', () async {
      if (section.status != 'OPEN') {
        failWith('SECTION_NOT_OPEN', 'Lớp học phần chưa được mở đăng ký.');
      }
    });
    await check('ACADEMIC_RESULT', 'Kết quả học tập', () async {
      if (enrollments.any(
        (e) =>
            e.id != excludedEnrollmentId &&
            _isCourseInProgress(e, sections, section.courseId),
      )) {
        failWith('COURSE_IN_PROGRESS', 'Môn đang học hoặc chờ công bố điểm.');
      }
      if (enrollmentType == 'IMPROVEMENT') {
        if (!improvementAllowed) {
          failWith('IMPROVEMENT_NOT_ALLOWED', 'Chưa cho phép học cải thiện.');
        }
        if (!passed.contains(course!.id)) {
          failWith(
            'IMPROVEMENT_REQUIRES_PASSED_COURSE',
            'Học cải thiện yêu cầu môn đã đạt được công nhận.',
          );
        }
      } else if (passed.contains(course!.id)) {
        failWith('COURSE_ALREADY_PASSED', 'Sinh viên đã học đạt môn này.');
      }
    }, applicable: course != null);
    await check('PREREQUISITE', 'Môn tiên quyết', () async {
      final rules = await prerequisiteRules(
        session,
        courseIds: {section.courseId},
        curriculumVersionId: student?.curriculumVersionId,
        transaction: tx,
      );
      final missing = {
        for (final rule in missingPrerequisites(
          rules[section.courseId] ?? const [],
          passed: passed,
          current: currentCourseIds(active, sections, term.id!),
        ))
          rule.courseId: rule,
      };
      final thesis = await GraduationThesisRules.load(
        session,
        versionIds: {?student?.curriculumVersionId},
        courseIds: {section.courseId},
        transaction: tx,
      );
      final thesisProblem = thesis.problem(
        section.courseId,
        student?.curriculumVersionId,
        passed,
      );
      // Điều kiện khóa luận đã nêu tiểu luận chuyên ngành, không nhắc lại.
      if (thesisProblem != null) {
        missing.removeWhere((id, _) => thesis.isProject(id));
      }
      if (missing.isEmpty) {
        if (thesisProblem == null) return;
        failWith('PREREQUISITE_NOT_MET', thesisProblem);
      }
      final courses = await Course.db.find(
        session,
        where: (t) => t.id.inSet(missing.keys.toSet()),
        orderBy: (t) => t.code,
        transaction: tx,
      );
      final parallel = courses.where((c) => missing[c.id]!.parallel);
      failWith(
        'PREREQUISITE_NOT_MET',
        'Chưa đạt môn học trước: ${_courseNames(courses)}.'
            '${parallel.isEmpty ? '' : ' Được học song song: hãy đăng ký '
                      '${_courseNames(parallel)} trong học kỳ này trước.'}'
            '${thesisProblem == null ? '' : ' $thesisProblem'}',
      );
    }, applicable: course != null);
    await check('DUPLICATE_ENROLLMENT', 'Đăng ký trùng', () async {
      _checkExistingRegistrations(active, sections, section, term, course!);
    }, applicable: course != null);
    await check('CREDIT_LIMIT', 'Giới hạn tín chỉ', () async {
      if (credits + requested > kMaxCreditsPerTerm) {
        failWith(
          'CREDIT_LIMIT_EXCEEDED',
          'Vượt giới hạn ${kMaxCreditsPerTerm.toInt()} tín chỉ của học kỳ.',
        );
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
      () async => _validateCapacity(
        session,
        tx,
        section,
        plannedSeat:
            student != null &&
            course != null &&
            enrollmentType == 'REGULAR' &&
            !_hasAttempted(enrollments, sections, course.id!) &&
            await _isPlannedCourse(session, tx, student, term, course.id!),
      ),
    );
    return RegistrationEligibilityDto(
      eligible: isEligible(checks),
      registeredCredits: credits,
      requestedCredits: requested,
      projectedCredits: credits + requested,
      maxAllowedCredits: kMaxCreditsPerTerm,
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
      failWith('STUDENT_NOT_FOUND', 'Không tìm thấy hồ sơ sinh viên.');
    }
    requireStudyingStudent(student);
    final term = await _term(session, null, termId);
    final context = await requireOpenContext(
      session,
      studentId,
      termId: term.id,
    );
    final version = await _curriculumVersion(session, student, null);
    final planned = resolvePlannedSemester(student, version, term);
    final progress = await AcademicProgressService.getProgress(
      session,
      student,
    );
    final (:enrollments, :sections) = await loadStudentEnrollments(
      session,
      studentId,
    );
    final active = enrollments.where((e) => e.status == 'ENROLLED').toList();
    final planCourseIds = {
      for (final item in progress?.courses ?? <AcademicCourseProgressDto>[])
        item.courseId,
    };
    final openSections = planCourseIds.isEmpty
        ? <CourseSectionDto>[]
        : await sectionsForStudent(
            session,
            student,
            term,
            await CourseSection.db.find(
              session,
              where: (t) =>
                  t.termId.equals(termId) &
                  t.status.equals('OPEN') &
                  t.teachingPhase.inSet(context.editablePhases!.toSet()) &
                  t.courseId.inSet(planCourseIds),
              orderBy: (t) => t.sectionCode,
            ),
          );
    // Môn Admin đã ẩn không đăng ký được nên không hiện lớp để chọn.
    final sectionCourseIds = {for (final s in openSections) s.courseId};
    final hiddenCourseIds = {
      if (sectionCourseIds.isNotEmpty)
        for (final course in await Course.db.find(
          session,
          where: (t) => t.id.inSet(sectionCourseIds) & t.isActive.equals(false),
        ))
          course.id!,
    };
    final courses = <RegistrationPlanCourseDto>[];
    for (final item in progress?.courses ?? <AcademicCourseProgressDto>[]) {
      // A passed course may also have an improvement enrollment in progress.
      final inProgress = enrollments.any(
        (e) => _isCourseInProgress(e, sections, item.courseId),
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
      final (reasonCode, reason) = _planReason(status, unresolved: unresolved);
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
          reasonCode: reasonCode,
          reason: reason,
          sections: [
            if (!hiddenCourseIds.contains(item.courseId))
              for (final section in openSections)
                if (section.courseId == item.courseId) section,
          ],
        ),
      );
    }
    return StudentRegistrationPlanDto(
      term: term,
      plannedSemester: planned,
      planResolutionStatus: planned == null ? 'UNRESOLVED' : 'RESOLVED',
      planResolutionMessage: planned == null
          ? 'Cần năm nhập học, CTĐT đã công bố và kỳ HK1/HK2 của năm học YYYY-YYYY.'
          : null,
      registrationOpen: true,
      maxAllowedCredits: kMaxCreditsPerTerm,
      registeredCredits: await registeredCreditsForTerm(
        session,
        null,
        active,
        sections,
        term.id!,
      ),
      courses: courses,
    );
  }

  /// DTO của [sections] trong học kỳ [term], với `availableSeats` là số chỗ
  /// [student] thật sự đăng ký được: môn học đúng kế hoạch lần đầu không dùng
  /// được chỗ dự phòng (cùng quy tắc với [_validateCapacity]).
  static Future<List<CourseSectionDto>> sectionsForStudent(
    Session session,
    Student student,
    AcademicTerm term,
    List<CourseSection> sections,
  ) async {
    final dtos = await CourseSectionService.toDtos(session, sections);
    if (dtos.every((s) => s.reservedSeats == 0)) return dtos;
    final version = await _curriculumVersion(session, student, null);
    final planned = resolvePlannedSemester(student, version, term);
    if (planned == null) return dtos;
    final items = await CurriculumItem.db.find(
      session,
      where: (t) =>
          t.curriculumVersionId.equals(version!.id!) &
          t.semester.equals(planned) &
          t.courseId.inSet({for (final s in dtos) s.courseId}),
    );
    final (:enrollments, sections: taken) = await loadStudentEnrollments(
      session,
      student.id!,
    );
    final plannedIds = {
      for (final item in items)
        if (!_hasAttempted(enrollments, taken, item.courseId)) item.courseId,
    };
    return [
      for (final s in dtos)
        plannedIds.contains(s.courseId)
            ? s.copyWith(
                availableSeats: math.max(
                  0,
                  s.capacity - s.reservedSeats - s.currentEnrollment,
                ),
              )
            : s,
    ];
  }

  /// Ma ly do va noi dung hien thi cho mot mon trong ke hoach dang ky.
  static (String?, String?) _planReason(
    String status, {
    required bool unresolved,
  }) {
    if (unresolved) {
      return (
        'PLANNED_SEMESTER_UNRESOLVED',
        'Chưa đủ dữ liệu xác định học kỳ kế hoạch.',
      );
    }
    if (status == 'IN_PROGRESS') {
      return ('COURSE_IN_PROGRESS', 'Môn đang học hoặc đang chờ công bố điểm.');
    }
    if (status == 'PASSED' && !improvementAllowed) {
      return ('IMPROVEMENT_NOT_ALLOWED', null);
    }
    return (null, null);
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
      final context = await requireOpenContext(
        session,
        studentId,
        transaction: tx,
        termId: term.id,
      );
      _requireEditablePhase(context, section.teachingPhase);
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
        newEnrollment(
          studentId: studentId,
          sectionId: sectionId,
          enrollmentType: enrollmentType,
          registrationOrigin: _origin(context),
          source: EnrollmentSource.selfRegistered,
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
      final current = await _requireActiveEnrollment(
        session,
        tx,
        studentId,
        enrollmentId,
      );
      final section = await _lockSection(session, tx, current.sectionId);
      final context = await requireOpenContext(
        session,
        studentId,
        transaction: tx,
        termId: section.termId,
      );
      _requireEditablePhase(context, section.teachingPhase);
      await _requireNoParallelDependents(session, tx, studentId, section);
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
      final current = await _requireActiveEnrollment(
        session,
        tx,
        studentId,
        enrollmentId,
      );
      if (current.sectionId == targetSectionId) {
        failWith('ALREADY_ENROLLED', 'Sinh viên đã đăng ký lớp học phần này.');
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
        failWith(
          'INVALID_SECTION_SWITCH',
          'Chỉ được chuyển sang lớp cùng môn và học kỳ.',
        );
      }
      final term = await _term(session, tx, target.termId);
      final context = await requireOpenContext(
        session,
        studentId,
        transaction: tx,
        termId: term.id,
      );
      _requireEditablePhase(context, oldSection.teachingPhase);
      _requireEditablePhase(context, target.teachingPhase);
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
        newEnrollment(
          studentId: studentId,
          sectionId: targetSectionId,
          enrollmentType: current.enrollmentType,
          registrationOrigin: _origin(context),
          source: EnrollmentSource.selfRegistered,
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
    final sectionIds = {for (final e in enrollments) e.sectionId};
    final sections = sectionIds.isEmpty
        ? <int, CourseSection>{}
        : {
            for (final s in await CourseSection.db.find(
              session,
              where: (t) => t.id.inSet(sectionIds),
            ))
              s.id!: s,
          };
    final visible = [
      for (final enrollment in enrollments)
        if (sections[enrollment.sectionId] case final section?)
          if (termId == null || section.termId == termId) (enrollment, section),
    ];
    final dtos = await CourseSectionService.toDtos(session, [
      for (final (_, section) in visible) section,
    ]);
    return [
      for (var i = 0; i < visible.length; i++)
        _enrollmentDto(visible[i].$1, visible[i].$2, dtos[i]),
    ];
  }

  /// F17 is scoped to the sole open term; historical reads use list() directly.
  static Future<List<StudentEnrollmentDto>> listRegistrations(
    Session session,
    int studentId, {
    int? termId,
  }) async {
    final context = await requireOpenContext(
      session,
      studentId,
      termId: termId,
    );
    return list(session, studentId, termId: context.term!.id);
  }

  /// Dang ky bi huy theo lop (SECTION_CANCELLED) cua sinh vien, chi doc va
  /// khong phu thuoc dot dang ky dang mo. [termId] null = moi hoc ky.
  static Future<List<StudentEnrollmentDto>> listCancelledSections(
    Session session,
    int studentId, {
    int? termId,
  }) async {
    if (termId != null) await requireTerm(session, termId);
    final all = await list(session, studentId, termId: termId);
    final cancelled = all.where((e) => e.status == 'SECTION_CANCELLED').toList()
      ..sort((a, b) {
        final at = a.cancelledAt ?? a.registeredAt;
        final bt = b.cancelledAt ?? b.registeredAt;
        return bt.compareTo(at);
      });
    return cancelled;
  }

  /// Lich hoc cua mot hoc ky, ke ca hoc ky da qua: cong bo diem chuyen luot
  /// hoc sang COMPLETED nhung sinh vien van thuoc lop do.
  ///
  /// O day `status` chi cho biet sinh vien co trong danh sach lop, nen luon la
  /// ENROLLED: client chi ve buoi hoc co trang thai nay. Ket qua hoc tap lay
  /// tu Academic Progress. Lop con la ban nhap chua hien cho sinh vien.
  static Future<List<StudentEnrollmentDto>> timetable(
    Session session,
    int studentId,
    int termId,
  ) async {
    final all = await list(session, studentId, termId: termId);
    return [
      for (final e in all)
        if (kSectionMemberStatuses.contains(e.status) &&
            e.section.status != 'CANCELLED' &&
            e.section.status != 'DRAFT')
          e.copyWith(status: 'ENROLLED', isOfficial: true),
    ];
  }

  /// Suggestions are a snapshot; register() rechecks everything under locks.
  static Future<List<RegistrationRecommendationDto>> recommendCourses(
    Session session,
    int studentId,
    int termId,
  ) =>
      _registrationAdvice(session, studentId, termId, includeIneligible: false);

  static Future<RegistrationAdvisoryDto> getRegistrationAdvisory(
    Session session,
    int studentId,
    int termId,
  ) async => RegistrationAdvisoryDto(
    termId: termId,
    items: await _registrationAdvice(
      session,
      studentId,
      termId,
      includeIneligible: true,
    ),
  );

  static Future<List<RegistrationRecommendationDto>> _registrationAdvice(
    Session session,
    int studentId,
    int termId, {
    required bool includeIneligible,
  }) async {
    final student = requireStudyingStudent(
      await Student.db.findById(session, studentId),
    );
    final term = await _term(session, null, termId);
    if (!includeIneligible) {
      await requireOpenContext(session, studentId, termId: term.id);
    }
    final version = await _curriculumVersion(session, student, null);
    if (version?.status != 'PUBLISHED') {
      failWith('CURRICULUM_NOT_PUBLISHED', 'CTĐT chưa được công bố.');
    }
    final progress = await AcademicProgressService.getProgress(
      session,
      student,
    );
    if (progress == null) return [];
    final candidates = progress.courses
        .where(
          (item) =>
              includeIneligible ||
              (item.status != 'PASSED' && item.status != 'IN_PROGRESS'),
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
    final byCourse = <int, List<CourseSection>>{};
    for (final section in openSections) {
      byCourse.putIfAbsent(section.courseId, () => []).add(section);
    }
    final result = <RegistrationRecommendationDto>[];
    for (final item in candidates) {
      final sections = byCourse[item.courseId] ?? <CourseSection>[];
      final valid = <CourseSectionDto>[];
      final evaluations = <RegistrationSectionCheckDto>[];
      for (final section in sections) {
        try {
          final evaluation = await _evaluate(
            session,
            null,
            studentId,
            section,
            term,
          );
          evaluations.add(
            RegistrationSectionCheckDto(
              sectionId: section.id!,
              eligibilityStatus: _advisoryStatus(evaluation),
              result: evaluation,
            ),
          );
          if (evaluation.eligible) {
            valid.add(await CourseSectionService.toDto(session, section));
          }
        } on AppException {
          // Giu cach F24 bo qua lop khong kha dung; F27 khong giau loi du lieu.
          if (includeIneligible) rethrow;
        }
      }
      if (valid.isEmpty && !includeIneligible) continue;
      final recommendation = _toRecommendation(item, valid);
      _addAdvisoryDetails(recommendation, item, evaluations);
      result.add(recommendation);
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
    var rank = 0;
    for (final item in result) {
      if (item.isPriority == true) item.priorityRank = ++rank;
    }
    return result;
  }

  /// Khong the xac nhan lich hoc khi thieu du lieu. Loi nghiep vu da ro
  /// (tien quyet, het cho...) van la INELIGIBLE du co mot kiem tra chua ro.
  static String _advisoryStatus(RegistrationEligibilityDto result) {
    if (result.eligible) return 'ELIGIBLE';
    const missingData = {'SECTION_INCOMPLETE', 'TERM_PHASE_NOT_CONFIGURED'};
    final failed = result.checks.where(
      (c) => c.isBlocking && c.status == 'FAILED',
    );
    return failed.any((c) => !missingData.contains(c.errorCode))
        ? 'INELIGIBLE'
        : 'UNKNOWN';
  }

  static void _addAdvisoryDetails(
    RegistrationRecommendationDto recommendation,
    AcademicCourseProgressDto course,
    List<RegistrationSectionCheckDto> evaluations,
  ) {
    // Chi lay bo checks cua mot lop; khong ghep cac dieu kien da dat cua
    // nhieu lop thanh mot ket luan du dieu kien khong co that.
    final representative =
        evaluations
            .where((e) => e.eligibilityStatus == 'ELIGIBLE')
            .firstOrNull ??
        evaluations
            .where((e) => e.eligibilityStatus == 'UNKNOWN')
            .firstOrNull ??
        evaluations.firstOrNull;
    final status = representative?.eligibilityStatus ?? 'INELIGIBLE';
    recommendation.eligibilityStatus = status;
    recommendation.eligible = status == 'UNKNOWN' ? null : status == 'ELIGIBLE';
    recommendation.isPriority =
        course.isRequired &&
        course.status != 'PASSED' &&
        course.status != 'IN_PROGRESS';
    recommendation.sectionChecks = evaluations;
    recommendation.checks =
        representative?.result.checks ??
        [
          RegistrationConditionDto(
            code: 'SECTION_STATUS',
            title: 'Lớp học phần',
            status: 'FAILED',
            isBlocking: true,
            message: 'Chưa có lớp mở cho môn học trong học kỳ này.',
            errorCode: 'NO_OPEN_SECTIONS',
          ),
        ];
    recommendation.evidence = [
      RegistrationEvidenceDto(
        code: 'CURRICULUM_REQUIREMENT',
        value: course.isRequired ? 'REQUIRED' : 'ELECTIVE',
      ),
      RegistrationEvidenceDto(code: 'ACADEMIC_STATUS', value: course.status),
      for (final evaluation in evaluations)
        RegistrationEvidenceDto(
          code: 'CREDIT_LIMIT',
          sectionId: evaluation.sectionId,
          value:
              '${evaluation.result.registeredCredits} + '
              '${evaluation.result.requestedCredits} / ${evaluation.result.maxAllowedCredits}',
        ),
    ];
    if (status != 'ELIGIBLE') {
      final blocked = recommendation.checks!
          .where((c) => c.status == 'FAILED')
          .map((c) => c.message)
          .join(' ');
      recommendation.reason = '${recommendation.reason} $blocked'.trim();
    }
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
      courseCode: sections.firstOrNull?.courseCode ?? item.course.code,
      courseName: sections.firstOrNull?.courseName ?? item.course.name,
      credits: sections.firstOrNull?.credits ?? item.course.credits,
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
    final roster = await enrolledRoster(session, sectionId);
    return [
      for (final (:enrollment, :student, :account) in roster)
        RegisteredStudentDto(
          studentId: student.id!,
          studentCode: student.studentCode,
          studentName: account?.name,
          schoolEmail: account?.schoolEmail ?? '',
          enrollmentId: enrollment.id!,
          registeredAt: enrollment.registeredAt,
          status: enrollment.status,
        ),
    ];
  }

  static Future<void> _lockStudent(
    Session session,
    Transaction tx,
    int id,
  ) async {
    if (!await lockStudentRow(session, tx, id)) {
      failWith('STUDENT_NOT_FOUND', 'Không tìm thấy hồ sơ sinh viên.');
    }
  }

  static Future<Enrollment> _requireActiveEnrollment(
    Session session,
    Transaction tx,
    int studentId,
    int enrollmentId,
  ) async {
    final current = await Enrollment.db.findById(
      session,
      enrollmentId,
      transaction: tx,
    );
    if (current == null ||
        current.studentId != studentId ||
        current.status != 'ENROLLED') {
      failWith('ENROLLMENT_NOT_FOUND', 'Không tìm thấy đăng ký hiệu lực.');
    }
    return current;
  }

  static Future<CourseSection> _lockSection(
    Session session,
    Transaction tx,
    int id,
  ) async {
    if (!await lockSectionRow(session, tx, id)) {
      failWith('SECTION_NOT_FOUND', 'Không tìm thấy lớp học phần.');
    }
    return (await CourseSection.db.findById(session, id, transaction: tx))!;
  }

  static Future<AcademicTerm> _term(
    Session session,
    Transaction? tx,
    int id,
  ) => requireTerm(session, id, transaction: tx);

  static Future<CurriculumVersion?> _curriculumVersion(
    Session session,
    Student student,
    Transaction? tx,
  ) async {
    final versionId = student.curriculumVersionId;
    return versionId == null
        ? null
        : CurriculumVersion.db.findById(session, versionId, transaction: tx);
  }

  static String _courseNames(Iterable<Course> courses) =>
      courses.map((c) => '${c.name} (${c.code})').join(', ');

  /// Không cho hủy môn học trước khi sinh viên còn đăng ký trong cùng học kỳ
  /// một môn được học song song với nó: phải hủy môn đó trước.
  static Future<void> _requireNoParallelDependents(
    Session session,
    Transaction tx,
    int studentId,
    CourseSection section,
  ) async {
    final (:enrollments, :sections) = await loadStudentEnrollments(
      session,
      studentId,
      transaction: tx,
    );
    final passed = passedCourseIds(enrollments, sections);
    if (passed.contains(section.courseId)) return;
    final others = currentCourseIds(enrollments, sections, section.termId)
      ..remove(section.courseId);
    if (others.isEmpty) return;
    final student = await Student.db.findById(
      session,
      studentId,
      transaction: tx,
    );
    final rules = await prerequisiteRules(
      session,
      courseIds: others,
      curriculumVersionId: student!.curriculumVersionId,
      transaction: tx,
    );
    final dependentIds = {
      for (final id in others)
        if ((rules[id] ?? const <PrerequisiteRule>[]).any(
          (r) => r.parallel && r.courseId == section.courseId,
        ))
          id,
    };
    if (dependentIds.isEmpty) return;
    final dependents = await Course.db.find(
      session,
      where: (t) => t.id.inSet(dependentIds),
      orderBy: (t) => t.code,
      transaction: tx,
    );
    failWith(
      'PARALLEL_COURSE_REGISTERED',
      'Môn này là môn học trước của ${_courseNames(dependents)} mà bạn đang '
          'đăng ký học song song. Hãy hủy ${_courseNames(dependents)} trước.',
    );
  }

  /// Mon [courseId] dang hoc hoac da hoc xong nhung chua cong bo diem.
  static bool _isCourseInProgress(
    Enrollment e,
    Map<int, CourseSection> sections,
    int courseId,
  ) =>
      sections[e.sectionId]?.courseId == courseId &&
      sections[e.sectionId]?.status != 'CANCELLED' &&
      (e.status == 'ENROLLED' ||
          (e.status == 'COMPLETED' &&
              (e.gradeStatus != 'PUBLISHED' || e.publishedAt == null)));

  static void _checkExistingRegistrations(
    List<Enrollment> active,
    Map<int, CourseSection> sections,
    CourseSection target,
    AcademicTerm term,
    Course course,
  ) {
    if (active.any((e) => e.sectionId == target.id)) {
      failWith('ALREADY_ENROLLED', 'Sinh viên đã đăng ký lớp học phần này.');
    }
    if (hasActiveEnrollmentForCourse(
      active,
      sections,
      courseId: course.id!,
      termId: term.id!,
    )) {
      failWith(
        'COURSE_ALREADY_ENROLLED',
        'Sinh viên đã đăng ký môn trong học kỳ này.',
      );
    }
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
      failWith('SECTION_INCOMPLETE', 'Lớp chưa có lịch học.');
    }
    final conflict = await findScheduleConflict(
      session,
      range: requireTeachingPhaseRange(term, target.teachingPhase),
      slots: targetSlots.map(timetableSlot).toList(),
      others: active.map((e) => sections[e.sectionId]).nonNulls,
      transaction: tx,
    );
    if (conflict != null) {
      failWith(
        'TIMETABLE_CONFLICT',
        'Trùng thời khóa biểu với lớp đã đăng ký.',
      );
    }
  }

  /// Sinh viên học đúng kế hoạch ([plannedSeat]) chỉ dùng được
  /// `capacity - reservedSeats`; phần giữ lại dành cho học lại, học vượt,
  /// học bù và cải thiện.
  static Future<void> _validateCapacity(
    Session session,
    Transaction? tx,
    CourseSection section, {
    required bool plannedSeat,
  }) async {
    final count = await countEnrolled(session, section.id!, transaction: tx);
    if (count >= section.capacity) {
      failWith('SECTION_FULL', 'Lớp học phần đã hết chỗ.');
    }
    if (plannedSeat && count >= section.capacity - section.reservedSeats) {
      failWith(
        'PLANNED_SEATS_FULL',
        'Lớp đã hết chỗ cho sinh viên học đúng kế hoạch; '
            'chỗ còn lại dành cho học lại và học vượt.',
      );
    }
  }

  /// Sinh viên đã từng học xong môn (đạt hoặc rớt) thì là học lại/cải thiện.
  static bool _hasAttempted(
    List<Enrollment> enrollments,
    Map<int, CourseSection> sections,
    int courseId,
  ) => enrollments.any(
    (e) =>
        e.status == 'COMPLETED' && sections[e.sectionId]?.courseId == courseId,
  );

  /// Môn nằm đúng học kỳ kế hoạch của khóa sinh viên trong [term].
  static Future<bool> _isPlannedCourse(
    Session session,
    Transaction? tx,
    Student student,
    AcademicTerm term,
    int courseId,
  ) async {
    final version = await _curriculumVersion(session, student, tx);
    final planned = resolvePlannedSemester(student, version, term);
    if (planned == null) return false;
    final item = await CurriculumItem.db.findFirstRow(
      session,
      where: (t) =>
          t.curriculumVersionId.equals(version!.id!) &
          t.courseId.equals(courseId) &
          t.semester.equals(planned),
      transaction: tx,
    );
    return item != null;
  }

  static Future<StudentEnrollmentDto> _toDto(
    Session session,
    Enrollment enrollment, {
    CourseSection? section,
  }) async {
    section ??= await CourseSection.db.findById(session, enrollment.sectionId);
    return _enrollmentDto(
      enrollment,
      section!,
      await CourseSectionService.toDto(session, section),
    );
  }

  static StudentEnrollmentDto _enrollmentDto(
    Enrollment enrollment,
    CourseSection section,
    CourseSectionDto sectionDto,
  ) {
    return StudentEnrollmentDto(
      enrollmentId: enrollment.id!,
      section: sectionDto,
      status: enrollment.status,
      isOfficial:
          enrollment.status == 'ENROLLED' && section.status != 'CANCELLED',
      enrollmentType: enrollment.enrollmentType,
      source: enrollment.source,
      registrationOrigin: enrollment.registrationOrigin,
      registeredAt: enrollment.registeredAt,
      cancelledAt: enrollment.cancelledAt,
      cancelReason: enrollment.status == 'SECTION_CANCELLED'
          ? section.cancelReason
          : null,
    );
  }
}
