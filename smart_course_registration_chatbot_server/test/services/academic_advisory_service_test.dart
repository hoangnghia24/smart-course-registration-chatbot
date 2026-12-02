import 'dart:convert';

import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/academic_advisory_service.dart';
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
  double limit = 28,
  String? sectionTerm,
  Map<int, List<Map<String, Object?>>> availableSections = const {},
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
    gpaStatus: 'NO_DATA',
    courses: courses,
  ),
  prerequisites: prerequisites,
  prerequisiteNames: {
    for (final item in courses) item.courseId: item.course.name,
  },
  creditLimit: limit,
  sectionTerm: sectionTerm,
  availableSections: availableSections,
);

void main() {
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
    expect(prompt['curriculum'], 'Công nghệ thông tin');
    expect(prompt['earnedCredits'], isNull);
    expect((prompt['warnings'] as List).join(' '), contains('tự chọn'));
    expect(
      ((prompt['plans'] as List).single['recommendedCourses'] as List),
      isEmpty,
    );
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
}
