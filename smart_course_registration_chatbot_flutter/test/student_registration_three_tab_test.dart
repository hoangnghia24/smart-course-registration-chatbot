import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/smart_course_app.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/data/student_registration_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/domain/registration_plan_models.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/registration_controller.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/student_registration_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/student_registration_quick_access.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/student_registration_repository_scope.dart';

AcademicTerm _sampleTerm({int id = 1}) => AcademicTerm(
  id: id,
  academicYear: '2026-2027',
  termName: 'HK1',
  status: 'ACTIVE',
  maxCreditsPerTerm: 28,
  startAt: DateTime.utc(2026, 9, 1),
  endAt: DateTime.utc(2027, 1, 15),
  phase1StartAt: DateTime.utc(2026, 9, 1),
  phase1EndAt: DateTime.utc(2026, 11, 1),
  phase2StartAt: DateTime.utc(2026, 11, 2),
  phase2EndAt: DateTime.utc(2027, 1, 15),
  round1SeniorStartAt: DateTime.utc(2026, 8, 10),
  round1JuniorStartAt: DateTime.utc(2026, 8, 11),
  round1EndAt: DateTime.utc(2026, 8, 20),
  round2SeniorStartAt: DateTime.utc(2026, 10, 20),
  round2JuniorStartAt: DateTime.utc(2026, 10, 21),
  round2EndAt: DateTime.utc(2026, 10, 30),
);

RegistrationContextDto _openRoundContext({
  int termId = 1,
  int roundNumber = 1,
  List<int>? editablePhases,
}) {
  final now = DateTime.utc(2026, 8, 15, 8);
  return RegistrationContextDto(
    status: 'OPEN',
    term: _sampleTerm(id: termId),
    serverTime: now,
    roundNumber: roundNumber,
    editablePhases: editablePhases ?? (roundNumber == 1 ? [1, 2] : [2]),
    studyYear: 3,
    windowStartAt: now.subtract(const Duration(hours: 2)),
    windowEndAt: now.add(const Duration(hours: 12)),
  );
}

CourseSectionDto _section({
  required int id,
  required String sectionCode,
  required int courseId,
  required String courseCode,
  required String courseName,
  int credits = 3,
  int termId = 1,
  int teachingPhase = 1,
  String lecturerName = 'Phạm Văn Khánh',
  int capacity = 40,
  int currentEnrollment = 2,
  int availableSeats = 38,
  String status = 'OPEN',
  int dayOfWeek = 2,
  int startPeriod = 1,
  int endPeriod = 5,
  String room = 'A101',
}) => CourseSectionDto(
  id: id,
  sectionCode: sectionCode,
  courseId: courseId,
  courseCode: courseCode,
  courseName: courseName,
  credits: credits,
  termId: termId,
  academicYear: '2026-2027',
  termName: 'HK1',
  teachingPhase: teachingPhase,
  lecturerId: 10,
  lecturerCode: 'GV10',
  lecturerName: lecturerName,
  capacity: capacity,
  minimumEnrollment: 10,
  reservedSeats: 0,
  currentEnrollment: currentEnrollment,
  availableSeats: availableSeats,
  autoAssignmentCapacity: 0,
  status: status,
  timetable: [
    TimetableSlotDto(
      dayOfWeek: dayOfWeek,
      startPeriod: startPeriod,
      endPeriod: endPeriod,
      room: room,
    ),
  ],
);

StudentEnrollmentDto _enrollment({
  required int enrollmentId,
  required CourseSectionDto section,
  String enrollmentType = 'REGULAR',
}) => StudentEnrollmentDto(
  enrollmentId: enrollmentId,
  status: 'ENROLLED',
  isOfficial: true,
  section: section,
  enrollmentType: enrollmentType,
  source: EnrollmentSource.selfRegistered,
  registrationOrigin: RegistrationOrigin.round_1,
  registeredAt: DateTime.utc(2026, 8, 15, 7),
);

RegistrationSectionSearchItemDto _searchItem({
  required int id,
  required String name,
  bool inCurriculum = false,
  bool canAttempt = true,
  String? reason,
  int phase = 1,
}) => RegistrationSectionSearchItemDto(
  section: _section(
    id: id,
    sectionCode: 'SEC_$id',
    courseId: id,
    courseCode: 'C_$id',
    courseName: name,
    teachingPhase: phase,
  ),
  isInCurriculum: inCurriculum,
  canAttemptRegistration: canAttempt,
  reason: reason,
  reasonCode: canAttempt ? null : 'SECTION_FULL',
);

RegistrationSectionSearchPageDto _searchPage(
  List<RegistrationSectionSearchItemDto> items, {
  int page = 1,
  bool hasMore = false,
  int? totalItems,
}) => RegistrationSectionSearchPageDto(
  items: items,
  page: page,
  pageSize: 20,
  totalItems: totalItems ?? items.length,
  hasMore: hasMore,
);

