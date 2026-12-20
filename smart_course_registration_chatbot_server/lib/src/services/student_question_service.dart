import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'course_section_service.dart';
import 'enrollment_rules.dart';
import 'prerequisite_rules.dart';
import 'student_registration_service.dart';
import 'term_planning_rules.dart';
import 'text_search.dart';

/// Loại câu hỏi mà backend trả lời được chính xác từ database.
enum StudentQuestionKind {
  myRegistrations,
  prerequisites,
  eligibility,
  openSections,
}

/// Trả lời thẳng từ database những câu hỏi có đáp án xác định (môn học trước,
/// lớp còn chỗ, môn đang đăng ký, vì sao chưa đăng ký được). Không qua LLM nên
/// mã môn, số chỗ và lịch học không thể bị diễn đạt sai.
class StudentQuestionService {
  StudentQuestionService._();

  static final _myRegistrations = RegExp(
    r'\b(dang|da) dang ky (duoc )?(nhung |cac )?(mon|hoc phan|lop|gi)\b|'
    r'\b(mon|hoc phan|lop)\b.{0,25}\b(dang|da) dang ky\b|'
    r'\bdang hoc (nhung |cac )?(mon|hoc phan|lop|gi)\b|'
    r'\b(mon|hoc phan|lop)\b.{0,20}\bdang hoc\b',
  );
  static final _prerequisites = RegExp(
    r'tien quyet|\bmon (hoc )?truoc\b|\bhoc phan (hoc )?truoc\b|'
    r'\btruoc khi hoc\b|\bhoc (mon )?(gi|nao) truoc\b',
  );
  static final _eligibility = RegExp(
    r'dang ky (mon )?duoc|khong (the )?dang ky|chua (the )?dang ky|'
    r'co the dang ky|duoc dang ky|du dieu kien',
  );
  static final _openSections = RegExp(
    r'\b(lop|nhom) nao\b|\bco lop\b|\bcon (lop|cho|slot)\b|\bdang mo\b|'
    r'\b(duoc )?mo lop\b|\blop mo\b|\b(may|bao nhieu) (lop|nhom|cho|slot)\b',
  );

  /// Câu hỏi tư vấn/so sánh hoặc về điểm: để luồng khác xử lý.
  static final _advice = RegExp(
    r'\bnen\b|so sanh|lo trinh|ke hoach|\bdiem\b|\bgpa\b|ket qua',
  );

  /// Câu hỏi về ngành/khóa khác không được trả lời bằng CTĐT của sinh viên.
  static final _otherProgram = RegExp(
    r'\bnganh\b|chuong trinh|\bctdt\b|\bkhoa \d|\bk2\d\b',
  );

  /// [namesCourse]: câu hỏi có nêu tên hoặc mã một môn cụ thể.
  static StudentQuestionKind? classify(
    String question, {
    required bool namesCourse,
  }) {
    final q = foldText(question);
    if (_advice.hasMatch(q)) return null;
    if (!namesCourse) {
      final asksMine =
          _myRegistrations.hasMatch(q) &&
          !_eligibility.hasMatch(q) &&
          !_otherProgram.hasMatch(q);
      return asksMine ? StudentQuestionKind.myRegistrations : null;
    }
    if (_prerequisites.hasMatch(q)) {
      return _otherProgram.hasMatch(q)
          ? null
          : StudentQuestionKind.prerequisites;
    }
    if (_eligibility.hasMatch(q)) return StudentQuestionKind.eligibility;
    if (_openSections.hasMatch(q)) return StudentQuestionKind.openSections;
    return null;
  }

