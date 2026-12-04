import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart';
import 'enrollment_rules.dart';

/// A snapshot for one request. No advisory state is stored in the database.
class StudentAcademicContext {
  StudentAcademicContext({
    required this.student,
    required this.version,
    required this.curriculum,
    required this.progress,
    required this.prerequisites,
    required this.prerequisiteNames,
    required this.creditLimit,
    this.sectionTerm,
    this.availableSections = const {},
  });

  final Student student;
  final CurriculumVersion version;
  final Curriculum curriculum;
  final AcademicProgressDto progress;
  final Map<int, List<int>> prerequisites;
  final Map<int, String> prerequisiteNames;
  final double creditLimit;
  final String? sectionTerm;
  final Map<int, List<Map<String, Object?>>> availableSections;
}

class AdvisoryCourse {
  AdvisoryCourse(
    this.course,
    this.reasonCode,
    this.reasonMessage, {
    this.prerequisites = const [],
  });

  final AcademicCourseProgressDto course;
  final String reasonCode;
  final String reasonMessage;
  final List<String> prerequisites;

  Map<String, Object?> toJson() => {
    'courseId': course.courseId,
    'code': course.course.code,
    'name': course.course.name,
    'credits': course.course.credits,
    'curriculumSemester': course.semester,
    'required': course.isRequired,
    'status': course.status,
    'reasonCode': reasonCode,
    'reason': reasonMessage,
    if (prerequisites.isNotEmpty) 'prerequisites': prerequisites,
  };
}

class AdvisoryTermPlan {
  AdvisoryTermPlan(this.semester, this.courses, this.blocked);

  final int semester;
  final List<AdvisoryCourse> courses;
  final List<AdvisoryCourse> blocked;

  int get credits {
    var total = 0;
    for (final item in courses) {
      total += item.course.course.credits;
    }
    return total;
  }

  Map<String, Object?> toJson() {
    final recommendedCourses = <Map<String, Object?>>[];
    for (var i = 0; i < courses.length; i++) {
      final item = courses[i].toJson();
      item['plannedSemester'] = semester;
      item['priority'] = i + 1;
      recommendedCourses.add(item);
    }

    final blockedCourses = <Map<String, Object?>>[];
    for (final course in blocked) {
      final item = course.toJson();
      item['plannedSemester'] = semester;
      blockedCourses.add(item);
    }

    return {
      'semester': semester,
      'plannedCredits': credits,
      'recommendedCourses': recommendedCourses,
      'blockedCourses': blockedCourses,
    };
  }
}