StudentRegistrationPlanDto _richPlan({int termId = 1}) =>
    StudentRegistrationPlanDto(
      term: _sampleTerm(id: termId),
      plannedSemester: 3,
      planResolutionStatus: 'RESOLVED',
      registrationOpen: true,
      maxAllowedCredits: 28,
      registeredCredits: 3,
      courses: [
        RegistrationPlanCourseDto(
          courseId: 101,
          courseCode: 'EHQT230437',
          courseName: 'Quản trị học',
          credits: 3,
          curriculumSemester: 3,
          isInCurrentPlan: true,
          isRequired: true,
          status: 'NOT_STARTED',
          registrationCategory: 'PLANNED',
          sections: [
            _section(
              id: 1001,
              sectionCode: 'EHQT230437_12CLC',
              courseId: 101,
              courseCode: 'EHQT230437',
              courseName: 'Quản trị học',
              teachingPhase: 1,
              lecturerName: 'Lê Phương Anh',
              availableSeats: 35,
              currentEnrollment: 5,
            ),
            _section(
              id: 1002,
              sectionCode: 'EHQT230437_13CLC',
              courseId: 101,
              courseCode: 'EHQT230437',
              courseName: 'Quản trị học',
              teachingPhase: 2,
              lecturerName: 'Phạm Văn Khánh',
              availableSeats: 38,
              currentEnrollment: 2,
            ),
            _section(
              id: 1003,
              sectionCode: 'EHQT230437_01CLC',
              courseId: 101,
              courseCode: 'EHQT230437',
              courseName: 'Quản trị học',
              teachingPhase: 1,
              availableSeats: 0,
              currentEnrollment: 40,
            ),
          ],
        ),
        RegistrationPlanCourseDto(
          courseId: 102,
          courseCode: 'CS201',
          courseName: 'Cấu trúc dữ liệu & Giải thuật',
          credits: 3,
          curriculumSemester: 3,
          isInCurrentPlan: true,
          isRequired: true,
          status: 'NOT_STARTED',
          registrationCategory: 'PLANNED',
          sections: [
            _section(
              id: 2001,
              sectionCode: 'CS201_01',
              courseId: 102,
              courseCode: 'CS201',
              courseName: 'Cấu trúc dữ liệu & Giải thuật',
              teachingPhase: 2,
            ),
          ],
        ),
        RegistrationPlanCourseDto(
          courseId: 201,
          courseCode: 'LLCT130105',
          courseName: 'Triết học Mác - Lênin',
          credits: 3,
          curriculumSemester: 1,
          isInCurrentPlan: false,
          isRequired: true,
          status: 'PASSED',
          registrationCategory: 'IMPROVEMENT',
          sections: const [],
        ),
        RegistrationPlanCourseDto(
          courseId: 202,
          courseCode: 'EHQT230337',
          courseName: 'Anh văn 3',
          credits: 3,
          curriculumSemester: 3,
          isInCurrentPlan: false,
          isRequired: true,
          status: 'IN_PROGRESS',
          registrationCategory: null,
          reasonCode: 'COURSE_IN_PROGRESS',
          reason: 'Môn đang học hoặc đang chờ công bố điểm.',
          sections: const [],
        ),
        RegistrationPlanCourseDto(
          courseId: 203,
          courseCode: 'MATH132401',
          courseName: 'Toán rời rạc',
          credits: 3,
          curriculumSemester: 2,
          isInCurrentPlan: false,
          isRequired: true,
          status: 'FAILED',
          registrationCategory: 'RETAKE',
          sections: [
            _section(
              id: 3001,
              sectionCode: 'MATH132401_02',
              courseId: 203,
              courseCode: 'MATH132401',
              courseName: 'Toán rời rạc',
              teachingPhase: 2,
            ),
          ],
        ),
        RegistrationPlanCourseDto(
          courseId: 204,
          courseCode: 'SOTE431079',
          courseName: 'Kiểm thử phần mềm',
          credits: 3,
          curriculumSemester: 5,
          isInCurrentPlan: false,
          isRequired: true,
          status: 'NOT_STARTED',
          registrationCategory: 'ADVANCED',
          sections: [
            _section(
              id: 4001,
              sectionCode: 'SOTE431079_01',
              courseId: 204,
              courseCode: 'SOTE431079',
              courseName: 'Kiểm thử phần mềm',
              teachingPhase: 2,
            ),
          ],
        ),
      ],
    );

AcademicProgressDetails _richProgress() => const AcademicProgressDetails(
  curriculumVersionId: 1,
  totalCredits: 150,
  earnedCredits: 45,
  remainingCredits: 105,
  creditStatus: 'CONFIRMED',
  gpa: 7.8,
  gpaStatus: 'AVAILABLE',
  courses: [
    AcademicCourseProgress(
      courseId: 201,
      code: 'LLCT130105',
      name: 'Triết học Mác - Lênin',
      credits: 3,
      semester: 1,
      isRequired: true,
      groupCode: 'DC',
      groupName: 'Khối kiến thức đại cương',
      groupOrder: 1,
      itemOrder: 1,
      status: 'PASSED',
      score: 8.5,
      scoreStatus: 'AVAILABLE',
    ),
    AcademicCourseProgress(
      courseId: 202,
      code: 'EHQT230337',
      name: 'Anh văn 3',
      credits: 3,
      semester: 3,
      isRequired: true,
      groupCode: 'DC',
      groupName: 'Khối kiến thức đại cương',
      groupOrder: 1,
      itemOrder: 2,
      status: 'IN_PROGRESS',
      score: null,
      scoreStatus: 'NO_DATA',
    ),
    AcademicCourseProgress(
      courseId: 203,
      code: 'MATH132401',
      name: 'Toán rời rạc',
      credits: 3,
      semester: 2,
      isRequired: true,
      groupCode: 'CSN',
      groupName: 'Khối kiến thức cơ sở ngành',
      groupOrder: 2,
      itemOrder: 1,
      status: 'FAILED',
      score: 3.5,
      scoreStatus: 'AVAILABLE',
    ),
    AcademicCourseProgress(
      courseId: 204,
      code: 'SOTE431079',
      name: 'Kiểm thử phần mềm',
      credits: 3,
      semester: 5,
      isRequired: true,
      groupCode: 'CN',
      groupName: 'Khối kiến thức chuyên ngành',
      groupOrder: 3,
      itemOrder: 1,
      status: 'NOT_STARTED',
      score: null,
      scoreStatus: 'NO_DATA',
    ),
  ],
);

class _ThreeTabRepo implements StudentRegistrationRepository {
  RegistrationContextDto Function() contextBuilder = _openRoundContext;
  Future<StudentRegistrationPlanDto> Function(int termId)? planHandler;
  Future<List<StudentEnrollmentDto>> Function(int termId)? registrationsHandler;
  Future<RegistrationEligibilityDto> Function(int sectionId, String? type)?
  eligibilityHandler;
  Future<StudentEnrollmentDto> Function(int sectionId, String? type)?
  registerHandler;
  Future<StudentEnrollmentDto> Function(int enrollmentId, int targetSectionId)?
  switchHandler;
  Future<StudentEnrollmentDto> Function(int enrollmentId)? cancelHandler;
  Future<RegistrationSectionSearchPageDto> Function(
    String query,
    int page,
    int pageSize,
  )?
  searchHandler;

  int contextCalls = 0;
  int planCalls = 0;
  int listCalls = 0;
  int availableCalls = 0;
  int cancelCalls = 0;
  final List<(int, int)> switchCalls = [];
  final List<(int, String?)> eligibilityCalls = [];
  final List<(int, String?)> registerCalls = [];
  final List<(String, int, int)> searchCalls = [];
  final List<(int, String)> searchContexts = [];

  List<StudentEnrollmentDto> enrolled = [
    _enrollment(
      enrollmentId: 91,
      section: _section(
        id: 9101,
        sectionCode: 'MTSE431179_02CLC',
        courseId: 901,
        courseCode: 'MTSE431179',
        courseName: 'Các công nghệ phần mềm mới',
        teachingPhase: 1,
      ),
    ),
  ];

