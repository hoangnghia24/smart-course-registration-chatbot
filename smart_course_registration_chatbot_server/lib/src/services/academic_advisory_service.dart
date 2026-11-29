import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart';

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

  int get credits =>
      courses.fold(0, (sum, item) => sum + item.course.course.credits);

  Map<String, Object?> toJson() => {
    'semester': semester,
    'plannedCredits': credits,
    'recommendedCourses': [
      for (var i = 0; i < courses.length; i++)
        {
          ...courses[i].toJson(),
          'plannedSemester': semester,
          'priority': i + 1,
        },
    ],
    'blockedCourses': [
      for (final item in blocked)
        {...item.toJson(), 'plannedSemester': semester},
    ],
  };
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
    final planned =
        terms
            .where((e) => e.status == 'PLANNED' && e.startAt.isAfter(now))
            .toList()
          ..sort((a, b) => a.startAt.compareTo(b.startAt));
    final active = terms.where((e) => e.status == 'ACTIVE').toList();
    final sectionTerm =
        planned.isNotEmpty &&
            (planned.length == 1 || planned[0].startAt != planned[1].startAt)
        ? planned.first
        : null;
    final limitTerm =
        sectionTerm ?? (active.length == 1 ? active.single : null);
    // Calendar terms do not encode the student's curriculum semester.
    final limit = limitTerm != null && limitTerm.maxCreditsPerTerm > 0
        ? limitTerm.maxCreditsPerTerm
        : 28.0;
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
      occupied.update(row.sectionId, (value) => value + 1, ifAbsent: () => 1);
    }
    final sectionsByCourse = <int, List<Map<String, Object?>>>{};
    for (final section in sections.where((e) => e.status == 'OPEN')) {
      final seats = section.capacity - (occupied[section.id] ?? 0);
      sectionsByCourse.putIfAbsent(section.courseId, () => []).add({
        'sectionCode': section.sectionCode,
        'phase': section.teachingPhase,
        'availableSeats': seats < 0 ? 0 : seats,
        'status': section.status,
        'lecturerCode': lecturersById[section.lecturerId],
        'timetable': slots
            .where((slot) => slot.courseSectionId == section.id)
            .map(
              (slot) => {
                'dayOfWeek': slot.dayOfWeek,
                'startPeriod': slot.startPeriod,
                'endPeriod': slot.endPeriod,
                'room': slot.room,
              },
            )
            .toList(),
      });
    }
    final prerequisitesByCourse = <int, List<int>>{};
    for (final row in prerequisites) {
      prerequisitesByCourse
          .putIfAbsent(row.courseId, () => [])
          .add(row.prerequisiteCourseId);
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

  static int nextSemester(StudentAcademicContext context) {
    final started = context.progress.courses
        .where((e) => e.status != 'NOT_STARTED')
        .map((e) => e.semester);
    if (started.isEmpty) return 1;
    return started.reduce((a, b) => a > b ? a : b) + 1;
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
          final reason = _reason(course, semester);
          selected.add(
            AdvisoryCourse(course, reason.$1, reason.$2, prerequisites: names),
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

  static (String, String) _reason(
    AcademicCourseProgressDto course,
    int semester,
  ) {
    if (course.status == 'FAILED') {
      return ('RETAKE_REQUIRED', 'Môn bắt buộc đã trượt, cần ưu tiên học lại.');
    }
    if (course.semester < semester) {
      return (
        'OVERDUE_REQUIRED',
        'Môn bắt buộc từ học kỳ trước chưa hoàn thành.',
      );
    }
    if (course.semester == semester) {
      return ('REQUIRED_CURRENT_TERM', 'Môn bắt buộc theo học kỳ dự kiến.');
    }
    return (
      'ADVANCE_ELIGIBLE',
      'Môn bắt buộc của kỳ sau, có thể cân nhắc học vượt nếu được mở lớp.',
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
    final named = all
        .where(
          (course) =>
              normalized.contains(course.course.code.toLowerCase()) ||
              normalized.contains(course.course.name.toLowerCase()),
        )
        .toList();
    final selected = all
        .where((course) {
          if (asksPassed && course.status == 'PASSED') return true;
          if (asksFailed && course.status == 'FAILED') return true;
          if (asksRemaining &&
              course.isRequired &&
              course.status == 'NOT_STARTED') {
            return true;
          }
          if (asksOverview && course.status == 'FAILED') return true;
          return normalized.contains(course.course.code.toLowerCase()) ||
              normalized.contains(course.course.name.toLowerCase());
        })
        .take(60)
        .map(
          (e) => {
            'code': e.course.code,
            'name': e.course.name,
            'credits': e.course.credits,
            'semester': e.semester,
            'required': e.isRequired,
            'status': e.status,
          },
        )
        .toList();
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
      'sectionTerm': targetSemester == nextSemester(context)
          ? context.sectionTerm
          : null,
      'openSections':
          targetSemester == nextSemester(context) && context.sectionTerm != null
          ? {
              for (final plan in plans.take(1))
                for (final item in plan.courses)
                  item.course.course.code:
                      context.availableSections[item.course.courseId] ??
                      const [],
            }
          : const {},
      'statusCounts': {
        for (final status in ['PASSED', 'FAILED', 'IN_PROGRESS', 'NOT_STARTED'])
          status: all.where((e) => e.status == status).length,
      },
      'requiredRemainingCount': all
          .where((e) => e.isRequired && e.status != 'PASSED')
          .length,
      'namedCourseChecks': named.map((course) {
        final prereqs = context.prerequisites[course.courseId] ?? const <int>[];
        final passed = all
            .where((e) => e.status == 'PASSED')
            .map((e) => e.courseId)
            .toSet();
        final unknown = prereqs.any(
          (id) =>
              !context.prerequisiteNames.containsKey(id) ||
              !all.any((e) => e.courseId == id),
        );
        final missing = prereqs.where((id) => !passed.contains(id)).toList();
        final reasonCode = course.status == 'PASSED'
            ? 'ALREADY_PASSED'
            : course.status == 'IN_PROGRESS'
            ? course.statusDetail == 'CURRENTLY_ENROLLED'
                  ? 'ALREADY_ENROLLED'
                  : 'INSUFFICIENT_DATA'
            : unknown
            ? 'PREREQUISITE_UNKNOWN'
            : missing.isNotEmpty
            ? 'PREREQUISITE_NOT_MET'
            : null;
        return {
          'course': course.course.code,
          'status': course.status,
          'reasonCode': reasonCode,
          'declaredPrerequisites': prereqs
              .map((id) => context.prerequisiteNames[id] ?? 'ID $id')
              .toList(),
          'missingPrerequisites': missing
              .map((id) => context.prerequisiteNames[id] ?? 'ID $id')
              .toList(),
          'academicEligibility': reasonCode == null
              ? 'NO_KNOWN_BLOCK'
              : 'BLOCKED',
        };
      }).toList(),
      'knownCourses': selected,
      'plans': plans.map((e) => e.toJson()).toList(),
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