class AcademicAdvisoryService {
  static Future<StudentAcademicContext?> getStudentAcademicContext(
    Session session,
    Student student,
  ) async {
    final version = await CurriculumVersion.db.findById(
      session,
      student.curriculumVersionId,
    );
    if (version == null ||
        (version.status != 'PUBLISHED' && version.status != 'ARCHIVED')) {
      return null;
    }
    final curriculum = await Curriculum.db.findById(
      session,
      version.curriculumId,
    );
    final progress = await AcademicProgressService.getProgress(
      session,
      student,
    );
    if (curriculum == null || progress == null) return null;

    final courseIds = progress.courses.map((e) => e.courseId).toSet();
    final prerequisites = courseIds.isEmpty
        ? <Prerequisite>[]
        : await Prerequisite.db.find(
            session,
            where: (t) => t.courseId.inSet(courseIds),
          );
    final prerequisiteIds = prerequisites
        .map((e) => e.prerequisiteCourseId)
        .toSet();
    final prerequisiteCourses = prerequisiteIds.isEmpty
        ? <Course>[]
        : await Course.db.find(
            session,
            where: (t) => t.id.inSet(prerequisiteIds),
          );
    final terms = await AcademicTerm.db.find(session);
    final now = DateTime.now().toUtc();
    final planned = <AcademicTerm>[];
    final active = <AcademicTerm>[];
    for (final term in terms) {
      if (term.status == 'PLANNED' && term.startAt.isAfter(now)) {
        planned.add(term);
      }
      if (term.status == 'ACTIVE') {
        active.add(term);
      }
    }
    planned.sort((a, b) => a.startAt.compareTo(b.startAt));

    AcademicTerm? sectionTerm;
    if (planned.length == 1) {
      sectionTerm = planned.first;
    } else if (planned.length > 1 && planned[0].startAt != planned[1].startAt) {
      sectionTerm = planned.first;
    }

    var limitTerm = sectionTerm;
    if (limitTerm == null && active.length == 1) {
      limitTerm = active.single;
    }
    final limit = limitTerm == null || limitTerm.maxCreditsPerTerm <= 0
        ? 28.0
        : maxAllowedCredits(limitTerm);
    final sectionsByCourse = await _loadAvailableSections(
      session,
      sectionTerm,
      courseIds,
    );
    final prerequisitesByCourse = <int, List<int>>{};
    for (final row in prerequisites) {
      if (!prerequisitesByCourse.containsKey(row.courseId)) {
        prerequisitesByCourse[row.courseId] = [];
      }
      prerequisitesByCourse[row.courseId]!.add(row.prerequisiteCourseId);
    }
    return StudentAcademicContext(
      student: student,
      version: version,
      curriculum: curriculum,
      progress: progress,
      prerequisites: prerequisitesByCourse,
      prerequisiteNames: {
        for (final course in prerequisiteCourses)
          if (course.id != null) course.id!: '${course.code} ${course.name}',
      },
      creditLimit: limit,
      sectionTerm: sectionTerm == null
          ? null
          : '${sectionTerm.academicYear} ${sectionTerm.termName}',
      availableSections: sectionsByCourse,
    );
  }

  static Future<Map<int, List<Map<String, Object?>>>> _loadAvailableSections(
    Session session,
    AcademicTerm? sectionTerm,
    Set<int> courseIds,
  ) async {
    final sections = sectionTerm == null || courseIds.isEmpty
        ? <CourseSection>[]
        : await CourseSection.db.find(
            session,
            where: (t) =>
                t.termId.equals(sectionTerm.id!) & t.courseId.inSet(courseIds),
          );
    final sectionIds = sections.map((e) => e.id).whereType<int>().toSet();
    final slots = sectionIds.isEmpty
        ? <TimetableSlot>[]
        : await TimetableSlot.db.find(
            session,
            where: (t) => t.courseSectionId.inSet(sectionIds),
          );
    final lecturerIds = sections.map((e) => e.lecturerId).toSet();
    final lecturers = lecturerIds.isEmpty
        ? <Lecturer>[]
        : await Lecturer.db.find(
            session,
            where: (t) => t.id.inSet(lecturerIds),
          );
    final lecturersById = {
      for (final lecturer in lecturers)
        if (lecturer.id != null) lecturer.id!: lecturer.lecturerCode,
    };
    final enrolled = sectionIds.isEmpty
        ? <Enrollment>[]
        : await Enrollment.db.find(
            session,
            where: (t) =>
                t.sectionId.inSet(sectionIds) & t.status.equals('ENROLLED'),
          );
    final occupied = <int, int>{};
    for (final row in enrolled) {
      occupied[row.sectionId] = (occupied[row.sectionId] ?? 0) + 1;
    }
    final sectionsByCourse = <int, List<Map<String, Object?>>>{};
    for (final section in sections) {
      if (section.status != 'OPEN') continue;
      final timetable = <Map<String, Object?>>[];
      for (final slot in slots) {
        if (slot.courseSectionId != section.id) continue;
        timetable.add({
          'dayOfWeek': slot.dayOfWeek,
          'startPeriod': slot.startPeriod,
          'endPeriod': slot.endPeriod,
          'room': slot.room,
        });
      }
      if (!sectionsByCourse.containsKey(section.courseId)) {
        sectionsByCourse[section.courseId] = [];
      }
      final seats = section.capacity - (occupied[section.id] ?? 0);
      sectionsByCourse[section.courseId]!.add({
        'sectionCode': section.sectionCode,
        'phase': section.teachingPhase,
        'availableSeats': seats < 0 ? 0 : seats,
        'status': section.status,
        'lecturerCode': lecturersById[section.lecturerId],
        'timetable': timetable,
      });
    }
    return sectionsByCourse;
  }

