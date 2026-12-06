import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart';
import 'enrollment_rules.dart';
import 'prerequisite_rules.dart';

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
    this.gradeRecords = const [],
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

  /// Từng lượt học có kết quả, kể cả lượt trượt trước khi học lại đạt.
  final List<GradeRecord> gradeRecords;
}

/// Một lượt học của sinh viên. Điểm chỉ có giá trị khi đã công bố chính thức
/// (`isOfficialResult`); lượt chưa công bố chỉ có `result = PENDING`.
class GradeRecord {
  GradeRecord({
    required this.courseId,
    required this.code,
    required this.name,
    required this.credits,
    required this.result,
    required this.inCurriculum,
    this.term,
    this.termStartAt,
    this.processScore,
    this.finalExamScore,
    this.score,
  });

  final int courseId;
  final String code;
  final String name;
  final int credits;

  /// PASSED, FAILED (điểm đã công bố) hoặc PENDING (đang học/chờ điểm).
  final String result;
  final bool inCurriculum;
  final String? term;
  final DateTime? termStartAt;
  final double? processScore;
  final double? finalExamScore;
  final double? score;

  Map<String, Object?> toJson() => {
    'code': code,
    'name': name,
    'credits': credits,
    'term': term,
    'result': result,
    if (processScore != null) 'processScore': processScore,
    if (finalExamScore != null) 'finalExamScore': finalExamScore,
    if (score != null) 'score': score,
    if (!inCurriculum) 'inCurriculum': false,
  };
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
    // Các truy vấn không phụ thuộc nhau được chạy song song.
    final (version, progress, terms) = await (
      CurriculumVersion.db.findById(session, student.curriculumVersionId),
      AcademicProgressService.getProgress(session, student),
      AcademicTerm.db.find(session),
    ).wait;
    if (version == null ||
        (version.status != 'PUBLISHED' && version.status != 'ARCHIVED') ||
        progress == null) {
      return null;
    }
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
    final courseIds = progress.courses.map((e) => e.courseId).toSet();
    final (curriculum, prerequisites, sectionsByCourse, gradeRecords) = await (
      Curriculum.db.findById(session, version.curriculumId),
      blockingPrerequisites(
        session,
        courseIds: courseIds,
        curriculumVersionId: student.curriculumVersionId,
      ),
      _loadAvailableSections(session, sectionTerm, courseIds),
      _loadGradeRecords(
        session,
        student,
        progress,
        {
          for (final term in terms)
            if (term.id != null) term.id!: term,
        },
      ),
    ).wait;
    if (curriculum == null) return null;
    final prerequisiteIds = prerequisites
        .map((e) => e.prerequisiteCourseId)
        .toSet();
    final prerequisiteCourses = prerequisiteIds.isEmpty
        ? <Course>[]
        : await Course.db.find(
            session,
            where: (t) => t.id.inSet(prerequisiteIds),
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
      gradeRecords: gradeRecords,
    );
  }

  /// Lịch sử học tập theo cùng quy tắc với `AcademicProgressService`: bỏ lượt
  /// hủy, chỉ đưa điểm đã công bố chính thức, lượt khác là PENDING.
  static Future<List<GradeRecord>> _loadGradeRecords(
    Session session,
    Student student,
    AcademicProgressDto progress,
    Map<int, AcademicTerm> termsById,
  ) async {
    if (student.id == null) return const [];
    final enrollments = await Enrollment.db.find(
      session,
      where: (t) => t.studentId.equals(student.id!),
    );
    final active = enrollments
        .where(
          (e) => e.status != 'CANCELLED' && e.status != 'SECTION_CANCELLED',
        )
        .toList();
    if (active.isEmpty) return const [];

    final sections = await CourseSection.db.find(
      session,
      where: (t) => t.id.inSet(active.map((e) => e.sectionId).toSet()),
    );
    final sectionsById = {
      for (final section in sections)
        if (section.id != null && section.status != 'CANCELLED')
          section.id!: section,
    };
    final curriculumCourses = {
      for (final item in progress.courses) item.courseId: item.course,
    };
    final otherCourseIds = sectionsById.values
        .map((e) => e.courseId)
        .where((id) => !curriculumCourses.containsKey(id))
        .toSet();
    final otherCourses = otherCourseIds.isEmpty
        ? <Course>[]
        : await Course.db.find(
            session,
            where: (t) => t.id.inSet(otherCourseIds),
          );
    final otherById = {
      for (final course in otherCourses)
        if (course.id != null) course.id!: course,
    };

    final records = <GradeRecord>[];
    for (final enrollment in active) {
      final section = sectionsById[enrollment.sectionId];
      if (section == null) continue;
      final item = curriculumCourses[section.courseId];
      final other = otherById[section.courseId];
      if (item == null && other == null) continue;
      final term = termsById[section.termId];
      final official = isOfficialResult(enrollment);
      records.add(
        GradeRecord(
          courseId: section.courseId,
          code: item?.code ?? other!.code,
          name: item?.name ?? other!.name,
          credits: item?.credits ?? other!.credits,
          result: official ? enrollment.resultStatus : 'PENDING',
          inCurriculum: item != null,
          term: term == null ? null : '${term.academicYear} ${term.termName}',
          termStartAt: term?.startAt,
          processScore: official ? enrollment.processScore : null,
          finalExamScore: official ? enrollment.finalExamScore : null,
          score: official ? enrollment.score : null,
        ),
      );
    }
    records.sort((a, b) {
      final at = a.termStartAt, bt = b.termStartAt;
      if (at != null && bt != null && at != bt) return at.compareTo(bt);
      return a.code.compareTo(b.code);
    });
    return records;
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

  static final _gradePattern = RegExp(
    r'điểm|diem|kết quả học|ket qua hoc|gpa',
  );
  static final _passedPattern = RegExp(
    r'đã học|da hoc|hoàn thành|hoan thanh|học xong|hoc xong|qua môn|qua mon|'
    r'đậu|đã qua|da qua',
  );
  static final _failedPattern = RegExp(
    r'trượt|truot|rớt|rot mon|học lại|hoc lai|không qua|khong qua|'
    r'chưa qua|chua qua|nợ môn|no mon',
  );

  /// Hỏi xem toàn bộ điểm.
  static final _tablePattern = RegExp(
    r'bảng điểm|bang diem|kết quả học|ket qua hoc|có điểm|co diem|'
    r'xem điểm|xem diem|điểm các môn|diem cac mon|điểm tất cả|diem tat ca|'
    r'điểm của (tôi|mình|em)$|diem cua (toi|minh|em)$',
  );
  static final _highestPattern = RegExp(
    r'cao nhất|cao nhat|tốt nhất|tot nhat|giỏi nhất|gioi nhat',
  );
  static final _lowestPattern = RegExp(
    r'thấp nhất|thap nhat|kém nhất|kem nhat|tệ nhất|te nhat',
  );

  /// Ngưỡng điểm, ví dụ "trên 8", "dưới 5", "từ 8.5 trở lên".
  static final _thresholdPattern = RegExp(
    r'(trên|tren|lớn hơn|lon hon|dưới|duoi|nhỏ hơn|nho hon|từ|>=|<=|>|<)'
    r'\s*(\d+(?:[.,]\d+)?)',
  );

  /// Hỏi môn chưa có điểm/đang chờ công bố điểm.
  static final _pendingPattern = RegExp(
    r'chưa có điểm|chua co diem|chờ điểm|cho diem|chờ công bố|cho cong bo|'
    r'chưa công bố|chua cong bo|chưa có kết quả|chua co ket qua',
  );
  static final _planPattern = RegExp(
    r'nên học|nen hoc|lộ trình|lo trinh|kỳ tiếp|ky tiep|kỳ tới|ky toi|'
    r'kỳ sau|ky sau|đăng ký|dang ky|học lại|hoc lai|học vượt|hoc vuot|'
    r'kế hoạch|ke hoach|tiên quyết|tien quyet|chưa thể học|chua the hoc',
  );
  static final _reasonPattern = RegExp(
    r'tại sao|tai sao|vì sao|vi sao|lý do|ly do|so sánh|so sanh|nên|'
    r'cải thiện|cai thien|làm sao|lam sao|thế nào|the nao',
  );

  /// Câu hỏi về điểm/kết quả học tập của chính sinh viên.
  static bool asksGradeData(String question) =>
      _gradePattern.hasMatch(question.toLowerCase());

  /// Câu hỏi chỉ cần liệt kê điểm/kết quả (không hỏi lý do, lộ trình):
  /// backend tự trả lời bằng [quickGradeAnswer], không cần gọi LLM.
  static bool isGradeListQuestion(String question) {
    final q = question.toLowerCase();
    return (_gradePattern.hasMatch(q) ||
            _passedPattern.hasMatch(q) ||
            _failedPattern.hasMatch(q)) &&
        !_planPattern.hasMatch(q) &&
        !_reasonPattern.hasMatch(q);
  }

  /// Câu trả lời dựng sẵn từ điểm đã công bố; null nếu câu hỏi cần LLM.
  static String? quickGradeAnswer(
    StudentAcademicContext context,
    String question,
  ) {
    if (!isGradeListQuestion(question)) return null;
    final q = question.toLowerCase();
    final asksGrades = _gradePattern.hasMatch(q);
    final asksPassed = _passedPattern.hasMatch(q);
    final asksFailed = _failedPattern.hasMatch(q);
    final asksPending = _pendingPattern.hasMatch(q);
    final courses = context.progress.courses;
    final records = context.gradeRecords;
    final pending = courses
        .where((c) => c.statusDetail == 'PENDING_GRADE')
        .map((c) => '- ${c.course.code} ${c.course.name}')
        .toList();

    // Hỏi riêng GPA (không hỏi bảng điểm): chỉ trả GPA.
    if (RegExp(r'gpa|điểm trung bình|diem trung binh|điểm tb').hasMatch(q) &&
        !RegExp(r'bảng điểm|bang diem').hasMatch(q)) {
      return _gpaLine(context.progress);
    }

    // Hỏi riêng môn chưa có điểm: chỉ liệt kê môn đang chờ công bố.
    if (asksPending) {
      return pending.isEmpty
          ? 'Bạn không có môn nào đang chờ công bố điểm.'
          : ['Môn đang chờ công bố điểm:', ...pending].join('\n');
    }

    // Hỏi môn điểm cao/thấp nhất hoặc lọc theo ngưỡng điểm.
    final ranked = _rankedAnswer(records, q);
    if (ranked != null) return ranked;

    // Hỏi điểm của một vài môn cụ thể.
    final named = courses
        .where(
          (c) =>
              q.contains(c.course.code.toLowerCase()) ||
              q.contains(c.course.name.toLowerCase()),
        )
        .toList();
    if (named.isNotEmpty) {
      final lines = <String>[];
      for (final course in named) {
        lines.add('${course.course.code} ${course.course.name}:');
        final attempts = records.where((r) => r.courseId == course.courseId);
        if (attempts.isEmpty) lines.add('- Chưa có lượt học nào.');
        for (final record in attempts) {
          lines.add('- ${_recordLine(record, withName: false)}');
        }
      }
      return lines.join('\n');
    }

    // Câu hỏi về điểm không thuộc dạng nào ở trên: để LLM trả lời từ
    // gradeRecords thay vì in cả bảng điểm.
    final asksTable = _tablePattern.hasMatch(q.replaceAll('?', '').trim());
    if (asksGrades && !asksTable && !asksPassed && !asksFailed) return null;

    final sections = <String>[];
    if (asksTable) {
      final official = records.where((r) => r.result != 'PENDING');
      if (official.isEmpty) {
        sections.add('Bạn chưa có điểm nào được công bố chính thức.');
      } else {
        final lines = ['Bảng điểm đã công bố của bạn:'];
        String? term;
        for (final record in official) {
          if (lines.length == 1 || record.term != term) {
            term = record.term;
            lines.add('\n${term ?? 'Chưa rõ học kỳ'}');
          }
          lines.add('- ${_recordLine(record, withTerm: false)}');
        }
        sections.add(lines.join('\n'));
      }
    } else if (asksPassed) {
      final passed = courses.where((c) => c.status == 'PASSED').toList();
      sections.add(
        passed.isEmpty
            ? 'Bạn chưa hoàn thành môn nào trong CTĐT.'
            : [
                'Bạn đã hoàn thành ${passed.length} môn trong CTĐT:',
                for (final c in passed)
                  '- ${c.course.code} ${c.course.name} '
                      '(${c.course.credits} TC)${_passedScore(records, c)}',
              ].join('\n'),
      );
    }

    // Bảng điểm đã ghi Đạt/Rớt từng lượt, nên chỉ tóm tắt môn rớt khi được hỏi.
    if (asksFailed) {
      final failedIds = {
        for (final r in records)
          if (r.result == 'FAILED') r.courseId,
      };
      final failed = courses.where((c) => c.status == 'FAILED');
      final retaken = courses.where(
        (c) => c.status == 'PASSED' && failedIds.contains(c.courseId),
      );
      final lines = <String>[
        if (failed.isEmpty) 'Bạn hiện không có môn nào đang rớt.',
        if (failed.isNotEmpty) 'Môn đang rớt, chưa học lại đạt:',
        for (final c in failed) '- ${_failedLine(records, c)}',
        if (retaken.isNotEmpty) 'Môn đã rớt nhưng học lại đạt:',
        for (final c in retaken)
          '- ${c.course.code} ${c.course.name}${_passedScore(records, c)}',
      ];
      sections.add(lines.join('\n'));
    }

    final progress = context.progress;
    if (progress.creditStatus == 'CONFIRMED' &&
        progress.earnedCredits != null) {
      final total = progress.totalCredits;
      sections.add(
        'Tín chỉ tích lũy: ${_number(progress.earnedCredits!)}'
        '${total == null ? '' : '/${_number(total)}'}.',
      );
    }
    if (asksTable) sections.add(_gpaLine(progress));
    return sections.join('\n\n');
  }

  /// Lượt điểm cao nhất (đã công bố) của từng môn, sắp giảm dần.
  static List<GradeRecord> _bestPerCourse(List<GradeRecord> records) {
    final best = <int, GradeRecord>{};
    for (final r in records) {
      if (r.result == 'PENDING' || r.score == null) continue;
      final current = best[r.courseId];
      if (current == null || r.score! > current.score!) best[r.courseId] = r;
    }
    return best.values.toList()..sort((a, b) => b.score!.compareTo(a.score!));
  }

  /// Môn điểm cao/thấp nhất ("3 môn điểm cao nhất") hoặc lọc theo ngưỡng
  /// ("môn trên 8", "dưới 5"). Null nếu câu hỏi không thuộc hai dạng này.
  static String? _rankedAnswer(List<GradeRecord> records, String q) {
    final highest = _highestPattern.hasMatch(q);
    final lowest = _lowestPattern.hasMatch(q);
    final threshold = _thresholdPattern.firstMatch(q);
    final value = threshold == null
        ? null
        : double.tryParse(threshold.group(2)!.replaceAll(',', '.'));
    final byThreshold = value != null && value <= 10;
    if (!highest && !lowest && !byThreshold) return null;

    final best = _bestPerCourse(records);
    if (best.isEmpty) return 'Bạn chưa có điểm nào được công bố chính thức.';
    String line(GradeRecord r) =>
        '- ${r.code} ${r.name}: ${_number(r.score!)}'
        '${r.term == null ? '' : ' (${r.term})'}';

    if (byThreshold) {
      final op = threshold!.group(1)!;
      final below = RegExp(r'dưới|duoi|nhỏ hơn|nho hon|<').hasMatch(op);
      final inclusive =
          RegExp(r'từ|=').hasMatch(op) ||
          RegExp(r'trở lên|tro len|trở xuống|tro xuong').hasMatch(q);
      final matched = best.where((r) {
        final s = r.score!;
        if (below) return inclusive ? s <= value : s < value;
        return inclusive ? s >= value : s > value;
      }).toList();
      if (below) matched.sort((a, b) => a.score!.compareTo(b.score!));
      final label = switch ((below, inclusive)) {
        (false, false) => 'trên ${_number(value)}',
        (false, true) => 'từ ${_number(value)} trở lên',
        (true, false) => 'dưới ${_number(value)}',
        (true, true) => 'từ ${_number(value)} trở xuống',
      };
      if (matched.isEmpty) return 'Bạn không có môn nào điểm $label.';
      return [
        'Có ${matched.length} môn điểm $label:',
        ...matched.map(line),
      ].join('\n');
    }

    // Có nêu số môn ("3 môn") thì lấy đúng số đó; không thì lấy các môn
    // đồng điểm cao/thấp nhất.
    final countMatch = RegExp(r'(\d+)\s*(môn|mon)').firstMatch(q);
    final count = countMatch == null ? null : int.parse(countMatch.group(1)!);
    final ordered = lowest ? best.reversed.toList() : best;
    final picked = count != null && count > 0
        ? ordered.take(count).toList()
        : ordered.where((r) => r.score == ordered.first.score).toList();
    final title = lowest ? 'thấp nhất' : 'cao nhất';
    return [
      picked.length == 1
          ? 'Môn có điểm $title của bạn:'
          : '${picked.length} môn có điểm $title của bạn:',
      ...picked.map(line),
      if (lowest && picked.any((r) => r.result == 'FAILED'))
        'Điểm lấy theo lượt cao nhất của mỗi môn; môn rớt chưa học lại vẫn được tính.',
    ].join('\n');
  }

  static String _gpaLine(AcademicProgressDto progress) => progress.gpa == null
      ? 'GPA: chưa có điểm tổng kết nào được công bố để tính.'
      : 'GPA tích lũy: ${progress.gpa!.toStringAsFixed(2)}/10 '
            '(điểm cao nhất mỗi môn, trọng số tín chỉ, không tính GDTC/GDQP).';

  static String _recordLine(
    GradeRecord r, {
    bool withName = true,
    bool withTerm = true,
  }) {
    final name = withName ? '${r.code} ${r.name}: ' : '';
    final term = !withTerm || r.term == null ? '' : ' (${r.term})';
    if (r.result == 'PENDING') return '${name}chưa có điểm công bố$term';
    final scores = [
      if (r.processScore != null) 'QT ${_number(r.processScore!)}',
      if (r.finalExamScore != null) 'CK ${_number(r.finalExamScore!)}',
      if (r.score != null) 'TK ${_number(r.score!)}',
    ];
    final result = r.result == 'PASSED' ? 'Đạt' : 'Rớt';
    final detail = scores.isEmpty ? '' : '${scores.join(', ')} - ';
    return '$name$detail$result$term';
  }

  static String _failedLine(
    List<GradeRecord> records,
    AcademicCourseProgressDto course,
  ) {
    final last = records
        .where((r) => r.courseId == course.courseId && r.result == 'FAILED')
        .lastOrNull;
    return last == null
        ? '${course.course.code} ${course.course.name}: Rớt'
        : _recordLine(last);
  }

  static String _passedScore(
    List<GradeRecord> records,
    AcademicCourseProgressDto course,
  ) {
    final passed = records.where(
      (r) =>
          r.courseId == course.courseId &&
          r.result == 'PASSED' &&
          r.score != null,
    );
    return passed.isEmpty ? '' : ': ${_number(passed.last.score!)}';
  }

  static String _number(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toString();

  /// Tổng hợp đạt/rớt từ tiến độ CTĐT và lịch sử lượt học.
  static Map<String, Object?> gradeSummary(StudentAcademicContext context) {
    final passed = <String>[];
    final failed = <String>[];
    final pending = <String>[];
    for (final course in context.progress.courses) {
      final label = '${course.course.code} ${course.course.name}';
      if (course.status == 'PASSED') passed.add(label);
      if (course.status == 'FAILED') failed.add(label);
      if (course.statusDetail == 'PENDING_GRADE') pending.add(label);
    }
    final retakenPassed = <String>{};
    final failedIds = context.gradeRecords
        .where((r) => r.result == 'FAILED')
        .map((r) => r.courseId)
        .toSet();
    for (final course in context.progress.courses) {
      if (course.status == 'PASSED' && failedIds.contains(course.courseId)) {
        retakenPassed.add('${course.course.code} ${course.course.name}');
      }
    }
    return {
      'passedCount': passed.length,
      'failedNotYetPassed': failed,
      'failedThenPassed': retakenPassed.toList(),
      'pendingGrade': pending,
      'gpa': context.progress.gpa,
      'gpaStatus': context.progress.gpaStatus,
    };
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
    final asksPassed = _passedPattern.hasMatch(normalized);
    final asksFailed = _failedPattern.hasMatch(normalized);
    final asksGrades = _gradePattern.hasMatch(normalized);
    final asksPlan = _planPattern.hasMatch(normalized);
    // Câu hỏi chỉ về kết quả học tập không cần lộ trình: bớt dữ liệu cho LLM.
    final gradeOnly = !asksPlan && (asksGrades || asksPassed || asksFailed);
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
          if (course.statusDetail != null) 'statusDetail': course.statusDetail,
          if (course.score != null) 'score': course.score,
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
    if (!gradeOnly) {
      for (final plan in plans) {
        planData.add(plan.toJson());
      }
    }

    final namedIds = named.map((e) => e.courseId).toSet();
    final includeGrades = asksGrades || asksFailed || asksPassed;
    final gradeRecords = <Map<String, Object?>>[];
    for (final record in context.gradeRecords) {
      if (!includeGrades && !namedIds.contains(record.courseId)) continue;
      // Lượt chưa có điểm chỉ gửi cho LLM khi sinh viên hỏi về nó.
      if (record.result == 'PENDING' &&
          !_pendingPattern.hasMatch(normalized) &&
          !namedIds.contains(record.courseId)) {
        continue;
      }
      if (asksFailed && !asksGrades && !asksPassed) {
        // Hỏi riêng môn rớt: chỉ cần lượt trượt và lượt học lại của môn đó.
        final failedBefore = context.gradeRecords.any(
          (r) => r.courseId == record.courseId && r.result == 'FAILED',
        );
        if (!failedBefore && !namedIds.contains(record.courseId)) continue;
      }
      if (gradeRecords.length >= 80) break;
      gradeRecords.add(record.toJson());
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
      'gradeSummary': gradeSummary(context),
      if (gradeRecords.isNotEmpty) 'gradeRecords': gradeRecords,
      'plans': planData,
      'warnings': [
        'Lộ trình dự kiến có điều kiện; không xác nhận có thể đăng ký ngay.',
        'Điểm chỉ gồm kết quả đã công bố chính thức; lượt PENDING là đang học hoặc chờ công bố điểm.',
        context.progress.gpa == null
            ? 'Chưa có điểm tổng kết đã công bố nên chưa có GPA; không tự tính.'
            : 'gpa là GPA tích lũy thang 10 (cùng thang với điểm từng môn) do backend tính (điểm cao nhất mỗi môn, trọng số tín chỉ, bỏ GDTC/GDQP); dùng đúng giá trị này, không tự tính lại.',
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
