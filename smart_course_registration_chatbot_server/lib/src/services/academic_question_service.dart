import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart';
import 'academic_year_summary_service.dart';
import 'prerequisite_rules.dart';
import 'student_question_service.dart';
import 'text_search.dart';

enum AcademicQuestionKind {
  /// Cần học những môn nào, bao nhiêu môn để vào chuyên ngành.
  specializationEntry,

  /// Cần điểm trung bình bao nhiêu để vào chuyên ngành.
  specializationGpa,

  /// Điểm trung bình và xếp loại theo học kỳ, năm học.
  yearSummary,
}

/// Trả lời thẳng từ database hai nhóm câu hỏi: vào chuyên ngành, và kết quả
/// từng học kỳ. Không qua LLM vì LLM có lúc bịa ra điểm chuẩn chuyên ngành.
class AcademicQuestionService {
  AcademicQuestionService._();

  /// Thông báo "Đăng ký chuyên ngành khóa 2024" của Khoa CNTT, đăng 14/11/2026.
  static const _notice =
      'https://fit.hcmute.edu.vn/bai-viet/'
      'thong-bao-dang-ky-chuyen-nganh-khoa-2024';

  /// Dưới mức này thì điểm giữa của nhóm có thể lộ điểm của từng người.
  static const _minPeers = 5;

  static const _spec = 'chuyen nganh';
  static const _shortNames =
      '(?:cong nghe phan mem|cnpm|he thong thong tin|httt|tri tue nhan tao|'
      'ttnt|mang va an ninh mang|manm)';
  static final _entersSpecialization = RegExp(
    r'\b(?:vao|xet|phan|len|dau|do|chon|dang ky) '
    '(?:(?:duoc|vao|hoc|dung|nguyen vong) )*$_spec\\b|'
    '\\bvao (?:(?:duoc|hoc) )*$_shortNames\\b|'
    '\\b(?:de|muon) (?:(?:duoc|hoc|theo) )+$_spec\\b|'
    '\\bdieu kien\\b.{0,40}\\b$_spec\\b|'
    '\\b$_spec\\b.{0,60}\\b(?:dieu kien|yeu cau)\\b',
  );
  static final _notEntering = RegExp(
    r'\btieu luan\b|\bkhoa luan\b|\btu chon\b|\bnen (?:chon|vao|hoc|theo)\b|'
    r'\b(?:mon|hoc phan) chuyen nganh\b|'
    r'\bda (?:duoc )?(?:chon|dang ky|phan|vao|xet) (?:vao )?chuyen nganh\b',
  );

  /// Có ý hỏi điều phải làm trước khi vào chuyên ngành. "Vào chuyên ngành thì
  /// có những môn gì" là hỏi danh sách môn chuyên ngành, để luồng khác trả lời.
  static final _asksRequirement = RegExp(
    r'\b(?:can|phai|truoc|dieu kien|yeu cau|bao nhieu|may|khi nao|luc nao|'
    r'bao gio|ky nao|the nao|lam sao|cach|duoc khong|duoc chua)\b|'
    r'\bde\b(?! xuat)',
  );
  static final _grade = RegExp(r'\bdiem\b|\bgpa\b|\bdtb\b');
  static final _otherProgram = RegExp(
    r'(?<!chuyen )\bnganh\b|chuong trinh|\bctdt\b|\bkhoa \d|\bk2\d\b',
  );

  static const _average = '(?:diem trung binh|diem tb|gpa|dtb)';
  static const _period = r'(?:hoc ky|ky|hk ?\d?|nam hoc|nam)';
  static final _yearSummary = RegExp(
    '\\bxep loai\\b|\\bhoc luc\\b|'
    '\\b$_average\\b.{0,25}\\b$_period\\b|'
    '\\b$_period\\b.{0,30}\\b$_average\\b',
  );

  /// Đặt mục tiêu, so sánh, hoặc hỏi xếp loại khác học lực.
  static final _notYearSummary = RegExp(
    r'tot nghiep|\bde (?:dat|duoc|len)\b|\bmuon\b|\bcan\b|\bnen\b|cai thien|'
    r'so sanh|\bmon\b|\blop\b|quy dinh|quy che|cach (?:tinh|xep)|'
    r'\bthe nao\b|\blop khac\b',
  );

