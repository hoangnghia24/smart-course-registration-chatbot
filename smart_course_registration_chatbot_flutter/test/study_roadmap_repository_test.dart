import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/study_roadmap/data/serverpod_study_roadmap_repository.dart';

StudyRoadmapResponse _sampleEightSemesterDto() {
  StudyRoadmapCourse makeCourse({
    required int id,
    required String code,
    required String name,
    int? credits = 3,
    int? theoryPeriods = 30,
    int? practicePeriods = 30,
    int? displayOrder = 1,
    List<StudyRoadmapCourseReference> prerequisites = const [],
    List<StudyRoadmapCourseReference> priors = const [],
    List<StudyRoadmapCourseReference> equivalents = const [],
  }) => StudyRoadmapCourse(
    courseId: id,
    courseCode: code,
    courseName: name,
    credits: credits,
    theoryPeriods: theoryPeriods,
    practicePeriods: practicePeriods,
    displayOrder: displayOrder,
    prerequisiteCourses: prerequisites,
    priorCourses: priors,
    equivalentCourses: equivalents,
  );

  return StudyRoadmapResponse(
    program: StudyRoadmapProgram(
      curriculumId: 10,
      curriculumCode: 'CNTT',
      curriculumName: 'Kỹ sư Công nghệ Thông tin',
      majorCode: '7480201',
      majorName: 'Công nghệ thông tin',
      curriculumVersionId: 2023,
      curriculumVersionCode: 'K23-CNTT',
      effectiveYear: 2023,
      facultyName: 'Khoa Công nghệ Thông tin',
      totalCredits: 150,
      specializationName: 'Công nghệ phần mềm',
    ),
    semesters: [
      for (var sem = 1; sem <= 8; sem++)
        StudyRoadmapSemester(
          semesterNumber: sem,
          semesterCode: 'HK$sem',
          semesterTitle: 'Học kỳ $sem',
          requiredCourses: [
            makeCourse(
              id: sem * 100 + 1,
              code: 'CNTT${sem}01',
              name: 'Học phần bắt buộc HK$sem',
              credits: 3,
              theoryPeriods: 30,
              practicePeriods: sem == 1 ? 0 : 30,
              displayOrder: 1,
              prerequisites: sem == 5
                  ? [
                      StudyRoadmapCourseReference(
                        courseId: 301,
                        courseCode: 'PRTE230385',
                        courseName: 'Kỹ thuật lập trình',
                      ),
                    ]
                  : const [],
              priors: sem == 5
                  ? [
                      StudyRoadmapCourseReference(
                        courseId: 401,
                        courseCode: 'SOEN330679',
                        courseName: 'Công nghệ phần mềm',
                      ),
                    ]
                  : const [],
              equivalents: sem == 5
                  ? [
                      StudyRoadmapCourseReference(
                        courseId: 901,
                        courseCode: 'SOTE331079',
                        courseName: 'Kiểm thử phần mềm (CT cũ)',
                      ),
                    ]
                  : const [],
            ),
          ],
          electiveGroups: sem == 5
              ? [
                  StudyRoadmapElectiveGroup(
                    groupId: 5,
                    groupCode: 'Nhóm 05',
                    groupName: 'Tự chọn chuyên ngành Công nghệ phần mềm',
                    requiredCredits: 6,
                    minCourses: 2,
                    selectionNote: 'Chọn tối thiểu 2 học phần đủ 6 tín chỉ.',
                    displayOrder: 1,
                    courses: [
                      makeCourse(
                        id: 511,
                        code: 'SEEL430179',
                        name: 'Chuyên đề tự chọn 1',
                      ),
                    ],
                  ),
                ]
              : const [],
        ),
    ],
  );
}