  /// Các môn được nêu bằng mã hoặc tên trong [question], không phân biệt dấu.
  /// Tên nằm gọn trong một tên dài hơn cũng được nêu thì bị bỏ ("Lập trình"
  /// khi câu hỏi viết "Lập trình Web").
  static List<Course> namedCourses(String question, List<Course> courses) {
    final q = foldText(
      question.replaceAll(RegExp(r'\bAI\b'), 'Trí tuệ nhân tạo'),
    );
    final matches = <(Course, String)>[];
    for (final course in courses) {
      for (final label in courseLabels(course.code, course.name)) {
        if (containsPhrase(q, label)) {
          matches.add((course, label));
          break;
        }
      }
    }
    return [
      for (final (course, label) in matches)
        if (!matches.any(
          (other) => other.$2 != label && containsPhrase(other.$2, label),
        ))
          course,
    ];
  }

  /// Câu trả lời; null nếu câu hỏi cần LLM hoặc chưa đủ dữ liệu.
  static Future<String?> answer(
    Session session,
    Student student,
    String question,
  ) async {
    final courses = await Course.db.find(
      session,
      where: (t) => t.isActive.equals(true),
      orderBy: (t) => t.code,
    );
    final named = namedCourses(question, courses);
    return switch (classify(question, namesCourse: named.isNotEmpty)) {
      StudentQuestionKind.myRegistrations => _registrationsAnswer(
        session,
        student,
      ),
      StudentQuestionKind.prerequisites => _prerequisitesAnswer(
        session,
        student,
        named,
      ),
      StudentQuestionKind.eligibility => _eligibilityAnswer(
        session,
        student,
        named,
      ),
      StudentQuestionKind.openSections => _openSectionsAnswer(
        session,
        student,
        named,
      ),
      null => null,
    };
  }

  static Future<String> _registrationsAnswer(
    Session session,
    Student student,
  ) async {
    final now = DateTime.now().toUtc();
    final termIds = {
      for (final term in await AcademicTerm.db.find(
        session,
        where: (t) => t.endAt > now,
      ))
        term.id!,
    };
    final records = [
      for (final e in await StudentRegistrationService.list(
        session,
        student.id!,
      ))
        if (termIds.contains(e.section.termId)) e,
    ];
    final active = records.where((e) => e.isOfficial).toList();
    bool stillNeeded(StudentEnrollmentDto e) =>
        e.status == 'SECTION_CANCELLED' &&
        !active.any(
          (a) =>
              a.section.courseId == e.section.courseId &&
              a.section.termId == e.section.termId,
        );
    final cancelled = records.where(stillNeeded).toList();

    final byTerm = <String, List<CourseSectionDto>>{};
    for (final e in active) {
      byTerm.putIfAbsent(_termLabel(e.section), () => []).add(e.section);
    }
    return [
      if (byTerm.isEmpty) 'Bạn hiện chưa đăng ký học phần nào.',
      for (final entry in byTerm.entries)
        [
          'Học phần bạn đang đăng ký ở ${entry.key} '
              '(${entry.value.length} môn, '
              '${entry.value.fold(0, (sum, s) => sum + s.credits)} tín chỉ):',
          for (final s in entry.value)
            '- ${s.courseName} - lớp ${s.sectionCode}: ${_schedule(s)}',
        ].join('\n'),
      if (cancelled.isNotEmpty)
        [
          'Lớp đã bị nhà trường hủy, bạn cần chọn lớp khác nếu còn muốn học:',
          for (final e in cancelled)
            '- ${e.section.courseName} - lớp ${e.section.sectionCode} '
                '(${_termLabel(e.section)})',
        ].join('\n'),
    ].join('\n\n');
  }

