import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/smart_course_app.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/login_demo_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/course_lookup_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/course_lookup_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/course_registration_period.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/course_section_widgets.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/data/course_lookup_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/data/serverpod_course_lookup_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student/student_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/data/student_registration_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/registration_controller.dart';

AcademicTerm term(int id, String name, {bool registrationOpen = true}) =>
    AcademicTerm(
      id: id,
      academicYear: '2026-2027',
      termName: name,
      status: id == 1 ? 'ACTIVE' : 'PLANNED',
      maxCreditsPerTerm: 25,
      startAt: DateTime(2026, 9),
      endAt: DateTime(2027, 1),
      phase1StartAt: DateTime.utc(2026, 9, 1),
      phase1EndAt: DateTime.utc(2026, 10, 31),
      phase2StartAt: DateTime.utc(2026, 11, 1),
      phase2EndAt: DateTime.utc(2027, 1, 31),
      round1SeniorStartAt: DateTime.utc(2026, 12, 1),
      round1JuniorStartAt: DateTime.utc(2026, 12, 1),
      round1EndAt: DateTime.utc(
        2026,
        12,
        registrationOpen ? 10 : 1,
      ),
    );

RegistrationContextDto openContext(
  int id,
  String name, {
  String windowType = 'INITIAL',
  DateTime? serverTime,
  DateTime? windowStartAt,
  DateTime? windowEndAt,
}) {
  final now = (serverTime ?? DateTime.utc(2026, 12, 2, 12)).toUtc();
  final start = (windowStartAt ?? now.subtract(const Duration(hours: 1)))
      .toUtc();
  final end = (windowEndAt ?? now.add(const Duration(hours: 2))).toUtc();
  final initial = windowType.toUpperCase() == 'INITIAL';
  return RegistrationContextDto(
    status: 'OPEN',
    term: term(id, name).copyWith(
      round1SeniorStartAt: initial
          ? start
          : start.subtract(const Duration(days: 3)),
      round1EndAt: initial ? end : start.subtract(const Duration(days: 2)),
      round2SeniorStartAt: initial ? null : start,
      round2JuniorStartAt: initial ? null : start,
      round2EndAt: initial ? null : end,
    ),
    serverTime: now,
    roundNumber: initial ? 1 : 2,
    editablePhases: initial ? const [1, 2] : const [2],
    windowStartAt: start,
    windowEndAt: end,
  );
}

RegistrationContextDto closedContext({DateTime? serverTime}) =>
    RegistrationContextDto(
      status: 'CLOSED',
      serverTime: (serverTime ?? DateTime.utc(2026, 12, 2, 12)).toUtc(),
    );

RegistrationContextDto multipleOpenContext({DateTime? serverTime}) =>
    RegistrationContextDto(
      status: 'MULTIPLE_OPEN_TERMS',
      serverTime: (serverTime ?? DateTime.utc(2026, 12, 2, 12)).toUtc(),
    );

CourseSectionDto section(int id, int courseId, int termId, {int seats = 12}) =>
    CourseSectionDto(
      id: id,
      sectionCode: 'LHP$id',
      courseId: courseId,
      courseCode: courseId == 10 ? 'MOPR' : 'OOPR',
      courseName: courseId == 10
          ? 'Lập trình di động'
          : 'Lập trình hướng đối tượng',
      credits: 3,
      termId: termId,
      academicYear: '2026-2027',
      termName: termId == 1 ? 'Học kỳ 1' : 'Học kỳ 2',
      teachingPhase: 2,
      lecturerId: 7,
      lecturerCode: 'GV007',
      lecturerName: 'gv@school.edu.vn',
      capacity: 40,
      minimumEnrollment: 10,
      reservedSeats: 0,
      currentEnrollment: 40 - seats,
      availableSeats: seats,
      autoAssignmentCapacity: 0,
      status: 'OPEN',
      timetable: [
        TimetableSlotDto(
          dayOfWeek: 2,
          startPeriod: 3,
          endPeriod: 5,
          room: 'B205',
        ),
      ],
    );

class FakeLookup
    implements
        CourseLookupRepository,
        CourseDetailsRepository,
        CourseSectionLookupRepository {
  RegistrationContextDto context = openContext(1, 'Học kỳ 1');
  RegistrationContextDto Function()? contextLoader;
  Map<int, List<CourseSectionDto>> byTerm = {
    1: [
      section(101, 10, 1),
      section(102, 11, 1, seats: 0),
      section(103, 10, 1).copyWith(status: 'CLOSED'),
      section(104, 10, 1).copyWith(status: 'DRAFT'),
    ],
    2: [section(201, 10, 2)],
  };
  final calls = <int>[];
  Object? contextError;
  Object? listError;
  Object? detailError;
  int detailCalls = 0;
  int lookupCalls = 0;
  int contextCalls = 0;
  Completer<RegistrationContextDto>? pendingContext;
  Completer<List<CourseSectionDto>>? pendingSections;
  Completer<CourseSectionDto>? pendingDetail;

  @override
  Future<List<CourseInfo>> lookup({
    required String query,
    required CourseLookupFilter filter,
  }) async {
    lookupCalls++;
    return [
      const CourseInfo(
        id: 10,
        code: 'MOPR',
        name: 'Lập trình di động',
        credits: 3,
        inMajor: false,
        isCompleted: false,
      ),
      const CourseInfo(
        id: 11,
        code: 'OOPR',
        name: 'Lập trình hướng đối tượng',
        credits: 3,
        inMajor: false,
        isCompleted: false,
      ),
    ];
  }

  @override
  Future<CourseInfo> getCourseById(int courseId) async => CourseInfo(
    id: courseId,
    code: courseId == 10 ? 'MOPR' : 'OOPR',
    name: courseId == 10 ? 'Lập trình di động' : 'Lập trình hướng đối tượng',
    credits: 3,
    inMajor: false,
    isCompleted: false,
    description: 'Mô tả từ F03',
    isActive: true,
  );

  @override
  Future<RegistrationContextDto> getRegistrationContext() async {
    contextCalls++;
    if (contextError != null) throw contextError!;
    if (pendingContext != null) return pendingContext!.future;
    if (contextLoader != null) return contextLoader!();
    return context;
  }

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) async {
    calls.add(termId);
    if (listError != null) throw listError!;
    if (pendingSections != null) return pendingSections!.future;
    return byTerm[termId] ?? [];
  }

  @override
  Future<CourseSectionDto> getSectionDetails(int sectionId) async {
    detailCalls++;
    if (detailError != null) throw detailError!;
    if (pendingDetail != null) return pendingDetail!.future;
    return byTerm.values
        .expand((items) => items)
        .firstWhere((item) => item.id == sectionId);
  }
}