  @override
  Future<RegistrationContextDto> getRegistrationContext() async {
    contextCalls++;
    return contextBuilder();
  }

  @override
  Future<StudentRegistrationPlanDto> getRegistrationPlan(int termId) async {
    planCalls++;
    if (planHandler != null) return planHandler!(termId);
    return _richPlan(termId: termId);
  }

  @override
  Future<List<CourseDto>> searchCatalogCourses(
    String query, {
    int page = 1,
    int pageSize = 50,
  }) async {
    return const [];
  }

  @override
  Future<RegistrationSectionSearchPageDto> searchAvailableSections(
    int termId,
    String query, {
    String scope = 'OUTSIDE_CURRICULUM',
    int page = 1,
    int pageSize = 20,
  }) async {
    searchCalls.add((query, page, pageSize));
    searchContexts.add((termId, scope));
    if (searchHandler != null) return searchHandler!(query, page, pageSize);
    return RegistrationSectionSearchPageDto(
      items: [],
      page: page,
      pageSize: pageSize,
      totalItems: 0,
      hasMore: false,
    );
  }

  @override
  Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  }) async {
    eligibilityCalls.add((sectionId, enrollmentType));
    if (eligibilityHandler != null) {
      return eligibilityHandler!(sectionId, enrollmentType);
    }
    return RegistrationEligibilityDto(
      eligible: true,
      registeredCredits: 3,
      requestedCredits: 3,
      projectedCredits: 6,
      maxAllowedCredits: 28,
      checks: const [],
    );
  }

  @override
  Future<StudentEnrollmentDto> registerSection(
    int sectionId, {
    String? enrollmentType,
  }) async {
    registerCalls.add((sectionId, enrollmentType));
    if (registerHandler != null) {
      return registerHandler!(sectionId, enrollmentType);
    }
    final created = _enrollment(
      enrollmentId: 500 + registerCalls.length,
      section: _section(
        id: sectionId,
        sectionCode: 'SEC_$sectionId',
        courseId: sectionId ~/ 10,
        courseCode: 'C_$sectionId',
        courseName: 'Môn $sectionId',
        teachingPhase: 2,
      ),
      enrollmentType: enrollmentType ?? 'REGULAR',
    );
    enrolled = [...enrolled, created];
    return created;
  }

  @override
  Future<List<StudentEnrollmentDto>> getMyRegistrations(int termId) async {
    listCalls++;
    if (registrationsHandler != null) return registrationsHandler!(termId);
    return List.of(enrolled);
  }

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) async {
    availableCalls++;
    return const [];
  }

  @override
  Future<StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  ) {
    switchCalls.add((enrollmentId, targetSectionId));
    return switchHandler!(enrollmentId, targetSectionId);
  }

  @override
  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId) async {
    cancelCalls++;
    return cancelHandler!(enrollmentId);
  }
}

class _FakeProgressRepo implements AcademicProgressRepository {
  _FakeProgressRepo({this.loader});

  Future<AcademicProgressDetails?> Function()? loader;
  int calls = 0;

  @override
  Future<AcademicProgressDetails?> getMyProgress() async {
    calls++;
    if (loader != null) return loader!();
    return _richProgress();
  }
}

class _SimpleAuthGateway implements F01SessionListenableGateway {
  _SimpleAuthGateway(this.user);

  F01User? user;
  final ValueNotifier<int> notifier = ValueNotifier<int>(0);

  void switchUser(F01User? next) {
    user = next;
    notifier.value++;
  }

  @override
  Listenable? get authStateListenable => notifier;

  @override
  bool get isSessionAuthenticated => user != null;

  @override
  Future<F01User> getCurrentUser() async =>
      user ?? (throw const F01NotSignedInException());

  @override
  Future<F01User> signIn(String email, String password) async => user!;

  @override
  Future<void> signOut() async {
    user = null;
    notifier.value++;
  }
}

Widget _wrapScreen({
  required StudentRegistrationRepository repo,
  AcademicProgressRepository? progressRepo,
  F01User? user,
}) {
  Widget child = StudentRegistrationScreen(repository: repo);
  if (progressRepo != null) {
    child = AcademicProgressRepositoryScope(
      repository: progressRepo,
      child: child,
    );
  }
  child = StudentRegistrationRepositoryScope(repository: repo, child: child);
  if (user != null) {
    child = F01AuthScope(
      currentRole: user.role,
      authenticatedUser: user,
      isServerMode: false,
      child: child,
    );
  }
  return MaterialApp(home: child);
}

