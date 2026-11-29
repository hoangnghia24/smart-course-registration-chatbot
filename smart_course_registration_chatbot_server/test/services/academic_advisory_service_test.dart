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
}) => StudentAcademicContext(
  student: Student(
    userAccountId: 1,
    studentCode: '26110001',
    curriculumVersionId: 1,
    academicStatus: 'ACTIVE',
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
}