  static Future<String?> _prerequisitesAnswer(
    Session session,
    Student student,
    List<Course> named,
  ) async {
    final versionId = student.curriculumVersionId;
    if (versionId == null) return null;
    final items = await CurriculumItem.db.find(
      session,
      where: (t) =>
          t.curriculumVersionId.equals(versionId) &
          t.courseId.inSet({for (final c in named) c.id!}),
    );
    final inCurriculum = {for (final item in items) item.courseId};
    // Môn trùng tên có nhiều mã: ưu tiên mã trong CTĐT của sinh viên.
    final targets = inCurriculum.isEmpty
        ? named
        : named.where((c) => inCurriculum.contains(c.id)).toList();
    final rows = await blockingPrerequisites(
      session,
      courseIds: {for (final c in targets) c.id!},
      curriculumVersionId: versionId,
    );
    final required = await _coursesById(session, {
      for (final row in rows) row.prerequisiteCourseId,
    });
    final passed = await _passedCourseIds(session, student);
    return [
      for (final course in targets)
        () {
          final ids = {
            for (final row in rows)
              if (row.courseId == course.id) row.prerequisiteCourseId,
          };
          final title = '${course.name} (${course.code})';
          if (ids.isEmpty) {
            return inCurriculum.contains(course.id)
                ? 'Trong CTĐT của bạn, $title không yêu cầu môn học trước.'
                : '$title không thuộc CTĐT của bạn và không có môn học trước '
                      'nào được khai báo.';
          }
          return [
            'Môn học trước của $title:',
            for (final id in ids)
              if (required[id] case final c?)
                '- ${c.name} (${c.code}): '
                    '${passed.contains(id) ? 'bạn đã đạt' : 'bạn chưa đạt'}',
          ].join('\n');
        }(),
    ].join('\n\n');
  }

  static Future<String?> _openSectionsAnswer(
    Session session,
    Student student,
    List<Course> named,
  ) async {
    final context = await StudentRegistrationService.getRegistrationContext(
      session,
      student.id!,
    );
    if (context.term == null) return null;
    final sections = await _sectionsOf(session, context, named);
    final period =
        'đợt ${context.roundNumber} ${context.term!.termName} '
        '${context.term!.academicYear}';
    return [
      for (final group in _byName(named))
        () {
          final own = sections
              .where((s) => group.any((c) => c.id == s.courseId))
              .toList();
          if (own.isEmpty) {
            return '${_title(group)} chưa có lớp nào mở trong $period.';
          }
          return [
            '${group.first.name} có ${own.length} lớp đang mở trong $period:',
            for (final s in own) _sectionLine(s),
          ].join('\n');
        }(),
    ].join('\n\n');
  }

  static Future<String?> _eligibilityAnswer(
    Session session,
    Student student,
    List<Course> named,
  ) async {
    final context = await StudentRegistrationService.getRegistrationContext(
      session,
      student.id!,
    );
    if (context.status == 'CLOSED') {
      return 'Hiện không có đợt đăng ký học phần nào đang mở nên bạn chưa '
          'đăng ký được môn này.';
    }
    if (context.status != 'OPEN') return null;
    final sections = await _sectionsOf(session, context, named);
    final passed = await _passedCourseIds(session, student);
    final answers = <String>[];
    for (final group in _byName(named)) {
      final title = _title(group);
      final own = sections.where((s) => group.any((c) => c.id == s.courseId));
      if (own.isEmpty) {
        answers.add(
          group.any((c) => passed.contains(c.id))
              ? 'Bạn đã học đạt $title. Môn này cũng chưa có lớp nào mở trong '
                    'đợt đăng ký hiện tại.'
              : '$title chưa có lớp nào mở trong đợt đăng ký hiện tại nên bạn '
                    'chưa đăng ký được.',
        );
        continue;
      }
      final eligible = <CourseSectionDto>[];
      // Lý do -> các lớp gặp lý do đó.
      final reasons = <String, List<String>>{};
      for (final section in own) {
        final result =
            await StudentRegistrationService.checkRegistrationEligibility(
              session,
              student.id!,
              section.id,
            );
        if (result.eligible) {
          eligible.add(section);
          continue;
        }
        for (final check in result.checks) {
          if (check.status != 'FAILED') continue;
          reasons
              .putIfAbsent(
                await _reason(session, student, section, check, passed),
                () => [],
              )
              .add(section.sectionCode);
        }
      }
      answers.add(
        [
          eligible.isEmpty
              ? 'Bạn chưa đăng ký được $title vì:'
              : 'Bạn đủ điều kiện đăng ký $title ở lớp:',
          if (eligible.isEmpty)
            for (final entry in reasons.entries)
              entry.value.length == own.length
                  ? '- ${entry.key}'
                  : '- ${entry.key} (lớp ${entry.value.join(', ')})'
          else
            for (final s in eligible) _sectionLine(s),
        ].join('\n'),
      );
    }
    return answers.join('\n\n');
  }

