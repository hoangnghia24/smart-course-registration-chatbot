import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/smart_course_app.dart';
import 'package:smart_course_registration_chatbot_flutter/core/widgets/shared_app_header.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/login_demo_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student/student_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/data/serverpod_student_registration_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/data/student_registration_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/domain/registration_lecturer_formatter.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/domain/registration_view_model.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/domain/registration_window_policy.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/registration_controller.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/registration_result_card.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/registration_results_section.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/student_registration_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/student_registration_quick_access.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/student_registration_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/domain/timetable_week.dart';

import 'fixtures/f17_card_fixtures.dart';

AcademicTerm term(
  int? id, {
  String status = 'ACTIVE',
  DateTime? now,
  DateTime? registrationStart,
  DateTime? registrationEnd,
  DateTime? adjustmentStart,
  DateTime? adjustmentEnd,
  bool configured = true,
}) => AcademicTerm(
  id: id,
  academicYear: '2025-2026',
  termName: 'Học kỳ $id',
  status: status,
  maxCreditsPerTerm: 24,
  startAt: DateTime.utc(2025),
  endAt: DateTime.utc(2026),
  round1SeniorStartAt: configured
      ? registrationStart ??
            (now ?? DateTime.utc(2026, 12, 2, 12)).subtract(
              const Duration(days: 1),
            )
      : null,
  round1EndAt: configured
      ? registrationEnd ??
            (now ?? DateTime.utc(2026, 12, 2, 12)).add(const Duration(days: 1))
      : null,
  round2SeniorStartAt: adjustmentStart,
  round2JuniorStartAt: adjustmentStart,
  round2EndAt: adjustmentEnd,
);

RegistrationContextDto openContext(
  int? termId, {
  String termStatus = 'ACTIVE',
  String windowType = 'INITIAL',
  DateTime? serverTime,
  DateTime? windowStartAt,
  DateTime? windowEndAt,
}) {
  final now = (serverTime ?? DateTime.utc(2026, 12, 2, 12)).toUtc();
  final start = (windowStartAt ?? now.subtract(const Duration(hours: 1)))
      .toUtc();
  final end = (windowEndAt ?? now.add(const Duration(hours: 1))).toUtc();
  final initial = windowType.toUpperCase() == 'INITIAL';
  return RegistrationContextDto(
    status: 'OPEN',
    term: term(
      termId,
      status: termStatus,
      now: now,
      registrationStart: initial
          ? start
          : start.subtract(const Duration(days: 3)),
      registrationEnd: initial ? end : start.subtract(const Duration(days: 2)),
      adjustmentStart: initial ? null : start,
      adjustmentEnd: initial ? null : end,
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

StudentEnrollmentDto enrollment(
  int id,
  int termId, {
  bool official = true,
  String status = 'ENROLLED',
  String sectionStatus = 'OPEN',
  String type = 'REGULAR',
  EnrollmentSource source = EnrollmentSource.selfRegistered,
  String? lecturerName,
  String lecturerCode = 'GV01',
  List<TimetableSlotDto> timetable = const [],
}) => StudentEnrollmentDto(
  enrollmentId: id,
  section: CourseSectionDto(
    id: id,
    sectionCode: 'LỚP-HỌC-PHẦN-$id',
    courseId: id,
    courseCode: 'MH$id',
    courseName: 'Học phần kiểm thử dài $id',
    credits: 3,
    termId: termId,
    academicYear: '2025-2026',
    termName: 'Học kỳ $termId',
    teachingPhase: 2,
    lecturerId: 1,
    lecturerCode: lecturerCode,
    lecturerName: lecturerName,
    capacity: 50,
    minimumEnrollment: 1,
    reservedSeats: 0,
    currentEnrollment: 10,
    availableSeats: 40,
    autoAssignmentCapacity: 0,
    status: sectionStatus,
    timetable: timetable,
  ),
  status: status,
  isOfficial: official,
  enrollmentType: type,
  source: source,
  registrationOrigin: RegistrationOrigin.initial,
  registeredAt: DateTime.utc(2025, 9, 1),
);

class FakeRegistrationRepository implements StudentRegistrationRepository {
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
  FakeRegistrationRepository({
    required this.contextLoader,
    required this.resultLoader,
  });

  Future<RegistrationContextDto> Function() contextLoader;
  Future<List<StudentEnrollmentDto>> Function(int) resultLoader;
  Future<RegistrationEligibilityDto> Function(int)? eligibilityLoader;
  Future<StudentEnrollmentDto> Function(int)? registerLoader;
  Future<StudentRegistrationPlanDto> Function(int)? planLoader;
  Future<List<CourseDto>> Function(String, int, int)? catalogSearchLoader;
  int contextCalls = 0;
  final requestedTerms = <int>[];
  final requestedPlanTerms = <int>[];

  @override
  Future<RegistrationContextDto> getRegistrationContext() {
    contextCalls++;
    return contextLoader();
  }

  @override
  Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  }) =>
      eligibilityLoader?.call(sectionId) ??
      Future<RegistrationEligibilityDto>.error(UnimplementedError());

  @override
  Future<StudentEnrollmentDto> registerSection(
    int sectionId, {
    String? enrollmentType,
  }) =>
      registerLoader?.call(sectionId) ??
      Future<StudentEnrollmentDto>.error(UnimplementedError());

  @override
  Future<List<StudentEnrollmentDto>> getMyRegistrations(int termId) {
    requestedTerms.add(termId);
    return resultLoader(termId);
  }

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) async =>
      const [];

  @override
  Future<StudentRegistrationPlanDto> getRegistrationPlan(int termId) {
    requestedPlanTerms.add(termId);
    if (planLoader != null) return planLoader!(termId);
    return Future<StudentRegistrationPlanDto>.value(
      StudentRegistrationPlanDto(
        term: term(termId),
        plannedSemester: 1,
        planResolutionStatus: 'RESOLVED',
        registrationOpen: true,
        maxAllowedCredits: 28,
        registeredCredits: 0,
        courses: const [],
      ),
    );
  }

  @override
  Future<List<CourseDto>> searchCatalogCourses(
    String query, {
    int page = 1,
    int pageSize = 50,
  }) =>
      catalogSearchLoader?.call(query, page, pageSize) ??
      Future<List<CourseDto>>.value(const []);

  @override
  Future<StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  ) => throw UnimplementedError();

  @override
  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId) =>
      throw UnimplementedError();
}

class FakeRegistrationAuthGateway implements F01SessionListenableGateway {
  FakeRegistrationAuthGateway({F01User? initialUser})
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

Future<void> openRegistrationFromDashboard(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byKey(const ValueKey('drawer-registration')));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  expect(find.byType(StudentRegistrationScreen), findsOneWidget);
}

class RecordingClient extends Client {
  RecordingClient() : super('http://localhost:8080/') {
    registrations = RecordingStudentEndpoint(this);
    sections = RecordingCourseSectionEndpoint(this);
  }

  late final RecordingStudentEndpoint registrations;
  late final RecordingCourseSectionEndpoint sections;

  @override
  EndpointStudent get student => registrations;

  @override
  EndpointCourseSection get courseSection => sections;
}

class RecordingCourseSectionEndpoint extends EndpointCourseSection {
  RecordingCourseSectionEndpoint(super.caller);
  int? lastTermId;

  @override
  Future<List<CourseSectionDto>> getAvailableSections({int? termId}) async {
    lastTermId = termId;
    return [enrollment(10, termId!).section];
  }
}

class RecordingStudentEndpoint extends EndpointStudent {
  RecordingStudentEndpoint(super.caller);
  int contextCalls = 0;
  int? lastTermId;
  (int, int)? lastSwitchArgs;
  int? lastCancelId;
  int? lastEligibilitySectionId;
  String? lastEligibilityType;
  int? lastRegisteredSectionId;
  String? lastRegisteredType;

  @override
  Future<RegistrationContextDto> getRegistrationContext() async {
    contextCalls++;
    return openContext(1);
  }

  @override
  Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  }) async {
    lastEligibilitySectionId = sectionId;
    lastEligibilityType = enrollmentType;
    return RegistrationEligibilityDto(
      eligible: true,
      registeredCredits: 3,
      requestedCredits: 3,
      projectedCredits: 6,
      maxAllowedCredits: 28,
      checks: [
        RegistrationConditionDto(
          code: 'REGISTRATION_PERIOD',
          title: 'Thời hạn đăng ký',
          status: 'PASSED',
          isBlocking: true,
          message: 'Đủ điều kiện.',
        ),
      ],
    );
  }

  @override
  Future<StudentEnrollmentDto> registerSection(
    int sectionId, {
    String? enrollmentType,
  }) async {
    lastRegisteredSectionId = sectionId;
    lastRegisteredType = enrollmentType;
    return enrollment(sectionId, 1);
  }

  @override
  Future<List<StudentEnrollmentDto>> getMyRegistrations({int? termId}) async {
    lastTermId = termId;
    return [enrollment(1, termId!)];
  }

  @override
  Future<StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  ) async {
    lastSwitchArgs = (enrollmentId, targetSectionId);
    return enrollment(99, 1);
  }

  @override
  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId) async {
    lastCancelId = enrollmentId;
    return enrollment(enrollmentId, 1, official: false, status: 'CANCELLED');
  }
}