  static int nextSemester(StudentAcademicContext context) {
    int? latestSemester;
    for (final course in context.progress.courses) {
      if (course.status == 'NOT_STARTED') continue;
      if (latestSemester == null || course.semester > latestSemester) {
        latestSemester = course.semester;
      }
    }
    if (latestSemester == null) return 1;
    return latestSemester + 1;
  }

  /// Plans only mandatory courses: elective group quotas are not represented in
  /// the current schema, so choosing an elective would invent a requirement.
  static List<AdvisoryTermPlan> buildStudyPlan(
    StudentAcademicContext context, {
    required int targetSemester,
    int termCount = 1,
    double? requestedCredits,
    bool allowAdvance = false,
  }) {
    final limit = requestedCredits == null
        ? context.creditLimit
        : requestedCredits.clamp(0, context.creditLimit).toDouble();
    final completed = context.progress.courses
        .where((e) => e.status == 'PASSED')
        .map((e) => e.courseId)
        .toSet();
    final unavailable = context.progress.courses
        .where((e) => e.status == 'IN_PROGRESS')
        .map((e) => e.courseId)
        .toSet();
    final plans = <AdvisoryTermPlan>[];
    for (var offset = 0; offset < termCount.clamp(1, 4); offset++) {
      final semester = targetSemester + offset;
      final candidates = context.progress.courses
          .where(
            (e) =>
                e.isRequired &&
                !completed.contains(e.courseId) &&
                !unavailable.contains(e.courseId) &&
                (allowAdvance || e.semester <= semester),
          )
          .toList();
      candidates.sort((a, b) {
        final priority = _priority(
          a,
          semester,
        ).compareTo(_priority(b, semester));
        if (priority != 0) return priority;
        final term = a.semester.compareTo(b.semester);
        return term != 0 ? term : a.course.code.compareTo(b.course.code);
      });
      final selected = <AdvisoryCourse>[];
      final blocked = <AdvisoryCourse>[];
      var credits = 0;
      for (final course in candidates) {
        final prereqIds =
            context.prerequisites[course.courseId] ?? const <int>[];
        final missing = prereqIds
            .where((id) => !completed.contains(id))
            .toList();
        final names = prereqIds
            .map((id) => context.prerequisiteNames[id] ?? 'ID $id')
            .toList();
        final unknown = prereqIds.any(
          (id) =>
              !context.prerequisiteNames.containsKey(id) ||
              !context.progress.courses.any((e) => e.courseId == id),
        );
        if (unknown) {
          blocked.add(
            AdvisoryCourse(
              course,
              'PREREQUISITE_UNKNOWN',
              'Chưa đủ dữ liệu kết quả của môn tiên quyết để xác nhận.',
              prerequisites: names,
            ),
          );
        } else if (missing.isNotEmpty) {
          blocked.add(
            AdvisoryCourse(
              course,
              'PREREQUISITE_NOT_MET',
              'Chưa có kết quả đạt chính thức của: ${missing.map((id) => context.prerequisiteNames[id]).join(', ')}.',
              prerequisites: names,
            ),
          );
        } else if (credits + course.course.credits > limit) {
          blocked.add(
            AdvisoryCourse(
              course,
              'CREDIT_LIMIT_EXCEEDED',
              'Thêm môn này sẽ vượt giới hạn ${limit.toStringAsFixed(0)} tín chỉ.',
              prerequisites: names,
            ),
          );
        } else {
          selected.add(
            _recommendedCourse(course, semester, names),
          );
          credits += course.course.credits;
        }
      }
      plans.add(AdvisoryTermPlan(semester, selected, blocked));
      // Only later terms may assume successful completion of planned courses.
      completed.addAll(selected.map((e) => e.course.courseId));
    }
    return plans;
  }