  static Future<String> _reason(
    Session session,
    Student student,
    CourseSectionDto section,
    RegistrationConditionDto check,
    Set<int> passed,
  ) async {
    switch (check.errorCode) {
      case 'PREREQUISITE_NOT_MET':
        final rows = await blockingPrerequisites(
          session,
          courseIds: {section.courseId},
          curriculumVersionId: student.curriculumVersionId,
        );
        final missing = await _coursesById(
          session,
          {for (final r in rows) r.prerequisiteCourseId}.difference(passed),
        );
        return 'Bạn chưa đạt môn học trước: '
            '${missing.values.map((c) => '${c.name} (${c.code})').join(', ')}.';
      case 'COURSE_ALREADY_PASSED':
        return 'Bạn đã học đạt môn này. Nếu muốn nâng điểm, hãy chọn đăng ký '
            'học cải thiện.';
      default:
        return check.message.replaceFirst('Sinh viên', 'Bạn');
    }
  }

  static Future<List<CourseSectionDto>> _sectionsOf(
    Session session,
    RegistrationContextDto context,
    List<Course> courses,
  ) async => CourseSectionService.toDtos(
    session,
    await CourseSection.db.find(
      session,
      where: (t) =>
          t.termId.equals(context.term!.id!) &
          t.status.equals('OPEN') &
          t.teachingPhase.inSet(context.editablePhases!.toSet()) &
          t.courseId.inSet({for (final c in courses) c.id!}),
      orderBy: (t) => t.sectionCode,
    ),
  );

  static Future<Set<int>> _passedCourseIds(
    Session session,
    Student student,
  ) async {
    final (:enrollments, :sections) = await loadStudentEnrollments(
      session,
      student.id!,
    );
    return passedCourseIds(enrollments, sections);
  }

  static Future<Map<int, Course>> _coursesById(
    Session session,
    Set<int> ids,
  ) async => {
    if (ids.isNotEmpty)
      for (final c in await Course.db.find(
        session,
        where: (t) => t.id.inSet(ids),
        orderBy: (t) => t.code,
      ))
        c.id!: c,
  };

  /// Gộp các mã môn trùng tên vào một nhóm.
  static Iterable<List<Course>> _byName(List<Course> courses) {
    final groups = <String, List<Course>>{};
    for (final c in courses) {
      groups.putIfAbsent(foldText(c.name), () => []).add(c);
    }
    return groups.values;
  }

  static String _title(List<Course> group) =>
      '${group.first.name} (${group.map((c) => c.code).join(', ')})';

  static String _termLabel(CourseSectionDto s) =>
      '${s.termName} ${s.academicYear}';

  static String _sectionLine(CourseSectionDto s) =>
      '- ${s.sectionCode}: ${_schedule(s)}, '
      'GV ${s.lecturerName ?? s.lecturerCode}, '
      '${s.availableSeats == 0 ? 'hết chỗ' : 'còn ${s.availableSeats} chỗ'}';

  static String _schedule(CourseSectionDto s) => s.timetable.isEmpty
      ? 'chưa có lịch học'
      : s.timetable
            .map(
              (t) =>
                  '${weekdayLabel(t.dayOfWeek)} tiết '
                  '${t.startPeriod}–${t.endPeriod}'
                  '${s.deliveryMode == kDeliveryOnline
                      ? ' (trực tuyến)'
                      : t.room.isEmpty
                      ? ''
                      : ' phòng ${t.room}'}',
            )
            .join('; ');
}