  static String _fold(String question, int? admissionYear) =>
      StudentQuestionService.withoutOwnCohort(
        question.replaceAll(RegExp(r'\bAI\b'), 'Trí tuệ nhân tạo'),
        admissionYear,
      );

  static AcademicQuestionKind? classify(
    String question, {
    int? admissionYear,
  }) {
    final q = _fold(question, admissionYear);
    if (_otherProgram.hasMatch(q)) return null;
    if (_entersSpecialization.hasMatch(q) &&
        !_notEntering.hasMatch(q) &&
        _asksRequirement.hasMatch(q)) {
      return _grade.hasMatch(q)
          ? AcademicQuestionKind.specializationGpa
          : AcademicQuestionKind.specializationEntry;
    }
    if (_yearSummary.hasMatch(q) && !_notYearSummary.hasMatch(q)) {
      return AcademicQuestionKind.yearSummary;
    }
    return null;
  }

  /// Câu trả lời; null nếu câu hỏi không thuộc hai nhóm trên hoặc thiếu dữ liệu.
  static Future<String?> answer(
    Session session,
    Student student,
    String question,
  ) async => switch (classify(question, admissionYear: student.admissionYear)) {
    AcademicQuestionKind.specializationEntry => _entryAnswer(
      session,
      student,
      await _Specializations.load(session, student),
      _fold(question, student.admissionYear),
    ),
    AcademicQuestionKind.specializationGpa => _gpaAnswer(
      session,
      student,
      await _Specializations.load(session, student),
      _fold(question, student.admissionYear),
    ),
    AcademicQuestionKind.yearSummary => _yearSummaryAnswer(
      session,
      student,
      _fold(question, student.admissionYear),
    ),
    null => null,
  };

  static const _noSpecialization =
      'Chương trình đào tạo của bạn không chia chuyên ngành, nên bạn học theo '
      'kế hoạch chung, không cần đăng ký chuyên ngành.';

  static Future<String?> _entryAnswer(
    Session session,
    Student student,
    _Specializations? specs,
    String q,
  ) async {
    if (specs == null) return null;
    if (specs.all.isEmpty) return _noSpecialization;
    final chosen = specs.asked(q) ?? specs.ofStudent;
    final first = specs.firstSemester;
    final progress = await AcademicProgressService.getProgress(
      session,
      student,
    );
    if (progress == null || first == null) return null;
    final status = {for (final c in progress.courses) c.courseId: c.status};

    final common = [
      for (final item in specs.items)
        if (item.semester < first &&
            item.countsTowardDegree &&
            specs.isCommon(item))
          item,
    ]..sort((a, b) => a.semester.compareTo(b.semester));
    final required = common.where((i) => i.isRequired).toList();
    final missing = [
      for (final item in required)
        if (status[item.courseId] != 'PASSED') item,
    ];
    final electives = specs.electiveBlocks(
      common.where((i) => !i.isRequired),
      passed: (id) => status[id] == 'PASSED',
    );
    return [
      _currentLine(specs, chosen),
      'Quy định: thông báo đăng ký chuyên ngành gần nhất của Khoa CNTT (khóa '
          '2024) chỉ yêu cầu đăng ký 2 nguyện vọng đúng hạn, không nêu môn nào '
          'bắt buộc phải đạt trước. Ai không đăng ký thì Khoa phân chuyên '
          'ngành và không được đổi.',
      [
        'Theo chương trình đào tạo của bạn, môn chuyên ngành bắt đầu từ học kỳ '
            '$first. Để theo kịp, bạn nên hoàn thành trước ${required.length} '
            'môn bắt buộc (${specs.credits(required)} tín chỉ) của học kỳ 1 '
            'đến ${first - 1}. Bạn đã đạt '
            '${required.length - missing.length} môn'
            '${missing.isEmpty ? ', đủ hết rồi.' : ', còn ${missing.length} môn:'}',
        for (final item in missing) specs.line(item, status[item.courseId]),
        for (final (:name, :earned, :needed) in electives)
          '- $name: đã đạt $earned/$needed tín chỉ',
      ].join('\n'),
      ?await _foundationText(session, specs, chosen, status),
      ?specs.ownCoursesText(chosen),
      if (chosen == null)
        'Các chuyên ngành: ${specs.names}. Bạn hỏi kèm tên chuyên ngành, mình '
            'sẽ cho biết môn nền cần cho chuyên ngành đó.',
      'Nguồn quy định: $_notice',
    ].nonNulls.join('\n\n');
  }

