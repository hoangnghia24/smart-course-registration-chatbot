import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/serverpod_section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/domain/admin_course_section.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/data/serverpod_term_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/data/term_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_academic_term.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_term_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_courses_step_view.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_detail_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_section_plan_view.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';

class _FakeTermWithSuggestionRepo
    implements TermManagementRepository, TermOfferingSuggestionRepository {
  _FakeTermWithSuggestionRepo({
    required this.term,
    required this.suggestion,
    List<AdminTermCourse>? termCourses,
    List<AdminTermCourse>? catalog,
  }) : termCourses = List<AdminTermCourse>.from(termCourses ?? const []),
       catalog = List<AdminTermCourse>.from(catalog ?? const []);

  final AdminAcademicTerm term;
  final TermOfferingSuggestionDto suggestion;
  List<AdminTermCourse> termCourses;
  final List<AdminTermCourse> catalog;
  List<int>? lastSavedCourseIds;

  @override
  bool get supportsTermCoursePersistence => true;

  @override
  bool get supportsTermOfferingSuggestion => true;

  @override
  Future<List<AdminAcademicTerm>> getTerms() async => [term];

  @override
  Future<AdminAcademicTerm> getTermDetails(int termId) async => term;

  @override
  Future<AdminAcademicTerm> createTerm(AdminAcademicTerm t) async => t;

  @override
  Future<AdminAcademicTerm> updateTerm(AdminAcademicTerm t) async => t;

  @override
  Future<List<AdminTermCourse>> getTermCourses(int termId) async =>
      List<AdminTermCourse>.from(termCourses);

  @override
  Future<List<AdminTermCourse>> saveTermCourses(
    int termId,
    List<int> courseIds,
  ) async {
    lastSavedCourseIds = List<int>.from(courseIds);
    final byId = {
      for (final item in suggestion.items)
        item.courseId: AdminTermCourse(
          courseId: item.courseId,
          code: item.code,
          name: item.name,
          credits: item.credits,
          isActive: true,
          hasSections: item.existingSectionCount > 0,
          canOpenOnline: item.canOpenOnline,
        ),
      for (final c in [...catalog, ...termCourses]) c.courseId: c,
    };
    termCourses = [
      for (final id in courseIds)
        if (byId[id] != null) byId[id]!,
    ];
    return List<AdminTermCourse>.from(termCourses);
  }

  @override
  Future<List<AdminTermCourse>> searchTermCourseCatalog({
    String query = '',
    int page = 1,
    int pageSize = 20,
  }) async => catalog;

  @override
  Future<TermOfferingSuggestionDto> suggestTermOffering(int termId) async =>
      suggestion;
}