Map<String, dynamic> _sampleContractV11Json() => {
  'program': {
    'curriculumId': 10,
    'curriculumCode': 'CNTT',
    'curriculumName': 'Kỹ sư Công nghệ Thông tin',
    'majorCode': '7480201',
    'majorName': 'Công nghệ thông tin',
    'curriculumVersionId': 2023,
    'curriculumVersionCode': 'K23-CNTT',
    'effectiveYear': 2023,
    'facultyName': 'Khoa Công nghệ Thông tin',
    'totalCredits': 150,
    'specializationName': 'Công nghệ phần mềm',
  },
  'semesters': [
    {
      'semesterNumber': 1,
      'semesterCode': 'HK1',
      'semesterTitle': 'Học kỳ 1',
      'requiredCourses': [
        {
          'courseId': 101,
          'courseCode': 'INIT130185',
          'courseName': 'Nhập môn ngành CNTT',
          'credits': 3,
          'theoryPeriods': 30,
          'practicePeriods': 30,
          'displayOrder': 1,
          'prerequisiteCourses': <Map<String, dynamic>>[],
          'priorCourses': <Map<String, dynamic>>[],
          'equivalentCourses': <Map<String, dynamic>>[],
        },
      ],
      'electiveGroups': <Map<String, dynamic>>[],
    },
    {
      'semesterNumber': 5,
      'semesterCode': 'HK5',
      'semesterTitle': 'Học kỳ 5',
      'requiredCourses': [
        {
          'courseId': 501,
          'courseCode': 'SOTE431079',
          'courseName': 'Kiểm thử phần mềm nâng cao',
          'credits': 3,
          'theoryPeriods': 45,
          'practicePeriods': 15,
          'displayOrder': 1,
          'prerequisiteCourses': [
            {
              'courseId': 301,
              'courseCode': 'PRTE230385',
              'courseName': 'Kỹ thuật lập trình',
            },
          ],
          'priorCourses': [
            {
              'courseId': 401,
              'courseCode': 'SOEN330679',
              'courseName': 'Công nghệ phần mềm',
            },
            {
              'courseId': 402,
              'courseCode': 'DBMS330284',
              'courseName': 'Hệ quản trị cơ sở dữ liệu',
            },
          ],
          'equivalentCourses': [
            {
              'courseId': 901,
              'courseCode': 'SOTE331079',
              'courseName': 'Kiểm thử phần mềm (CT cũ)',
            },
          ],
        },
      ],
      'electiveGroups': [
        {
          'groupId': 5,
          'groupCode': 'Nhóm 05',
          'groupName': 'Tự chọn chuyên ngành Công nghệ phần mềm',
          'requiredCredits': 6,
          'minCourses': 2,
          'selectionNote': 'Sinh viên chọn tối thiểu 2 học phần đủ 6 tín chỉ.',
          'displayOrder': 1,
          'courses': [
            for (var i = 1; i <= 17; i++)
              {
                'courseId': 600 + i,
                'courseCode': 'SEEL43${i.toString().padLeft(2, '0')}79',
                'courseName': 'Chuyên đề tự chọn CNPM $i',
                'credits': 3,
                'theoryPeriods': 30,
                'practicePeriods': 30,
                'displayOrder': i,
                'prerequisiteCourses': <Map<String, dynamic>>[],
                'priorCourses': <Map<String, dynamic>>[],
                'equivalentCourses': <Map<String, dynamic>>[],
              },
          ],
        },
      ],
    },
  ],
};

