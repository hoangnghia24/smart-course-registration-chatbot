import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart';
import 'enrollment_rules.dart';
import 'graduation_thesis_rules.dart';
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
  specializationCourses,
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
    r'\b(mon|hoc phan|lop)\b.{0,20}\bdang hoc\b|'
    // Tổng số do máy chủ cộng: để LLM tự cộng thì có lúc sai.
    r'\b((dang|da) dang ky|dang hoc) (duoc )?(bao nhieu|may) (tin chi|mon|hoc phan)\b',
  );
  static final _pastTerm = RegExp(
    r'\b(ky|nam|nam hoc) (truoc|roi|ngoai|vua roi|vua qua)\b',
  );
  static final _prerequisites = RegExp(
    r'tien quyet|\bmon (hoc )?truoc\b|\bhoc phan (hoc )?truoc\b|'
    r'\btruoc khi hoc\b|\bhoc (mon )?(gi|nao) truoc\b|'
    // "cần học trước môn nào", "môn nào phải học trước", "phải qua môn gì".
    r'\b(hoc|dat|qua|hoan thanh) truoc (nhung |cac )?((mon|hoc phan) )?(gi|nao)\b|'
    r'\b(mon|hoc phan) (gi|nao) ((can|phai|duoc) )*(hoc|dat|qua|hoan thanh) truoc\b|'
    r'\b(can|phai) (hoc|dat|qua|hoan thanh) ((xong|nhung|cac) )*(mon|hoc phan) (gi|nao)\b|'
    r'dieu kien.{0,40}khoa luan|khoa luan.{0,40}dieu kien',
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

  /// Hỏi hoặc nhờ gợi ý môn chuyên ngành: danh sách môn nằm trong CTĐT, để LLM
  /// tự trả lời thì có lúc bịa ra môn không tồn tại.
  static final _specialization = RegExp(r'\bchuyen nganh\b');
  static final _asksCourses = RegExp(
    r'\bmon\b|hoc phan|\bgoi y\b|\bde xuat\b|\bhoc (nhung )?gi\b',
  );
  static final _notCourseList = RegExp(
    r'\bdiem\b|\bgpa\b|ket qua|so sanh|khac (nhau|gi)|\b(tai|vi) sao\b|'
    r'dang ky|dang mo|mo lop|\b(co|con) lop\b|dang hoc|da (hoc|dat|qua)|'
    r'\brot\b|truot|tin chi|(?<!chuyen )\bnganh\b|chuong trinh|\bctdt\b|'
    r'\bkhoa \d|\bk2\d\b',
  );

  /// [namesCourse]: câu hỏi có nêu tên hoặc mã một môn cụ thể.
  static StudentQuestionKind? classify(
    String question, {
    required bool namesCourse,
  }) {
    final q = foldText(question);
    if (!namesCourse &&
        _specialization.hasMatch(q) &&
        _asksCourses.hasMatch(q) &&
        !_notCourseList.hasMatch(q)) {
      return StudentQuestionKind.specializationCourses;
    }
    if (_advice.hasMatch(q)) return null;
    if (!namesCourse) {
      final asksMine =
          _myRegistrations.hasMatch(q) &&
          !_eligibility.hasMatch(q) &&
          !_pastTerm.hasMatch(q) &&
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
    final q = _foldQuestion(question);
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

  static String _foldQuestion(String question) => foldText(
    question.replaceAll(RegExp(r'\bAI\b'), 'Trí tuệ nhân tạo'),
  ).replaceAll(RegExp(r'khoa luan(?! tot nghiep)'), 'khoa luan tot nghiep');

  /// [course] chỉ xuất hiện trong [question] như tên chuyên ngành. "Công nghệ
  /// phần mềm" và "Trí tuệ nhân tạo" vừa là chuyên ngành vừa là môn học; môn
  /// "An ninh mạng" nằm trong tên chuyên ngành "Mạng và an ninh mạng".
  static bool namesSpecialization(String question, Course course) {
    final q = _foldQuestion(question);
    return courseLabels(course.code, course.name).any(
      (label) =>
          containsPhrase(q, 'chuyen nganh $label') ||
          containsPhrase(q, 'chuyen nganh cua $label') ||
          containsPhrase(q, 'chuyen nganh mang va $label'),
    );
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
    final named = [
      for (final course in namedCourses(question, courses))
        if (!namesSpecialization(question, course)) course,
    ];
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
      StudentQuestionKind.specializationCourses => _specializationAnswer(
        session,
        student,
        question,
      ),
      null => null,
    };
  }

  /// Môn thuộc khối "Kiến thức chuyên ngành" trong CTĐT của sinh viên, theo
  /// chuyên ngành đã chọn hoặc chuyên ngành được nêu tên trong câu hỏi.
  static Future<String?> _specializationAnswer(
    Session session,
    Student student,
    String question,
  ) async {
    final versionId = student.curriculumVersionId;
    if (versionId == null) return null;
    final groups = {
      for (final g in await CurriculumGroup.db.find(
        session,
        where: (t) => t.curriculumVersionId.equals(versionId),
      ))
        g.id!: g,
    };
    final specializationIds = {
      for (final g in groups.values) ?g.specializationId,
    };
    final specializations = specializationIds.isEmpty
        ? <Specialization>[]
        : await Specialization.db.find(
            session,
            where: (t) => t.id.inSet(specializationIds),
            orderBy: (t) => t.name,
          );
    final q = _foldQuestion(question);
    final chosen =
        specializations
            .where((s) => containsPhrase(q, foldText(s.name)))
            .firstOrNull ??
        specializations
            .where((s) => s.id == student.specializationId)
            .firstOrNull;
    if (specializations.isNotEmpty && chosen == null) {
      return 'Bạn chưa chọn chuyên ngành nên mình chưa xác định được môn '
          'chuyên ngành của bạn. CTĐT của bạn có các chuyên ngành: '
          '${specializations.map((s) => s.name).join(', ')}. '
          'Bạn có thể hỏi, ví dụ: "Chuyên ngành ${specializations.first.name} '
          'có những môn nào?".';
    }

    final items = await CurriculumItem.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(versionId),
      orderBy: (t) => t.semester,
    );
    final memberships = await loadItemMemberships(session, items);
    bool inScope(CurriculumItem item) =>
        itemGroupIds(item, memberships).any((id) {
          final specialization = groupSpecialization(id, groups);
          return _isSpecializedGroup(id, groups) &&
              (specialization == null || specialization == chosen?.id);
        });
    final scoped = [
      for (final item in items)
        if (inScope(item)) item,
    ];
    if (scoped.isEmpty) return null;
    final courses = await _coursesById(session, {
      for (final item in scoped) item.courseId,
    });
    final progress = await AcademicProgressService.getProgress(
      session,
      student,
    );
    final status = {
      for (final c in progress?.courses ?? <AcademicCourseProgressDto>[])
        c.courseId: c.status,
    };
    String line(CurriculumItem item) {
      final course = courses[item.courseId]!;
      final label = switch (status[item.courseId]) {
        'PASSED' => ', đã đạt',
        'FAILED' => ', chưa đạt, cần học lại',
        'IN_PROGRESS' => ', đang học',
        _ => '',
      };
      return '- ${course.name} (${course.code}): ${course.credits} tín chỉ, '
          'học kỳ ${item.semester}$label';
    }

    List<String> block(String title, bool isRequired) {
      final own = scoped.where((i) => i.isRequired == isRequired).toList();
      return own.isEmpty ? const [] : ['$title:', ...own.map(line)];
    }

    return [
      chosen == null
          ? 'Các môn chuyên ngành trong CTĐT của bạn:'
          : 'Các môn chuyên ngành ${chosen.name} trong CTĐT của bạn:',
      ...block('Bắt buộc', true),
      ...block('Tự chọn', false),
      'Đây là danh sách theo CTĐT. Môn có đăng ký được hay không còn tùy lớp '
          'mở và điều kiện môn học trước.',
    ].join('\n');
  }

  /// Nhóm [groupId] hoặc nhóm cha là khối "Kiến thức chuyên ngành".
  static bool _isSpecializedGroup(
    int groupId,
    Map<int, CurriculumGroup> groups,
  ) {
    final seen = <int>{};
    for (
      int? id = groupId;
      id != null && seen.add(id);
      id = groups[id]?.parentGroupId
    ) {
      final name = groups[id]?.groupName;
      if (name != null && foldText(name).startsWith('kien thuc chuyen nganh')) {
        return true;
      }
    }
    return false;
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
    final rules = await prerequisiteRules(
      session,
      courseIds: {for (final c in targets) c.id!},
      curriculumVersionId: versionId,
    );
    final required = await _coursesById(session, {
      for (final list in rules.values)
        for (final rule in list) rule.courseId,
    });
    final passed = await _passedCourseIds(session, student);
    final thesis = await GraduationThesisRules.load(
      session,
      versionIds: {versionId},
      courseIds: {for (final c in targets) c.id!},
    );
    return [
      for (final course in targets)
        () {
          if (thesis.appliesTo(course.id!)) {
            return _thesisAnswer(course, thesis, versionId, passed);
          }
          final own = rules[course.id] ?? const <PrerequisiteRule>[];
          final title = '${course.name} (${course.code})';
          if (own.isEmpty) {
            return inCurriculum.contains(course.id)
                ? 'Trong CTĐT của bạn, $title không yêu cầu môn học trước.'
                : '$title không thuộc CTĐT của bạn và không có môn học trước '
                      'nào được khai báo.';
          }
          return [
            'Môn học trước của $title:',
            for (final rule in own)
              if (required[rule.courseId] case final c?)
                '- ${c.name} (${c.code}): '
                    '${passed.contains(rule.courseId)
                        ? 'bạn đã đạt'
                        : rule.parallel
                        ? 'bạn chưa đạt, được đăng ký song song trong cùng học kỳ'
                        : 'bạn chưa đạt'}',
          ].join('\n');
        }(),
    ].join('\n\n');
  }

  static String _thesisAnswer(
    Course course,
    GraduationThesisRules thesis,
    int versionId,
    Set<int> passed,
  ) {
    const minimum = GraduationThesisRules.minCredits;
    return [
      'Điều kiện đăng ký ${course.name} (${course.code}):',
      '- Hoàn thành tiểu luận chuyên ngành: '
          '${thesis.projectDone(passed) ? 'bạn đã đạt' : 'bạn chưa đạt'}',
      '- Đạt ít nhất $minimum tín chỉ: '
          'bạn đã đạt ${thesis.earnedCredits(versionId, passed)} tín chỉ',
      thesis.problem(course.id!, versionId, passed) == null
          ? 'Bạn đã đủ điều kiện đăng ký khóa luận tốt nghiệp.'
          : 'Bạn chưa đủ điều kiện đăng ký khóa luận tốt nghiệp.',
    ].join('\n');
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
    final sections = await _sectionsOf(session, student, context, named);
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
    final sections = await _sectionsOf(session, student, context, named);
    final passed = await _passedCourseIds(session, student);
    final thesis = await GraduationThesisRules.load(
      session,
      versionIds: {?student.curriculumVersionId},
      courseIds: {for (final c in named) c.id!},
    );
    final answers = <String>[];
    for (final group in _byName(named)) {
      final title = _title(group);
      final own = sections.where((s) => group.any((c) => c.id == s.courseId));
      if (own.isEmpty) {
        final thesisProblem = group
            .map(
              (c) => thesis.problem(c.id!, student.curriculumVersionId, passed),
            )
            .nonNulls
            .firstOrNull;
        answers.add(
          group.any((c) => passed.contains(c.id))
              ? 'Bạn đã học đạt $title. Môn này cũng chưa có lớp nào mở trong '
                    'đợt đăng ký hiện tại.'
              : '$title chưa có lớp nào mở trong đợt đăng ký hiện tại nên bạn '
                    'chưa đăng ký được.${thesisProblem == null ? '' : ' $thesisProblem'}',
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
                _reason(check),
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

  static String _reason(RegistrationConditionDto check) {
    switch (check.errorCode) {
      case 'PREREQUISITE_NOT_MET':
        return check.message.replaceFirst('Chưa đạt', 'Bạn chưa đạt');
      case 'COURSE_ALREADY_PASSED':
        return 'Bạn đã học đạt môn này. Nếu muốn nâng điểm, hãy chọn đăng ký '
            'học cải thiện.';
      default:
        return check.message.replaceFirst('Sinh viên', 'Bạn');
    }
  }

  static Future<List<CourseSectionDto>> _sectionsOf(
    Session session,
    Student student,
    RegistrationContextDto context,
    List<Course> courses,
  ) async => StudentRegistrationService.sectionsForStudent(
    session,
    student,
    context.term!,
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
                  '${t.startPeriod}–${t.endPeriod}, '
                  '${slotPlaceLabel(s.deliveryMode, t.room)}',
            )
            .join('; ');
}
