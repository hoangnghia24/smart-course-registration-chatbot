import 'dart:convert';

import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/academic_advisory_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/academic_progress_service.dart';
import 'package:test/test.dart';

AcademicCourseProgressDto course(
  int id,
  int semester,
  String status, {
  int credits = 3,
  bool required = true,
}) => AcademicCourseProgressDto(
  courseId: id,
  course: CourseItemDto(code: 'C$id', name: 'Môn $id', credits: credits),
  semester: semester,
  isRequired: required,
  status: status,
  scoreStatus: 'NO_DATA',
);

StudentAcademicContext context(
  List<AcademicCourseProgressDto> courses, {
  Map<int, List<int>> prerequisites = const {},
  Map<int, Set<int>> parallel = const {},
  double limit = 28,
  String? sectionTerm,
  Map<int, List<Map<String, Object?>>> availableSections = const {},
  List<GradeRecord> gradeRecords = const [],
  double? gpa,
  double? gpa4,
  double? earnedCredits,
  RegistrationContextDto? registration,
  List<OpenCourseOffer> openCourses = const [],
}) => StudentAcademicContext(
  student: Student(
    userAccountId: 1,
    studentCode: '26110001',
    curriculumVersionId: 1,
    academicStatus: 'STUDYING',
    admissionYear: 2026,
  ),
  version: CurriculumVersion(
    curriculumId: 1,
    versionCode: 'K26',
    effectiveYear: 2026,
    status: 'PUBLISHED',
  ),
  curriculum: Curriculum(
    code: 'CNTT',
    name: 'Công nghệ thông tin',
    majorCode: '7480201',
    status: 'ACTIVE',
  ),
  progress: AcademicProgressDto(
    curriculumVersionId: 1,
    creditStatus: 'POLICY_PENDING',
    gpa: gpa,
    earnedCredits: earnedCredits,
    gpa4: gpa4,
    gpaStatus: gpa == null ? 'NO_DATA' : 'AVAILABLE',
    courses: courses,
  ),
  prerequisites: prerequisites,
  parallelPrerequisites: parallel,
  prerequisiteNames: {
    for (final item in courses) item.courseId: item.course.name,
  },
  creditLimit: limit,
  sectionTerm: sectionTerm,
  availableSections: availableSections,
  gradeRecords: gradeRecords,
  registration: registration,
  openCourses: openCourses,
);

GradeRecord grade(
  int id,
  String result, {
  String term = '2025-2026 HK1',
  double? score,
}) => GradeRecord(
  courseId: id,
  code: 'C$id',
  name: 'Môn $id',
  credits: 3,
  result: result,
  inCurriculum: true,
  term: term,
  processScore: score == null ? null : score - 1,
  finalExamScore: score,
  score: score,
);