  static String? _currentLine(_Specializations specs, Specialization? asked) {
    final own = specs.ofStudent;
    if (own == null) return null;
    return own.id == asked?.id
        ? 'Bạn đang thuộc chuyên ngành ${own.name}.'
        : 'Bạn đang thuộc chuyên ngành ${own.name}, không phải ${asked!.name}. '
              'Muốn đổi thì phải hỏi Khoa CNTT.';
  }

  /// Môn chung là môn học trước của các môn thuộc chuyên ngành [chosen].
  static Future<String?> _foundationText(
    Session session,
    _Specializations specs,
    Specialization? chosen,
    Map<int, String> status,
  ) async {
    if (chosen == null) return null;
    final own = specs.itemsOf(chosen);
    if (own.isEmpty) return null;
    final rules = await prerequisiteRules(
      session,
      courseIds: {for (final item in own) item.courseId},
      curriculumVersionId: chosen.curriculumVersionId,
    );
    final needed = {
      for (final list in rules.values)
        for (final rule in list) rule.courseId,
    };
    final foundation = [
      for (final item in specs.items)
        if (needed.contains(item.courseId) && specs.isCommon(item)) item,
    ]..sort((a, b) => a.semester.compareTo(b.semester));
    if (foundation.isEmpty) return null;
    return [
      'Môn nền của chuyên ngành ${chosen.name} (là môn học trước của các môn '
          'chuyên ngành, chưa đạt thì chưa đăng ký được):',
      for (final item in foundation) specs.line(item, status[item.courseId]),
    ].join('\n');
  }

  static Future<String?> _gpaAnswer(
    Session session,
    Student student,
    _Specializations? specs,
    String q,
  ) async {
    if (specs == null) return null;
    if (specs.all.isEmpty) return _noSpecialization;
    final asked = specs.asked(q);
    final progress = await AcademicProgressService.getProgress(
      session,
      student,
    );
    final gpa = progress?.gpa;
    final gpa4 = progress?.gpa4;
    final peers = [
      for (final spec in asked == null ? specs.all : [asked])
        if (await _peerGpa(session, spec) case final peer?)
          '- ${spec.name}: ${peer.median.toStringAsFixed(2)} '
              '(${peer.count} sinh viên)',
    ];
    return [
      ?_currentLine(specs, asked ?? specs.ofStudent),
      'Khoa CNTT không công bố mức điểm trung bình tối thiểu để vào chuyên '
          'ngành${asked == null ? '' : ' ${asked.name}'}. Thông báo gần nhất '
          '(khóa 2024) chỉ yêu cầu đăng ký 2 nguyện vọng đúng hạn. Cách xét khi '
          'một chuyên ngành có quá nhiều người đăng ký do Khoa quyết định, bạn '
          'nên hỏi Khoa để có câu trả lời chính thức.',
      gpa == null
          ? 'Bạn chưa có môn nào đạt nên mình chưa tính được GPA tích lũy.'
          : 'GPA tích lũy hiện tại của bạn: ${gpa.toStringAsFixed(2)}/10'
                '${gpa4 == null ? '' : ', thang 4: ${gpa4.toStringAsFixed(2)}, loại ${academicClassification(gpa4)}'}.',
      if (peers.isNotEmpty)
        [
          'Để tham khảo, GPA tích lũy ở mức giữa của sinh viên đang học chuyên '
              'ngành (một nửa cao hơn, một nửa thấp hơn):',
          ...peers,
          'Đây là số liệu trong hệ thống, không phải điểm chuẩn.',
        ].join('\n'),
      'Nguồn quy định: $_notice',
    ].join('\n\n');
  }