void main() {
  final instant = DateTime.utc(2026, 12, 2, 12);

  group('resolveRegistrationWindowFromContext', () {
    test('maps rounds 1 and 2 with authoritative editable phases', () {
      for (final type in ['INITIAL', 'ADJUSTMENT']) {
        final context = resolveRegistrationWindowFromContext(
          openContext(
            type == 'INITIAL' ? 1 : 2,
            termStatus: type == 'INITIAL' ? 'PLANNED' : 'ACTIVE',
            windowType: type,
            serverTime: instant,
            windowStartAt: instant.subtract(const Duration(hours: 2)),
            windowEndAt: instant.add(const Duration(hours: 3)),
          ),
        );
        expect(context.status, RegistrationWindowStatus.open);
        expect(context.term?.id, type == 'INITIAL' ? 1 : 2);
        expect(
          context.roundNumber,
          type == 'INITIAL' ? 1 : 2,
        );
        expect(context.serverTime, instant);
        expect(context.activeUntil, instant.add(const Duration(hours: 3)));
        expect(context.editablePhases, type == 'INITIAL' ? [1, 2] : [2]);
        expect(context.canEditPhase(1), type == 'INITIAL');
        expect(context.canEditPhase(2), isTrue);
      }
    });

    test('NOT_YET_OPEN keeps personal start but blocks edits', () {
      final dto = openContext(
        1,
        serverTime: instant,
        windowStartAt: instant.add(const Duration(hours: 1)),
      )..status = 'NOT_YET_OPEN';
      final context = resolveRegistrationWindowFromContext(dto);
      expect(context.status, RegistrationWindowStatus.notYetOpen);
      expect(context.windowStartAt, instant.add(const Duration(hours: 1)));
      expect(context.editablePhases, [1, 2]);
      expect(context.canEditPhase(1), isFalse);
    });

    test('accepts inclusive windowStartAt and windowEndAt endpoints', () {
      final start = instant;
      final end = instant.add(const Duration(hours: 1));
      expect(
        resolveRegistrationWindowFromContext(
          openContext(
            1,
            serverTime: start,
            windowStartAt: start,
            windowEndAt: end,
          ),
        ).status,
        RegistrationWindowStatus.open,
      );
      expect(
        resolveRegistrationWindowFromContext(
          openContext(
            1,
            serverTime: end,
            windowStartAt: start,
            windowEndAt: end,
          ),
        ).status,
        RegistrationWindowStatus.open,
      );
    });

    test('maps CLOSED and MULTIPLE_OPEN_TERMS accurately', () {
      final closed = resolveRegistrationWindowFromContext(
        closedContext(serverTime: instant),
      );
      expect(closed.status, RegistrationWindowStatus.closed);
      expect(closed.term, isNull);

      final conflict = resolveRegistrationWindowFromContext(
        multipleOpenContext(serverTime: instant),
      );
      expect(conflict.status, RegistrationWindowStatus.multipleOpenTerms);
      expect(conflict.term, isNull);
    });

    test('rejects unrecognized status and inconsistent DTO payloads', () {
      final invalidPayloads = <RegistrationContextDto>[
        RegistrationContextDto(status: 'PAUSED', serverTime: instant),
        RegistrationContextDto(status: '', serverTime: instant),
        RegistrationContextDto(
          status: 'OPEN',
          term: null,
          serverTime: instant,
          roundNumber: 1,
          editablePhases: const [1, 2],
          windowStartAt: instant,
          windowEndAt: instant.add(const Duration(hours: 1)),
        ),
        openContext(null, serverTime: instant),
        openContext(0, serverTime: instant),
        openContext(1, termStatus: 'CLOSED', serverTime: instant),
        openContext(1, termStatus: 'COMPLETED', serverTime: instant),
        RegistrationContextDto(
          status: 'OPEN',
          term: term(1, now: instant),
          serverTime: instant,
          roundNumber: 3,
          editablePhases: const [1, 2],
          windowStartAt: instant.subtract(const Duration(hours: 1)),
          windowEndAt: instant.add(const Duration(hours: 1)),
        ),
        RegistrationContextDto(
          status: 'OPEN',
          term: term(1, now: instant),
          serverTime: instant,
          roundNumber: 1,
          editablePhases: const [1, 2],
          windowStartAt: null,
          windowEndAt: instant.add(const Duration(hours: 1)),
        ),
        RegistrationContextDto(
          status: 'OPEN',
          term: term(1, now: instant),
          serverTime: instant,
          roundNumber: 1,
          editablePhases: const [1, 2],
          windowStartAt: instant.add(const Duration(hours: 2)),
          windowEndAt: instant.add(const Duration(hours: 1)),
        ),
        openContext(
          1,
          serverTime: instant,
          windowStartAt: instant.add(const Duration(minutes: 1)),
          windowEndAt: instant.add(const Duration(hours: 1)),
        ),
        openContext(
          1,
          serverTime: instant.add(const Duration(hours: 2)),
          windowStartAt: instant.subtract(const Duration(hours: 1)),
          windowEndAt: instant.add(const Duration(hours: 1)),
        ),
        RegistrationContextDto(
          status: 'CLOSED',
          term: term(1, now: instant),
          serverTime: instant,
        ),
        RegistrationContextDto(
          status: 'MULTIPLE_OPEN_TERMS',
          term: term(1, now: instant),
          serverTime: instant,
        ),
      ];

      for (final dto in invalidPayloads) {
        expect(
          () => resolveRegistrationWindowFromContext(dto),
          throwsA(isA<RegistrationContextInconsistentException>()),
        );
      }
    });
  });

  group('formatRegistrationLecturerLine', () {
    test(
      'formats trimmed name, email, code fallback, and neutral fallback',
      () {
        final base = enrollment(1, 1).section;
        expect(
          formatRegistrationLecturerLine(
            base.copyWith(lecturerName: '  TS. Hoàng Công Trình  '),
          ),
          'GV: TS. Hoàng Công Trình',
        );
        expect(
          formatRegistrationLecturerLine(
            base.copyWith(lecturerName: '  lecturer@hcmute.edu.vn  '),
          ),
          'Email giảng viên: lecturer@hcmute.edu.vn',
        );
        expect(
          formatRegistrationLecturerLine(
            base.copyWith(lecturerName: null, lecturerCode: '  GV-009  '),
          ),
          'Mã giảng viên: GV-009',
        );
        expect(
          formatRegistrationLecturerLine(
            base.copyWith(lecturerName: '   ', lecturerCode: 'GV-010'),
          ),
          'Mã giảng viên: GV-010',
        );
        expect(
          formatRegistrationLecturerLine(
            base.copyWith(lecturerName: '', lecturerCode: '   '),
          ),
          'Chưa có thông tin giảng viên',
        );
      },
    );
  });

  test(
    'Serverpod repository calls registration, sections, and switch RPCs with typed args',
    () async {
      final client = RecordingClient();
      final repository = ServerpodStudentRegistrationRepository(client);
      final context = await repository.getRegistrationContext();
      expect(context.status, 'OPEN');
      expect(context.term?.id, 1);
      final records = await repository.getMyRegistrations(1);
      expect(records.single.section.courseCode, 'MH1');
      final available = await repository.getAvailableSections(1);
      expect(available.single.id, 10);
      final eligibility = await repository.checkRegistrationEligibility(
        777,
        enrollmentType: 'REGULAR',
      );
      expect(eligibility.eligible, isTrue);
      final registered = await repository.registerSection(
        777,
        enrollmentType: 'REGULAR',
      );
      expect(registered.enrollmentId, 777);
      final switched = await repository.switchSection(555, 888);
      expect(switched.enrollmentId, 99);
      final cancelled = await repository.cancelRegistration(555);
      expect(cancelled.status, 'CANCELLED');
      expect(client.registrations.contextCalls, 1);
      expect(client.registrations.lastTermId, 1);
      expect(client.registrations.lastEligibilitySectionId, 777);
      expect(client.registrations.lastEligibilityType, 'REGULAR');
      expect(client.registrations.lastRegisteredSectionId, 777);
      expect(client.registrations.lastRegisteredType, 'REGULAR');
      expect(client.sections.lastTermId, 1);
      expect(client.registrations.lastSwitchArgs, (555, 888));
      expect(client.registrations.lastCancelId, 555);
      expect(() => repository.getMyRegistrations(0), throwsArgumentError);
      expect(() => repository.getAvailableSections(0), throwsArgumentError);
      expect(() => repository.switchSection(0, 888), throwsArgumentError);
      expect(() => repository.switchSection(555, 0), throwsArgumentError);
      expect(() => repository.cancelRegistration(0), throwsArgumentError);
    },
  );

  test('eligibility is authoritative and register is sent once', () async {
    final repo = FakeRegistrationRepository(
      contextLoader: () async => openContext(1),
      resultLoader: (_) async => const [],
    );
    var eligibilityCalls = 0;
    var registerCalls = 0;
    repo.eligibilityLoader = (_) async {
      eligibilityCalls++;
      return RegistrationEligibilityDto(
        eligible: true,
        registeredCredits: 0,
        requestedCredits: 3,
        projectedCredits: 3,
        maxAllowedCredits: 28,
        checks: [
          RegistrationConditionDto(
            code: 'REGISTRATION_PERIOD',
            title: 'Thời hạn đăng ký',
            status: 'PASSED',
            isBlocking: true,
            message: 'Đủ điều kiện.',
          ),
        ],
      );
    };
    repo.registerLoader = (sectionId) async {
      registerCalls++;
      return enrollment(sectionId, 1);
    };
    final controller = RegistrationController(repo);
    addTearDown(controller.dispose);

    await controller.loadContext();
    final eligibility = await controller.checkRegistrationEligibility(10);
    expect(eligibility.eligible, isTrue);
    final outcome = await controller.registerSection(10);
    expect(outcome.kind, RegistrationResultKind.succeeded);
    expect(eligibilityCalls, 1);
    expect(registerCalls, 1);
  });

  test(
    'duplicate register taps are ignored while request is pending',
    () async {
      final repo = FakeRegistrationRepository(
        contextLoader: () async => openContext(1),
        resultLoader: (_) async => const [],
      );
      final completer = Completer<StudentEnrollmentDto>();
      var registerCalls = 0;
      repo.registerLoader = (_) {
        registerCalls++;
        return completer.future;
      };
      final controller = RegistrationController(repo);
      addTearDown(controller.dispose);

      await controller.loadContext();
      final first = controller.registerSection(10);
      final second = await controller.registerSection(10);
      expect(second.kind, RegistrationResultKind.ignored);
      expect(registerCalls, 1);
      completer.complete(enrollment(10, 1));
      expect((await first).kind, RegistrationResultKind.succeeded);
    },
  );

  test(
    'groups by official flag and selected term, preserving backend order',
    () {
      final model = RegistrationViewModel([
        enrollment(1, 1, source: EnrollmentSource.autoAssigned),
        enrollment(2, 1, official: false, status: 'CANCELLED'),
        enrollment(3, 2),
        enrollment(4, 1, type: 'IMPROVEMENT'),
        enrollment(5, 1, official: false, status: 'ENROLLED'),
      ], 1);
      expect(model.active.map((e) => e.enrollmentId), [1, 4]);
      expect(model.history.map((e) => e.enrollmentId), [2, 5]);
      expect(model.activeCredits, 6);
    },
  );

  for (final contradictory in [
    enrollment(1, 1, status: 'CANCELLED'),
    enrollment(2, 1, status: 'SECTION_CANCELLED'),
    enrollment(3, 1, status: 'COMPLETED'),
    enrollment(4, 1, sectionStatus: 'CANCELLED'),
  ]) {
    test(
      'rejects contradictory official record ${contradictory.enrollmentId}',
      () {
        expect(
          () => RegistrationViewModel([contradictory], 1),
          throwsA(isA<RegistrationDataInconsistentException>()),
        );
      },
    );
  }

  test('ENROLLED without official flag and unknown status remain valid', () {
    final model = RegistrationViewModel([
      enrollment(1, 1, official: false),
      enrollment(2, 1, status: 'FUTURE_STATUS'),
    ], 1);
    expect(model.history.single.enrollmentId, 1);
    expect(model.active.single.enrollmentId, 2);
    expect(model.activeCredits, 3);
  });

  group('RegistrationController V2.1 behavior', () {
    test(
      'multiple open terms and inconsistent DTOs never request results',
      () async {
        for (final dto in [
          multipleOpenContext(serverTime: instant),
          RegistrationContextDto(status: 'UNKNOWN', serverTime: instant),
          RegistrationContextDto(
            status: 'OPEN',
            term: null,
            serverTime: instant,
            roundNumber: 1,
            editablePhases: const [1, 2],
            windowStartAt: instant,
            windowEndAt: instant.add(const Duration(hours: 1)),
          ),
        ]) {
          final repository = FakeRegistrationRepository(
            contextLoader: () async => dto,
            resultLoader: (_) async => [enrollment(1, 1)],
          );
          final controller = RegistrationController(repository);
          await controller.loadContext();
          expect(repository.requestedTerms, isEmpty);
          expect(controller.activeTerm, isNull);
          expect(controller.results, isNull);
          controller.dispose();
        }
      },
    );

    test('device clock skew (past/future term dates) obeys serverTime', () async {
      // Simulate serverTime in year 2099 (completely independent of DateTime.now()).
      final serverInstant = DateTime.utc(2099, 6, 15, 10);
      final repository = FakeRegistrationRepository(
        contextLoader: () async => openContext(
          7,
          windowType: 'ADJUSTMENT',
          serverTime: serverInstant,
          windowStartAt: serverInstant.subtract(const Duration(hours: 2)),
          windowEndAt: serverInstant.add(const Duration(hours: 2)),
        ),
        resultLoader: (_) async => [enrollment(7, 7)],
      );
      final controller = RegistrationController(repository);
      await controller.loadContext();
      expect(controller.window.status, RegistrationWindowStatus.open);
      expect(controller.roundNumber, 2);
      expect(controller.activeTerm?.id, 7);
      expect(controller.results?.active.single.enrollmentId, 7);
      controller.dispose();
    });

    test(
      'accounts for request latency and avoids premature results if expired mid-context',
      () async {
        var monotonic = Duration.zero;
        var calls = 0;
        final repository = FakeRegistrationRepository(
          contextLoader: () async {
            calls++;
            if (calls == 1) {
              // Request took 3s while only 1s remained at serverTime -> expired in transit.
              monotonic += const Duration(seconds: 3);
              return openContext(
                1,
                serverTime: instant,
                windowStartAt: instant.subtract(const Duration(hours: 1)),
                windowEndAt: instant.add(const Duration(seconds: 1)),
              );
            }
            return closedContext(
              serverTime: instant.add(const Duration(seconds: 3)),
            );
          },
          resultLoader: (_) async => [enrollment(1, 1)],
        );
        final controller = RegistrationController(
          repository,
          elapsed: () => monotonic,
        );
        await controller.loadContext();
        expect(calls, 2);
        expect(repository.requestedTerms, isEmpty);
        expect(controller.window.status, RegistrationWindowStatus.closed);
        expect(controller.results, isNull);
        controller.dispose();
      },
    );

    test(
      'monotonic expiry while results are loading triggers re-verification and discards stale records',
      () async {
        var monotonic = Duration.zero;
        var contextCalls = 0;
        final pendingResults = Completer<List<StudentEnrollmentDto>>();
        final repository = FakeRegistrationRepository(
          contextLoader: () async {
            contextCalls++;
            if (contextCalls == 1) {
              return openContext(
                1,
                serverTime: instant,
                windowStartAt: instant.subtract(const Duration(hours: 1)),
                windowEndAt: instant.add(const Duration(seconds: 5)),
              );
            }
            return closedContext(
              serverTime: instant.add(const Duration(seconds: 6)),
            );
          },
          resultLoader: (_) => pendingResults.future,
        );
        final controller = RegistrationController(
          repository,
          elapsed: () => monotonic,
        );
        final future = controller.loadContext();
        await Future<void>.delayed(Duration.zero);
        expect(controller.resultsLoading, isTrue);

        monotonic += const Duration(seconds: 6);
        pendingResults.complete([enrollment(1, 1)]);
        await future;

        expect(contextCalls, 2);
        expect(controller.window.status, RegistrationWindowStatus.closed);
        expect(controller.results, isNull);
        controller.dispose();
      },
    );

    test(
      're-verifies and locks module when getMyRegistrations throws REGISTRATION_CLOSED or MULTIPLE_OPEN_TERMS',
      () async {
        for (final scenario in [
          (
            'REGISTRATION_CLOSED',
            closedContext(serverTime: instant),
            RegistrationWindowStatus.closed,
          ),
          (
            'MULTIPLE_OPEN_TERMS',
            multipleOpenContext(serverTime: instant),
            RegistrationWindowStatus.multipleOpenTerms,
          ),
        ]) {
          var contextCalls = 0;
          final repository = FakeRegistrationRepository(
            contextLoader: () async => ++contextCalls == 1
                ? openContext(1, serverTime: instant)
                : scenario.$2,
            resultLoader: (_) async => throw AppException(
              code: scenario.$1,
              message: 'Window changed',
            ),
          );
          final controller = RegistrationController(repository);
          await controller.loadContext();
          expect(contextCalls, 2);
          expect(controller.window.status, scenario.$3);
          expect(controller.results, isNull);
          expect(controller.resultsError, isNull);
          controller.dispose();
        }
      },
    );

    test(
      'breaks loop cleanly if backend stays OPEN while getMyRegistrations returns REGISTRATION_CLOSED',
      () async {
        var contextCalls = 0;
        var resultCalls = 0;
        final repository = FakeRegistrationRepository(
          contextLoader: () async {
            contextCalls++;
            return openContext(1, serverTime: instant);
          },
          resultLoader: (_) async {
            resultCalls++;
            throw AppException(
              code: 'REGISTRATION_CLOSED',
              message: 'Closed on read',
            );
          },
        );
        final controller = RegistrationController(repository);
        await controller.loadContext();
        expect(contextCalls, 2);
        expect(resultCalls, 2);
        expect(controller.window.status, RegistrationWindowStatus.closed);
        expect(controller.results, isNull);
        controller.dispose();
      },
    );

    test(
      'old response cannot replace results after open term changes or late context arrives',
      () async {
        final firstResults = Completer<List<StudentEnrollmentDto>>();
        var nextTerm = false;
        final repository = FakeRegistrationRepository(
          contextLoader: () async => nextTerm
              ? openContext(2, serverTime: instant)
              : openContext(1, serverTime: instant),
          resultLoader: (id) =>
              id == 1 ? firstResults.future : Future.value([enrollment(2, 2)]),
        );
        final controller = RegistrationController(repository);
        final firstLoad = controller.loadContext();
        await Future<void>.delayed(Duration.zero);
        nextTerm = true;
        await controller.loadContext();
        firstResults.complete([enrollment(1, 1)]);
        await firstLoad;
        expect(controller.activeTerm?.id, 2);
        expect(controller.results!.active.single.enrollmentId, 2);
        controller.dispose();
      },
    );

    test(
      'late context response is discarded after newer context request',
      () async {
        final firstContext = Completer<RegistrationContextDto>();
        final secondContext = Completer<RegistrationContextDto>();
        var calls = 0;
        final repository = FakeRegistrationRepository(
          contextLoader: () =>
              ++calls == 1 ? firstContext.future : secondContext.future,
          resultLoader: (id) async => [enrollment(id, id)],
        );
        final controller = RegistrationController(
          repository,
          requestTimeout: Duration.zero,
        );
        final firstRun = controller.loadContext();
        await Future<void>.delayed(Duration.zero);
        expect(controller.contextLoading, isFalse);
        expect(controller.contextError, contains('quá thời gian chờ'));

        final secondRun = controller.refresh();
        secondContext.complete(openContext(2, serverTime: instant));
        await secondRun;
        firstContext.complete(openContext(1, serverTime: instant));
        await firstRun;

        expect(controller.activeTerm?.id, 2);
        expect(controller.results?.active.single.enrollmentId, 2);
        expect(repository.requestedTerms, [2]);
        controller.dispose();
      },
    );

    for (final lateError in [false, true]) {
      test(
        'timeout retry ignores late ${lateError ? 'error' : 'response'}',
        () async {
          final first = Completer<List<StudentEnrollmentDto>>();
          final second = Completer<List<StudentEnrollmentDto>>();
          var calls = 0;
          final repository = FakeRegistrationRepository(
            contextLoader: () async => openContext(1, serverTime: instant),
            resultLoader: (_) => ++calls == 1 ? first.future : second.future,
          );
          final controller = RegistrationController(
            repository,
            requestTimeout: Duration.zero,
          );
          await controller.loadContext();
          await Future<void>.delayed(Duration.zero);
          expect(controller.resultsLoading, isFalse);
          expect(controller.resultsError, contains('quá thời gian chờ'));
          expect(controller.results, isNull);

          final retry = controller.refresh();
          second.complete([enrollment(2, 1)]);
          await retry;
          expect(controller.results!.active.single.enrollmentId, 2);
          expect(controller.results!.activeCredits, 3);
          if (lateError) {
            first.completeError(Exception('old request'));
          } else {
            first.complete([enrollment(1, 1)]);
          }
          await Future<void>.delayed(Duration.zero);
          expect(controller.results!.active.single.enrollmentId, 2);
          expect(controller.resultsError, isNull);
          expect(calls, 2);
          controller.dispose();
        },
      );
    }

    test(
      'overlapping refresh calls are ignored; later refresh still works',
      () async {
        final first = Completer<List<StudentEnrollmentDto>>();
        var repositoryCalls = 0;
        final repository = FakeRegistrationRepository(
          contextLoader: () async => openContext(1, serverTime: instant),
          resultLoader: (_) => repositoryCalls++ == 0
              ? first.future
              : Future.value([enrollment(2, 1)]),
        );
        final controller = RegistrationController(repository);
        final firstLoad = controller.loadContext();
        await Future<void>.delayed(Duration.zero);
        expect(controller.resultsLoading, isTrue);
        await controller.refresh();
        await controller.refresh();
        expect(repository.requestedTerms, [1]);
        first.complete([enrollment(1, 1)]);
        await firstLoad;
        expect(controller.results!.active.single.enrollmentId, 1);
        await controller.refresh();
        expect(repository.requestedTerms, [1, 1]);
        expect(controller.results!.active.single.enrollmentId, 2);
        controller.dispose();
      },
    );

    test('disposed controller ignores a late response', () async {
      final pending = Completer<RegistrationContextDto>();
      final repository = FakeRegistrationRepository(
        contextLoader: () => pending.future,
        resultLoader: (_) async => [],
      );
      final controller = RegistrationController(repository);
      final request = controller.loadContext();
      controller.dispose();
      pending.complete(openContext(1, serverTime: instant));
      await request;
      expect(repository.requestedTerms, isEmpty);
    });

    test('context and result errors have separate retries', () async {
      var contextFailure = true;
      var resultFailure = true;
      final repository = FakeRegistrationRepository(
        contextLoader: () async {
          if (contextFailure) {
            throw Exception('network');
          }
          return openContext(1, serverTime: instant);
        },
        resultLoader: (_) async {
          if (resultFailure) {
            throw AppException(code: 'STUDENT_INACTIVE', message: 'Blocked');
          }
          return [];
        },
      );
      final controller = RegistrationController(repository);
      await controller.loadContext();
      expect(controller.contextError, isNotNull);
      contextFailure = false;
      await controller.loadContext();
      await Future<void>.delayed(Duration.zero);
      expect(controller.resultsError, contains('trạng thái được đăng ký'));
      resultFailure = false;
      await controller.refresh();
      expect(controller.results!.isEmpty, isTrue);
      controller.dispose();
    });

    test(
      'refresh checks context again and clears previous results when closed',
      () async {
        var closed = false;
        final repository = FakeRegistrationRepository(
          contextLoader: () async => closed
              ? closedContext(serverTime: instant)
              : openContext(1, serverTime: instant),
          resultLoader: (_) async => [enrollment(1, 1)],
        );
        final controller = RegistrationController(repository);
        await controller.loadContext();
        expect(controller.results!.activeCredits, 3);
        closed = true;
        await controller.refresh();
        expect(controller.window.status, RegistrationWindowStatus.closed);
        expect(controller.results, isNull);
        expect(repository.requestedTerms, [1]);
        controller.dispose();
      },
    );
  });

  group('StudentRegistrationScreen widget tests', () {
    testWidgets('đợt 2 vẫn hiện kết quả phase 1 nhưng khóa hủy và đổi lớp', (
      tester,
    ) async {
      final phase1 = enrollment(1, 1);
      phase1.section.teachingPhase = 1;
      final phase2 = enrollment(2, 1);
      final model = RegistrationViewModel([phase1, phase2], 1);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: RegistrationResultsSection(
                model: model,
                canEditPhase: (phase) => phase == 2,
                onCancel: (_) {},
                onSwitchSection: (_) {},
              ),
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('f17-active-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('f17-active-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('f17-cancel-btn-1')), findsNothing);
      expect(find.byKey(const ValueKey('f17-switch-btn-1')), findsNothing);
      expect(find.byKey(const ValueKey('f17-cancel-btn-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('f17-switch-btn-2')), findsOneWidget);
    });

    testWidgets(
      'shows INITIAL and ADJUSTMENT window metadata without dropdown',
      (
        tester,
      ) async {
        var windowType = 'INITIAL';
        final repository = FakeRegistrationRepository(
          contextLoader: () async => openContext(
            1,
            windowType: windowType,
            serverTime: instant,
            windowStartAt: instant.subtract(const Duration(hours: 1)),
            windowEndAt: instant.add(const Duration(hours: 2)),
          ),
          resultLoader: (_) async => [enrollment(1, 1)],
        );
        await tester.pumpWidget(
          MaterialApp(home: StudentRegistrationScreen(repository: repository)),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('f17-active-term')), findsOneWidget);
        expect(find.textContaining('Đợt đăng ký 1'), findsOneWidget);
        expect(find.byType(DropdownButtonFormField<int>), findsNothing);

        windowType = 'ADJUSTMENT';
        await tester.tap(find.byKey(const ValueKey('f17-refresh')));
        await tester.pumpAndSettle();
        expect(find.textContaining('Đợt đăng ký 2'), findsOneWidget);
      },
    );

    testWidgets(
      'exact inclusive end boundary avoids continuous timer/request loop',
      (tester) async {
        final end = instant;
        final repository = FakeRegistrationRepository(
          contextLoader: () async => openContext(
            1,
            serverTime: end,
            windowStartAt: end.subtract(const Duration(hours: 1)),
            windowEndAt: end,
          ),
          resultLoader: (_) async => [enrollment(1, 1)],
        );
        await tester.pumpWidget(
          MaterialApp(
            home: StudentRegistrationScreen(
              repository: repository,
              elapsed: () => Duration.zero,
            ),
          ),
        );
        await tester.pumpAndSettle();
        // Should do at most initial + 1 boundary re-check, never spin endlessly.
        expect(repository.contextCalls, 2);
        expect(find.text('3 tín chỉ'), findsOneWidget);
      },
    );

    testWidgets('end timer closes visible results and ignores late response', (
      tester,
    ) async {
      var closed = false;
      final pending = Completer<List<StudentEnrollmentDto>>();
      final repository = FakeRegistrationRepository(
        contextLoader: () async => closed
            ? closedContext(serverTime: instant.add(const Duration(seconds: 6)))
            : openContext(
                1,
                serverTime: instant,
                windowStartAt: instant.subtract(const Duration(hours: 1)),
                windowEndAt: instant.add(const Duration(seconds: 5)),
              ),
        resultLoader: (_) => pending.future,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: StudentRegistrationScreen(repository: repository),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('f17-results-loading')), findsOneWidget);
      closed = true;
      await tester.pump(const Duration(seconds: 6));
      await tester.pump();
      expect(find.byKey(const ValueKey('f17-window-closed')), findsOneWidget);
      expect(find.text('0 tín chỉ'), findsNothing);
      pending.complete([enrollment(1, 1)]);
      await tester.pump();
      expect(find.text('3 tín chỉ'), findsNothing);
      expect(repository.requestedTerms, [1]);
    });

    testWidgets(
      'resume revalidates a closed window and disposes timer safely',
      (
        tester,
      ) async {
        var monotonic = Duration.zero;
        var closed = false;
        final repository = FakeRegistrationRepository(
          contextLoader: () async => closed
              ? closedContext(
                  serverTime: instant.add(const Duration(seconds: 6)),
                )
              : openContext(
                  1,
                  serverTime: instant,
                  windowStartAt: instant.subtract(const Duration(hours: 1)),
                  windowEndAt: instant.add(const Duration(seconds: 5)),
                ),
          resultLoader: (_) async => [enrollment(1, 1)],
        );
        await tester.pumpWidget(
          MaterialApp(
            home: StudentRegistrationScreen(
              repository: repository,
              elapsed: () => monotonic,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('3 tín chỉ'), findsOneWidget);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        monotonic += const Duration(seconds: 6);
        closed = true;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('f17-window-closed')), findsOneWidget);
        expect(find.text('3 tín chỉ'), findsNothing);
        expect(repository.requestedTerms, [1]);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 10));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('shows only official results and GV label on narrow viewport', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = FakeRegistrationRepository(
        contextLoader: () async => openContext(1, serverTime: instant),
        resultLoader: (_) async => [
          enrollment(
            1,
            1,
            lecturerName: 'TS. Trần Thị Minh',
            timetable: [
              TimetableSlotDto(
                dayOfWeek: 1,
                startPeriod: 1,
                endPeriod: 3,
                room: 'A101',
              ),
            ],
          ),
          enrollment(2, 1, official: false, status: 'CANCELLED'),
        ],
      );
      await tester.pumpWidget(
        MaterialApp(home: StudentRegistrationScreen(repository: repository)),
      );
      await tester.pumpAndSettle();
      expect(find.text('3 tín chỉ'), findsOneWidget);
      expect(find.text('Đã đăng ký'), findsOneWidget);
      expect(find.byKey(const ValueKey('f17-card-status-2')), findsNothing);
      expect(find.text('GV: TS. Trần Thị Minh'), findsOneWidget);
      expect(find.textContaining('Thứ Hai'), findsOneWidget);
      expect(find.byKey(const ValueKey('f17-history-2')), findsNothing);
      expect(find.textContaining('Lịch sử đăng ký'), findsNothing);
      expect(find.byType(DropdownButtonFormField<int>), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty result shows zero credits and refresh reloads', (
      tester,
    ) async {
      final repository = FakeRegistrationRepository(
        contextLoader: () async => openContext(1, serverTime: instant),
        resultLoader: (_) async => [],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: StudentRegistrationScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('0 tín chỉ'), findsOneWidget);
      expect(
        find.text('Chưa có học phần đăng ký trong học kỳ này.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('f17-refresh')));
      await tester.pumpAndSettle();
      expect(repository.requestedTerms, [1, 1]);
    });

    testWidgets('inconsistent DTO hides total and recovers on retry', (
      tester,
    ) async {
      var calls = 0;
      final repository = FakeRegistrationRepository(
        contextLoader: () async => openContext(1, serverTime: instant),
        resultLoader: (_) async => ++calls == 1
            ? [enrollment(1, 1, status: 'COMPLETED')]
            : [enrollment(2, 1)],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: StudentRegistrationScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f17-results-error')), findsOneWidget);
      expect(
        find.text('Dữ liệu đăng ký chưa nhất quán. Vui lòng thử tải lại.'),
        findsOneWidget,
      );
      expect(find.text('0 tín chỉ'), findsNothing);
      expect(find.text('3 tín chỉ'), findsNothing);
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('3 tín chỉ'), findsOneWidget);
      expect(find.byKey(const ValueKey('f17-results-error')), findsNothing);
    });

    testWidgets('timeout retry keeps new UI data after old response arrives', (
      tester,
    ) async {
      final oldRequest = Completer<List<StudentEnrollmentDto>>();
      var calls = 0;
      final repository = FakeRegistrationRepository(
        contextLoader: () async => openContext(1, serverTime: instant),
        resultLoader: (_) => ++calls == 1
            ? oldRequest.future
            : Future.value([enrollment(2, 1), enrollment(3, 1)]),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: StudentRegistrationScreen(repository: repository),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('f17-results-loading')), findsOneWidget);
      await tester.pump(const Duration(seconds: 20));
      await tester.pump();
      expect(find.byKey(const ValueKey('f17-results-error')), findsOneWidget);
      expect(find.text('0 tín chỉ'), findsNothing);
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('6 tín chỉ'), findsOneWidget);
      oldRequest.complete([enrollment(1, 1)]);
      await tester.pumpAndSettle();
      expect(find.text('6 tín chỉ'), findsOneWidget);
      expect(find.textContaining('LỚP-HỌC-PHẦN-1'), findsNothing);
      expect(calls, 2);
    });

    testWidgets('loading states never display zero or stale results', (
      tester,
    ) async {
      final pendingContext = Completer<RegistrationContextDto>();
      final pendingResults = Completer<List<StudentEnrollmentDto>>();
      final repository = FakeRegistrationRepository(
        contextLoader: () => pendingContext.future,
        resultLoader: (_) => pendingResults.future,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: StudentRegistrationScreen(repository: repository),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('f17-terms-loading')), findsOneWidget);
      expect(find.text('0 tín chỉ'), findsNothing);
      expect(find.byKey(const ValueKey('f17-window-closed')), findsNothing);

      pendingContext.complete(openContext(1, serverTime: instant));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('f17-results-loading')), findsOneWidget);
      expect(find.text('0 tín chỉ'), findsNothing);
      pendingResults.complete([enrollment(1, 1)]);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f17-results-loading')), findsNothing);
      expect(find.text('3 tín chỉ'), findsOneWidget);
    });

    testWidgets('refresh clears old results when open term changes', (
      tester,
    ) async {
      final second = Completer<List<StudentEnrollmentDto>>();
      var nextTerm = false;
      final repository = FakeRegistrationRepository(
        contextLoader: () async => nextTerm
            ? openContext(2, serverTime: instant)
            : openContext(1, serverTime: instant),
        resultLoader: (id) =>
            id == 1 ? Future.value([enrollment(1, 1)]) : second.future,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: StudentRegistrationScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('LỚP-HỌC-PHẦN-1'), findsWidgets);
      expect(find.text('3 tín chỉ'), findsOneWidget);
      nextTerm = true;
      await tester.tap(find.byKey(const ValueKey('f17-refresh')));
      await tester.pump();
      expect(find.byKey(const ValueKey('f17-results-loading')), findsOneWidget);
      expect(find.text('3 tín chỉ'), findsNothing);
      expect(find.text('0 tín chỉ'), findsNothing);
      expect(find.textContaining('LỚP-HỌC-PHẦN-1'), findsNothing);
      second.complete([]);
      await tester.pumpAndSettle();
      expect(find.text('0 tín chỉ'), findsOneWidget);
    });

    for (final width in [390.0, 900.0]) {
      testWidgets('result cards fit a ${width.toInt()} px viewport', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repository = FakeRegistrationRepository(
          contextLoader: () async => openContext(1, serverTime: instant),
          resultLoader: (_) async => [
            enrollment(
              1,
              1,
              lecturerName: null,
              timetable: [
                TimetableSlotDto(
                  dayOfWeek: 7,
                  startPeriod: 1,
                  endPeriod: 3,
                  room: 'Phòng học dài ABC',
                ),
                TimetableSlotDto(
                  dayOfWeek: 4,
                  startPeriod: 5,
                  endPeriod: 7,
                  room: 'B101',
                ),
              ],
            ),
          ],
        );
        await tester.pumpWidget(
          MaterialApp(
            home: StudentRegistrationScreen(repository: repository),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Chủ Nhật'), findsOneWidget);
        expect(find.textContaining('Mã giảng viên'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('closed window and context error have distinct states', (
      tester,
    ) async {
      var fail = true;
      final repository = FakeRegistrationRepository(
        contextLoader: () async {
          if (fail) throw Exception('offline');
          return closedContext(serverTime: instant);
        },
        resultLoader: (_) async => [],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: StudentRegistrationScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f17-terms-error')), findsOneWidget);
      fail = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f17-window-closed')), findsOneWidget);
      expect(repository.requestedTerms, isEmpty);
    });

    testWidgets('inconsistent context DTO locks module cleanly with retry', (
      tester,
    ) async {
      var broken = true;
      final repository = FakeRegistrationRepository(
        contextLoader: () async => broken
            ? RegistrationContextDto(status: 'UNKNOWN', serverTime: instant)
            : openContext(1, serverTime: instant),
        resultLoader: (_) async => [enrollment(1, 1)],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: StudentRegistrationScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f17-terms-error')), findsOneWidget);
      expect(
        find.text('Dữ liệu đợt đăng ký chưa nhất quán. Vui lòng thử tải lại.'),
        findsOneWidget,
      );
      expect(repository.requestedTerms, isEmpty);

      broken = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('3 tín chỉ'), findsOneWidget);
    });

    testWidgets('result error retry rechecks context before reloading', (
      tester,
    ) async {
      var fail = true;
      var contextCalls = 0;
      final repository = FakeRegistrationRepository(
        contextLoader: () async {
          contextCalls++;
          return openContext(1, serverTime: instant);
        },
        resultLoader: (_) async {
          if (fail) throw Exception('offline');
          return [enrollment(1, 1)];
        },
      );
      await tester.pumpWidget(
        MaterialApp(
          home: StudentRegistrationScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f17-results-error')), findsOneWidget);
      fail = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(contextCalls, 2);
      expect(repository.requestedTerms, [1, 1]);
      expect(find.text('3 tín chỉ'), findsOneWidget);
    });

    testWidgets(
      'multiple open terms lock the module without requesting results',
      (tester) async {
        final repository = FakeRegistrationRepository(
          contextLoader: () async => multipleOpenContext(serverTime: instant),
          resultLoader: (_) async => [],
        );
        await tester.pumpWidget(
          MaterialApp(
            home: StudentRegistrationScreen(repository: repository),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f17-multiple-terms')),
          findsOneWidget,
        );
        expect(repository.requestedTerms, isEmpty);
        expect(find.byType(DropdownButtonFormField<int>), findsNothing);
      },
    );

    testWidgets('quick access opens the guarded F17 screen', (tester) async {
      final repository = FakeRegistrationRepository(
        contextLoader: () async => openContext(1, serverTime: instant),
        resultLoader: (_) async => [],
      );
      await tester.pumpWidget(
        StudentRegistrationRepositoryScope(
          repository: repository,
          child: const MaterialApp(
            home: Scaffold(
              body: StudentRegistrationQuickAccess(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Đăng ký học phần'));
      await tester.pumpAndSettle();
      expect(find.byType(StudentRegistrationScreen), findsOneWidget);
      expect(repository.requestedTerms, [1]);
    });

    testWidgets(
      'nonofficial records other than SECTION_CANCELLED never render in results',
      (tester) async {
        final records = [
          enrollment(1, 1, official: false, status: 'CANCELLED'),
          enrollment(2, 1, official: false, status: 'SECTION_CANCELLED'),
          enrollment(3, 1, official: false, status: 'COMPLETED'),
          enrollment(4, 1, official: false, status: 'ENROLLED'),
          enrollment(5, 1, official: false, status: 'OTHER'),
          enrollment(
            6,
            1,
            source: EnrollmentSource.autoAssigned,
            type: 'IMPROVEMENT',
          ),
          enrollment(7, 1),
        ];
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: RegistrationResultsSection(
                  model: RegistrationViewModel(records, 1),
                ),
              ),
            ),
          ),
        );
        expect(find.text('6 tín chỉ'), findsOneWidget);
        expect(find.text('Phân lớp tự động'), findsOneWidget);
        expect(find.text('Tự đăng ký'), findsOneWidget);
        expect(find.text('Học cải thiện'), findsOneWidget);
        expect(find.textContaining('Lịch sử đăng ký'), findsNothing);
        // SECTION_CANCELLED renders in its dedicated notice section.
        expect(
          find.byKey(const ValueKey('f17-section-cancelled-section')),
          findsOneWidget,
        );
        expect(find.text('Lớp học phần đã bị hủy'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('f17-section-cancelled-2')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('f17-active-2')), findsNothing);
        // Other non-official records never render.
        for (final label in [
          'Đã hủy đăng ký',
          'Đăng ký đã kết thúc',
          'Đăng ký không còn hiệu lực',
          'Trạng thái: OTHER',
        ]) {
          expect(find.text(label), findsNothing);
        }
      },
    );

    test(
      'card review fixtures have distinct, matching course and section data',
      () {
        final records = f17CardFixtures();
        expect(records, hasLength(4));
        expect(
          records.map((record) => record.section.courseId).toSet(),
          hasLength(4),
        );
        expect(
          records.map((record) => record.section.courseCode).toSet(),
          hasLength(4),
        );
        expect(
          records.map((record) => record.section.id).toSet(),
          hasLength(4),
        );
        expect(
          records.map((record) => record.section.sectionCode).toSet(),
          hasLength(4),
        );
        expect(
          records.map((record) => record.section.courseName).toSet(),
          hasLength(4),
        );
        for (final record in records) {
          expect(
            record.section.sectionCode,
            startsWith('${record.section.courseCode}_'),
          );
        }
        expect(records.map((record) => record.source).toSet(), {
          EnrollmentSource.selfRegistered,
          EnrollmentSource.autoAssigned,
        });
        expect(
          records.any((record) => record.enrollmentType == 'IMPROVEMENT'),
          isTrue,
        );
        expect(records.last.section.timetable, hasLength(2));
        expect(records.last.section.lecturerName!.length, greaterThan(40));
      },
    );

    testWidgets(
      'result cards show GV, Email, fallback code, and requested labels only',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: RegistrationResultsSection(
                  model: RegistrationViewModel(f17CardFixtures(), 1),
                ),
              ),
            ),
          ),
        );
        expect(find.text('12 tín chỉ'), findsOneWidget);
        expect(find.text('Phân lớp tự động'), findsNWidgets(2));
        expect(find.text('Tự đăng ký'), findsNWidgets(2));
        expect(find.text('Học cải thiện'), findsOneWidget);
        expect(find.text('GV: TS. Nguyễn Văn An'), findsOneWidget);
        expect(find.textContaining('Email giảng viên:'), findsNWidgets(2));
        expect(find.text('Mã giảng viên: GV103'), findsOneWidget);
        expect(find.textContaining('D401'), findsOneWidget);
        expect(find.textContaining('E205'), findsOneWidget);
        for (final omitted in [
          'Mã học phần',
          'Đăng ký hiệu lực',
          'Đăng ký thông thường',
          'Đăng ký lúc',
        ]) {
          expect(find.textContaining(omitted), findsNothing);
        }
        expect(tester.takeException(), isNull);
      },
    );

    for (final width in [320.0, 390.0, 900.0]) {
      testWidgets(
        'long course keeps credits at top right at ${width.toInt()} px',
        (tester) async {
          tester.view.physicalSize = Size(width, 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final record = f17CardFixtures().last;
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(18),
                  child: RegistrationResultCard(enrollment: record),
                ),
              ),
            ),
          );
          final title = find.text(record.section.courseName);
          final badge = find.byKey(const ValueKey('f17-card-credits-104'));
          final card = find.byType(RegistrationResultCard);
          expect(
            (tester.getTopLeft(title).dy - tester.getTopLeft(badge).dy).abs(),
            lessThan(1),
          );
          expect(
            tester.getTopRight(badge).dx,
            lessThan(tester.getTopRight(card).dx),
          );
          expect(find.textContaining('SE431180_01CLC'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('role guard blocks non-students before screen loads', (
      tester,
    ) async {
      final repository = FakeRegistrationRepository(
        contextLoader: () async => openContext(1, serverTime: instant),
        resultLoader: (_) async => [],
      );
      await tester.pumpWidget(
        F01AuthScope(
          currentRole: F01Role.admin,
          authenticatedUser: const F01User(
            accountId: 1,
            role: F01Role.admin,
            status: 'ACTIVE',
          ),
          isServerMode: true,
          child: MaterialApp(
            home: F01RoleGuard(
              allowedRoles: const {F01Role.student},
              child: StudentRegistrationScreen(repository: repository),
            ),
          ),
        ),
      );
      expect(
        find.byKey(const ValueKey('f01-role-guard-blocked')),
        findsOneWidget,
      );
      expect(repository.requestedTerms, isEmpty);
    });

    testWidgets('role guard also blocks lecturer', (tester) async {
      final repository = FakeRegistrationRepository(
        contextLoader: () async => openContext(1, serverTime: instant),
        resultLoader: (_) async => [],
      );
      await tester.pumpWidget(
        F01AuthScope(
          currentRole: F01Role.lecturer,
          authenticatedUser: const F01User(
            accountId: 2,
            role: F01Role.lecturer,
            status: 'ACTIVE',
          ),
          isServerMode: true,
          child: MaterialApp(
            home: F01RoleGuard(
              allowedRoles: const {F01Role.student},
              child: StudentRegistrationScreen(repository: repository),
            ),
          ),
        ),
      );
      expect(
        find.byKey(const ValueKey('f01-role-guard-blocked')),
        findsOneWidget,
      );
      expect(repository.requestedTerms, isEmpty);
    });

    testWidgets('real Student Dashboard opens F17 once and returns', (
      tester,
    ) async {
      final gateway = FakeRegistrationAuthGateway(initialUser: studentA);
      final repository = FakeRegistrationRepository(
        contextLoader: () async => openContext(1, serverTime: instant),
        resultLoader: (_) async => [enrollment(1, 1)],
      );
      await tester.pumpWidget(
        StudentRegistrationRepositoryScope(
          repository: repository,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(StudentDashboard), findsOneWidget);
      expect(find.text('Trạng thái đăng ký học phần'), findsOneWidget);
      await openRegistrationFromDashboard(tester);
      await tester.pumpAndSettle();
      expect(find.byType(SharedAppHeader), findsOneWidget);
      expect(find.text('3 tín chỉ'), findsOneWidget);
      expect(repository.requestedTerms, [1]);
      expect(find.byKey(const ValueKey('f17-back')), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(StudentDashboard), findsOneWidget);
      expect(find.text('Trạng thái đăng ký học phần'), findsOneWidget);
    });

    testWidgets(
      'logout during F17 request removes route and ignores late data',
      (
        tester,
      ) async {
        final gateway = FakeRegistrationAuthGateway(initialUser: studentA);
        final pendingA = Completer<List<StudentEnrollmentDto>>();
        final repository = FakeRegistrationRepository(
          contextLoader: () async => openContext(1, serverTime: instant),
          resultLoader: (_) => pendingA.future,
        );
        await tester.pumpWidget(
          StudentRegistrationRepositoryScope(
            repository: repository,
            child: SmartCourseApp(f01Gateway: gateway),
          ),
        );
        await tester.pumpAndSettle();
        await openRegistrationFromDashboard(tester);
        expect(
          find.byKey(const ValueKey('f17-results-loading')),
          findsOneWidget,
        );
        final screenContext = tester.element(
          find.byType(StudentRegistrationScreen),
        );
        await F01AuthScope.maybeOf(screenContext)!.authController!.signOut();
        await tester.pumpAndSettle();
        expect(find.byType(LoginDemoScreen), findsOneWidget);
        expect(find.byType(StudentRegistrationScreen), findsNothing);
        pendingA.complete([enrollment(101, 1)]);
        await tester.pumpAndSettle();
        expect(find.textContaining('LỚP-HỌC-PHẦN-101'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('account switch isolates late A response from B results', (
      tester,
    ) async {
      final gateway = FakeRegistrationAuthGateway(initialUser: studentA);
      final pendingA = Completer<List<StudentEnrollmentDto>>();
      final repository = FakeRegistrationRepository(
        contextLoader: () async => openContext(1, serverTime: instant),
        resultLoader: (_) => gateway.currentUser?.accountId == 101
            ? pendingA.future
            : Future.value([enrollment(201, 1), enrollment(202, 1)]),
      );
      await tester.pumpWidget(
        StudentRegistrationRepositoryScope(
          repository: repository,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();
      await openRegistrationFromDashboard(tester);
      final screenContext = tester.element(
        find.byType(StudentRegistrationScreen),
      );
      final auth = F01AuthScope.maybeOf(screenContext)!.authController!;
      await auth.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(LoginDemoScreen), findsOneWidget);
      await auth.signIn(email: 'b@example.test', password: 'test');
      await tester.pumpAndSettle();
      expect(find.byType(StudentDashboard), findsOneWidget);
      await openRegistrationFromDashboard(tester);
      await tester.pumpAndSettle();
      expect(find.text('6 tín chỉ'), findsOneWidget);
      expect(find.textContaining('LỚP-HỌC-PHẦN-201'), findsWidgets);
      pendingA.complete([enrollment(101, 1)]);
      await tester.pumpAndSettle();
      expect(find.text('6 tín chỉ'), findsOneWidget);
      expect(find.textContaining('LỚP-HỌC-PHẦN-101'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('late A auth error cannot sign out Student B', (tester) async {
      final gateway = FakeRegistrationAuthGateway(initialUser: studentA);
      final pendingA = Completer<List<StudentEnrollmentDto>>();
      final repository = FakeRegistrationRepository(
        contextLoader: () async => openContext(1, serverTime: instant),
        resultLoader: (_) => gateway.currentUser?.accountId == 101
            ? pendingA.future
            : Future.value([enrollment(202, 1)]),
      );
      await tester.pumpWidget(
        StudentRegistrationRepositoryScope(
          repository: repository,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();
      await openRegistrationFromDashboard(tester);
      final context = tester.element(find.byType(StudentRegistrationScreen));
      final auth = F01AuthScope.maybeOf(context)!.authController!;
      await auth.signOut();
      await tester.pumpAndSettle();
      await auth.signIn(email: 'b@example.test', password: 'test');
      await tester.pumpAndSettle();
      await openRegistrationFromDashboard(tester);
      await tester.pumpAndSettle();
      pendingA.completeError(
        AppException(
          code: 'AUTH_REQUIRED',
          message: 'Old session expired',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(StudentRegistrationScreen), findsOneWidget);
      expect(find.text('3 tín chỉ'), findsOneWidget);
      expect(gateway.signOutCalls, 1);
      expect(gateway.currentUser?.accountId, 202);
      expect(tester.takeException(), isNull);
    });

    testWidgets('official auth error through F17 wrapper ends the session', (
      tester,
    ) async {
      final gateway = FakeRegistrationAuthGateway(initialUser: studentA);
      var calls = 0;
      final repository = FakeRegistrationRepository(
        contextLoader: () async => openContext(1, serverTime: instant),
        resultLoader: (_) async {
          if (++calls == 1) return [enrollment(1, 1)];
          throw AppException(code: 'AUTH_REQUIRED', message: 'Unauthorized');
        },
      );
      await tester.pumpWidget(
        StudentRegistrationRepositoryScope(
          repository: repository,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();
      await openRegistrationFromDashboard(tester);
      await tester.pumpAndSettle();
      expect(find.text('3 tín chỉ'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('f17-refresh')));
      await tester.pumpAndSettle();
      expect(find.byType(LoginDemoScreen), findsOneWidget);
      expect(find.byType(StudentRegistrationScreen), findsNothing);
      expect(find.text('3 tín chỉ'), findsNothing);
      expect(gateway.signOutCalls, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('official auth error on getRegistrationContext ends session', (
      tester,
    ) async {
      final gateway = FakeRegistrationAuthGateway(initialUser: studentA);
      final pending = Completer<RegistrationContextDto>();
      final repository = FakeRegistrationRepository(
        contextLoader: () => pending.future,
        resultLoader: (_) async => [],
      );
      await tester.pumpWidget(
        StudentRegistrationRepositoryScope(
          repository: repository,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pump();
      await openRegistrationFromDashboard(tester);
      pending.completeError(
        AppException(code: 'AUTH_REQUIRED', message: 'Expired'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginDemoScreen), findsOneWidget);
      expect(find.byType(StudentRegistrationScreen), findsNothing);
      expect(gateway.signOutCalls, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('RegistrationResultCard courseCode display (SCRC-48)', () {
    testWidgets(
      'displays courseCode distinctly from sectionCode and preserves all card fields',
      (tester) async {
        final record = f17CardFixtures().first;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: RegistrationResultCard(enrollment: record)),
          ),
        );

        final courseCodeFinder = find.byKey(
          ValueKey('f17-card-course-code-${record.enrollmentId}'),
        );
        final sectionCodeFinder = find.byKey(
          ValueKey('f17-card-section-code-${record.enrollmentId}'),
        );
        expect(courseCodeFinder, findsOneWidget);
        expect(sectionCodeFinder, findsOneWidget);
        expect(
          find.text('Mã môn: ${record.section.courseCode}', findRichText: true),
          findsOneWidget,
        );
        expect(
          find.text(
            'Mã LHP: ${record.section.sectionCode}',
            findRichText: true,
          ),
          findsOneWidget,
        );
        expect(find.text(record.section.courseName), findsOneWidget);
        expect(find.text('${record.section.credits} TC'), findsOneWidget);
        expect(
          find.text('Đợt giảng dạy: ${record.section.teachingPhase}'),
          findsOneWidget,
        );
        expect(find.text('Đã đăng ký'), findsOneWidget);
        expect(find.text('Phân lớp tự động'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders long courseCode and long courseName on 320px viewport without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final base = f17CardFixtures()[3];
        final longRecord = base.copyWith(
          section: base.section.copyWith(
            courseCode: 'SE431180_EXTENDED_CURRICULUM_CODE_2026',
            sectionCode: 'SE431180_01CLC_NHOM_THUC_HANH_SO_1',
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: RegistrationResultCard(
                  enrollment: longRecord,
                  onSwitchSection: () {},
                  onCancel: () {},
                ),
              ),
            ),
          ),
        );

        expect(
          find.text(
            'Mã môn: ${longRecord.section.courseCode}',
            findRichText: true,
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'Mã LHP: ${longRecord.section.sectionCode}',
            findRichText: true,
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('TASK 30.2 — SECTION_CANCELLED handling (Bug 8)', () {
    testWidgets(
      'displays active and SECTION_CANCELLED separately, excludes cancelled credits and actions',
      (tester) async {
        final active = enrollment(10, 1).copyWith(
          section: enrollment(10, 1).section.copyWith(
            courseCode: 'IT001',
            courseName: 'Nhập môn lập trình',
            sectionCode: 'IT001-01',
            credits: 3,
          ),
        );
        final cancelled =
            enrollment(
              20,
              1,
              official: false,
              status: 'SECTION_CANCELLED',
              sectionStatus: 'CANCELLED',
            ).copyWith(
              cancelledAt: DateTime.utc(2026, 12, 2, 10, 30),
              section: enrollment(20, 1).section.copyWith(
                courseCode: 'SE401',
                courseName: 'Kiến trúc phần mềm',
                sectionCode: 'SE401-02',
                credits: 4,
                status: 'CANCELLED',
              ),
            );

        final model = RegistrationViewModel([active, cancelled], 1);
        expect(model.active.map((e) => e.enrollmentId), [10]);
        expect(model.sectionCancelled.map((e) => e.enrollmentId), [20]);
        expect(model.activeCredits, 3);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: RegistrationResultsSection(
                  model: model,
                  onSwitchSection: (_) {},
                  onCancel: (_) {},
                ),
              ),
            ),
          ),
        );

        expect(find.text('3 tín chỉ'), findsOneWidget);
        expect(find.byKey(const ValueKey('f17-active-10')), findsOneWidget);
        expect(find.byKey(const ValueKey('f17-active-20')), findsNothing);
        expect(
          find.byKey(const ValueKey('f17-section-cancelled-section')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('f17-section-cancelled-20')),
          findsOneWidget,
        );
        expect(find.text('Kiến trúc phần mềm'), findsOneWidget);
        expect(find.textContaining('SE401-02'), findsOneWidget);
        expect(find.text('Lớp học phần đã bị hủy'), findsOneWidget);
        expect(find.textContaining('Thời điểm hủy:'), findsOneWidget);
        // Active card has switch/cancel; cancelled notice card has neither.
        expect(find.byKey(const ValueKey('f17-switch-btn-10')), findsOneWidget);
        expect(find.byKey(const ValueKey('f17-cancel-btn-10')), findsOneWidget);
        expect(find.byKey(const ValueKey('f17-switch-btn-20')), findsNothing);
        expect(find.byKey(const ValueKey('f17-cancel-btn-20')), findsNothing);
      },
    );

    test(
      'controller rejects cancelRegistration and submitSectionSwitch on SECTION_CANCELLED',
      () async {
        final cancelled = enrollment(
          20,
          1,
          official: false,
          status: 'SECTION_CANCELLED',
          sectionStatus: 'CANCELLED',
        );
        var switchCalled = false;
        var cancelCalled = false;
        final repo = _TrackingRegistrationRepository(
          contextLoader: () async => openContext(1),
          resultLoader: (_) async => [cancelled],
          onSwitch: () => switchCalled = true,
          onCancel: () => cancelCalled = true,
        );
        final controller = RegistrationController(repo);
        addTearDown(controller.dispose);
        await controller.loadContext();

        final cancelOutcome = await controller.cancelRegistration(cancelled);
        expect(cancelOutcome.kind, CancelRegistrationResultKind.ignored);
        expect(cancelCalled, isFalse);

        final switchOutcome = await controller.submitSectionSwitch(
          current: cancelled,
          targetSectionId: 99,
        );
        expect(switchOutcome.kind, SwitchSectionResultKind.cancelled);
        expect(switchCalled, isFalse);
      },
    );

    test('meetingsForWeek excludes SECTION_CANCELLED enrollments', () {
      final activeTerm = AcademicTerm(
        id: 1,
        academicYear: '2026-2027',
        termName: 'HK1',
        status: 'ACTIVE',
        maxCreditsPerTerm: 24,
        startAt: DateTime(2026, 9, 1),
        endAt: DateTime(2026, 12, 31),
        phase1StartAt: DateTime(2026, 9, 1),
        phase1EndAt: DateTime(2026, 10, 31),
        phase2StartAt: DateTime(2026, 9, 1),
        phase2EndAt: DateTime(2026, 12, 31),
      );
      final slot = TimetableSlotDto(
        dayOfWeek: 1,
        startPeriod: 1,
        endPeriod: 3,
        room: 'A101',
      );
      final enrolled = enrollment(1, 1, timetable: [slot]);
      final cancelled = enrollment(
        2,
        1,
        official: false,
        status: 'SECTION_CANCELLED',
        sectionStatus: 'CANCELLED',
        timetable: [slot],
      );

      final meetings = meetingsForWeek(
        activeTerm,
        [enrolled, cancelled],
        DateTime(2026, 9, 7),
      );
      expect(meetings, hasLength(1));
      expect(meetings.single.section.id, 1);
    });

    testWidgets(
      'closed registration window hides previous active and SECTION_CANCELLED records',
      (tester) async {
        final repo = FakeRegistrationRepository(
          contextLoader: () async => closedContext(),
          resultLoader: (_) async => [
            enrollment(1, 1),
            enrollment(
              2,
              1,
              official: false,
              status: 'SECTION_CANCELLED',
              sectionStatus: 'CANCELLED',
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(home: StudentRegistrationScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('f17-window-closed')), findsOneWidget);
        expect(find.text('Lớp học phần đã bị hủy'), findsNothing);
        expect(find.byKey(const ValueKey('f17-active-1')), findsNothing);
        expect(repo.requestedTerms, isEmpty);
      },
    );

    testWidgets(
      'account switch clears previous student SECTION_CANCELLED data',
      (tester) async {
        var currentStudent = 'SV1';
        final repo = FakeRegistrationRepository(
          contextLoader: () async => openContext(1),
          resultLoader: (_) async => currentStudent == 'SV1'
              ? [
                  enrollment(
                    21,
                    1,
                    official: false,
                    status: 'SECTION_CANCELLED',
                    sectionStatus: 'CANCELLED',
                  ).copyWith(
                    section: enrollment(21, 1).section.copyWith(
                      courseName: 'Môn bị hủy của SV1',
                      sectionCode: 'SV1-CANCEL-01',
                      status: 'CANCELLED',
                    ),
                  ),
                ]
              : [
                  enrollment(31, 1).copyWith(
                    section: enrollment(31, 1).section.copyWith(
                      courseName: 'Môn hiệu lực của SV2',
                      sectionCode: 'SV2-ACTIVE-01',
                    ),
                  ),
                ],
        );

        const sv1 = F01User(
          accountId: 101,
          role: F01Role.student,
          status: 'ACTIVE',
          name: 'Sinh viên 1',
          studentCode: '22110001',
        );
        const sv2 = F01User(
          accountId: 202,
          role: F01Role.student,
          status: 'ACTIVE',
          name: 'Sinh viên 2',
          studentCode: '22110002',
        );

        Widget buildWithUser(F01User? user) => F01AuthScope(
          authenticatedUser: user,
          currentRole: user?.role,
          isServerMode: true,
          child: MaterialApp(home: StudentRegistrationScreen(repository: repo)),
        );

        await tester.pumpWidget(buildWithUser(sv1));
        await tester.pumpAndSettle();

        expect(find.text('Môn bị hủy của SV1'), findsOneWidget);
        expect(find.text('Lớp học phần đã bị hủy'), findsOneWidget);

        // Sign out SV1: previous student's cancelled data must clear.
        currentStudent = 'SV2';
        await tester.pumpWidget(buildWithUser(null));
        await tester.pumpAndSettle();

        expect(find.text('Môn bị hủy của SV1'), findsNothing);
        expect(find.text('Lớp học phần đã bị hủy'), findsNothing);

        // Sign in SV2: only SV2's active registration appears.
        await tester.pumpWidget(buildWithUser(sv2));
        await tester.pumpAndSettle();

        expect(find.text('Môn bị hủy của SV1'), findsNothing);
        expect(find.text('Lớp học phần đã bị hủy'), findsNothing);
        expect(find.text('Môn hiệu lực của SV2'), findsOneWidget);
      },
    );
  });
}

class _TrackingRegistrationRepository extends FakeRegistrationRepository {
  _TrackingRegistrationRepository({
    required super.contextLoader,
    required super.resultLoader,
    required this.onSwitch,
    required this.onCancel,
  });

  final VoidCallback onSwitch;
  final VoidCallback onCancel;

  @override
  Future<StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  ) {
    onSwitch();
    return super.switchSection(enrollmentId, targetSectionId);
  }

  @override
  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId) {
    onCancel();
    return super.cancelRegistration(enrollmentId);
  }
}