void main() {
  test('the thesis is planned only after the project and 125 credits', () {
    AcademicCourseProgressDto named(int id, int semester, String name) {
      final item = course(id, semester, 'NOT_STARTED', credits: 5);
      return item.copyWith(course: item.course.copyWith(name: name));
    }

    List<AdvisoryTermPlan> plan(double earned) =>
        AcademicAdvisoryService.buildStudyPlan(
          context([
            named(1, 7, 'Tiểu luận chuyên ngành CNPM'),
            named(2, 8, 'Khóa luận tốt nghiệp'),
          ], earnedCredits: earned),
          targetSemester: 7,
          termCount: 2,
        );
    // 120 tín chỉ + 5 tín chỉ tiểu luận ở học kỳ 7 = 125.
    expect(plan(120).last.courses.single.course.courseId, 2);
    final blocked = plan(119).last.blocked.single;
    expect(blocked.reasonCode, 'PREREQUISITE_NOT_MET');
    expect(blocked.reasonMessage, contains('124/125'));
  });

  test('semester follows the calendar, not the furthest course studied', () {
    StudentAcademicContext at({int? registering}) {
      final base = context([course(1, 1, 'PASSED'), course(2, 7, 'PASSED')]);
      return StudentAcademicContext(
        student: base.student,
        version: base.version,
        curriculum: base.curriculum,
        progress: base.progress,
        prerequisites: const {},
        prerequisiteNames: const {},
        creditLimit: 28,
        currentPlannedSemester: 5,
        registrationPlannedSemester: registering,
        registration: registering == null
            ? null
            : RegistrationContextDto(
                status: 'OPEN',
                serverTime: DateTime.utc(2026, 12, 21),
              ),
      );
    }

    expect(AcademicAdvisoryService.nextSemester(at()), 6);
    final open = at(registering: 5);
    int target(String q) =>
        AcademicAdvisoryService.defaultTargetSemester(open, q);
    expect(target('Tôi nên đăng ký môn gì?'), 5);
    expect(target('Kỳ tới tôi nên học gì?'), 6);
    expect(target('Học kỳ tôi đang học có môn gì?'), 5);
    expect(
      AcademicAdvisoryService.studentProfile(open)['currentCurriculumSemester'],
      5,
    );
  });

  test('passed and currently enrolled courses are never recommended', () {
    final plans = AcademicAdvisoryService.buildStudyPlan(
      context([
        course(1, 1, 'PASSED'),
        course(2, 1, 'IN_PROGRESS'),
        course(3, 1, 'NOT_STARTED'),
      ]),
      targetSemester: 1,
    );
    expect(plans.single.courses.map((e) => e.course.courseId), [3]);
  });

  test(
    'failed mandatory course comes first and passed retake stays excluded',
    () {
      final plan = AcademicAdvisoryService.buildStudyPlan(
        context([
          course(1, 1, 'PASSED'),
          course(2, 1, 'FAILED'),
          course(3, 2, 'NOT_STARTED'),
        ]),
        targetSemester: 2,
      ).single;
      expect(plan.courses.first.course.courseId, 2);
      expect(plan.courses.first.reasonCode, 'RETAKE_REQUIRED');
      expect(plan.courses.map((e) => e.course.courseId), isNot(contains(1)));
    },
  );

  test(
    'unmet prerequisite blocks and planned pass unlocks the second term',
    () {
      final academic = context(
        [
          course(1, 1, 'FAILED'),
          course(2, 2, 'NOT_STARTED'),
        ],
        prerequisites: {
          2: [1],
        },
      );
      final plans = AcademicAdvisoryService.buildStudyPlan(
        academic,
        targetSemester: 2,
        termCount: 2,
      );
      expect(plans.first.blocked.single.reasonCode, 'PREREQUISITE_NOT_MET');
      expect(plans.last.courses.map((e) => e.course.courseId), contains(2));
    },
  );

  test('courses of one curriculum semester can be planned together', () {
    final academic = context(
      [course(1, 1, 'NOT_STARTED'), course(2, 1, 'NOT_STARTED')],
      prerequisites: {
        1: [2],
      },
      parallel: {
        1: {2},
      },
    );
    final plan = AcademicAdvisoryService.buildStudyPlan(
      academic,
      targetSemester: 1,
    ).single;
    expect(plan.courses.map((e) => e.course.courseId), [2, 1]);
    expect(plan.blocked, isEmpty);
  });

  test('credit cap and advance request are applied explicitly', () {
    final academic = context([
      course(1, 1, 'NOT_STARTED', credits: 3),
      course(2, 1, 'NOT_STARTED', credits: 3),
      course(3, 2, 'NOT_STARTED', credits: 2),
    ], limit: 5);
    final normal = AcademicAdvisoryService.buildStudyPlan(
      academic,
      targetSemester: 1,
    ).single;
    expect(normal.credits, 3);
    expect(normal.blocked.single.reasonCode, 'CREDIT_LIMIT_EXCEEDED');
    expect(normal.blocked.map((e) => e.course.courseId), isNot(contains(3)));
    final advance = AcademicAdvisoryService.buildStudyPlan(
      academic,
      targetSemester: 1,
      allowAdvance: true,
    ).single;
    expect(advance.courses.map((e) => e.course.courseId), contains(3));
    expect(advance.credits, 5);
    expect(advance.courses.last.reasonCode, 'ADVANCE_ELIGIBLE');
  });

  test('unknown elective quota and credits remain unknown in prompt', () {
    final academic = context([course(1, 1, 'NOT_STARTED', required: false)]);
    final prompt =
        jsonDecode(
              AcademicAdvisoryService.buildPromptData(
                academic,
                'Tôi còn thiếu bao nhiêu tín chỉ?',
                targetSemester: 1,
                termCount: 1,
              ),
            )
            as Map<String, dynamic>;
    expect(
      (prompt['studentProfile'] as Map)['program'],
      'Công nghệ thông tin',
    );
    expect(prompt['earnedCredits'], isNull);
    expect((prompt['warnings'] as List).join(' '), contains('tự chọn'));
    expect(
      ((prompt['plans'] as List).single['recommendedCourses'] as List),
      isEmpty,
    );
  });

  test('prompt includes the student major profile without a study plan', () {
    final academic = context([
      course(1, 1, 'PASSED'),
      course(2, 2, 'IN_PROGRESS'),
      course(3, 3, 'NOT_STARTED'),
    ]);
    final prompt =
        jsonDecode(
              AcademicAdvisoryService.buildPromptData(
                academic,
                'tôi học ngành gì?',
                targetSemester: 3,
                termCount: 1,
              ),
            )
            as Map<String, dynamic>;
    final profile = prompt['studentProfile'] as Map<String, dynamic>;
    expect(profile['major'], 'Công nghệ thông tin');
    expect(profile['majorCode'], '7480201');
    expect(profile, isNot(contains('curriculumVersion')));
    expect(profile, isNot(contains('curriculumEffectiveYear')));
    expect(profile['studentCode'], '26110001');
    expect(profile['nextCurriculumSemester'], 3);
    expect(prompt['plans'], isEmpty);
  });

  test('current and general course questions include course data', () {
    final academic = context([
      course(1, 1, 'PASSED'),
      course(2, 2, 'IN_PROGRESS'),
      course(3, 3, 'NOT_STARTED'),
    ]);
    List<String> codes(String question) =>
        ((jsonDecode(
                      AcademicAdvisoryService.buildPromptData(
                        academic,
                        question,
                        targetSemester: 3,
                        termCount: 1,
                      ),
                    )
                    as Map<String, dynamic>)['knownCourses']
                as List)
            .map((e) => (e as Map)['code'] as String)
            .toList();
    expect(codes('Kỳ này tôi đang học môn gì?'), ['C2']);
    expect(codes('Cho tôi xem các môn học của tôi'), ['C1', 'C2']);
  });

  test('open course questions include the round and open courses', () {
    final courses = [course(1, 1, 'PASSED'), course(2, 2, 'NOT_STARTED')];
    final term = AcademicTerm(
      academicYear: '2026-2027',
      termName: 'HK2',
      status: 'PLANNED',
      maxCreditsPerTerm: 28,
      startAt: DateTime.utc(2027, 2, 1),
      endAt: DateTime.utc(2027, 6, 30),
    );
    Map<String, Object?> section(String code, int seats) => {
      'sectionCode': code,
      'phase': 1,
      'availableSeats': seats,
      'status': 'OPEN',
      'timetable': const [],
    };
    final academic = context(
      courses,
      sectionTerm: '2026-2027 HK2',
      registration: RegistrationContextDto(
        status: 'OPEN',
        term: term,
        serverTime: DateTime.utc(2027, 1, 10),
        roundNumber: 1,
        windowStartAt: DateTime.utc(2027, 1, 5),
        windowEndAt: DateTime.utc(2027, 1, 15),
        editablePhases: [1, 2],
      ),
      openCourses: [
        OpenCourseOffer(
          courseId: 2,
          code: 'C2',
          name: 'Môn 2',
          credits: 3,
          progress: courses[1],
          sections: [section('C2_01', 10), section('C2_02', 5)],
        ),
        OpenCourseOffer(
          courseId: 9,
          code: 'X9',
          name: 'Môn ngoài',
          credits: 2,
          sections: [section('X9_01', 0)],
        ),
      ],
    );
    Map<String, dynamic> prompt(String question) =>
        jsonDecode(
              AcademicAdvisoryService.buildPromptData(
                academic,
                question,
                targetSemester: 2,
                termCount: 1,
              ),
            )
            as Map<String, dynamic>;

    final all = prompt('Đợt này đang mở những môn nào?');
    final registration = all['registration'] as Map<String, dynamic>;
    expect(registration['status'], 'OPEN');
    expect(registration['round'], 1);
    expect(registration['registrationTerm'], '2026-2027 HK2');
    final open = (all['openCourses'] as List).cast<Map<String, dynamic>>();
    expect(open.map((e) => e['code']), ['C2', 'X9']);
    expect(open.first['availableSeats'], 15);
    expect(open.first['openSectionCount'], 2);
    expect(open.last['inCurriculum'], false);
    expect(open.first.containsKey('sections'), isFalse);
    expect(all['plans'], isEmpty);

    final named = prompt('Môn 2 còn lớp nào đang mở?');
    final namedOpen = (named['openCourses'] as List).single as Map;
    expect(namedOpen['code'], 'C2');
    expect((namedOpen['sections'] as List), hasLength(2));

    expect(prompt('Tôi đã rớt môn nào?').containsKey('openCourses'), isFalse);
  });

  test(
    'named course checks preserve backend status and prerequisite reason',
    () {
      final academic = context(
        [
          course(1, 1, 'FAILED'),
          course(2, 2, 'NOT_STARTED'),
        ],
        prerequisites: {
          2: [1],
        },
      );
      final prompt =
          jsonDecode(
                AcademicAdvisoryService.buildPromptData(
                  academic,
                  'Tại sao tôi chưa thể học Môn 2?',
                  targetSemester: 2,
                  termCount: 1,
                ),
              )
              as Map<String, dynamic>;
      final checks = prompt['namedCourseChecks'] as List;
      expect(checks.single['reasonCode'], 'PREREQUISITE_NOT_MET');
      expect(checks.single['missingPrerequisites'], ['Môn 1']);
    },
  );

  test(
    'named checks keep result precedence and missing prerequisite names',
    () {
      final academic = context(
        [
          course(1, 1, 'PASSED'),
          course(
            2,
            1,
            'IN_PROGRESS',
          ).copyWith(statusDetail: 'CURRENTLY_ENROLLED'),
          course(3, 1, 'IN_PROGRESS').copyWith(statusDetail: 'PENDING_GRADE'),
          course(4, 2, 'NOT_STARTED'),
          course(5, 2, 'NOT_STARTED'),
          course(6, 2, 'NOT_STARTED'),
        ],
        prerequisites: {
          1: [99],
          2: [99],
          3: [99],
          4: [99],
          5: [2],
          6: [1],
        },
      );
      final prompt =
          jsonDecode(
                AcademicAdvisoryService.buildPromptData(
                  academic,
                  'Kiểm tra C1 C2 C3 C4 C5 C6',
                  targetSemester: 2,
                  termCount: 1,
                ),
              )
              as Map<String, dynamic>;

      final checks = prompt['namedCourseChecks'] as List;
      expect(checks.map((check) => check['reasonCode']), [
        'ALREADY_PASSED',
        'ALREADY_ENROLLED',
        'INSUFFICIENT_DATA',
        'PREREQUISITE_UNKNOWN',
        'PREREQUISITE_NOT_MET',
        null,
      ]);
      expect(checks[3]['declaredPrerequisites'], ['ID 99']);
      expect(checks[3]['missingPrerequisites'], ['ID 99']);
      expect(checks[5]['missingPrerequisites'], isEmpty);
      expect(checks[5]['academicEligibility'], 'NO_KNOWN_BLOCK');
      expect(prompt['statusCounts'], {
        'PASSED': 1,
        'FAILED': 0,
        'IN_PROGRESS': 2,
        'NOT_STARTED': 3,
      });
      expect(prompt['requiredRemainingCount'], 5);
    },
  );

  test('prompt limits related courses to 60 in their original order', () {
    final courses = <AcademicCourseProgressDto>[];
    for (var id = 1; id <= 65; id++) {
      courses.add(course(id, 1, 'PASSED'));
    }
    final prompt =
        jsonDecode(
              AcademicAdvisoryService.buildPromptData(
                context(courses),
                'Tôi đã học những môn nào?',
                targetSemester: 2,
                termCount: 1,
              ),
            )
            as Map<String, dynamic>;

    final selected = prompt['knownCourses'] as List;
    expect(selected.length, 60);
    expect(selected.first['code'], 'C1');
    expect(selected.last['code'], 'C60');
    expect(prompt['statusCounts']['PASSED'], 65);
  });

  test('calendar sections appear only for the next curriculum semester', () {
    final academic = context(
      [course(1, 1, 'PASSED'), course(2, 2, 'NOT_STARTED')],
      sectionTerm: '2026-2027 HK2',
      availableSections: {
        2: [
          {'sectionCode': 'C2-01', 'availableSeats': 12},
        ],
      },
    );
    for (final semester in [2, 3]) {
      final prompt =
          jsonDecode(
                AcademicAdvisoryService.buildPromptData(
                  academic,
                  'Tôi nên học môn nào?',
                  targetSemester: semester,
                  termCount: 1,
                ),
              )
              as Map<String, dynamic>;
      if (semester == 2) {
        expect(prompt['sectionTerm'], '2026-2027 HK2');
        expect(prompt['openSections']['C2'], academic.availableSections[2]);
      } else {
        expect(prompt['sectionTerm'], isNull);
        expect(prompt['openSections'], isEmpty);
      }
    }
  });

  test('grade questions get summary and attempts but no study plan', () {
    final academic = context(
      [
        course(1, 1, 'PASSED'),
        course(2, 1, 'PASSED'),
        course(3, 1, 'FAILED'),
        course(4, 2, 'IN_PROGRESS'),
        course(5, 2, 'NOT_STARTED'),
      ],
      gradeRecords: [
        grade(1, 'PASSED', score: 8),
        grade(2, 'FAILED', score: 3),
        grade(2, 'PASSED', term: '2025-2026 HK2', score: 6.5),
        grade(3, 'FAILED', score: 2),
        grade(4, 'PENDING', term: '2026-2027 HK1'),
      ],
    );
    final prompt =
        jsonDecode(
              AcademicAdvisoryService.buildPromptData(
                academic,
                'Bảng điểm của tôi thế nào?',
                targetSemester: 2,
                termCount: 1,
              ),
            )
            as Map<String, dynamic>;

    final summary = prompt['gradeSummary'] as Map<String, dynamic>;
    expect(summary['passedCount'], 2);
    expect(summary['failedNotYetPassed'], ['C3 Môn 3']);
    expect(summary['failedThenPassed'], ['C2 Môn 2']);
    final records = (prompt['gradeRecords'] as List)
        .cast<Map<String, dynamic>>();
    // Lượt PENDING không được gửi khi sinh viên chỉ hỏi bảng điểm.
    expect(records, hasLength(4));
    expect(records[1], containsPair('score', 3.0));
    expect(records.map((r) => r['result']), isNot(contains('PENDING')));
    expect(prompt['plans'], isEmpty);
  });

  test('failed-course question keeps only failed attempts and the plan', () {
    final academic = context(
      [course(1, 1, 'PASSED'), course(2, 1, 'PASSED'), course(3, 1, 'FAILED')],
      gradeRecords: [
        grade(1, 'PASSED', score: 8),
        grade(2, 'FAILED', score: 3),
        grade(2, 'PASSED', term: '2025-2026 HK2', score: 6.5),
        grade(3, 'FAILED', score: 2),
      ],
    );
    final prompt =
        jsonDecode(
              AcademicAdvisoryService.buildPromptData(
                academic,
                'Tôi trượt môn nào, cần học lại gì?',
                targetSemester: 2,
                termCount: 1,
              ),
            )
            as Map<String, dynamic>;
    final codes = (prompt['gradeRecords'] as List).map((r) => r['code']);
    expect(codes, ['C2', 'C2', 'C3']);
    expect(prompt['plans'], isNotEmpty);
  });

  test('plan questions without grade intent omit grade records', () {
    final prompt =
        jsonDecode(
              AcademicAdvisoryService.buildPromptData(
                context(
                  [course(1, 1, 'PASSED'), course(2, 2, 'NOT_STARTED')],
                  gradeRecords: [grade(1, 'PASSED', score: 8)],
                ),
                'Kỳ tiếp theo tôi nên học những môn nào?',
                targetSemester: 2,
                termCount: 1,
              ),
            )
            as Map<String, dynamic>;
    expect(prompt.containsKey('gradeRecords'), isFalse);
    expect(prompt['plans'], isNotEmpty);
  });

  group('quickGradeAnswer', () {
    final academic = context(
      [
        course(1, 1, 'PASSED'),
        course(2, 1, 'PASSED'),
        course(3, 1, 'FAILED'),
        course(4, 2, 'NOT_STARTED'),
        course(5, 2, 'IN_PROGRESS').copyWith(statusDetail: 'PENDING_GRADE'),
      ],
      gradeRecords: [
        grade(1, 'PASSED', score: 8),
        grade(2, 'FAILED', score: 3),
        grade(2, 'PASSED', term: '2025-2026 HK2', score: 6.5),
        grade(3, 'FAILED', score: 2),
        grade(5, 'PENDING'),
      ],
    );

    test('graded-course question lists only published grades', () {
      final answer = AcademicAdvisoryService.quickGradeAnswer(
        academic,
        'Những môn nào tôi đã có điểm rồi?',
      )!;
      expect(answer, contains('C1 Môn 1'));
      expect(answer, contains('C3 Môn 3'));
      expect(answer, isNot(contains('C5')));
      expect(answer, isNot(contains('C4')));
      expect(answer, isNot(contains('chờ công bố')));
    });

    test('pending question lists only courses waiting for grades', () {
      final answer = AcademicAdvisoryService.quickGradeAnswer(
        academic,
        'Môn nào tôi chưa có điểm?',
      )!;
      expect(answer, contains('C5 Môn 5'));
      expect(answer, isNot(contains('C1')));
    });

    test('LLM prompt omits pending attempts unless asked', () {
      final data =
          jsonDecode(
                AcademicAdvisoryService.buildPromptData(
                  academic,
                  'Bảng điểm của tôi',
                  targetSemester: 2,
                  termCount: 1,
                ),
              )
              as Map<String, dynamic>;
      final codes = (data['gradeRecords'] as List).map((r) => r['code']);
      expect(codes, isNot(contains('C5')));
    });

    test('lists failed and retaken courses without the LLM', () {
      final answer = AcademicAdvisoryService.quickGradeAnswer(
        academic,
        'Tôi đã rớt những môn nào?',
      )!;
      expect(answer, contains('Môn đang rớt'));
      expect(answer, contains('C3 Môn 3: QT 1, CK 2, TK 2 - Rớt'));
      expect(answer, contains('học lại đạt'));
      expect(answer, contains('C2 Môn 2: 6.5'));
      expect(answer, isNot(contains('C1 Môn 1')));
    });

    test('grade table groups official attempts by term', () {
      final answer = AcademicAdvisoryService.quickGradeAnswer(
        academic,
        'Cho mình xem bảng điểm',
      )!;
      expect(answer, contains('2025-2026 HK1'));
      expect(answer, contains('2025-2026 HK2'));
      expect(answer, contains('C1 Môn 1: QT 7, CK 8, TK 8 - Đạt'));
      expect(answer, contains('GPA'));
    });

    test('passed list and single course lookup', () {
      final passed = AcademicAdvisoryService.quickGradeAnswer(
        academic,
        'Mình đã học xong những môn nào?',
      )!;
      expect(passed, contains('Bạn đã hoàn thành 2 môn'));
      final single = AcademicAdvisoryService.quickGradeAnswer(
        academic,
        'Điểm môn C2 của tôi',
      )!;
      expect(single, startsWith('C2 Môn 2:'));
      expect(single.split('\n'), hasLength(3));
    });

    test('GPA question answers only the GPA', () {
      final answer = AcademicAdvisoryService.quickGradeAnswer(
        context([course(1, 1, 'PASSED')], gpa: 7.85),
        'GPA của tôi là bao nhiêu?',
      )!;
      expect(answer, startsWith('GPA tích lũy: 7.85/10'));
      expect(
        AcademicAdvisoryService.quickGradeAnswer(
          context([course(1, 1, 'PASSED')], gpa: 7.85, gpa4: 3.12),
          'GPA của tôi là bao nhiêu?',
        ),
        startsWith('GPA tích lũy: 7.85/10 (hệ 4: 3.12/4)'),
      );
      expect(answer, isNot(contains('C1')));
      expect(
        AcademicAdvisoryService.quickGradeAnswer(academic, 'Điểm trung bình?'),
        contains('chưa có điểm tổng kết'),
      );
    });

    test('highest, lowest and top-N use the best score per course', () {
      String ask(String q) =>
          AcademicAdvisoryService.quickGradeAnswer(academic, q)!;
      final highest = ask('môn tôi có điểm cao nhất');
      expect(highest, startsWith('Môn có điểm cao nhất'));
      expect(highest, contains('C1 Môn 1: 8'));
      expect(highest, isNot(contains('Bảng điểm')));
      // C2 rớt 3 rồi học lại 6.5: lấy 6.5, nên thấp nhất là C3 (2).
      final lowest = ask('Môn nào điểm thấp nhất?');
      expect(lowest, contains('C3 Môn 3: 2'));
      expect(lowest, isNot(contains('C2')));
      final top2 = ask('2 môn điểm cao nhất của tôi');
      expect(top2.split('\n'), hasLength(3));
      expect(top2, contains('C2 Môn 2: 6.5'));
    });

    test('filters courses by a score threshold', () {
      final above = AcademicAdvisoryService.quickGradeAnswer(
        academic,
        'Những môn có điểm trên 6',
      )!;
      expect(above, startsWith('Có 2 môn điểm trên 6:'));
      expect(above, isNot(contains('C3')));
      final below = AcademicAdvisoryService.quickGradeAnswer(
        academic,
        'môn nào điểm dưới 5',
      )!;
      expect(below, contains('C3 Môn 3: 2'));
      expect(below, isNot(contains('C1')));
    });

    test('unrecognized grade questions fall back to the LLM', () {
      expect(
        AcademicAdvisoryService.quickGradeAnswer(
          academic,
          'Điểm học kỳ 2025-2026 HK2 có khác gì kỳ trước',
        ),
        isNull,
      );
    });

    test('reason and plan questions still go to the LLM', () {
      for (final question in [
        'Tại sao tôi rớt môn C3?',
        'Tôi rớt môn nào, kỳ tới nên học lại gì?',
        'Điểm của tôi có ổn không, làm sao cải thiện?',
      ]) {
        expect(
          AcademicAdvisoryService.quickGradeAnswer(academic, question),
          isNull,
          reason: question,
        );
      }
    });
  });

  group('HCMUTE 4-point scale', () {
    test('converts every band boundary', () {
      final bands = <double, double>{
        10.0: 4.0,
        9.0: 4.0,
        8.9: 3.7,
        8.5: 3.7,
        8.4: 3.5,
        8.0: 3.5,
        7.9: 3.0,
        7.0: 3.0,
        6.9: 2.5,
        6.5: 2.5,
        6.4: 2.0,
        5.5: 2.0,
        5.4: 1.5,
        5.0: 1.5,
        4.9: 1.0,
        4.0: 1.0,
        3.9: 0.0,
        0.0: 0.0,
      };
      bands.forEach((score, point) {
        expect(gradePoint4(score), point, reason: 'score $score');
      });
      // 8.45 lam tron 8.5 truoc khi quy doi.
      expect(gradePoint4(8.45), 3.7);
    });

    test('converts score to letter grade with the same bands', () {
      final letters = {
        9.0: 'A+',
        8.5: 'A',
        8.4: 'B+',
        7.0: 'B',
        6.5: 'C+',
        5.5: 'C',
        5.0: 'D+',
        4.0: 'D',
        3.9: 'F',
      };
      letters.forEach((score, letter) {
        expect(letterGrade(score), letter, reason: 'score $score');
      });
      expect(letterGrade(8.45), 'A');
    });

    test('weights 4-point GPA by credits', () {
      // (3.7*3 + 2.0*2) / 5 = 3.02
      expect(
        calculateGpa4([(score: 8.6, credits: 3), (score: 6.0, credits: 2)]),
        3.02,
      );
      expect(calculateGpa4(const []), isNull);
    });

    test('default total credits: engineer 150, Viet-Japan 160', () {
      Curriculum c(String code, [String? type]) => Curriculum(
        code: code,
        name: code,
        majorCode: 'x',
        status: 'ACTIVE',
        trainingType: type,
      );
      expect(defaultTotalCreditsFor(c('CNTT')), 150);
      expect(defaultTotalCreditsFor(c('CNTT-JP')), 160);
      expect(
        defaultTotalCreditsFor(c('CNTT', 'Chất lượng cao tiếng Nhật')),
        160,
      );
      expect(defaultTotalCreditsFor(null), 150);
    });
  });

  group('calculateGpa', () {
    test('weights 10-point scores by credits', () {
      // (9*3 + 6*2 + 3*1) / 6 = 7.0
      expect(
        calculateGpa([
          (score: 9.0, credits: 3),
          (score: 6.0, credits: 2),
          (score: 3.0, credits: 1),
        ]),
        7.0,
      );
      // (7.3*3 + 6.1*2) / 5 = 6.82
      expect(
        calculateGpa([(score: 7.3, credits: 3), (score: 6.1, credits: 2)]),
        6.82,
      );
      expect(calculateGpa(const []), isNull);
    });
  });
}