class _RegistrationWidgetRepository implements StudentRegistrationRepository {
  @override
  Future<RegistrationSectionSearchPageDto> searchAvailableSections(
    int termId,
    String query, {
    String scope = 'OUTSIDE_CURRICULUM',
    int page = 1,
    int pageSize = 20,
  }) async => RegistrationSectionSearchPageDto(
    items: [],
    page: page,
    pageSize: pageSize,
    totalItems: 0,
    hasMore: false,
  );
  _RegistrationWidgetRepository({
    required this.detailLoader,
    required this.eligibilityLoader,
    required this.registerLoader,
  });

  final Future<CourseSectionDto> Function(int) detailLoader;
  final Future<RegistrationEligibilityDto> Function(int) eligibilityLoader;
  final Future<StudentEnrollmentDto> Function(int) registerLoader;
  int detailCalls = 0;
  int eligibilityCalls = 0;
  int registerCalls = 0;

  @override
  Future<RegistrationContextDto> getRegistrationContext() async =>
      openContext(1, 'Học kỳ 1');

  @override
  Future<StudentRegistrationPlanDto> getRegistrationPlan(int termId) async =>
      StudentRegistrationPlanDto(
        term: openContext(termId, 'Học kỳ 1').term!,
        plannedSemester: 1,
        planResolutionStatus: 'RESOLVED',
        registrationOpen: true,
        maxAllowedCredits: 28,
        registeredCredits: 0,
        courses: const [],
      );

  @override
  Future<List<CourseDto>> searchCatalogCourses(
    String query, {
    int page = 1,
    int pageSize = 50,
  }) async => const [];

  @override
  Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  }) {
    eligibilityCalls++;
    return eligibilityLoader(sectionId);
  }

  @override
  Future<StudentEnrollmentDto> registerSection(
    int sectionId, {
    String? enrollmentType,
  }) {
    registerCalls++;
    return registerLoader(sectionId);
  }

  @override
  Future<List<StudentEnrollmentDto>> getMyRegistrations(int termId) async =>
      const [];

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) async =>
      const [];

  @override
  Future<StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  ) => throw UnimplementedError();

  @override
  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId) =>
      throw UnimplementedError();

  Future<CourseSectionDto> loadDetail(int sectionId) {
    detailCalls++;
    return detailLoader(sectionId);
  }
}

RegistrationEligibilityDto _widgetEligibility({
  required bool eligible,
  String status = 'PASSED',
  String message = 'Đủ điều kiện.',
}) => RegistrationEligibilityDto(
  eligible: eligible,
  registeredCredits: 3,
  requestedCredits: 3,
  projectedCredits: 6,
  maxAllowedCredits: 28,
  checks: [
    RegistrationConditionDto(
      code: 'REGISTRATION_PERIOD',
      title: 'Thời hạn đăng ký',
      status: status,
      isBlocking: !eligible,
      message: message,
      errorCode: eligible ? null : 'REGISTRATION_CLOSED',
    ),
  ],
);

StudentEnrollmentDto _widgetEnrollment(int sectionId) => StudentEnrollmentDto(
  enrollmentId: sectionId,
  section: section(sectionId, 10, 1),
  status: 'ENROLLED',
  isOfficial: true,
  enrollmentType: 'REGULAR',
  source: EnrollmentSource.selfRegistered,
  registrationOrigin: RegistrationOrigin.initial,
  registeredAt: DateTime.utc(2026, 12, 2),
);

class CatalogOnlyLookup
    implements CourseLookupRepository, CourseDetailsRepository {
  int lookupCalls = 0;

  @override
  Future<List<CourseInfo>> lookup({
    required String query,
    required CourseLookupFilter filter,
  }) async {
    lookupCalls++;
    return [
      const CourseInfo(
        id: 10,
        code: 'MOPR',
        name: 'Lập trình di động',
        credits: 3,
        inMajor: false,
        isCompleted: false,
      ),
    ];
  }

  @override
  Future<CourseInfo> getCourseById(int courseId) async => const CourseInfo(
    id: 10,
    code: 'MOPR',
    name: 'Lập trình di động',
    credits: 3,
    inMajor: false,
    isCompleted: false,
    description: 'Chi tiết F03',
  );
}