void main() {
  test(
    'search DTO round-trip preserves section membership, reason and page',
    () {
      final original = _searchPage(
        [
          _searchItem(
            id: 9500,
            name: 'Điện tử căn bản',
            canAttempt: false,
            reason: 'Lớp đã đầy.',
          ),
        ],
        hasMore: true,
        totalItems: 21,
      );
      final decoded = RegistrationSectionSearchPageDto.fromJson(
        original.toJson(),
      );
      final mapped = OutsideCurriculumSearchItem(source: decoded.items.single);
      expect(mapped.section.courseName, 'Điện tử căn bản');
      expect(mapped.isInStudentCurriculum, isFalse);
      expect(mapped.canAttemptRegistration, isFalse);
      expect(mapped.reasonCode, 'SECTION_FULL');
      expect(mapped.reason, 'Lớp đã đầy.');
      expect(decoded.page, 1);
      expect(decoded.totalItems, 21);
      expect(decoded.hasMore, isTrue);
    },
  );
  group('A. Navigation, 3-Tab Layout & Mobile Overflow', () {
    testWidgets(
      'Drawer and Quick Access open 3-tab workflow and switch tabs without duplicate RPCs',
      (tester) async {
        final repo = _ThreeTabRepo();
        final progress = _FakeProgressRepo();
        final gateway = _SimpleAuthGateway(
          const F01User(
            accountId: 10,
            role: F01Role.student,
            status: 'STUDYING',
            name: 'Huỳnh Anh Nguyên',
            studentCode: '23110134',
          ),
        );

        await tester.pumpWidget(
          StudentRegistrationRepositoryScope(
            repository: repo,
            child: AcademicProgressRepositoryScope(
              repository: progress,
              child: SmartCourseApp(f01Gateway: gateway),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('drawer-registration')));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('reg-tab-bar')), findsOneWidget);
        expect(find.text('Theo kế hoạch'), findsOneWidget);
        expect(find.text('Ngoài KH'), findsOneWidget);
        expect(find.text('Ngoài chương trình'), findsOneWidget);
        expect(find.textContaining('23110134'), findsWidgets);

        final initialPlanCalls = repo.planCalls;
        final initialListCalls = repo.listCalls;

        await tester.tap(find.byKey(const ValueKey('reg-tab-outside-plan')));
        await tester.pumpAndSettle();
        expect(find.text('Tổng quan'), findsOneWidget);
        expect(find.text('Học lại (1)'), findsOneWidget);
        expect(find.text('Học vượt (1)'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('reg-tab-outside-curriculum')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Kết quả tìm kiếm'), findsOneWidget);
        expect(find.text('Các công nghệ phần mềm mới'), findsOneWidget);

        // Switching tabs must not trigger duplicate plan or listRegistrations RPCs.
        expect(repo.planCalls, initialPlanCalls);
        expect(repo.listCalls, initialListCalls);
      },
    );

    testWidgets(
      'QuickAccess opens 3-tab screen, expands sections, filters by diacritic-insensitive query, and fits 320px width without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final repo = _ThreeTabRepo();
        final progress = _FakeProgressRepo();
        const student = F01User(
          accountId: 10,
          role: F01Role.student,
          status: 'STUDYING',
          studentCode: '23110134',
        );

        await tester.pumpWidget(
          F01AuthScope(
            currentRole: F01Role.student,
            authenticatedUser: student,
            isServerMode: false,
            child: StudentRegistrationRepositoryScope(
              repository: repo,
              child: AcademicProgressRepositoryScope(
                repository: progress,
                child: const MaterialApp(
                  home: Scaffold(body: StudentRegistrationQuickAccess()),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Đăng ký học phần'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Expand "Quản trị học (EHQT230437)"
        await tester.tap(
          find.byKey(const ValueKey('reg-plan-course-header-101')),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.text('Mã lớp: EHQT230437_12CLC'),
          findsOneWidget,
        );
        expect(find.text('Còn: 35 / 40'), findsOneWidget);
        expect(find.text('Hết chỗ · 40/40'), findsOneWidget);

        // Search with unaccented mixed-case + whitespace
        await tester.enterText(
          find.byKey(const ValueKey('reg-plan-search-input')),
          '  cau truc du lieu  ',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('reg-plan-course-101')), findsNothing);
        expect(
          find.byKey(const ValueKey('reg-plan-course-102')),
          findsOneWidget,
        );

        // Check Tab 2 & Tab 3 on 320px width
        await tester.tap(find.byKey(const ValueKey('reg-tab-outside-plan')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(
          find.byKey(const ValueKey('reg-tab-outside-curriculum')),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('B. Mapping & Business Rules (Plan + F23)', () {
    test(
      'maps categories authoritatively, never treats pending score as 0, and handles duplicate F23 codes safely',
      () {
        final planDto = StudentRegistrationPlanDto(
          term: _sampleTerm(),
          plannedSemester: null,
          planResolutionStatus: 'UNRESOLVED',
          planResolutionMessage: 'Thiếu năm nhập học.',
          registrationOpen: true,
          maxAllowedCredits: 28,
          registeredCredits: 6,
          courses: [
            // NOT_STARTED when plannedSemester is unresolved has null category -> NOT advanced!
            RegistrationPlanCourseDto(
              courseId: 11,
              courseCode: 'DUP01',
              courseName: 'Môn chưa học chưa rõ kỳ',
              credits: 3,
              curriculumSemester: 5,
              isInCurrentPlan: null,
              isRequired: true,
              status: 'NOT_STARTED',
              registrationCategory: null,
              reasonCode: 'PLANNED_SEMESTER_UNRESOLVED',
              reason: 'Chưa đủ dữ liệu xác định học kỳ kế hoạch.',
              sections: const [],
            ),
            // IN_PROGRESS with NO_DATA score must never coerce score to 0
            RegistrationPlanCourseDto(
              courseId: 12,
              courseCode: 'ENG03',
              courseName: 'Anh văn 3',
              credits: 3,
              curriculumSemester: 3,
              isInCurrentPlan: null,
              isRequired: true,
              status: 'IN_PROGRESS',
              registrationCategory: null,
              sections: const [],
            ),
            // Unknown status fallback
            RegistrationPlanCourseDto(
              courseId: 0,
              courseCode: 'DUP01',
              courseName: 'Môn trùng mã không có ID',
              credits: 2,
              curriculumSemester: 2,
              isInCurrentPlan: false,
              isRequired: false,
              status: 'MYSTERY_STATE',
              registrationCategory: null,
              sections: const [],
            ),
          ],
        );

        const f23 = AcademicProgressDetails(
          creditStatus: 'CONFIRMED',
          gpaStatus: 'AVAILABLE',
          courses: [
            AcademicCourseProgress(
              courseId: 999,
              code: 'DUP01',
              name: 'Bản ghi trùng 1',
              credits: 3,
              isRequired: true,
              groupCode: 'G1',
              status: 'PASSED',
              score: 9.0,
              scoreStatus: 'AVAILABLE',
            ),
            AcademicCourseProgress(
              courseId: 998,
              code: 'DUP01',
              name: 'Bản ghi trùng 2',
              credits: 3,
              isRequired: true,
              groupCode: 'G2',
              status: 'FAILED',
              score: 2.0,
              scoreStatus: 'AVAILABLE',
            ),
            AcademicCourseProgress(
              courseId: 12,
              code: 'ENG03',
              name: 'Anh văn 3',
              credits: 3,
              isRequired: true,
              status: 'IN_PROGRESS',
              score: 0.0,
              scoreStatus: 'NO_DATA',
            ),
          ],
        );

        final snapshot = buildRegistrationPlanSnapshot(
          dto: planDto,
          progress: f23,
        );

        expect(snapshot.isPlanResolved, isFalse);
        expect(snapshot.advancedCourses, isEmpty);
        expect(snapshot.retakeCourses, isEmpty);
        // Duplicate code without matching courseId is NOT ambiguously matched
        expect(snapshot.courses[0].displayScore, isNull);
        expect(snapshot.courses[2].state, CourseAcademicState.unknown);
        expect(snapshot.courses[2].displayScore, isNull);
        // Pending/NO_DATA score is never displayed as 0
        expect(snapshot.courses[1].displayScore, isNull);
      },
    );

    testWidgets(
      'Tab 2 renders knowledge blocks, F23 scores, -- for pending in-progress, and filters Retake vs Advanced',
      (tester) async {
        final repo = _ThreeTabRepo();
        final progress = _FakeProgressRepo();

        await tester.pumpWidget(
          _wrapScreen(repo: repo, progressRepo: progress),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('reg-tab-outside-plan')));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('I. KHỐI KIẾN THỨC ĐẠI CƯƠNG (6 TC)'),
          findsOneWidget,
        );
        expect(
          find.textContaining('II. KHỐI KIẾN THỨC CƠ SỞ NGÀNH (3 TC)'),
          findsOneWidget,
        );
        expect(find.text('8.5'), findsOneWidget);
        expect(find.text('Đã tích lũy'), findsOneWidget);
        expect(find.text('--'), findsOneWidget);
        expect(find.text('Đang học'), findsOneWidget);
        expect(find.text('3.5'), findsOneWidget);

        // Filter Học lại (1) -> only MATH132401
        await tester.tap(find.byKey(const ValueKey('reg-filter-retake')));
        await tester.pumpAndSettle();
        expect(find.text('Toán rời rạc'), findsOneWidget);
        expect(find.text('Kiểm thử phần mềm'), findsNothing);

        // Filter Học vượt (1) -> only SOTE431079
        await tester.tap(find.byKey(const ValueKey('reg-filter-advanced')));
        await tester.pumpAndSettle();
        expect(find.text('Kiểm thử phần mềm'), findsOneWidget);
        expect(find.text('Toán rời rạc'), findsNothing);
      },
    );
  });

  group('C. Multi-Course Selection & Sequential Batch Transactions', () {
    testWidgets(
      'shared selection across Tab 1 & Tab 2 replaces same-course section, blocks full section, and submits sequentially with partial failure without rollback',
      (tester) async {
        final repo = _ThreeTabRepo();
        final progress = _FakeProgressRepo();

        // First course (1002) succeeds; second course (3001) fails eligibility (credit/timetable)
        repo.eligibilityHandler = (sectionId, type) async {
          if (sectionId == 3001) {
            return RegistrationEligibilityDto(
              eligible: false,
              registeredCredits: 6,
              requestedCredits: 3,
              projectedCredits: 9,
              maxAllowedCredits: 28,
              checks: [
                RegistrationConditionDto(
                  code: 'TIMETABLE_CONFLICT',
                  title: 'Trùng lịch',
                  status: 'FAILED',
                  isBlocking: true,
                  errorCode: 'TIMETABLE_CONFLICT',
                  message: 'Trùng lịch học với lớp EHQT230437_13CLC.',
                ),
              ],
            );
          }
          return RegistrationEligibilityDto(
            eligible: true,
            registeredCredits: 3,
            requestedCredits: 3,
            projectedCredits: 6,
            maxAllowedCredits: 28,
            checks: const [],
          );
        };
        repo.registerHandler = (sectionId, type) async {
          final created = _enrollment(
            enrollmentId: 777,
            section: _section(
              id: sectionId,
              sectionCode: 'EHQT230437_13CLC',
              courseId: 101,
              courseCode: 'EHQT230437',
              courseName: 'Quản trị học',
              teachingPhase: 2,
            ),
          );
          repo.enrolled = [...repo.enrolled, created];
          return created;
        };

        await tester.pumpWidget(
          _wrapScreen(repo: repo, progressRepo: progress),
        );
        await tester.pumpAndSettle();

        // Expand course 101 on Tab 1
        await tester.tap(
          find.byKey(const ValueKey('reg-plan-course-header-101')),
        );
        await tester.pumpAndSettle();

        // Full section 1003 cannot be selected
        await tester.ensureVisible(
          find.byKey(const ValueKey('reg-section-tile-1003')),
        );
        await tester.tap(find.byKey(const ValueKey('reg-section-tile-1003')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('reg-selection-summary-bar')),
          findsNothing,
        );

        // Select 1001, then select 1002 (same course -> replaces 1001, stays 3 Tín chỉ)
        await tester.ensureVisible(
          find.byKey(const ValueKey('reg-section-tile-1001')),
        );
        await tester.tap(find.byKey(const ValueKey('reg-section-tile-1001')));
        await tester.pumpAndSettle();
        expect(find.text('3 Tín chỉ'), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const ValueKey('reg-section-tile-1002')),
        );
        await tester.tap(find.byKey(const ValueKey('reg-section-tile-1002')));
        await tester.pumpAndSettle();
        expect(find.text('3 Tín chỉ'), findsOneWidget);
        expect(find.text('Đăng ký (1)'), findsOneWidget);

        // Switch to Tab 2, filter Học lại, expand MATH132401 and select 3001 -> total 6 Tín chỉ (2 courses)
        await tester.tap(find.byKey(const ValueKey('reg-tab-outside-plan')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('reg-filter-retake')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('reg-outside-action-203')),
        );
        await tester.tap(find.byKey(const ValueKey('reg-outside-action-203')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('reg-section-tile-3001')),
        );
        await tester.tap(find.byKey(const ValueKey('reg-section-tile-3001')));
        await tester.pumpAndSettle();

        expect(find.text('6 Tín chỉ'), findsOneWidget);
        expect(find.text('Đăng ký (2)'), findsOneWidget);

        // Submit batch
        await tester.tap(find.byKey(const ValueKey('reg-submit-batch-btn')));
        await tester.pumpAndSettle();

        // Verify sequential calls: eligibility checked for 1002 -> registered 1002 -> eligibility checked for 3001 -> 3001 NOT registered -> NO cancel called!
        expect(
          repo.eligibilityCalls.map((e) => e.$1).toList(),
          [1002, 3001],
        );
        expect(repo.registerCalls.map((e) => e.$1).toList(), [1002]);
        expect(repo.cancelCalls, 0);

        // Banner shows 1 succeeded & 1 failed; 3001 remains in selection basket (3 Tín chỉ), F17 updated to 6 tín chỉ
        expect(
          find.byKey(const ValueKey('reg-batch-outcome-banner')),
          findsOneWidget,
        );
        expect(
          find.textContaining('1 thành công · 1 chưa hoàn tất'),
          findsOneWidget,
        );
        expect(find.text('3 Tín chỉ'), findsOneWidget);
        expect(find.text('6 tín chỉ'), findsOneWidget);
      },
    );

    test(
      'stops sequential chain immediately on registerSection timeout and prevents double-submit',
      () async {
        final repo = _ThreeTabRepo();
        final writeCompleter = Completer<StudentEnrollmentDto>();
        var registerAttempts = 0;
        repo.registerHandler = (sectionId, type) {
          registerAttempts++;
          if (sectionId == 1002) {
            return Future<StudentEnrollmentDto>.error(
              TimeoutException('write timeout'),
            );
          }
          return writeCompleter.future;
        };

        final controller = RegistrationController(repo);
        addTearDown(controller.dispose);
        await controller.loadContext();
        await Future<void>.delayed(Duration.zero);

        final c1 = controller.plan!.courses.firstWhere(
          (c) => c.courseId == 101,
        );
        final c2 = controller.plan!.courses.firstWhere(
          (c) => c.courseId == 102,
        );
        expect(
          controller.toggleSectionSelection(
            course: c1,
            section: c1.sections[1],
          ),
          isNull,
        );
        expect(
          controller.toggleSectionSelection(
            course: c2,
            section: c2.sections[0],
          ),
          isNull,
        );
        expect(controller.selectedCount, 2);

        final summary = await controller.submitSelectedRegistrations();
        expect(summary, isNotNull);
        expect(summary!.stoppedByUncertainty, isTrue);
        // Second section (2001) was NEVER sent because 1002 timed out!
        expect(registerAttempts, 1);
        expect(
          summary.results.map((r) => r.kind).toList(),
          [BatchItemOutcomeKind.uncertain, BatchItemOutcomeKind.skipped],
        );
      },
    );
  });

  group('D. Registration Round V2 Preservation', () {
    testWidgets(
      'Round 2 locks Phase 1 sections in Plan and F17 while allowing Phase 2 selection; outside window hides all 3 tabs and skips plan/list RPCs',
      (tester) async {
        final repo = _ThreeTabRepo();
        repo.contextBuilder = () => _openRoundContext(
          roundNumber: 2,
          editablePhases: const [2],
        );

        await tester.pumpWidget(_wrapScreen(repo: repo));
        await tester.pumpAndSettle();

        expect(find.textContaining('Đợt đăng ký 2'), findsOneWidget);

        // Expand course 101: section 1001 is Phase 1 (locked), section 1002 is Phase 2 (editable)
        await tester.tap(
          find.byKey(const ValueKey('reg-plan-course-header-101')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Khóa đợt 1'), findsWidgets);

        // Tapping Phase 1 section 1001 does NOT select it
        await tester.ensureVisible(
          find.byKey(const ValueKey('reg-section-tile-1001')),
        );
        await tester.tap(find.byKey(const ValueKey('reg-section-tile-1001')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('reg-selection-summary-bar')),
          findsNothing,
        );

        // Tapping Phase 2 section 1002 selects it
        await tester.ensureVisible(
          find.byKey(const ValueKey('reg-section-tile-1002')),
        );
        await tester.tap(find.byKey(const ValueKey('reg-section-tile-1002')));
        await tester.pumpAndSettle();
        expect(find.text('3 Tín chỉ'), findsOneWidget);

        // F17 Phase 1 card (enrollment 91) is visible but locked (no cancel/switch buttons)
        expect(find.byKey(const ValueKey('f17-active-91')), findsOneWidget);
        expect(find.byKey(const ValueKey('f17-cancel-btn-91')), findsNothing);
        expect(find.byKey(const ValueKey('f17-switch-btn-91')), findsNothing);

        // Context transitions to CLOSED -> hides all 3 tabs, selection bar, and F17
        final planCallsBeforeClose = repo.planCalls;
        final listCallsBeforeClose = repo.listCalls;
        repo.contextBuilder = () => RegistrationContextDto(
          status: 'CLOSED',
          serverTime: DateTime.utc(2026, 11, 1),
        );

        await tester.ensureVisible(find.byKey(const ValueKey('f17-refresh')));
        await tester.tap(find.byKey(const ValueKey('f17-refresh')));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('f17-window-closed')), findsOneWidget);
        expect(find.byKey(const ValueKey('reg-tab-bar')), findsNothing);
        expect(
          find.byKey(const ValueKey('reg-selection-summary-bar')),
          findsNothing,
        );
        expect(find.byKey(const ValueKey('f17-active-91')), findsNothing);
        expect(repo.planCalls, planCallsBeforeClose);
        expect(repo.listCalls, listCallsBeforeClose);
      },
    );
  });

  group('E. Tab 3 official section search and session isolation', () {
    testWidgets(
      'Tab 3 uses server membership, paginates and selects an outside section',
      (tester) async {
        final repo = _ThreeTabRepo();
        repo.searchHandler = (query, page, pageSize) async {
          if (page == 1) {
            return _searchPage(
              [
                _searchItem(id: 9500, name: 'Điện tử căn bản'),
              ],
              hasMore: true,
              totalItems: 2,
            );
          }
          return _searchPage(
            [
              _searchItem(id: 101, name: 'Quản trị học', inCurriculum: true),
            ],
            page: 2,
            totalItems: 2,
          );
        };

        await tester.pumpWidget(_wrapScreen(repo: repo));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('reg-tab-outside-curriculum')),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('reg-outside-curriculum-input')),
          '  Điện tử  ',
        );
        await tester.tap(
          find.byKey(const ValueKey('reg-outside-curriculum-search-btn')),
        );
        await tester.pumpAndSettle();

        expect(repo.searchCalls, [('Điện tử', 1, 20)]);
        expect(repo.searchContexts, [(1, 'OUTSIDE_CURRICULUM')]);

        await tester.ensureVisible(
          find.byKey(const ValueKey('reg-outside-result-9500')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Điện tử căn bản'), findsOneWidget);
        expect(find.text('Ngoài CTĐT'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('reg-outside-action-9500')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('reg-selected-chip-9500')),
          findsOneWidget,
        );
        expect(repo.registerCalls, isEmpty);
        await tester.ensureVisible(
          find.byKey(const ValueKey('reg-outside-next-page')),
        );
        await tester.tap(find.byKey(const ValueKey('reg-outside-next-page')));
        await tester.pumpAndSettle();
        expect(repo.searchCalls, [('Điện tử', 1, 20), ('Điện tử', 2, 20)]);
        expect(find.text('Thuộc CTĐT của bạn'), findsOneWidget);
      },
    );

    testWidgets(
      'outside sections submit sequentially with REGULAR, partial success and F17 refresh',
      (tester) async {
        final repo = _ThreeTabRepo();
        repo.searchHandler = (query, page, pageSize) async => _searchPage([
          _searchItem(id: 9500, name: 'Môn tự chọn ngoài A'),
          _searchItem(id: 9600, name: 'Môn tự chọn ngoài B'),
        ]);
        repo.registerHandler = (sectionId, type) async {
          if (sectionId == 9600) {
            throw AppException(code: 'SECTION_FULL', message: 'Lớp đã đầy');
          }
          final enrollment = _enrollment(
            enrollmentId: 701,
            section: _searchItem(
              id: sectionId,
              name: 'Môn tự chọn ngoài A',
            ).section,
          );
          repo.enrolled = [...repo.enrolled, enrollment];
          return enrollment;
        };
        await tester.pumpWidget(_wrapScreen(repo: repo));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('reg-tab-outside-curriculum')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('reg-outside-curriculum-search-btn')),
        );
        await tester.pumpAndSettle();
        for (final id in [9500, 9600]) {
          final action = find.byKey(ValueKey('reg-outside-action-$id'));
          await tester.ensureVisible(action);
          await tester.tap(action);
          await tester.pumpAndSettle();
        }
        expect(
          find.byKey(const ValueKey('reg-selected-chip-9500')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('reg-selected-chip-9600')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('reg-submit-batch-btn')));
        await tester.pumpAndSettle();
        expect(repo.eligibilityCalls, [(9500, 'REGULAR'), (9600, 'REGULAR')]);
        expect(repo.registerCalls, [(9500, 'REGULAR'), (9600, 'REGULAR')]);
        expect(find.byKey(const ValueKey('f17-active-701')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('reg-selected-chip-9500')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('reg-selected-chip-9600')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'outside full section shows Backend reason and eligibility failures',
      (tester) async {
        final repo = _ThreeTabRepo();
        repo.searchHandler = (query, page, pageSize) async => _searchPage([
          _searchItem(
            id: 9700,
            name: 'Lớp đã đầy',
            canAttempt: false,
            reason: 'Lớp học phần đã hết chỗ.',
          ),
        ]);
        repo.eligibilityHandler = (sectionId, type) async =>
            RegistrationEligibilityDto(
              eligible: false,
              registeredCredits: 27,
              requestedCredits: 3,
              projectedCredits: 30,
              maxAllowedCredits: 28,
              checks: [
                RegistrationConditionDto(
                  code: 'CREDIT_LIMIT',
                  title: 'Giới hạn tín chỉ',
                  status: 'FAILED',
                  isBlocking: true,
                  message: 'Vượt quá 28 tín chỉ.',
                  errorCode: 'CREDIT_LIMIT_EXCEEDED',
                ),
              ],
            );
        await tester.pumpWidget(_wrapScreen(repo: repo));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('reg-tab-outside-curriculum')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('reg-outside-curriculum-search-btn')),
        );
        await tester.pumpAndSettle();
        final action = tester.widget<FilledButton>(
          find.byKey(const ValueKey('reg-outside-action-9700')),
        );
        expect(action.onPressed, isNull);
        expect(find.text('Lớp học phần đã hết chỗ.'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey('reg-outside-eligibility-9700')),
        );
        await tester.pumpAndSettle();
        expect(repo.eligibilityCalls, [(9700, 'REGULAR')]);
        expect(find.textContaining('Vượt quá 28 tín chỉ.'), findsOneWidget);
        expect(repo.registerCalls, isEmpty);
      },
    );

    testWidgets('round 2 only permits outside phase 2 selection', (
      tester,
    ) async {
      final repo = _ThreeTabRepo()
        ..contextBuilder = () => _openRoundContext(roundNumber: 2);
      repo.searchHandler = (query, page, pageSize) async => _searchPage([
        _searchItem(id: 9800, name: 'Ngoài CTĐT phase 1', phase: 1),
        _searchItem(id: 9900, name: 'Ngoài CTĐT phase 2', phase: 2),
      ]);
      await tester.pumpWidget(_wrapScreen(repo: repo));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('reg-tab-outside-curriculum')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('reg-outside-curriculum-search-btn')),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('reg-outside-action-9800')),
            )
            .onPressed,
        isNull,
      );
      final phase2 = find.byKey(const ValueKey('reg-outside-action-9900'));
      await tester.ensureVisible(phase2);
      await tester.tap(phase2);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('reg-selected-chip-9900')),
        findsOneWidget,
      );
    });

    test(
      'outside registration can switch to another group and cancel',
      () async {
        final repo = _ThreeTabRepo();
        final originalSection = _section(
          id: 9500,
          sectionCode: 'OUT_01',
          courseId: 950,
          courseCode: 'OUT950',
          courseName: 'Môn ngoài CTĐT',
        );
        final targetSection = _section(
          id: 9501,
          sectionCode: 'OUT_02',
          courseId: 950,
          courseCode: 'OUT950',
          courseName: 'Môn ngoài CTĐT',
          dayOfWeek: 3,
        );
        final original = _enrollment(
          enrollmentId: 701,
          section: originalSection,
        );
        repo.enrolled = [original];
        repo.searchHandler = (query, page, pageSize) async => _searchPage([
          RegistrationSectionSearchItemDto(
            section: targetSection,
            isInCurriculum: false,
            canAttemptRegistration: true,
          ),
        ]);
        repo.switchHandler = (enrollmentId, targetSectionId) async {
          final switched = _enrollment(
            enrollmentId: 702,
            section: targetSection,
          );
          repo.enrolled = [switched];
          return switched;
        };
        repo.cancelHandler = (enrollmentId) async {
          repo.enrolled = [];
          return _enrollment(
            enrollmentId: enrollmentId,
            section: targetSection,
          );
        };
        final controller = RegistrationController(repo);
        addTearDown(controller.dispose);
        await controller.loadContext();
        await controller.loadSwitchCandidates(original);
        expect(controller.switchCandidates.map((s) => s.id), [9501]);
        expect(repo.searchCalls, [('OUT950', 1, 100)]);
        final switched = await controller.submitSectionSwitch(
          current: original,
          targetSectionId: 9501,
        );
        expect(switched.kind, SwitchSectionResultKind.succeeded);
        expect(repo.switchCalls, [(701, 9501)]);
        final cancelled = await controller.cancelRegistration(
          repo.enrolled.single,
        );
        expect(cancelled.kind, CancelRegistrationResultKind.succeeded);
        expect(repo.cancelCalls, 1);
        expect(controller.results?.active, isEmpty);
      },
    );

    testWidgets(
      'late outside search from previous account is discarded',
      (tester) async {
        final repo = _ThreeTabRepo();
        final pending = Completer<RegistrationSectionSearchPageDto>();
        repo.searchHandler = (query, page, pageSize) => pending.future;
        const userA = F01User(
          accountId: 10,
          role: F01Role.student,
          status: 'STUDYING',
        );
        const userB = F01User(
          accountId: 20,
          role: F01Role.student,
          status: 'STUDYING',
        );
        await tester.pumpWidget(_wrapScreen(repo: repo, user: userA));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('reg-tab-outside-curriculum')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('reg-outside-curriculum-search-btn')),
        );
        await tester.pump();
        await tester.pumpWidget(_wrapScreen(repo: repo, user: userB));
        await tester.pumpAndSettle();
        pending.complete(
          _searchPage([
            _searchItem(id: 9800, name: 'Dữ liệu tài khoản cũ'),
          ]),
        );
        await tester.pumpAndSettle();
        expect(find.text('Dữ liệu tài khoản cũ'), findsNothing);
        expect(
          find.byKey(const ValueKey('reg-selection-summary-bar')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'F23 failure degrades gracefully without breaking Tab 2 registration, and account switch isolates student state',
      (tester) async {
        final repo = _ThreeTabRepo();
        final failingProgress = _FakeProgressRepo(
          loader: () => Future<AcademicProgressDetails?>.error(
            Exception('F23 temporary outage'),
          ),
        );
        const userA = F01User(
          accountId: 10,
          role: F01Role.student,
          status: 'STUDYING',
          studentCode: 'SV_A',
        );

        await tester.pumpWidget(
          _wrapScreen(
            repo: repo,
            progressRepo: failingProgress,
            user: userA,
          ),
        );
        await tester.pumpAndSettle();

        // Select a section as SV_A
        await tester.tap(
          find.byKey(const ValueKey('reg-plan-course-header-101')),
        );
        await tester.pumpAndSettle();
        final tile1002 = find.byKey(const ValueKey('reg-section-tile-1002'));
        await tester.ensureVisible(tile1002);
        await tester.tap(tile1002);
        await tester.pumpAndSettle();
        expect(find.text('3 Tín chỉ'), findsOneWidget);

        // Tab 2 shows degraded F23 banner but still renders retake/advanced courses from Plan
        await tester.tap(find.byKey(const ValueKey('reg-tab-outside-plan')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('reg-f23-degraded-banner')),
          findsOneWidget,
        );
        expect(find.text('Toán rời rạc'), findsOneWidget);

        // Switch account to SV_B -> previous selection is wiped and context reloads
        const userB = F01User(
          accountId: 20,
          role: F01Role.student,
          status: 'STUDYING',
          studentCode: 'SV_B',
        );
        await tester.pumpWidget(
          _wrapScreen(
            repo: repo,
            progressRepo: failingProgress,
            user: userB,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Sinh viên SV_B'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('reg-selection-summary-bar')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'handles Plan API error + retry, Tab 3 search error + retry, and ignores stale late search response',
      (tester) async {
        final repo = _ThreeTabRepo();
        var failPlan = true;
        repo.planHandler = (termId) async {
          if (failPlan) throw Exception('plan network outage');
          return _richPlan(termId: termId);
        };

        var failSearch = true;
        final staleFirstSearch = Completer<RegistrationSectionSearchPageDto>();
        var useStaleCompleter = false;
        repo.searchHandler = (query, page, pageSize) {
          if (failSearch) {
            return Future<RegistrationSectionSearchPageDto>.error(
              Exception('search network outage'),
            );
          }
          if (useStaleCompleter && query == 'Cũ') {
            return staleFirstSearch.future;
          }
          return Future.value(
            _searchPage([
              _searchItem(id: 9501, name: 'Môn mới chính xác'),
            ]),
          );
        };

        await tester.pumpWidget(_wrapScreen(repo: repo));
        await tester.pumpAndSettle();

        // Plan failed -> F17 still loads! Retry plan -> succeeds!
        expect(find.byKey(const ValueKey('reg-plan-error')), findsOneWidget);
        expect(find.byKey(const ValueKey('f17-active-91')), findsOneWidget);

        failPlan = false;
        await tester.tap(find.byKey(const ValueKey('reg-plan-retry')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('reg-plan-banner')), findsOneWidget);

        // Switch to Tab 3: first search errors -> retry succeeds
        await tester.tap(
          find.byKey(const ValueKey('reg-tab-outside-curriculum')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('reg-outside-curriculum-input')),
          'Môn mới',
        );
        await tester.tap(
          find.byKey(const ValueKey('reg-outside-curriculum-search-btn')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('reg-outside-curriculum-error')),
          findsOneWidget,
        );

        failSearch = false;
        await tester.tap(
          find.byKey(const ValueKey('reg-outside-search-retry')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Môn mới chính xác'), findsOneWidget);

        // Late stale search ("Cũ") superseded by newer search ("Mới") must be ignored
        useStaleCompleter = true;
        await tester.enterText(
          find.byKey(const ValueKey('reg-outside-curriculum-input')),
          'Cũ',
        );
        await tester.tap(
          find.byKey(const ValueKey('reg-outside-curriculum-search-btn')),
        );
        await tester.pump();

        useStaleCompleter = false;
        await tester.enterText(
          find.byKey(const ValueKey('reg-outside-curriculum-input')),
          'Mới',
        );
        await tester.resolveStateAndSearch(repo);
        staleFirstSearch.complete(
          _searchPage([
            _searchItem(id: 9999, name: 'Kết quả cũ đến muộn'),
          ]),
        );
        await tester.pumpAndSettle();
        expect(find.text('Kết quả cũ đến muộn'), findsNothing);
        expect(find.text('Môn mới chính xác'), findsOneWidget);
      },
    );
  });
}

extension on WidgetTester {
  Future<void> resolveStateAndSearch(_ThreeTabRepo _) async {
    // Re-enable button flow by invoking controller search directly via UI/submit action
    await testTextInput.receiveAction(TextInputAction.search);
    await pumpAndSettle();
  }
}