  static int _priority(AcademicCourseProgressDto course, int semester) {
    if (course.status == 'FAILED') return 0;
    if (course.semester < semester) return 1;
    if (course.semester == semester) return 2;
    return 4;
  }

  static AdvisoryCourse _recommendedCourse(
    AcademicCourseProgressDto course,
    int semester,
    List<String> prerequisites,
  ) {
    String reasonCode;
    String reason;
    if (course.status == 'FAILED') {
      reasonCode = 'RETAKE_REQUIRED';
      reason = 'Môn bắt buộc đã trượt, cần ưu tiên học lại.';
    } else if (course.semester < semester) {
      reasonCode = 'OVERDUE_REQUIRED';
      reason = 'Môn bắt buộc từ học kỳ trước chưa hoàn thành.';
    } else if (course.semester == semester) {
      reasonCode = 'REQUIRED_CURRENT_TERM';
      reason = 'Môn bắt buộc theo học kỳ dự kiến.';
    } else {
      reasonCode = 'ADVANCE_ELIGIBLE';
      reason =
          'Môn bắt buộc của kỳ sau, có thể cân nhắc học vượt nếu được mở lớp.';
    }
    return AdvisoryCourse(
      course,
      reasonCode,
      reason,
      prerequisites: prerequisites,
    );
  }