class FakeLookupAuthGateway implements F01SessionListenableGateway {
  FakeLookupAuthGateway({F01User? initialUser})
    : currentUser = initialUser,
      session = ValueNotifier<bool>(initialUser != null);

  F01User? currentUser;
  final ValueNotifier<bool> session;
  int signOutCalls = 0;

  @override
  Listenable? get authStateListenable => session;

  @override
  bool get isSessionAuthenticated => session.value;

  @override
  Future<F01User> getCurrentUser() async =>
      currentUser ?? (throw const F01NotSignedInException());

  @override
  Future<F01User> signIn(String email, String password) async {
    final isB = email.startsWith('b');
    final user = F01User(
      accountId: isB ? 202 : 101,
      role: F01Role.student,
      status: 'STUDYING',
      studentCode: isB ? 'STUDENT-B' : 'STUDENT-A',
    );
    currentUser = user;
    session.value = true;
    return user;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    currentUser = null;
    session.value = false;
  }
}

const studentA = F01User(
  accountId: 101,
  role: F01Role.student,
  status: 'STUDYING',
  studentCode: 'STUDENT-A',
);

Future<void> pumpLive(
  WidgetTester tester,
  FakeLookup repo, {
  Duration Function()? elapsed,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: CourseLookupScreen(
        repository: repo,
        isLiveData: true,
        elapsed: elapsed,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openLookupFromDashboard(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
  await tester.pumpAndSettle();
  final item = find.byKey(const ValueKey('drawer-courseLookup'));
  await tester.ensureVisible(item);
  await tester.pumpAndSettle();
  await tester.tap(item);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  expect(find.byType(CourseLookupScreen), findsOneWidget);
}

void main() {
  testWidgets('F03-only live repository keeps its catalog lookup flow', (
    tester,
  ) async {
    final repo = CatalogOnlyLookup();
    await tester.pumpWidget(
      MaterialApp(
        home: CourseLookupScreen(
          repository: repo,
          isLiveData: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.lookupCalls, 1);
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
    expect(find.text('Chi tiết F03'), findsOneWidget);
    expect(find.byKey(const ValueKey('course-sections-panel')), findsNothing);
  });

  test(
    'Serverpod adapter passes context, term, and section IDs to V2.1 RPCs',
    () async {
      int? receivedTerm;
      int? receivedSection;
      var contextCalls = 0;
      var catalogSearches = 0;
      final repo = ServerpodCourseLookupRepository.fromRpc(
        search: (_, _, _) async {
          catalogSearches++;
          return [];
        },
        detail: (_) => throw UnimplementedError(),
        registrationContext: () async {
          contextCalls++;
          return openContext(1, 'Học kỳ 1', windowType: 'ADJUSTMENT');
        },
        sections: (id) async {
          receivedTerm = id;
          return [section(101, 10, id)];
        },
        sectionDetail: (id) async {
          receivedSection = id;
          return section(id, 10, 1);
        },
      );
      final context = await repo.getRegistrationContext();
      expect(context.status, 'OPEN');
      expect(context.roundNumber, 2);
      expect(context.term?.termName, 'Học kỳ 1');
      expect((await repo.getAvailableSections(1)).single.id, 101);
      expect((await repo.getSectionDetails(101)).id, 101);
      expect(contextCalls, 1);
      expect(receivedTerm, 1);
      expect(receivedSection, 101);
      await repo.lookup(query: 'MOPR', filter: CourseLookupFilter.all);
      expect(catalogSearches, 1);
    },
  );

  testWidgets(
    'Student groups only open sections by course without catalog search',
    (tester) async {
      final repo = FakeLookup();
      await pumpLive(tester, repo);
      expect(find.byKey(const ValueKey('course-search')), findsOneWidget);
      expect(find.text('Mô tả từ F03'), findsOneWidget);
      expect(repo.lookupCalls, 0);
      expect(repo.calls, [1]);
      expect(find.byKey(const ValueKey('section-term-picker')), findsNothing);
      expect(find.text('Học kỳ 1 · 2026-2027'), findsOneWidget);
      expect(find.byKey(const ValueKey('section-card-101')), findsOneWidget);
      expect(find.byKey(const ValueKey('section-card-102')), findsNothing);
      expect(find.byKey(const ValueKey('section-card-103')), findsNothing);
      expect(find.byKey(const ValueKey('section-card-104')), findsNothing);
      expect(find.text('1 lớp đang mở'), findsNWidgets(2));
      expect(
        find.byKey(const ValueKey('course-register-preview')),
        findsNothing,
      );
      expect(
        find.textContaining('Thời gian giảng dạy: 01/11/2026 – 31/01/2027'),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('course-live-toggle-OOPR')),
      );
      await tester.tap(find.byKey(const ValueKey('course-live-toggle-OOPR')));
      await tester.pumpAndSettle();
      expect(repo.calls, [1]);
      expect(find.byKey(const ValueKey('section-card-102')), findsOneWidget);
      expect(find.textContaining('Còn 0 chỗ'), findsOneWidget);
    },
  );

  testWidgets(
    'OPEN ADJUSTMENT window opens F05 automatically without a picker even when device clock differs',
    (tester) async {
      final repo = FakeLookup()
        ..context = openContext(
          2,
          'Học kỳ 2',
          windowType: 'ADJUSTMENT',
          serverTime: DateTime.utc(2099, 5, 1, 9),
          windowStartAt: DateTime.utc(2099, 5, 1, 8),
          windowEndAt: DateTime.utc(2099, 5, 1, 17),
        );
      await pumpLive(tester, repo);
      expect(repo.calls, [2]);
      expect(find.byKey(const ValueKey('section-term-picker')), findsNothing);
      expect(find.text('Học kỳ 2 · 2026-2027'), findsOneWidget);
      expect(find.byKey(const ValueKey('section-card-201')), findsOneWidget);
      expect(find.byKey(const ValueKey('section-card-101')), findsNothing);
      expect(
        find.byKey(const ValueKey('course-register-preview')),
        findsNothing,
      );
    },
  );

  testWidgets('detail fetches fresh data with room, capacity and email label', (
    tester,
  ) async {
    final repo = FakeLookup();
    await pumpLive(tester, repo);
    await tester.ensureVisible(find.byKey(const ValueKey('section-card-101')));
    await tester.tap(find.byKey(const ValueKey('section-card-101')));
    await tester.pumpAndSettle();
    expect(repo.detailCalls, 1);
    expect(
      find.byKey(const ValueKey('section-detail-content')),
      findsOneWidget,
    );
    expect(find.text('Email giảng viên: gv@school.edu.vn'), findsWidgets);
    expect(find.text('Ngày bắt đầu giảng dạy: 01/11/2026'), findsOneWidget);
    expect(find.text('Ngày kết thúc giảng dạy: 31/01/2027'), findsOneWidget);
    expect(find.text('Sĩ số hiện tại: 28'), findsOneWidget);
    expect(find.text('Sức chứa tối đa: 40'), findsOneWidget);
    expect(find.text('Số chỗ còn lại: 12'), findsOneWidget);
    expect(find.textContaining('Thứ 3 · Tiết 3–5 · Phòng B205'), findsWidgets);
  });

  testWidgets('eligibility checks control the registration button', (
    tester,
  ) async {
    final eligibleRepo = _RegistrationWidgetRepository(
      detailLoader: (_) async => section(101, 10, 1),
      eligibilityLoader: (_) async => _widgetEligibility(eligible: true),
      registerLoader: (_) async => _widgetEnrollment(101),
    );
    final eligibleController = RegistrationController(eligibleRepo);
    addTearDown(eligibleController.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CourseSectionDetailSheet(
            sectionId: 101,
            term: term(1, 'Học kỳ 1'),
            load: eligibleRepo.loadDetail,
            onRefreshList: () {},
            registrationController: eligibleController,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('section-register-submit')),
          )
          .onPressed,
      isNotNull,
    );

    final blockedRepo = _RegistrationWidgetRepository(
      detailLoader: (_) async => section(102, 10, 1),
      eligibilityLoader: (_) async => _widgetEligibility(
        eligible: false,
        status: 'FAILED',
        message: 'Lớp đã hết chỗ.',
      ),
      registerLoader: (_) async => _widgetEnrollment(102),
    );
    final blockedController = RegistrationController(blockedRepo);
    addTearDown(blockedController.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CourseSectionDetailSheet(
            key: const ValueKey('blocked-registration-detail'),
            sectionId: 102,
            term: term(1, 'Học kỳ 1'),
            load: blockedRepo.loadDetail,
            onRefreshList: () {},
            registrationController: blockedController,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('section-register-submit')),
          )
          .onPressed,
      isNull,
    );
    expect(
      find.byKey(const ValueKey('section-eligibility-content')),
      findsOneWidget,
    );
  });

  testWidgets('cancelling the confirmation dialog does not register', (
    tester,
  ) async {
    final repo = _RegistrationWidgetRepository(
      detailLoader: (_) async => section(101, 10, 1),
      eligibilityLoader: (_) async => _widgetEligibility(eligible: true),
      registerLoader: (_) async => _widgetEnrollment(101),
    );
    final controller = RegistrationController(repo);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CourseSectionDetailSheet(
            sectionId: 101,
            term: term(1, 'Học kỳ 1'),
            load: repo.loadDetail,
            onRefreshList: () {},
            registrationController: controller,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    tester
        .widget<FilledButton>(
          find.byKey(const ValueKey('section-register-submit')),
        )
        .onPressed!
        .call();
    await tester.pumpAndSettle();
    final cancel = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextButton),
    );
    expect(cancel, findsOneWidget);
    tester.widget<TextButton>(cancel).onPressed!.call();
    await tester.pumpAndSettle();
    expect(repo.registerCalls, 0);
  });

  testWidgets('successful registration reloads detail and eligibility once', (
    tester,
  ) async {
    late _RegistrationWidgetRepository repo;
    var refreshCalls = 0;
    repo = _RegistrationWidgetRepository(
      detailLoader: (_) async => section(101, 10, 1).copyWith(
        currentEnrollment: repo.detailCalls > 1 ? 29 : 28,
        availableSeats: repo.detailCalls > 1 ? 11 : 12,
      ),
      eligibilityLoader: (_) async => _widgetEligibility(eligible: true),
      registerLoader: (_) async => _widgetEnrollment(101),
    );
    final controller = RegistrationController(repo);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CourseSectionDetailSheet(
            sectionId: 101,
            term: term(1, 'Học kỳ 1'),
            load: repo.loadDetail,
            onRefreshList: () => refreshCalls++,
            registrationController: controller,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    tester
        .widget<FilledButton>(
          find.byKey(const ValueKey('section-register-submit')),
        )
        .onPressed!
        .call();
    await tester.pumpAndSettle();
    final confirm = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(FilledButton),
    );
    expect(confirm, findsOneWidget);
    tester.widget<FilledButton>(confirm).onPressed!.call();
    await tester.pump();
    expect(repo.registerCalls, 1);
    await tester.pumpAndSettle();
    expect(repo.registerCalls, 1);
    expect(repo.detailCalls, 2);
    expect(repo.eligibilityCalls, 2);
    expect(refreshCalls, 1);
    expect(
      find.byKey(const ValueKey('section-registration-success')),
      findsOneWidget,
    );
    expect(find.text('Sĩ số hiện tại: 29'), findsOneWidget);
    controller.dispose();
  });

  testWidgets(
    'registration button is locked while request is pending and sends one RPC',
    (tester) async {
      final pending = Completer<StudentEnrollmentDto>();
      final repo = _RegistrationWidgetRepository(
        detailLoader: (_) async => section(101, 10, 1),
        eligibilityLoader: (_) async => _widgetEligibility(eligible: true),
        registerLoader: (_) => pending.future,
      );
      final controller = RegistrationController(repo);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CourseSectionDetailSheet(
              sectionId: 101,
              term: term(1, 'Há»c ká»³ 1'),
              load: repo.loadDetail,
              onRefreshList: () {},
              registrationController: controller,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final submit = find.byKey(const ValueKey('section-register-submit'));
      tester.widget<FilledButton>(submit).onPressed!.call();
      await tester.pumpAndSettle();
      final confirm = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      );
      tester.widget<FilledButton>(confirm).onPressed!.call();
      await tester.pump();

      expect(repo.registerCalls, 1);
      final lockedSubmit = find.byKey(
        const ValueKey('section-register-submit'),
      );
      expect(
        tester.widget<FilledButton>(lockedSubmit).onPressed,
        isNull,
      );
      await tester.tap(lockedSubmit, warnIfMissed: false);
      await tester.pump();
      expect(repo.registerCalls, 1);

      pending.complete(_widgetEnrollment(101));
      await tester.pumpAndSettle();
      expect(repo.registerCalls, 1);
      expect(
        find.byKey(const ValueKey('section-registration-success')),
        findsOneWidget,
      );
      controller.dispose();
    },
  );

  testWidgets('Backend rejection is shown without a retrying register call', (
    tester,
  ) async {
    final repo = _RegistrationWidgetRepository(
      detailLoader: (_) async => section(101, 10, 1),
      eligibilityLoader: (_) async => _widgetEligibility(eligible: true),
      registerLoader: (_) async => throw AppException(
        code: 'SECTION_FULL',
        message: 'full',
      ),
    );
    final controller = RegistrationController(repo);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CourseSectionDetailSheet(
            sectionId: 101,
            term: term(1, 'Học kỳ 1'),
            load: repo.loadDetail,
            onRefreshList: () {},
            registrationController: controller,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    tester
        .widget<FilledButton>(
          find.byKey(const ValueKey('section-register-submit')),
        )
        .onPressed!
        .call();
    await tester.pumpAndSettle();
    final rejectionConfirm = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(FilledButton),
    );
    tester.widget<FilledButton>(rejectionConfirm).onPressed!.call();
    await tester.pumpAndSettle();
    expect(repo.registerCalls, 1);
    expect(
      find.byKey(const ValueKey('section-registration-result')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('section-registration-success')),
      findsNothing,
    );
    controller.dispose();
  });

  testWidgets('timeout stays uncertain and does not retry registration', (
    tester,
  ) async {
    final pending = Completer<StudentEnrollmentDto>();
    final repo = _RegistrationWidgetRepository(
      detailLoader: (_) async => section(101, 10, 1),
      eligibilityLoader: (_) async => _widgetEligibility(eligible: true),
      registerLoader: (_) => pending.future,
    );
    final controller = RegistrationController(
      repo,
      requestTimeout: const Duration(milliseconds: 20),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CourseSectionDetailSheet(
            sectionId: 101,
            term: term(1, 'Học kỳ 1'),
            load: repo.loadDetail,
            onRefreshList: () {},
            registrationController: controller,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    tester
        .widget<FilledButton>(
          find.byKey(const ValueKey('section-register-submit')),
        )
        .onPressed!
        .call();
    await tester.pumpAndSettle();
    final timeoutConfirm = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(FilledButton),
    );
    tester.widget<FilledButton>(timeoutConfirm).onPressed!.call();
    await tester.pump();
    expect(repo.registerCalls, 1);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('section-register-submit')),
          )
          .onPressed,
      isNull,
    );
    await tester.pump(const Duration(milliseconds: 40));
    await tester.pumpAndSettle();
    expect(repo.registerCalls, 1);
    expect(
      find.byKey(const ValueKey('section-registration-result')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('section-register-submit')),
      findsNothing,
    );
    controller.dispose();
    if (!pending.isCompleted) pending.complete(_widgetEnrollment(101));
  });

  testWidgets('local search by course name, course code and section code', (
    tester,
  ) async {
    final repo = FakeLookup();
    await pumpLive(tester, repo);
    for (final query in ['lap trinh di dong', 'MOPR', 'LHP101']) {
      await tester.enterText(
        find.byKey(const ValueKey('course-search')),
        query,
      );
      await tester.pump(const Duration(milliseconds: 260));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
      expect(find.byKey(const ValueKey('course-card-OOPR')), findsNothing);
    }
    expect(repo.lookupCalls, 0);
    expect(repo.calls, [1]);
  });

  testWidgets(
    'multiple open sections share one course; credits filter is local',
    (tester) async {
      final repo = FakeLookup()
        ..byTerm = {
          1: [
            section(101, 10, 1),
            section(105, 10, 1, seats: 0),
            section(102, 11, 1).copyWith(credits: 4),
          ],
        };
      await pumpLive(tester, repo);
      expect(find.text('2 học phần'), findsOneWidget);
      expect(find.text('2 lớp đang mở'), findsOneWidget);
      expect(find.byKey(const ValueKey('section-card-105')), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('course-filter-threeCredits')),
      );
      await tester.tap(
        find.byKey(const ValueKey('course-filter-threeCredits')),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 học phần'), findsOneWidget);
      expect(find.byKey(const ValueKey('course-card-OOPR')), findsNothing);
      expect(repo.lookupCalls, 0);
    },
  );

  testWidgets('checking registration blocks search and discards old results', (
    tester,
  ) async {
    final repo = FakeLookup()
      ..pendingContext = Completer<RegistrationContextDto>();
    await tester.pumpWidget(
      MaterialApp(home: CourseLookupScreen(repository: repo, isLiveData: true)),
    );
    await tester.pump();
    expect(
      find.byKey(const ValueKey('course-eligibility-loading')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('course-search')))
          .enabled,
      isFalse,
    );
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
    expect(repo.lookupCalls, 0);
    repo.pendingContext!.complete(openContext(1, 'Học kỳ 1'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
  });

  testWidgets(
    'registration expiry clears courses and ignores a late section response',
    (tester) async {
      final instant = DateTime.utc(2026, 12, 1, 8);
      var closed = false;
      final repo = FakeLookup()
        ..contextLoader = (() => closed
            ? closedContext(serverTime: instant.add(const Duration(seconds: 2)))
            : openContext(
                1,
                'Học kỳ 1',
                serverTime: instant,
                windowStartAt: instant.subtract(const Duration(hours: 1)),
                windowEndAt: instant.add(const Duration(seconds: 1)),
              ))
        ..pendingSections = Completer<List<CourseSectionDto>>();
      await tester.pumpWidget(
        MaterialApp(
          home: CourseLookupScreen(
            repository: repo,
            isLiveData: true,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(
        find.byKey(const ValueKey('course-eligibility-loading')),
        findsOneWidget,
      );
      closed = true;
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      repo.pendingSections!.complete(repo.byTerm[1]!);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('course-registration-closed')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('course-search')))
            .enabled,
        isFalse,
      );
      expect(repo.lookupCalls, 0);
    },
  );

  testWidgets('registration ending removes already visible course results', (
    tester,
  ) async {
    final instant = DateTime.utc(2026, 12, 1, 8);
    var closed = false;
    final repo = FakeLookup()
      ..contextLoader = (() => closed
          ? closedContext(serverTime: instant.add(const Duration(seconds: 2)))
          : openContext(
              1,
              'Học kỳ 1',
              serverTime: instant,
              windowStartAt: instant.subtract(const Duration(hours: 1)),
              windowEndAt: instant.add(const Duration(seconds: 1)),
            ));
    await pumpLive(tester, repo);
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
    closed = true;
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('course-registration-closed')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
    expect(repo.lookupCalls, 0);
  });

  testWidgets(
    'window closing while section detail sheet is open hides detail and locks list',
    (tester) async {
      final instant = DateTime.utc(2026, 12, 1, 8);
      var closed = false;
      final repo = FakeLookup()
        ..contextLoader = (() => closed
            ? closedContext(serverTime: instant.add(const Duration(seconds: 6)))
            : openContext(
                1,
                'Học kỳ 1',
                serverTime: instant,
                windowStartAt: instant.subtract(const Duration(hours: 1)),
                windowEndAt: instant.add(const Duration(seconds: 5)),
              ));
      await pumpLive(tester, repo);
      await tester.ensureVisible(
        find.byKey(const ValueKey('section-card-101')),
      );
      await tester.tap(find.byKey(const ValueKey('section-card-101')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('section-detail-content')),
        findsOneWidget,
      );

      closed = true;
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('section-detail-content')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('section-detail-window-closed')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('course-registration-closed')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'detail RPC returning REGISTRATION_CLOSED locks parent and blocks detail content',
    (tester) async {
      var calls = 0;
      final repo = FakeLookup()
        ..contextLoader = (() =>
            ++calls == 1 ? openContext(1, 'Học kỳ 1') : closedContext())
        ..detailError = AppException(
          code: 'REGISTRATION_CLOSED',
          message: 'Closed',
        );
      await pumpLive(tester, repo);
      await tester.ensureVisible(
        find.byKey(const ValueKey('section-card-101')),
      );
      await tester.tap(find.byKey(const ValueKey('section-card-101')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('section-detail-content')),
        findsNothing,
      );
      expect(
        find.text('Hiện chưa có đợt đăng ký học phần đang diễn ra.'),
        findsWidgets,
      );
      expect(
        find.byKey(const ValueKey('course-registration-closed')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'getAvailableSections throwing REGISTRATION_CLOSED or MULTIPLE_OPEN_TERMS re-verifies and locks',
    (tester) async {
      for (final scenario in [
        (
          'REGISTRATION_CLOSED',
          closedContext(),
          'Chưa có đợt đăng ký học phần đang diễn ra',
        ),
        (
          'MULTIPLE_OPEN_TERMS',
          multipleOpenContext(),
          'Không xác định được đợt đăng ký hiện tại',
        ),
      ]) {
        var calls = 0;
        final repo = FakeLookup()
          ..contextLoader = (() =>
              ++calls == 1 ? openContext(1, 'Học kỳ 1') : scenario.$2)
          ..listError = AppException(code: scenario.$1, message: 'Changed');
        await pumpLive(tester, repo);
        expect(calls, 2);
        expect(
          find.byKey(const ValueKey('course-registration-closed')),
          findsOneWidget,
        );
        expect(find.text(scenario.$3), findsOneWidget);
        expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
      }
    },
  );

  testWidgets('app resume refreshes registration context', (tester) async {
    final repo = FakeLookup()..context = closedContext();
    await pumpLive(tester, repo);
    expect(
      find.byKey(const ValueKey('course-registration-closed')),
      findsOneWidget,
    );
    repo.context = openContext(1, 'Học kỳ 1', windowType: 'ADJUSTMENT');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
    expect(repo.contextCalls, 2);
    expect(repo.lookupCalls, 0);
  });

  testWidgets('context error and empty section list offer retry', (
    tester,
  ) async {
    final repo = FakeLookup()..contextError = StateError('offline');
    await pumpLive(tester, repo);
    expect(
      find.byKey(const ValueKey('course-eligibility-error')),
      findsOneWidget,
    );
    expect(repo.lookupCalls, 0);
    repo.contextError = null;
    repo.byTerm[1] = [];
    await tester.tap(find.text('Tải lại'));
    await tester.pumpAndSettle();
    expect(
      find.text('Hiện chưa có lớp học phần đang mở phù hợp để tra cứu.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
  });

  testWidgets('empty and API error show distinct messages with retry', (
    tester,
  ) async {
    final repo = FakeLookup()..byTerm = {1: []};
    await pumpLive(tester, repo);
    expect(
      find.text('Hiện chưa có lớp học phần đang mở phù hợp để tra cứu.'),
      findsOneWidget,
    );
    repo.listError = StateError('network');
    await tester.ensureVisible(find.text('Tải lại').first);
    await tester.tap(find.text('Tải lại').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Không thể kết nối Backend'), findsOneWidget);
    repo.listError = null;
    repo.byTerm[1] = [section(101, 10, 1)];
    await tester.ensureVisible(find.text('Tải lại').first);
    await tester.tap(find.text('Tải lại').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('section-card-101')), findsOneWidget);
  });

  testWidgets('new account screen does not retain previous account sections', (
    tester,
  ) async {
    final first = FakeLookup();
    await pumpLive(tester, first);
    expect(find.byKey(const ValueKey('section-card-101')), findsOneWidget);

    final second = FakeLookup()
      ..context = openContext(2, 'Học kỳ 2')
      ..byTerm = {
        2: [section(201, 10, 2)],
      };
    await tester.pumpWidget(
      MaterialApp(
        home: CourseLookupScreen(
          key: const ValueKey('new-account'),
          repository: second,
          isLiveData: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('section-card-101')), findsNothing);
    expect(find.byKey(const ValueKey('section-card-201')), findsOneWidget);
  });

  testWidgets('CLOSED context does not request sections', (tester) async {
    final repo = FakeLookup()..context = closedContext();
    await pumpLive(tester, repo);
    expect(repo.calls, isEmpty);
    expect(repo.lookupCalls, 0);
    expect(
      find.text('Chưa có đợt đăng ký học phần đang diễn ra'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Danh sách học phần sẽ được cập nhật khi nhà trường mở đợt đăng ký.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
    expect(
      find.byKey(const ValueKey('course-filter-threeCredits')),
      findsNothing,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('course-search')))
          .enabled,
      isFalse,
    );
  });

  testWidgets('MULTIPLE_OPEN_TERMS context does not choose one arbitrarily', (
    tester,
  ) async {
    final repo = FakeLookup()..context = multipleOpenContext();
    await pumpLive(tester, repo);
    expect(repo.calls, isEmpty);
    expect(
      find.textContaining('Không xác định được đợt đăng ký hiện tại'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('section-term-picker')), findsNothing);
  });

  testWidgets('inconsistent context DTO locks F05 cleanly without sections', (
    tester,
  ) async {
    final repo = FakeLookup()
      ..context = RegistrationContextDto(
        status: 'UNEXPECTED_STATUS',
        serverTime: DateTime.utc(2026, 12, 2, 12),
      );
    await pumpLive(tester, repo);
    expect(repo.calls, isEmpty);
    expect(
      find.byKey(const ValueKey('course-eligibility-error')),
      findsOneWidget,
    );
    expect(
      find.textContaining('Dữ liệu đợt đăng ký chưa nhất quán'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
  });

  testWidgets(
    'session guard isolates late A auth error from Student B in F05',
    (tester) async {
      final gateway = FakeLookupAuthGateway(initialUser: studentA);
      final pendingA = Completer<List<CourseSectionDto>>();
      final repo = FakeLookup()
        ..contextLoader = (() => gateway.currentUser?.accountId == 101
            ? openContext(1, 'Học kỳ 1')
            : openContext(2, 'Học kỳ 2'))
        ..byTerm = {
          2: [section(201, 10, 2)],
        };
      // Use pending sections only for student A.
      final guardedRepo = _SessionAwareLookup(repo, gateway, pendingA);

      await tester.pumpWidget(
        CourseLookupRepositoryScope(
          repository: guardedRepo,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(StudentDashboard), findsOneWidget);
      await openLookupFromDashboard(tester);
      final lookupContext = tester.element(find.byType(CourseLookupScreen));
      final auth = F01AuthScope.maybeOf(lookupContext)!.authController!;
      await auth.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(LoginDemoScreen), findsOneWidget);
      await auth.signIn(email: 'b@example.test', password: 'test');
      await tester.pumpAndSettle();
      expect(find.byType(StudentDashboard), findsOneWidget);
      await openLookupFromDashboard(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('section-card-201')), findsOneWidget);

      pendingA.completeError(
        AppException(code: 'AUTH_REQUIRED', message: 'Old session'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CourseLookupScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('section-card-201')), findsOneWidget);
      expect(gateway.signOutCalls, 1);
      expect(gateway.currentUser?.accountId, 202);
    },
  );

  testWidgets(
    'official auth error on getRegistrationContext in F05 signs out',
    (
      tester,
    ) async {
      final gateway = FakeLookupAuthGateway(initialUser: studentA);
      final pendingContext = Completer<RegistrationContextDto>();
      final repo = FakeLookup()..pendingContext = pendingContext;
      await tester.pumpWidget(
        CourseLookupRepositoryScope(
          repository: repo,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();
      await openLookupFromDashboard(tester);
      pendingContext.completeError(
        AppException(code: 'AUTH_REQUIRED', message: 'Expired'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginDemoScreen), findsOneWidget);
      expect(find.byType(CourseLookupScreen), findsNothing);
      expect(gateway.signOutCalls, 1);
    },
  );

  test('teaching dates use configured teaching phase dates', () {
    final active = term(1, 'Học kỳ 1');
    expect(sectionTeachingDates(active, 1), '01/09/2026 – 31/10/2026');
    expect(sectionTeachingDates(active, 2), '01/11/2026 – 31/01/2027');
    expect(sectionTeachingDates(active, 3), contains('Chưa có'));
  });

  test(
    'specific errors and expired session are not confused with empty list',
    () {
      expect(
        sectionErrorMessage(
          AppException(code: 'STUDENT_NOT_FOUND', message: 'x'),
        ),
        contains('hồ sơ sinh viên'),
      );
      expect(
        sectionErrorMessage(
          AppException(code: 'STUDENT_INACTIVE', message: 'x'),
        ),
        contains('trạng thái được đăng ký'),
      );
      expect(
        sectionErrorMessage(
          AppException(code: 'REGISTRATION_CLOSED', message: 'x'),
        ),
        contains('chưa có đợt đăng ký'),
      );
      expect(
        sectionErrorMessage(
          AppException(code: 'MULTIPLE_OPEN_TERMS', message: 'x'),
        ),
        contains('Không xác định được đợt đăng ký'),
      );
      expect(
        sectionErrorMessage(AppException(code: 'AUTH_REQUIRED', message: 'x')),
        contains('hết hạn'),
      );
      expect(
        sectionErrorMessage(
          AppException(code: 'FORBIDDEN', message: 'x'),
          detail: true,
        ),
        contains('quyền xem chi tiết'),
      );
      expect(
        sectionErrorMessage(
          AppException(code: 'SECTION_NOT_FOUND', message: 'x'),
          detail: true,
        ),
        contains('không còn tồn tại'),
      );
    },
  );

  test('lecturer label follows the actual value supplied by Backend', () {
    final base = section(101, 10, 1);
    expect(sectionLecturerLabel(base), 'Email giảng viên');
    expect(
      sectionLecturerLabel(base.copyWith(lecturerName: 'Nguyễn Văn A')),
      'Họ và tên giảng viên',
    );
    expect(
      sectionLecturerLabel(base.copyWith(lecturerName: null)),
      'Mã giảng viên',
    );
  });

  test(
    'registrationErrorMessage giữ tên môn máy chủ nêu cho PREREQUISITE_NOT_MET và PARALLEL_COURSE_REGISTERED',
    () {
      expect(
        registrationErrorMessage(
          AppException(
            code: 'PREREQUISITE_NOT_MET',
            message: 'Chưa đạt môn học trước: Nhập môn lập trình.',
          ),
        ),
        'Chưa đạt môn học trước: Nhập môn lập trình.',
      );
      expect(
        registrationErrorMessage(
          AppException(code: 'PREREQUISITE_NOT_MET', message: ''),
        ),
        'Chưa đạt điều kiện môn tiên quyết.',
      );
      expect(
        registrationErrorMessage(
          AppException(
            code: 'PARALLEL_COURSE_REGISTERED',
            message: 'Phải hủy Kinh tế chính trị trước.',
          ),
        ),
        'Phải hủy Kinh tế chính trị trước.',
      );
    },
  );
}

class _SessionAwareLookup
    implements
        CourseLookupRepository,
        CourseDetailsRepository,
        CourseSectionLookupRepository {
  _SessionAwareLookup(this.inner, this.gateway, this.pendingA);

  final FakeLookup inner;
  final FakeLookupAuthGateway gateway;
  final Completer<List<CourseSectionDto>> pendingA;

  @override
  Future<CourseInfo> getCourseById(int courseId) =>
      inner.getCourseById(courseId);

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) {
    if (termId == 1 && gateway.currentUser?.accountId == 101) {
      return pendingA.future;
    }
    return inner.getAvailableSections(termId);
  }

  @override
  Future<RegistrationContextDto> getRegistrationContext() =>
      inner.getRegistrationContext();

  @override
  Future<CourseSectionDto> getSectionDetails(int sectionId) =>
      inner.getSectionDetails(sectionId);

  @override
  Future<List<CourseInfo>> lookup({
    required String query,
    required CourseLookupFilter filter,
  }) => inner.lookup(query: query, filter: filter);
}