  /// GPA tích lũy ở giữa của sinh viên chuyên ngành [spec], tính như GPA tích
  /// lũy cá nhân. Null khi ít người, để không lộ điểm của ai.
  static Future<({double median, int count})?> _peerGpa(
    Session session,
    Specialization spec,
  ) async {
    final rows = await session.db.unsafeQuery(
      '''
      SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY gpa), COUNT(*)
      FROM (
        SELECT SUM(best * credits) / SUM(credits) AS gpa
        FROM (
          SELECT e."studentId", MAX(e.score) AS best,
            MAX(COALESCE(i.credits, c.credits)) AS credits
          FROM app_student st
          JOIN app_enrollment e ON e."studentId" = st.id
          JOIN app_course_section s ON s.id = e."sectionId"
          JOIN app_course c ON c.id = s."courseId"
          JOIN app_curriculum_item i ON i."courseId" = c.id
            AND i."curriculumVersionId" = st."curriculumVersionId"
            AND i."countsTowardDegree"
          WHERE st."specializationId" = @specializationId
            AND s.status <> 'CANCELLED'
            AND e.status NOT IN ('CANCELLED', 'SECTION_CANCELLED')
            AND e."gradeStatus" = 'PUBLISHED' AND e."publishedAt" IS NOT NULL
            AND e."resultStatus" = 'PASSED'
            AND e.score IS NOT NULL
          GROUP BY e."studentId", c.id
        ) course_scores
        WHERE credits > 0
        GROUP BY "studentId"
      ) student_gpas
      ''',
      parameters: QueryParameters.named({'specializationId': spec.id}),
    );
    final median = (rows.first[0] as num?)?.toDouble();
    final count = rows.first[1] as int;
    return median == null || count < _minPeers
        ? null
        : (median: median, count: count);
  }

  static Future<String?> _yearSummaryAnswer(
    Session session,
    Student student,
    String q,
  ) async {
    final all = await loadYearSummaries(session, student);
    if (all.isEmpty) return 'Bạn chưa có kết quả học tập nào trong hệ thống.';
    final asked = [
      for (final year in all)
        if (q.contains(year.academicYear)) year,
    ];
    String line(
      double? gpa,
      double? gpa4,
      String? classification,
      String status,
    ) => gpa == null
        ? 'chưa có điểm công bố'
        : 'điểm trung bình ${gpa.toStringAsFixed(2)}, thang 4: '
              '${gpa4!.toStringAsFixed(2)}, loại $classification'
              '${status == 'PARTIAL' ? ' (tạm tính)' : ''}';
    final progress = await AcademicProgressService.getProgress(
      session,
      student,
    );
    return [
      'Kết quả học tập của bạn theo năm học và học kỳ:',
      for (final year in asked.isEmpty ? all : asked)
        [
          'Năm học ${year.academicYear}: '
              '${line(year.gpa, year.gpa4, year.classification, year.status)}',
          for (final t in year.terms)
            '- ${t.termName}: '
                '${line(t.gpa, t.gpa4, t.classification, t.status)}',
        ].join('\n'),
      if (progress?.gpa case final gpa?)
        'GPA tích lũy: ${gpa.toStringAsFixed(2)}/10, thang 4: '
            '${progress!.gpa4!.toStringAsFixed(2)}.',
      'Xếp loại theo thang 4: từ 3.6 Xuất sắc, 3.2 Giỏi, 2.5 Khá, 2.0 Trung '
          'bình, 1.0 Yếu, dưới 1.0 Kém. Môn chưa đạt vẫn tính vào điểm trung '
          'bình học kỳ và năm học, nhưng không tính vào GPA tích lũy.',
    ].join('\n\n');
  }
}

/// Các chuyên ngành trong CTĐT của một sinh viên và môn của từng chuyên ngành.
class _Specializations {
  _Specializations._(
    this.student,
    this.all,
    this.items,
    this._memberships,
    this._groups,
    this._courses,
  );

  final Student student;
  final List<Specialization> all;
  final List<CurriculumItem> items;
  final List<CurriculumItemMembership> _memberships;
  final Map<int, CurriculumGroup> _groups;
  final Map<int, Course> _courses;