  static String buildPromptData(
    StudentAcademicContext context,
    String question, {
    required int targetSemester,
    required int termCount,
    double? requestedCredits,
    bool allowAdvance = false,
  }) {
    final plans = buildStudyPlan(
      context,
      targetSemester: targetSemester,
      termCount: termCount,
      requestedCredits: requestedCredits,
      allowAdvance: allowAdvance,
    );
    final normalized = question.toLowerCase();
    final asksPassed = RegExp(
      r'đã học|da hoc|hoàn thành|hoan thanh',
    ).hasMatch(normalized);
    final asksFailed = RegExp(
      r'trượt|truot|học lại|hoc lai',
    ).hasMatch(normalized);
    final asksRemaining = RegExp(
      r'chưa học|chua hoc|còn thiếu|con thieu|còn những môn|con nhung mon',
    ).hasMatch(normalized);
    final asksOverview = RegExp(
      r'tín chỉ|tin chi|tiến độ|tien do',
    ).hasMatch(normalized);
    final all = context.progress.courses;
    final named = <AcademicCourseProgressDto>[];
    final selected = <Map<String, Object?>>[];
    final passedIds = <int>{};
    final knownIds = <int>{};
    final statusCounts = {
      'PASSED': 0,
      'FAILED': 0,
      'IN_PROGRESS': 0,
      'NOT_STARTED': 0,
    };
    var requiredRemainingCount = 0;

    // Chọn dữ liệu liên quan đến câu hỏi, giữ thứ tự môn từ tiến độ học tập.
    for (final course in all) {
      knownIds.add(course.courseId);
      if (course.status == 'PASSED') {
        passedIds.add(course.courseId);
      }
      if (statusCounts.containsKey(course.status)) {
        statusCounts[course.status] = statusCounts[course.status]! + 1;
      }
      if (course.isRequired && course.status != 'PASSED') {
        requiredRemainingCount++;
      }

      final isNamed =
          normalized.contains(course.course.code.toLowerCase()) ||
          normalized.contains(course.course.name.toLowerCase());
      if (isNamed) {
        named.add(course);
      }

      var include = isNamed;
      if (asksPassed && course.status == 'PASSED') include = true;
      if (asksFailed && course.status == 'FAILED') include = true;
      if (asksRemaining &&
          course.isRequired &&
          course.status == 'NOT_STARTED') {
        include = true;
      }
      if (asksOverview && course.status == 'FAILED') include = true;

      if (include && selected.length < 60) {
        selected.add({
          'code': course.course.code,
          'name': course.course.name,
          'credits': course.course.credits,
          'semester': course.semester,
          'required': course.isRequired,
          'status': course.status,
        });
      }
    }

    final namedCourseChecks = <Map<String, Object?>>[];
    for (final course in named) {
      final prerequisiteIds = context.prerequisites[course.courseId] ?? [];
      final declaredNames = <String>[];
      final missingNames = <String>[];
      var hasUnknownPrerequisite = false;
      for (final id in prerequisiteIds) {
        final name = context.prerequisiteNames[id] ?? 'ID $id';
        declaredNames.add(name);
        if (!passedIds.contains(id)) {
          missingNames.add(name);
        }
        if (!context.prerequisiteNames.containsKey(id) ||
            !knownIds.contains(id)) {
          hasUnknownPrerequisite = true;
        }
      }

      String? reasonCode;
      if (course.status == 'PASSED') {
        reasonCode = 'ALREADY_PASSED';
      } else if (course.status == 'IN_PROGRESS') {
        if (course.statusDetail == 'CURRENTLY_ENROLLED') {
          reasonCode = 'ALREADY_ENROLLED';
        } else {
          reasonCode = 'INSUFFICIENT_DATA';
        }
      } else if (hasUnknownPrerequisite) {
        reasonCode = 'PREREQUISITE_UNKNOWN';
      } else if (missingNames.isNotEmpty) {
        reasonCode = 'PREREQUISITE_NOT_MET';
      }

      namedCourseChecks.add({
        'course': course.course.code,
        'status': course.status,
        'reasonCode': reasonCode,
        'declaredPrerequisites': declaredNames,
        'missingPrerequisites': missingNames,
        'academicEligibility': reasonCode == null
            ? 'NO_KNOWN_BLOCK'
            : 'BLOCKED',
      });
    }

    final isNextSemester = targetSemester == nextSemester(context);
    final openSections = <String, Object?>{};
    if (isNextSemester && context.sectionTerm != null && plans.isNotEmpty) {
      for (final item in plans.first.courses) {
        openSections[item.course.course.code] =
            context.availableSections[item.course.courseId] ?? const [];
      }
    }
    final planData = <Map<String, Object?>>[];
    for (final plan in plans) {
      planData.add(plan.toJson());
    }

    return jsonEncode({
      'source': 'BACKEND_ACADEMIC_ADVISORY',
      'studentCode': context.student.studentCode,
      'curriculum': context.curriculum.name,
      'curriculumVersion': context.version.versionCode,
      'admissionYear': context.student.admissionYear,
      'creditStatus': context.progress.creditStatus,
      'earnedCredits': context.progress.earnedCredits,
      'remainingCredits': context.progress.remainingCredits,
      'creditLimit': context.creditLimit,
      'sectionTerm': isNextSemester ? context.sectionTerm : null,
      'openSections': openSections,
      'statusCounts': statusCounts,
      'requiredRemainingCount': requiredRemainingCount,
      'namedCourseChecks': namedCourseChecks,
      'knownCourses': selected,
      'plans': planData,
      'warnings': [
        'Lộ trình dự kiến có điều kiện; không xác nhận có thể đăng ký ngay.',
        'Chưa có định mức từng nhóm tự chọn nên chưa xác định được nhóm tự chọn còn thiếu.',
        'Chỉ kiểm tra quan hệ tiên quyết đã khai báo; chưa xác nhận dữ liệu tiên quyết đã đầy đủ cho các môn không có khai báo.',
        'Học kỳ CTĐT và học kỳ lịch chưa có ánh xạ chính thức; thông tin lớp của kỳ lịch tiếp theo chỉ để tham khảo.',
        if (context.sectionTerm == null)
          'Chưa xác định được học kỳ lịch tiếp theo để kiểm tra lớp mở.',
        'Dữ liệu lớp chỉ tham khảo; chưa kiểm tra trùng lịch hoặc quyền đăng ký tại thời điểm hiện tại.',
        if (context.progress.creditStatus != 'CONFIRMED')
          'Chưa đủ quy tắc để xác nhận tín chỉ tích lũy và tín chỉ còn thiếu.',
        if (context.prerequisites.isEmpty)
          'Chưa có quan hệ tiên quyết được khai báo trong database; không thể xác nhận dữ liệu tiên quyết đã đầy đủ.',
      ],
    });
  }
}