class _FakeSectionPlanningRepo extends SectionManagementRepository
    implements TermSectionPlanningRepository {
  _FakeSectionPlanningRepo({
    required this.previewResult,
    this.lecturers = const [],
  });

  TermSectionPlanResult previewResult;
  final List<AdminSectionLecturerOption> lecturers;
  Completer<TermSectionPlanResult>? pendingPreview;
  final List<TermSectionPlanInput> previewInputs = [];

  @override
  bool get supportsLecturerCatalog => true;

  @override
  bool get supportsTermSectionPlanning => true;

  @override
  Future<TermSectionPlanResult> previewTermSections(
    TermSectionPlanInput input,
  ) async {
    previewInputs.add(input);
    if (pendingPreview != null) return pendingPreview!.future;
    return previewResult;
  }

  @override
  Future<List<AdminSectionLecturerOption>> getEligibleLecturers({
    required int courseId,
    required int termId,
  }) async => lecturers;

  @override
  Future<AdminSectionPage> getSections({
    int? termId,
    int? teachingPhase,
    int? courseId,
    int? lecturerId,
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async => AdminSectionPage(
    items: const [],
    total: 0,
    page: page,
    pageSize: pageSize,
  );

  @override
  Future<AdminCourseSection> getSectionDetails(int sectionId) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> createSection(AdminCourseSection section) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> updateSection(AdminCourseSection section) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> openSection(int sectionId) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> closeSection(int sectionId) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> cancelSection(int sectionId) =>
      throw UnimplementedError();

  @override
  Future<List<AdminSectionTermOption>> getTerms() async => const [];

  @override
  Future<List<AdminSectionCourseOption>> getTermCourses(int termId) async =>
      const [];

  @override
  Future<List<AdminSectionCourseOption>> getCoursesPage({
    int page = 1,
    int pageSize = 50,
  }) async => const [];

  @override
  Future<List<AdminSectionCourseOption>> searchCourses({
    required String query,
    int page = 1,
    int pageSize = 50,
  }) async => const [];
}

AdminAcademicTerm _sampleTerm() => AdminAcademicTerm(
  id: 10,
  academicYear: '2026-2027',
  termName: 'Học kỳ 1',
  status: 'PLANNED',
  maxCreditsPerTerm: 28,
  startAt: DateTime.utc(2026, 8, 17),
  endAt: DateTime.utc(2027, 1, 15),
  phase1StartAt: DateTime.utc(2026, 8, 17),
  phase1EndAt: DateTime.utc(2026, 10, 25),
  phase2StartAt: DateTime.utc(2026, 10, 26),
  phase2EndAt: DateTime.utc(2027, 1, 15),
  round1SeniorStartAt: DateTime.utc(2026, 8, 11),
  round1JuniorStartAt: DateTime.utc(2026, 8, 12),
  round1EndAt: DateTime.utc(2026, 8, 15),
  round2SeniorStartAt: DateTime.utc(2026, 8, 18),
  round2JuniorStartAt: DateTime.utc(2026, 8, 19),
  round2EndAt: DateTime.utc(2026, 8, 22),
);

TermOfferingSuggestionDto _sampleSuggestion() => TermOfferingSuggestionDto(
  termId: 10,
  unresolvedCohorts: [
    TermOfferingCohortDto(
      curriculumVersionId: 99,
      programCode: 'KTDL',
      admissionYear: 2020,
      plannedSemester: null,
      teachingPhase: null,
      expectedStudents: 12,
    ),
  ],
  items: [
    // Môn xuất hiện ở 2 khóa + bị lệch đợt + chỉ học trực tiếp
    TermOfferingItemDto(
      courseId: 101,
      code: 'OOPR230279',
      name: 'Lập trình hướng đối tượng',
      credits: 3,
      teachingPhase: 1,
      phaseConflict: true,
      phaseOptions: [
        TermOfferingPhaseDto(
          teachingPhase: 1,
          expectedStudents: 80,
          cohorts: [
            TermOfferingCohortDto(
              curriculumVersionId: 1,
              programCode: 'CNTT',
              admissionYear: 2025,
              plannedSemester: 3,
              teachingPhase: 1,
              expectedStudents: 80,
            ),
          ],
        ),
        TermOfferingPhaseDto(
          teachingPhase: 2,
          expectedStudents: 40,
          cohorts: [
            TermOfferingCohortDto(
              curriculumVersionId: 2,
              programCode: 'KTDL',
              admissionYear: 2025,
              plannedSemester: 3,
              teachingPhase: 2,
              expectedStudents: 40,
            ),
          ],
        ),
        TermOfferingPhaseDto(
          teachingPhase: null,
          expectedStudents: 10,
          cohorts: [
            TermOfferingCohortDto(
              curriculumVersionId: 3,
              programCode: 'ATTT',
              admissionYear: 2025,
              plannedSemester: 3,
              teachingPhase: null,
              expectedStudents: 10,
            ),
          ],
        ),
      ],
      expectedStudents: 130,
      cohorts: [
        TermOfferingCohortDto(
          curriculumVersionId: 1,
          programCode: 'CNTT',
          admissionYear: 2025,
          plannedSemester: 3,
          teachingPhase: 1,
          expectedStudents: 80,
        ),
        TermOfferingCohortDto(
          curriculumVersionId: 2,
          programCode: 'KTDL',
          admissionYear: 2025,
          plannedSemester: 3,
          teachingPhase: 2,
          expectedStudents: 40,
        ),
      ],
      alreadyOffered: true,
      existingSectionCount: 1,
      existingSectionCountPhase1: 1,
      existingSectionCountPhase2: 0,
      suggestedSessionPeriods: 5,
      canOpenOnline: false,
    ),
    // Môn cho phép trực tuyến, chưa có lớp
    TermOfferingItemDto(
      courseId: 102,
      code: 'MATH101',
      name: 'Toán rời rạc',
      credits: 3,
      teachingPhase: 1,
      phaseConflict: false,
      phaseOptions: [
        TermOfferingPhaseDto(
          teachingPhase: 1,
          expectedStudents: 70,
          cohorts: [
            TermOfferingCohortDto(
              curriculumVersionId: 1,
              programCode: 'CNTT',
              admissionYear: 2025,
              plannedSemester: 3,
              teachingPhase: 1,
              expectedStudents: 70,
            ),
          ],
        ),
      ],
      expectedStudents: 70,
      cohorts: [
        TermOfferingCohortDto(
          curriculumVersionId: 1,
          programCode: 'CNTT',
          admissionYear: 2025,
          plannedSemester: 3,
          teachingPhase: 1,
          expectedStudents: 70,
        ),
      ],
      alreadyOffered: false,
      existingSectionCount: 0,
      existingSectionCountPhase1: 0,
      existingSectionCountPhase2: 0,
      suggestedSessionPeriods: 3,
      canOpenOnline: true,
    ),
  ],
);

TermSectionPlanResult _samplePlanResult() => TermSectionPlanResult(
  committed: false,
  createdSectionIds: const [],
  skippedPlanKeys: const ['101-1-2'],
  sections: [
    PlannedSectionDto(
      planKey: '101-1-1',
      sectionCode: 'OOPR230279-02',
      courseId: 101,
      courseCode: 'OOPR230279',
      courseName: 'Lập trình hướng đối tượng',
      teachingPhase: 1,
      sessionPeriods: 5,
      capacity: 45,
      reservedSeats: 5,
      minimumEnrollment: 10,
      deliveryMode: 'ONSITE',
      lecturerId: 7,
      lecturerCode: 'GV001',
      lecturerName: 'Nguyễn Văn A',
      lecturerSource: 'AUTO',
      weeklyPeriods: 5,
      timetable: [
        TimetableSlotDto(
          dayOfWeek: 1,
          startPeriod: 1,
          endPeriod: 5,
          room: 'A3-305',
        ),
      ],
    ),
    PlannedSectionDto(
      planKey: '101-1-2',
      sectionCode: 'OOPR230279-03',
      courseId: 101,
      courseCode: 'OOPR230279',
      courseName: 'Lập trình hướng đối tượng',
      teachingPhase: 1,
      sessionPeriods: 5,
      capacity: 45,
      reservedSeats: 5,
      minimumEnrollment: 10,
      deliveryMode: 'ONSITE',
      lecturerId: null,
      lecturerSource: 'NONE',
      weeklyPeriods: 5,
      timetable: const [],
      scheduleReasonCode: 'NO_FREE_LECTURER',
    ),
    PlannedSectionDto(
      planKey: '102-1-1',
      sectionCode: 'MATH101-01',
      courseId: 102,
      courseCode: 'MATH101',
      courseName: 'Toán rời rạc',
      teachingPhase: 1,
      sessionPeriods: 3,
      capacity: 45,
      reservedSeats: 5,
      minimumEnrollment: 10,
      deliveryMode: 'ONSITE',
      lecturerId: 8,
      lecturerCode: 'GV002',
      lecturerName: 'Trần Thị B',
      lecturerSource: 'MANUAL',
      weeklyPeriods: 3,
      timetable: [
        TimetableSlotDto(
          dayOfWeek: 2,
          startPeriod: 1,
          endPeriod: 3,
          room: '',
        ),
      ],
      scheduleReasonCode: 'NO_FREE_ROOM',
    ),
  ],
  incompleteSections: [
    IncompleteSectionDto(
      planKey: '101-1-2',
      sectionCode: 'OOPR230279-03',
      courseId: 101,
      missingSchedule: true,
      missingLecturer: true,
      reasonCodes: const ['NO_FREE_LECTURER'],
      message: 'Mọi giảng viên bộ môn đều bận.',
    ),
  ],
  lecturerWorkloads: [
    LecturerWorkloadDto(
      lecturerId: 7,
      lecturerCode: 'GV001',
      fullName: 'Nguyễn Văn A',
      departmentCode: 'CNPM',
      phase1: LecturerPhaseLoadDto(
        existingPeriods: 6,
        plannedPeriods: 5,
        totalPeriods: 11,
        estimatedPeriods: 0,
        sectionCount: 3,
      ),
      phase2: LecturerPhaseLoadDto(
        existingPeriods: 0,
        plannedPeriods: 0,
        totalPeriods: 0,
        estimatedPeriods: 0,
        sectionCount: 0,
      ),
    ),
  ],
  issues: [
    TermPlanIssueDto(
      severity: 'BLOCKING',
      code: 'ROOM_CONFLICT',
      message: 'Phòng A3-305 bị trùng lịch.',
    ),
    TermPlanIssueDto(
      severity: 'WARNING',
      code: 'SECTION_SKIPPED',
      message: '1 lớp sẽ không được tạo vì thiếu giảng viên.',
    ),
  ],
);

Widget _wrapAdmin(Widget child) {
  const user = F01User(
    accountId: 1,
    role: F01Role.admin,
    status: 'ACTIVE',
    name: 'Admin Test',
  );
  return F01AuthScope(
    currentRole: F01Role.admin,
    authenticatedUser: user,
    isServerMode: true,
    child: MaterialApp(home: child),
  );
}

void main() {
  group('Pure rules & Repository RPC mapping (Phase 3 Part 1)', () {
    test('computeR9SectionCount đúng công thức R9 và không chia cho 0', () {
      // ceil(95 / (45 - 5)) = ceil(95 / 40) = 3; existing=1 -> add 2
      expect(
        computeR9SectionCount(
          expectedStudents: 95,
          capacity: 45,
          reservedSeats: 5,
          existingSections: 1,
        ),
        2,
      );
      // 0 sinh viên -> 0 lớp
      expect(
        computeR9SectionCount(
          expectedStudents: 0,
          capacity: 45,
          reservedSeats: 5,
          existingSections: 0,
        ),
        0,
      );
      // Đã đủ lớp -> không âm
      expect(
        computeR9SectionCount(
          expectedStudents: 30,
          capacity: 45,
          reservedSeats: 5,
          existingSections: 3,
        ),
        0,
      );
      // capacity == null hoặc capacity <= reservedSeats -> null (không chia cho 0)
      expect(
        computeR9SectionCount(
          expectedStudents: 50,
          capacity: null,
          reservedSeats: 0,
          existingSections: 0,
        ),
        isNull,
      );
      expect(
        computeR9SectionCount(
          expectedStudents: 50,
          capacity: 10,
          reservedSeats: 10,
          existingSections: 0,
        ),
        isNull,
      );
      expect(
        computeR9SectionCount(
          expectedStudents: 50,
          capacity: 10,
          reservedSeats: 15,
          existingSections: 0,
        ),
        isNull,
      );
    });

    test(
      'splitExpectedStudentsByPhase gộp khóa không ghi đợt vào đợt đề xuất',
      () {
        final item = _sampleSuggestion().items.first; // teachingPhase = 1
        final split = splitExpectedStudentsByPhase(item);
        // 80 (đợt 1) + 10 (không ghi đợt -> gộp vào đợt 1) = 90; đợt 2 = 40
        expect(split.phase1, 90);
        expect(split.phase2, 40);
      },
    );

    test(
      'ServerpodTermManagementRepository & ServerpodSectionManagementRepository map suggestTermOffering, previewTermSections và weeklyPeriodsPhase1/2',
      () async {
        int? capturedTermId;
        TermSectionPlanInput? capturedPlanInput;

        final termRepo = ServerpodTermManagementRepository.fromRpc(
          getTerms: () async => const [],
          getTermDetails: (_) => throw UnimplementedError(),
          createTerm: (_) => throw UnimplementedError(),
          updateTerm: (_) => throw UnimplementedError(),
          suggestTermOffering: (termId) async {
            capturedTermId = termId;
            return _sampleSuggestion();
          },
        );
        expect(termRepo.supportsTermOfferingSuggestion, isTrue);
        final sug = await termRepo.suggestTermOffering(10);
        expect(capturedTermId, 10);
        expect(sug.items, hasLength(2));
        expect(() => termRepo.suggestTermOffering(0), throwsArgumentError);

        final sectionRepo = ServerpodSectionManagementRepository.fromRpc(
          getSections:
              ({
                int? termId,
                int? teachingPhase,
                int? courseId,
                int? lecturerId,
                String? status,
                required int page,
                required int pageSize,
              }) => throw UnimplementedError(),
          getSectionDetails: (_) => throw UnimplementedError(),
          createSection: (_) => throw UnimplementedError(),
          updateSection: (_) => throw UnimplementedError(),
          openSection: (_) => throw UnimplementedError(),
          closeSection: (_) => throw UnimplementedError(),
          cancelSection: (_) => throw UnimplementedError(),
          getTerms: () async => const [],
          getCoursesPage: (_, _) async => const [],
          searchCourses: (_, _, _) async => const [],
          getEligibleLecturers: (_, _) async => [
            EligibleLecturerDto(
              lecturerId: 7,
              lecturerCode: 'GV001',
              fullName: 'Nguyễn Văn A',
              departmentCode: 'CNPM',
              departmentName: 'Công nghệ phần mềm',
              matchesCourseDepartment: true,
              sectionCountInTerm: 2,
              weeklyPeriodsPhase1: 9,
              weeklyPeriodsPhase2: 3,
            ),
          ],
          previewTermSections: (input) async {
            capturedPlanInput = input;
            return _samplePlanResult();
          },
        );

        expect(sectionRepo.supportsTermSectionPlanning, isTrue);
        final lecturers = await sectionRepo.getEligibleLecturers(
          courseId: 101,
          termId: 10,
        );
        expect(lecturers.single.weeklyPeriodsPhase1, 9);
        expect(lecturers.single.weeklyPeriodsPhase2, 3);

        final planInput = TermSectionPlanInput(
          termId: 10,
          autoSchedule: true,
          items: [
            TermSectionPlanItem(
              courseId: 101,
              sectionCount: 2,
              teachingPhase: 1,
              phaseConfirmed: true,
              sessionPeriods: 5,
              capacity: 45,
              reservedSeats: 5,
              minimumEnrollment: 10,
              onlineSectionCount: 0,
              lecturerIds: const [],
            ),
          ],
        );
        final preview = await sectionRepo.previewTermSections(planInput);
        expect(capturedPlanInput?.termId, 10);
        expect(preview.sections, hasLength(3));
      },
    );
  });

  group('Step 2 — Offering Suggestions UI', () {
    testWidgets(
      'nhóm theo ngành-khóa-HK, đồng bộ checkbox môn trùng nhóm, không cho bỏ chọn môn đã có lớp, Chọn tất cả, cảnh báo unresolvedCohorts và chi tiết Lệch đợt',
      (tester) async {
        final termRepo = _FakeTermWithSuggestionRepo(
          term: _sampleTerm(),
          suggestion: _sampleSuggestion(),
          termCourses: const [
            AdminTermCourse(
              courseId: 101,
              code: 'OOPR230279',
              name: 'Lập trình hướng đối tượng',
              credits: 3,
              hasSections: true,
              canOpenOnline: false,
            ),
          ],
        );

        await tester.pumpWidget(
          _wrapAdmin(
            Scaffold(
              body: TermCoursesStepView(
                repository: termRepo,
                termId: 10,
                onCoursesUpdated: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Cảnh báo unresolvedCohorts
        expect(
          find.byKey(const ValueKey('f10-step2-unresolved-cohorts')),
          findsOneWidget,
        );
        expect(find.textContaining('KTDL – Khóa 2020'), findsOneWidget);

        // Hai nhóm CNTT và KTDL đều hiển thị môn OOPR230279 với trạng thái đang chọn
        expect(find.text('CNTT – K2025 – Học kỳ 3'), findsOneWidget);
        expect(find.text('KTDL – K2025 – Học kỳ 3'), findsOneWidget);

        // Bấm vào môn đã có lớp -> không bị bỏ chọn và hiện cảnh báo
        await tester.tap(
          find.byKey(
            const ValueKey('f10-step2-suggested-row-CNTT|2025|3-101'),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Không thể bỏ chọn môn OOPR230279'),
          findsOneWidget,
        );

        // Mở chi tiết Lệch đợt
        await tester.tap(
          find.byKey(
            const ValueKey('f10-step2-phase-conflict-CNTT|2025|3-101'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Chi tiết lệch đợt · OOPR230279'), findsOneWidget);
        expect(find.textContaining('Đợt 1 · 80 SV dự kiến'), findsOneWidget);
        expect(find.textContaining('Đợt 2 · 40 SV dự kiến'), findsOneWidget);
        await tester.tap(find.text('Đóng'));
        await tester.pumpAndSettle();

        // Chọn tất cả môn gợi ý -> chọn thêm MATH101, không trùng courseId
        await tester.tap(
          find.byKey(const ValueKey('f10-step2-select-all-suggested')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('f10-step2-save')));
        await tester.pumpAndSettle();

        expect(termRepo.lastSavedCourseIds?.toSet(), {101, 102});
        expect(termRepo.lastSavedCourseIds?.length, 2);
      },
    );
  });

  group('Step 3 — Section Plan Table & Preview UI', () {
    testWidgets(
      'khóa xem trước khi chưa xử lý lệch đợt, tách hai đợt tính đúng R9, khóa lớp trực tuyến khi canOpenOnline=false, chọn GV hiển thị weeklyPeriodsPhase1/2, xem trước & vô hiệu hóa preview cũ',
      (tester) async {
        tester.view.physicalSize = const Size(900, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        final sectionRepo = _FakeSectionPlanningRepo(
          previewResult: _samplePlanResult(),
          lecturers: const [
            AdminSectionLecturerOption(
              id: 7,
              code: 'GV001',
              name: 'Nguyễn Văn A',
              departmentCode: 'CNPM',
              weeklyPeriodsPhase1: 6,
              weeklyPeriodsPhase2: 3,
            ),
          ],
        );
        const courses = [
          AdminTermCourse(
            courseId: 101,
            code: 'OOPR230279',
            name: 'Lập trình hướng đối tượng',
            credits: 3,
            hasSections: true,
            canOpenOnline: false,
          ),
          AdminTermCourse(
            courseId: 102,
            code: 'MATH101',
            name: 'Toán rời rạc',
            credits: 3,
            hasSections: false,
            canOpenOnline: true,
          ),
        ];

        await tester.pumpWidget(
          _wrapAdmin(
            Scaffold(
              body: TermSectionPlanView(
                termId: 10,
                termCourses: courses,
                sectionRepository: sectionRepo,
                planningRepository: sectionRepo,
                suggestion: _sampleSuggestion(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Chưa xử lý lệch đợt -> nút Xem trước bị khóa
        expect(
          find.byKey(const ValueKey('f10-step3-plan-conflict-banner')),
          findsOneWidget,
        );
        final previewBtnFinder = find.byKey(
          const ValueKey('f10-step3-plan-preview-btn'),
        );
        await tester.scrollUntilVisible(
          previewBtnFinder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          tester.widget<FilledButton>(previewBtnFinder).onPressed,
          isNull,
        );

        // Kiểm tra môn canOpenOnline=false khóa ô lớp trực tuyến ở 0
        final online101 = find.byKey(
          const ValueKey('f10-step3-online-101-single'),
        );
        await tester.scrollUntilVisible(
          online101,
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.widget<TextField>(online101).enabled, isFalse);

        // Tách hai đợt cho môn 101
        final splitBtn = find.byKey(
          const ValueKey('f10-step3-split-101-single'),
        );
        await tester.ensureVisible(splitBtn);
        await tester.tap(splitBtn);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f10-step3-plan-row-101-phase1')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('f10-step3-plan-row-101-phase2')),
          findsOneWidget,
        );

        // Áp dụng chung capacity=45, reserved=5 cho tất cả -> tự tính R9
        final bulkCap = find.byKey(const ValueKey('f10-step3-bulk-capacity'));
        await tester.scrollUntilVisible(
          bulkCap,
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.enterText(bulkCap, '45');
        await tester.enterText(
          find.byKey(const ValueKey('f10-step3-bulk-reserved')),
          '5',
        );
        await tester.tap(
          find.byKey(const ValueKey('f10-step3-plan-apply-all')),
        );
        await tester.pumpAndSettle();

        // Kiểm tra R9 sau tách hai đợt:
        // phase1: expected=90, cap=45, res=5 -> ceil(90/40)=3, existingPhase1=1 -> thêm 2
        // phase2: expected=40, cap=45, res=5 -> ceil(40/40)=1, existingPhase2=0 -> thêm 1
        final addPhase1 = tester.widget<TextField>(
          find.byKey(const ValueKey('f10-step3-add-101-phase1')),
        );
        final addPhase2 = tester.widget<TextField>(
          find.byKey(const ValueKey('f10-step3-add-101-phase2')),
        );
        expect(addPhase1.controller?.text, '2');
        expect(addPhase2.controller?.text, '1');

        // Mở chọn giảng viên cho 101-phase1 -> hiển thị weeklyPeriodsPhase1/2
        final pickLectBtn = find.byKey(
          const ValueKey('f10-step3-pick-lect-101-phase1'),
        );
        await tester.scrollUntilVisible(
          pickLectBtn,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(pickLectBtn);
        await tester.tap(pickLectBtn);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Đ1: 6 tiết/tuần · Đ2: 3 tiết/tuần'),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('f10-step3-lect-7')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('f10-step3-lect-apply')));
        await tester.pumpAndSettle();

        // Xem trước kế hoạch
        await tester.scrollUntilVisible(
          previewBtnFinder,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(previewBtnFinder);
        await tester.tap(previewBtnFinder);
        await tester.pumpAndSettle();

        expect(sectionRepo.previewInputs, hasLength(1));
        expect(sectionRepo.previewInputs.single.autoSchedule, isTrue);
        expect(
          find.byKey(const ValueKey('f10-step3-preview-blocking-issues')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('f10-step3-preview-warning-issues')),
          findsOneWidget,
        );
        expect(find.text('Sẽ không tạo'), findsAtLeastNWidgets(1));
        expect(find.text('Hết phòng – chưa mở được'), findsOneWidget);

        // Cuộn xuống kiểm tra khối lượng giảng viên
        final workloadsFinder = find.byKey(
          const ValueKey('f10-step3-preview-workloads'),
        );
        await tester.scrollUntilVisible(
          workloadsFinder,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(workloadsFinder, findsOneWidget);

        // Thay đổi công tắc Tự xếp TKB -> vô hiệu hóa kết quả preview cũ
        final autoSwitch = find.byKey(
          const ValueKey('f10-step3-plan-auto-schedule'),
        );
        await tester.scrollUntilVisible(
          autoSwitch,
          -300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(autoSwitch);
        await tester.tap(autoSwitch);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f10-step3-preview-blocking-issues')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'mobile responsive 320x640 không overflow ở Bước 2 gợi ý và Bước 3 kế hoạch',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final termRepo = _FakeTermWithSuggestionRepo(
          term: _sampleTerm(),
          suggestion: _sampleSuggestion(),
          termCourses: const [
            AdminTermCourse(
              courseId: 101,
              code: 'OOPR230279',
              name: 'Lập trình hướng đối tượng',
              credits: 3,
              hasSections: true,
              canOpenOnline: false,
            ),
          ],
        );
        final sectionRepo = _FakeSectionPlanningRepo(
          previewResult: _samplePlanResult(),
        );

        await tester.pumpWidget(
          _wrapAdmin(
            TermDetailScreen(
              repository: termRepo,
              termId: 10,
              sectionRepository: sectionRepo,
              initialStep: 1,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final step3Tab = find.byKey(const ValueKey('f10-step-tab-2'));
        await tester.ensureVisible(step3Tab);
        await tester.tap(step3Tab);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('f10-step3-mode-plan')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