void main() {
  group('StudyRoadmapRepository & API Contract V1.1 1:1 mapping', () {
    test(
      'maps program, exact semester order, required courses, elective group credit quota (6 vs 51), LT/TH periods, and 3 independent relationship lists',
      () async {
        final repo = ServerpodStudyRoadmapRepository.fromContractJson(
          () async => _sampleContractV11Json(),
        );

        final roadmap = await repo.getMyStudyRoadmap();
        expect(roadmap, isNotNull);

        // 1. Program metadata 1:1
        final program = roadmap!.program;
        expect(program.curriculumId, 10);
        expect(program.curriculumCode, 'CNTT');
        expect(program.curriculumName, 'Kỹ sư Công nghệ Thông tin');
        expect(program.majorCode, '7480201');
        expect(program.majorName, 'Công nghệ thông tin');
        expect(program.curriculumVersionId, 2023);
        expect(program.curriculumVersionCode, 'K23-CNTT');
        expect(program.effectiveYear, 2023);
        expect(program.facultyName, 'Khoa Công nghệ Thông tin');
        expect(program.totalCredits, 150);
        expect(program.specializationName, 'Công nghệ phần mềm');

        // 2. Semesters keep exact Backend order (1, 5) without inventing 2..4
        expect(roadmap.semesters.map((s) => s.semesterNumber), [1, 5]);

        // 3 & 6. Required course with LT/TH periods distinct from credits
        final hk1Course = roadmap.semesters.first.requiredCourses.single;
        expect(hk1Course.courseCode, 'INIT130185');
        expect(hk1Course.credits, 3);
        expect(hk1Course.theoryPeriods, 30);
        expect(hk1Course.practicePeriods, 30);
        expect(hk1Course.prerequisiteCourses, isEmpty);
        expect(hk1Course.priorCourses, isEmpty);
        expect(hk1Course.equivalentCourses, isEmpty);

        // 7. Three relationship lists mapped 100% independently
        final hk5Required = roadmap.semesters[1].requiredCourses.single;
        expect(
          hk5Required.prerequisiteCourses.map((c) => c.displayLabel),
          ['PRTE230385 - Kỹ thuật lập trình'],
        );
        expect(
          hk5Required.priorCourses.map((c) => c.displayLabel),
          [
            'SOEN330679 - Công nghệ phần mềm',
            'DBMS330284 - Hệ quản trị cơ sở dữ liệu',
          ],
        );
        expect(
          hk5Required.equivalentCourses.map((c) => c.displayLabel),
          ['SOTE331079 - Kiểm thử phần mềm (CT cũ)'],
        );

        // 4 & 5. Elective group quota (6) vs listed catalog credits (51)
        final group = roadmap.semesters[1].electiveGroups.single;
        expect(group.groupId, 5);
        expect(group.groupCode, 'Nhóm 05');
        expect(group.groupName, 'Tự chọn chuyên ngành Công nghệ phần mềm');
        expect(group.requiredCredits, 6);
        expect(group.minCourses, 2);
        expect(group.listedCatalogCredits, 51);
        expect(
          group.selectionNote,
          'Sinh viên chọn tối thiểu 2 học phần đủ 6 tín chỉ.',
        );
        expect(roadmap.semesters[1].requiredCreditsSum, 3);
      },
    );

    test(
      'returns null when student is unassigned and preserves null optional fields without inventing totalCredits',
      () async {
        final unassignedRepo = ServerpodStudyRoadmapRepository.fromContractJson(
          () async => null,
        );
        expect(await unassignedRepo.getMyStudyRoadmap(), isNull);

        final sparseRepo = ServerpodStudyRoadmapRepository.fromContractJson(
          () async => {
            'program': {
              'curriculumCode': 'KTDL',
              'curriculumName': 'Kỹ thuật dữ liệu',
              'facultyName': null,
              'totalCredits': null,
              'specializationName': null,
            },
            'semesters': [
              {
                'semesterNumber': 2,
                'semesterTitle': 'Học kỳ 2',
                'requiredCourses': [
                  {
                    'courseId': 200,
                    'courseCode': 'DATA230184',
                    'courseName': 'Nhập môn Khoa học dữ liệu',
                    'credits': 3,
                    'theoryPeriods': null,
                    'practicePeriods': null,
                  },
                ],
                'electiveGroups': <Map<String, dynamic>>[],
              },
            ],
          },
        );

        final roadmap = await sparseRepo.getMyStudyRoadmap();
        expect(roadmap!.program.facultyName, isNull);
        expect(roadmap.program.totalCredits, isNull);
        expect(roadmap.program.specializationName, isNull);
        final course = roadmap.semesters.single.requiredCourses.single;
        expect(course.theoryPeriods, isNull);
        expect(course.practicePeriods, isNull);
      },
    );

    test(
      'ServerpodStudyRoadmapRepository.fromRpc maps 8-semester StudyRoadmapResponse DTO, 3 relationship lists, null optional fields, unassigned null, API error, and timeout',
      () async {
        // 1. RPC thành công với đủ 8 học kỳ DTO
        final repo = ServerpodStudyRoadmapRepository.fromRpc(
          () async => _sampleEightSemesterDto(),
        );
        final roadmap = await repo.getMyStudyRoadmap();
        expect(roadmap, isNotNull);
        expect(roadmap!.program.curriculumCode, 'CNTT');
        expect(roadmap.program.totalCredits, 150);
        expect(roadmap.semesters, hasLength(8));
        expect(
          roadmap.semesters.map((s) => s.semesterNumber).toList(),
          [1, 2, 3, 4, 5, 6, 7, 8],
        );

        final hk5Course = roadmap.semesters[4].requiredCourses.single;
        expect(hk5Course.courseCode, 'CNTT501');
        expect(
          hk5Course.prerequisiteCourses.map((c) => c.displayLabel),
          ['PRTE230385 - Kỹ thuật lập trình'],
        );
        expect(
          hk5Course.priorCourses.map((c) => c.displayLabel),
          ['SOEN330679 - Công nghệ phần mềm'],
        );
        expect(
          hk5Course.equivalentCourses.map((c) => c.displayLabel),
          ['SOTE331079 - Kiểm thử phần mềm (CT cũ)'],
        );
        expect(roadmap.semesters[4].electiveGroups.single.requiredCredits, 6);

        // 2. Sinh viên chưa có lộ trình -> null
        final unassignedRepo = ServerpodStudyRoadmapRepository.fromRpc(
          () async => null,
        );
        expect(await unassignedRepo.getMyStudyRoadmap(), isNull);

        // 3. Trường dữ liệu optional null/rỗng trong DTO
        final sparseDtoRepo = ServerpodStudyRoadmapRepository.fromRpc(
          () async => StudyRoadmapResponse(
            program: StudyRoadmapProgram(
              curriculumCode: 'KTDL',
              curriculumName: 'Kỹ thuật dữ liệu',
              facultyName: '',
              totalCredits: null,
              specializationName: null,
            ),
            semesters: [
              StudyRoadmapSemester(
                semesterNumber: 1,
                semesterCode: null,
                semesterTitle: '',
                requiredCourses: [
                  StudyRoadmapCourse(
                    courseId: 100,
                    courseCode: 'DATA1301',
                    courseName: 'Nhập môn KTDL',
                    credits: 3,
                    theoryPeriods: null,
                    practicePeriods: null,
                    prerequisiteCourses: const [],
                    priorCourses: const [],
                    equivalentCourses: const [],
                  ),
                ],
                electiveGroups: const [],
              ),
            ],
          ),
        );
        final sparse = await sparseDtoRepo.getMyStudyRoadmap();
        expect(sparse!.program.facultyName, isNull);
        expect(sparse.program.totalCredits, isNull);
        expect(sparse.semesters.single.semesterTitle, 'Học kỳ 1');
        expect(
          sparse.semesters.single.requiredCourses.single.theoryPeriods,
          isNull,
        );

        // 4. API lỗi -> ném nguyên ngoại lệ
        final errorRepo = ServerpodStudyRoadmapRepository.fromRpc(
          () async => throw AppException(
            code: 'INTERNAL_ERROR',
            message: 'Backend failure',
          ),
        );
        await expectLater(
          errorRepo.getMyStudyRoadmap(),
          throwsA(isA<AppException>()),
        );

        // 5. Timeout -> ném TimeoutException
        final timeoutRepo = ServerpodStudyRoadmapRepository.fromRpc(
          () => Completer<StudyRoadmapResponse?>().future,
          requestTimeout: const Duration(milliseconds: 20),
        );
        await expectLater(
          timeoutRepo.getMyStudyRoadmap(),
          throwsA(isA<TimeoutException>()),
        );
      },
    );

    test(
      'production Client constructor invokes real Serverpod RPC instead of StudyRoadmapRpcUnavailableException or mock data',
      () async {
        final client = Client('http://127.0.0.1:1/');
        final repo = ServerpodStudyRoadmapRepository(
          client,
          requestTimeout: const Duration(seconds: 2),
        );
        await expectLater(
          repo.getMyStudyRoadmap(),
          throwsA(isNot(isA<StudyRoadmapRpcUnavailableException>())),
        );
      },
    );
  });
}