  /// Null khi sinh viên chưa được gán CTĐT.
  static Future<_Specializations?> load(
    Session session,
    Student student,
  ) async {
    final versionId = student.curriculumVersionId;
    if (versionId == null) return null;
    final items = await CurriculumItem.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(versionId),
      orderBy: (t) => t.semester,
    );
    return _Specializations._(
      student,
      await Specialization.db.find(
        session,
        where: (t) => t.curriculumVersionId.equals(versionId),
        orderBy: (t) => t.name,
      ),
      items,
      await loadItemMemberships(session, items),
      {
        for (final group in await CurriculumGroup.db.find(
          session,
          where: (t) => t.curriculumVersionId.equals(versionId),
        ))
          group.id!: group,
      },
      {
        for (final course in await Course.db.find(
          session,
          where: (t) => t.id.inSet(<int>{for (final i in items) i.courseId}),
        ))
          course.id!: course,
      },
    );
  }

  String get names => all.map((s) => s.name).join(', ');

  Specialization? get ofStudent =>
      all.where((s) => s.id == student.specializationId).firstOrNull;

  /// Chuyên ngành được nêu tên hoặc viết tắt trong câu hỏi đã bỏ dấu [q].
  Specialization? asked(String q) => all
      .where(
        (s) =>
            containsPhrase(q, foldText(s.name)) ||
            containsPhrase(q, foldText(s.code)),
      )
      .firstOrNull;

  bool isCommon(CurriculumItem item) =>
      belongsToSpecialization(item, _memberships, _groups, null);

  List<CurriculumItem> itemsOf(Specialization spec) => [
    for (final item in items)
      if (!isCommon(item) &&
          belongsToSpecialization(item, _memberships, _groups, spec.id))
        item,
  ];

  /// Học kỳ có môn chuyên ngành đầu tiên.
  int? get firstSemester {
    final semesters = [
      for (final item in items)
        if (!isCommon(item)) item.semester,
    ]..sort();
    return semesters.firstOrNull;
  }

  int _creditsOf(CurriculumItem item) =>
      item.credits ?? _courses[item.courseId]!.credits;

  int credits(Iterable<CurriculumItem> list) =>
      list.fold(0, (sum, item) => sum + _creditsOf(item));

  String line(CurriculumItem item, String? status) {
    final course = _courses[item.courseId]!;
    final label = switch (status) {
      'PASSED' => ', đã đạt',
      'FAILED' => ', chưa đạt, cần học lại',
      'IN_PROGRESS' => ', đang học',
      _ => ', chưa học',
    };
    return '- ${course.name} (${course.code}): ${_creditsOf(item)} tín chỉ, '
        'học kỳ ${item.semester}$label';
  }

  /// Khối tự chọn có định mức tín chỉ, chứa các môn [electives].
  List<({String name, int earned, int needed})> electiveBlocks(
    Iterable<CurriculumItem> electives, {
    required bool Function(int courseId) passed,
  }) {
    final byBlock = <int, List<CurriculumItem>>{};
    for (final item in electives) {
      final block = electiveRoot(item, _memberships, _groups);
      if (block != null && (block.requiredCredits ?? 0) > 0) {
        (byBlock[block.id!] ??= []).add(item);
      }
    }
    return [
      for (final MapEntry(key: id, value: own) in byBlock.entries)
        (
          name: _groups[id]!.groupName,
          earned: credits(own.where((i) => passed(i.courseId))),
          needed: _groups[id]!.requiredCredits!,
        ),
    ];
  }

  /// Tên các môn sẽ học khi vào chuyên ngành [spec].
  String? ownCoursesText(Specialization? spec) {
    if (spec == null) return null;
    final own = itemsOf(spec);
    final required = own.where((i) => i.isRequired).toList();
    final options = own.where((i) => !i.isRequired).toList();
    if (own.isEmpty) return null;
    String names(List<CurriculumItem> list) =>
        list.map((i) => _courses[i.courseId]!.name).join('; ');
    final needed = electiveBlocks(
      options,
      passed: (_) => false,
    ).fold(0, (sum, block) => sum + block.needed);
    return [
      'Khi vào chuyên ngành ${spec.name}, bạn học:',
      if (required.isNotEmpty)
        '- ${required.length} môn bắt buộc (${credits(required)} tín chỉ): '
            '${names(required)}.',
      if (options.isNotEmpty)
        '- Tự chọn${needed == 0 ? '' : ' $needed tín chỉ'} trong '
            '${options.length} môn: ${names(options)}.',
    ].join('\n');
  }
}
