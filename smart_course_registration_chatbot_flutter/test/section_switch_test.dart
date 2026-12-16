import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/smart_course_app.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/login_demo_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/data/student_registration_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/domain/registration_lecturer_formatter.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/registration_controller.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/registration_result_card.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/student_registration_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/switch_section_sheet.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/student_registration_repository_scope.dart';

AcademicTerm _term(int id, {DateTime? now}) {
  final t = (now ?? DateTime.utc(2026, 12, 2, 12)).toUtc();
  return AcademicTerm(
    id: id,
    academicYear: '2026-2027',
    termName: 'Học kỳ $id',
    status: 'ACTIVE',
    maxCreditsPerTerm: 24,
    startAt: DateTime.utc(2026, 9),
    endAt: DateTime.utc(2027, 1),
    phase1StartAt: DateTime.utc(2026, 9, 1),
    phase1EndAt: DateTime.utc(2026, 10, 31),
    phase2StartAt: DateTime.utc(2026, 11, 1),
    phase2EndAt: DateTime.utc(2027, 1, 31),
    round1SeniorStartAt: t.subtract(const Duration(days: 1)),
    round1JuniorStartAt: t.subtract(const Duration(days: 1)),
    round1EndAt: t.add(const Duration(days: 1)),
  );
}

RegistrationContextDto _openContext(
  int termId, {
  DateTime? serverTime,
  DateTime? windowEndAt,
  String windowType = 'INITIAL',
}) {
  final now = (serverTime ?? DateTime.utc(2026, 12, 2, 12)).toUtc();
  return RegistrationContextDto(
    status: 'OPEN',
    term: _term(termId, now: now),
    serverTime: now,
    roundNumber: windowType == 'INITIAL' ? 1 : 2,
    editablePhases: windowType == 'INITIAL' ? const [1, 2] : const [2],
    windowStartAt: now.subtract(const Duration(hours: 2)),
    windowEndAt: (windowEndAt ?? now.add(const Duration(hours: 2))).toUtc(),
  );
}

RegistrationContextDto _closedContext({DateTime? serverTime}) =>
    RegistrationContextDto(
      status: 'CLOSED',
      serverTime: (serverTime ?? DateTime.utc(2026, 12, 2, 12)).toUtc(),
    );

CourseSectionDto _section({
  required int id,
  required int courseId,
  required int termId,
  required String sectionCode,
  String status = 'OPEN',
  String? lecturerName = 'TS. Nguyễn Văn An',
  String lecturerCode = 'GV01',
  int capacity = 50,
  int availableSeats = 12,
  int dayOfWeek = 2,
  int startPeriod = 1,
  int endPeriod = 3,
  String room = 'A101',
}) => CourseSectionDto(
  id: id,
  sectionCode: sectionCode,
  courseId: courseId,
  courseCode: 'CS$courseId',
  courseName: 'Lập trình di động $courseId',
  credits: 3,
  termId: termId,
  academicYear: '2026-2027',
  termName: 'Học kỳ $termId',
  teachingPhase: 1,
  lecturerId: 1,
  lecturerCode: lecturerCode,
  lecturerName: lecturerName,
  capacity: capacity,
  minimumEnrollment: 5,
  reservedSeats: 0,
  currentEnrollment: capacity - availableSeats,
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
  EnrollmentSource source = EnrollmentSource.selfRegistered,
  bool isOfficial = true,
  String status = 'ENROLLED',
}) => StudentEnrollmentDto(
  enrollmentId: enrollmentId,
  section: section,
  status: status,
  isOfficial: isOfficial,
  enrollmentType: enrollmentType,
  source: source,
  registrationOrigin: RegistrationOrigin.adjust_1,
  registeredAt: DateTime.utc(2026, 12, 2, 10),
);

class FakeSwitchRepository implements StudentRegistrationRepository {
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
  RegistrationContextDto Function()? contextLoader;
  Future<RegistrationContextDto> Function()? asyncContextLoader;
  Future<List<StudentEnrollmentDto>> Function(int termId)? resultsLoader;
  Future<List<CourseSectionDto>> Function(int termId)? sectionsLoader;
  Future<StudentEnrollmentDto> Function(int enrollmentId, int targetSectionId)?
  switchHandler;

  int contextCalls = 0;
  int registrationCalls = 0;
  int availableSectionCalls = 0;
  final List<(int, int)> switchCalls = [];

  @override
  Future<RegistrationContextDto> getRegistrationContext() async {
    contextCalls++;
    if (asyncContextLoader != null) return asyncContextLoader!();
    return contextLoader?.call() ?? _openContext(1);
  }

  @override
  Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  }) => throw UnimplementedError();

  @override
  Future<StudentEnrollmentDto> registerSection(
    int sectionId, {
    String? enrollmentType,
  }) => throw UnimplementedError();

  @override
  Future<List<StudentEnrollmentDto>> getMyRegistrations(int termId) async {
    registrationCalls++;
    return await (resultsLoader?.call(termId) ?? Future.value(const []));
  }

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) async {
    availableSectionCalls++;
    return await (sectionsLoader?.call(termId) ?? Future.value(const []));
  }

  @override
  Future<StudentRegistrationPlanDto> getRegistrationPlan(int termId) async =>
      StudentRegistrationPlanDto(
        term: _openContext(termId).term!,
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
  Future<StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  ) async {
    switchCalls.add((enrollmentId, targetSectionId));
    return await switchHandler!(enrollmentId, targetSectionId);
  }

  @override
  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId) =>
      throw UnimplementedError();
}

class FakeSwitchAuthGateway implements F01SessionListenableGateway {
  FakeSwitchAuthGateway({F01User? initialUser})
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

Future<void> _openRegistrationDrawerItem(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byKey(const ValueKey('drawer-registration')));
  await tester.pumpAndSettle();
}

void main() {
  final instant = DateTime.utc(2026, 12, 2, 12);
  final currentSec = _section(
    id: 1001,
    courseId: 10,
    termId: 1,
    sectionCode: 'CS10_01',
    lecturerName: 'TS. Nguyễn Văn An',
  );
  final otherOpenSec = _section(
    id: 1002,
    courseId: 10,
    termId: 1,
    sectionCode: 'CS10_02',
    lecturerName: 'ThS. Lê Thị Bình',
    availableSeats: 8,
    dayOfWeek: 4,
    room: 'B202',
  );
  final fullSec = _section(
    id: 1003,
    courseId: 10,
    termId: 1,
    sectionCode: 'CS10_03',
    lecturerName: 'gv3@hcmute.edu.vn',
    availableSeats: 0,
    dayOfWeek: 5,
    room: 'C303',
  );

  test('đợt 2 chặn đổi lớp nguồn hoặc đích phase 1 trước RPC', () async {
    final sourcePhase1 = _enrollment(enrollmentId: 5001, section: currentSec);
    final targetPhase2 = otherOpenSec.copyWith(teachingPhase: 2);
    final repo = FakeSwitchRepository()
      ..contextLoader = (() => _openContext(1, windowType: 'ADJUSTMENT'))
      ..resultsLoader = ((_) async => [sourcePhase1])
      ..sectionsLoader = ((_) async => [targetPhase2]);
    final controller = RegistrationController(repo);
    addTearDown(controller.dispose);
    await controller.loadContext();
    final blockedSource = await controller.submitSectionSwitch(
      current: sourcePhase1,
      targetSectionId: targetPhase2.id,
    );
    expect(blockedSource.kind, SwitchSectionResultKind.cancelled);
    expect(repo.switchCalls, isEmpty);

    final sourcePhase2 = _enrollment(
      enrollmentId: 5002,
      section: currentSec.copyWith(teachingPhase: 2),
    );
    repo.sectionsLoader = (_) async => [otherOpenSec];
    await controller.loadSwitchCandidates(sourcePhase2);
    final blockedTarget = await controller.submitSectionSwitch(
      current: sourcePhase2,
      targetSectionId: otherOpenSec.id,
    );
    expect(blockedTarget.kind, SwitchSectionResultKind.confirmedRejected);
    expect(repo.switchCalls, isEmpty);
  });

  test('đợt 2 cho đổi giữa các lớp phase 2', () async {
    final source = _enrollment(
      enrollmentId: 5002,
      section: currentSec.copyWith(teachingPhase: 2),
    );
    final target = otherOpenSec.copyWith(teachingPhase: 2);
    final repo = FakeSwitchRepository()
      ..contextLoader = (() => _openContext(1, windowType: 'ADJUSTMENT'))
      ..resultsLoader = ((_) async => [source])
      ..sectionsLoader = ((_) async => [source.section, target])
      ..switchHandler = ((_, _) async =>
          _enrollment(enrollmentId: 5003, section: target));
    final controller = RegistrationController(repo);
    addTearDown(controller.dispose);
    await controller.loadContext();
    await controller.loadSwitchCandidates(source);
    final outcome = await controller.submitSectionSwitch(
      current: source,
      targetSectionId: target.id,
    );
    expect(outcome.kind, SwitchSectionResultKind.succeeded);
    expect(repo.switchCalls, [(5002, target.id)]);
  });

  group('F16 pure filtering & card button rules', () {
    test(
      'filterSwitchCandidates keeps only same course, same term, OPEN, excluding current',
      () {
        final current = _enrollment(enrollmentId: 5001, section: currentSec);
        final filtered = filterSwitchCandidates(
          [
            currentSec, // same sectionId -> exclude
            otherOpenSec, // valid
            fullSec, // OPEN but full -> keep in list (UI disables selection)
            _section(
              id: 1004,
              courseId: 10,
              termId: 1,
              sectionCode: 'CS10_04',
              status: 'CLOSED',
            ), // not OPEN -> exclude
            _section(
              id: 1005,
              courseId: 10,
              termId: 2,
              sectionCode: 'CS10_T2',
            ), // wrong term -> exclude
            _section(
              id: 2001,
              courseId: 20,
              termId: 1,
              sectionCode: 'CS20_01',
            ), // wrong course -> exclude
          ],
          current: current,
          activeTermId: 1,
        );

        expect(filtered.map((s) => s.id), [1002, 1003]);
      },
    );

    testWidgets(
      'Chuyển nhóm button appears only on official cards with no Cancel button',
      (tester) async {
        final official = _enrollment(enrollmentId: 5001, section: currentSec);
        final nonOfficial = _enrollment(
          enrollmentId: 5002,
          section: otherOpenSec,
          isOfficial: false,
          status: 'CANCELLED',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  RegistrationResultCard(
                    enrollment: official,
                    onSwitchSection: () {},
                  ),
                  RegistrationResultCard(
                    enrollment: nonOfficial,
                    onSwitchSection: () {},
                  ),
                ],
              ),
            ),
          ),
        );

        expect(
          find.byKey(const ValueKey('f17-switch-btn-5001')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('f17-switch-btn-5002')), findsNothing);
        expect(find.text('Chuyển nhóm'), findsOneWidget);
        expect(find.text('C. Nhóm'), findsNothing);
        expect(find.textContaining('Hủy'), findsNothing);
      },
    );
  });

  group('F16 Bottom Sheet & RPC switching flows', () {
    testWidgets(
      'opens sheet, handles loading/error/retry/empty, disables full group, and closes with X',
      (tester) async {
        var failSections = true;
        var emptySections = false;
        final pendingSections = Completer<List<CourseSectionDto>>();
        var firstLoad = true;

        final repo = FakeSwitchRepository()
          ..contextLoader = (() => _openContext(1, serverTime: instant))
          ..resultsLoader = ((_) async => [
            _enrollment(enrollmentId: 5001, section: currentSec),
          ])
          ..sectionsLoader = ((_) {
            if (firstLoad) {
              firstLoad = false;
              return pendingSections.future;
            }
            if (failSections) return Future.error(Exception('network'));
            if (emptySections) return Future.value([currentSec]);
            return Future.value([currentSec, otherOpenSec, fullSec]);
          });

        await tester.pumpWidget(
          MaterialApp(home: StudentRegistrationScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        final switchBtn2 = find.byKey(const ValueKey('f17-switch-btn-5001'));
        await tester.ensureVisible(switchBtn2);
        await tester.tap(switchBtn2);
        await tester.pump();
        await tester.pump();

        expect(find.text('Chuyển nhóm học phần'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('f16-current-section')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('f16-candidates-loading')),
          findsOneWidget,
        );
        // Never pre-select any candidate.
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('f16-confirm-switch')),
              )
              .onPressed,
          isNull,
        );

        // Fail -> show error & retry.
        pendingSections.completeError(Exception('offline'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f16-candidates-error')),
          findsOneWidget,
        );

        // Retry with empty candidates.
        failSections = false;
        emptySections = true;
        await tester.tap(find.byKey(const ValueKey('f16-candidates-retry')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f16-candidates-empty')),
          findsOneWidget,
        );

        // Re-open with valid + full candidate.
        await tester.tap(find.byKey(const ValueKey('f16-close')));
        await tester.pumpAndSettle();
        expect(find.text('Chuyển nhóm học phần'), findsNothing);

        emptySections = false;
        await tester.ensureVisible(switchBtn2);
        await tester.tap(switchBtn2);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f16-candidate-1002')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('f16-candidate-1003')),
          findsOneWidget,
        );
        expect(find.text('Hết chỗ · 50/50'), findsOneWidget);
        expect(find.text('Còn 8/50 chỗ'), findsOneWidget);

        // Tapping full section 1003 keeps confirm disabled.
        await tester.ensureVisible(
          find.byKey(const ValueKey('f16-candidate-1003')),
        );
        await tester.tap(find.byKey(const ValueKey('f16-candidate-1003')));
        await tester.pump();
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('f16-confirm-switch')),
              )
              .onPressed,
          isNull,
        );
      },
    );

    testWidgets(
      'does NOT block conflicting schedule locally; submits exact enrollmentId & targetSectionId and guards double-submit',
      (tester) async {
        // Other enrolled course uses same dayOfWeek=4, start=1, end=3 as otherOpenSec!
        final otherCourseSec = _section(
          id: 9001,
          courseId: 99,
          termId: 1,
          sectionCode: 'CS99_01',
          dayOfWeek: 4,
          startPeriod: 1,
          endPeriod: 3,
          room: 'D101',
        );
        final switchCompleter = Completer<StudentEnrollmentDto>();
        var switched = false;

        final repo = FakeSwitchRepository()
          ..contextLoader = (() => _openContext(1, serverTime: instant))
          ..resultsLoader = ((_) async => [
            _enrollment(enrollmentId: 5001, section: currentSec),
            _enrollment(enrollmentId: 6001, section: otherCourseSec),
          ])
          ..sectionsLoader = ((_) async => [
            currentSec,
            otherOpenSec,
            otherCourseSec,
          ])
          ..switchHandler = (enrollmentId, targetId) {
            return switchCompleter.future;
          };

        await tester.pumpWidget(
          MaterialApp(home: StudentRegistrationScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        final switchBtn2 = find.byKey(const ValueKey('f17-switch-btn-5001'));
        await tester.ensureVisible(switchBtn2);
        await tester.tap(switchBtn2);
        await tester.pumpAndSettle();

        // Candidate 1002 overlaps schedule locally with CS99_01 yet MUST stay selectable.
        await tester.ensureVisible(
          find.byKey(const ValueKey('f16-candidate-1002')),
        );
        await tester.tap(find.byKey(const ValueKey('f16-candidate-1002')));
        await tester.pump();
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('f16-confirm-switch')),
              )
              .onPressed,
          isNotNull,
        );

        await tester.tap(find.byKey(const ValueKey('f16-confirm-switch')));
        await tester.pump();
        await tester.pump();

        // In flight: button disabled so tapping again does NOT double-submit.
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('f16-confirm-switch')),
              )
              .onPressed,
          isNull,
        );
        await tester.tap(
          find.byKey(const ValueKey('f16-confirm-switch')),
          warnIfMissed: false,
        );
        await tester.pump();
        expect(repo.switchCalls, [(5001, 1002)]);

        switched = true;
        final updated = _enrollment(
          enrollmentId: 7001,
          section: otherOpenSec,
          source: EnrollmentSource.selfRegistered,
        );
        repo.resultsLoader = (_) async => switched
            ? [
                updated,
                _enrollment(enrollmentId: 6001, section: otherCourseSec),
              ]
            : const [];
        switchCompleter.complete(updated);
        await tester.pumpAndSettle();

        expect(find.text('Chuyển nhóm học phần'), findsNothing);
        expect(find.textContaining('CS10_02'), findsWidgets);
        // Credits remain 6 (no double counting).
        expect(find.text('6 tín chỉ'), findsOneWidget);
        expect(
          find.text('Đã chuyển sang nhóm CS10_02 thành công.'),
          findsOneWidget,
        );
      },
    );

    for (final caseSpec in [
      ('REGULAR', EnrollmentSource.selfRegistered),
      ('REGULAR', EnrollmentSource.autoAssigned),
      ('IMPROVEMENT', EnrollmentSource.selfRegistered),
    ]) {
      testWidgets(
        'switches ${caseSpec.$1}/${caseSpec.$2.name}, updates enrollmentId and preserves enrollmentType',
        (tester) async {
          var switched = false;
          final initial = _enrollment(
            enrollmentId: 5001,
            section: currentSec,
            enrollmentType: caseSpec.$1,
            source: caseSpec.$2,
          );
          final updated = _enrollment(
            enrollmentId: 5099,
            section: otherOpenSec,
            enrollmentType: caseSpec.$1,
            source: EnrollmentSource.selfRegistered,
          );

          final repo = FakeSwitchRepository()
            ..contextLoader = (() => _openContext(1, serverTime: instant))
            ..resultsLoader = ((_) async => [switched ? updated : initial])
            ..sectionsLoader = ((_) async => [currentSec, otherOpenSec])
            ..switchHandler = (enrollmentId, targetId) async {
              expect(enrollmentId, 5001);
              expect(targetId, 1002);
              switched = true;
              return updated;
            };

          await tester.pumpWidget(
            MaterialApp(home: StudentRegistrationScreen(repository: repo)),
          );
          await tester.pumpAndSettle();

          final switchBtn = find.byKey(const ValueKey('f17-switch-btn-5001'));
          await tester.ensureVisible(switchBtn);
          await tester.tap(switchBtn);
          await tester.pumpAndSettle();
          await tester.ensureVisible(
            find.byKey(const ValueKey('f16-candidate-1002')),
          );
          await tester.tap(find.byKey(const ValueKey('f16-candidate-1002')));
          await tester.pump();
          await tester.tap(find.byKey(const ValueKey('f16-confirm-switch')));
          await tester.pumpAndSettle();

          expect(find.byKey(const ValueKey('f17-active-5099')), findsOneWidget);
          expect(find.byKey(const ValueKey('f17-active-5001')), findsNothing);
          expect(find.text('3 tín chỉ'), findsOneWidget);
          expect(find.text('Tự đăng ký'), findsOneWidget);
          if (caseSpec.$1 == 'IMPROVEMENT') {
            expect(find.text('Học cải thiện'), findsOneWidget);
          }
        },
      );
    }

    testWidgets(
      'confirmed Backend rejection keeps old card, shows mapped error, and refreshes seats',
      (tester) async {
        for (final scenario in [
          ('TIMETABLE_CONFLICT', 'trùng thời khóa biểu', false),
          ('SECTION_FULL', 'hết chỗ', true),
        ]) {
          var rejected = false;
          final fullAfterRejection = otherOpenSec.copyWith(
            availableSeats: 0,
            currentEnrollment: otherOpenSec.capacity,
          );
          final repo = FakeSwitchRepository()
            ..contextLoader = (() => _openContext(1, serverTime: instant))
            ..resultsLoader = ((_) async => [
              _enrollment(enrollmentId: 5001, section: currentSec),
            ])
            ..sectionsLoader = ((_) async => [
              currentSec,
              rejected && scenario.$3 ? fullAfterRejection : otherOpenSec,
            ])
            ..switchHandler = (_, _) async {
              rejected = true;
              throw AppException(code: scenario.$1, message: 'Rejected');
            };

          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey('reject-${scenario.$1}'),
              home: StudentRegistrationScreen(repository: repo),
            ),
          );
          await tester.pumpAndSettle();

          final switchBtn = find.byKey(const ValueKey('f17-switch-btn-5001'));
          await tester.ensureVisible(switchBtn);
          await tester.tap(switchBtn);
          await tester.pumpAndSettle();
          await tester.ensureVisible(
            find.byKey(const ValueKey('f16-candidate-1002')),
          );
          await tester.tap(find.byKey(const ValueKey('f16-candidate-1002')));
          await tester.pump();
          await tester.tap(find.byKey(const ValueKey('f16-confirm-switch')));
          await tester.pumpAndSettle();

          expect(
            find.byKey(const ValueKey('f16-switch-error')),
            findsOneWidget,
          );
          expect(find.textContaining(scenario.$2), findsOneWidget);
          expect(repo.switchCalls, hasLength(1));

          if (scenario.$3) {
            expect(find.text('Hết chỗ · 50/50'), findsOneWidget);
          }

          await tester.tap(find.byKey(const ValueKey('f16-close')));
          await tester.pumpAndSettle();
          // Original enrollment still intact!
          expect(find.byKey(const ValueKey('f17-active-5001')), findsOneWidget);
          expect(find.textContaining('CS10_01'), findsOneWidget);
        }
      },
    );

    testWidgets(
      'switchSection timeout reconciles without retrying: succeeds if Backend committed change',
      (tester) async {
        var backendCommitted = false;
        final initial = _enrollment(enrollmentId: 5001, section: currentSec);
        final updated = _enrollment(enrollmentId: 5088, section: otherOpenSec);

        final repo = FakeSwitchRepository()
          ..contextLoader = (() => _openContext(1, serverTime: instant))
          ..resultsLoader = ((_) async => [
            backendCommitted ? updated : initial,
          ])
          ..sectionsLoader = ((_) async => [currentSec, otherOpenSec])
          ..switchHandler = (_, _) async {
            backendCommitted = true;
            throw TimeoutException('Lost response');
          };

        await tester.pumpWidget(
          MaterialApp(home: StudentRegistrationScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        final switchBtn2 = find.byKey(const ValueKey('f17-switch-btn-5001'));
        await tester.ensureVisible(switchBtn2);
        await tester.tap(switchBtn2);
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('f16-candidate-1002')),
        );
        await tester.tap(find.byKey(const ValueKey('f16-candidate-1002')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('f16-confirm-switch')));
        await tester.pumpAndSettle();

        // switchSection was NEVER retried (still 1 call), yet reconciliation noticed CS10_02!
        expect(repo.switchCalls, [(5001, 1002)]);
        expect(find.text('Chuyển nhóm học phần'), findsNothing);
        expect(find.byKey(const ValueKey('f17-active-5088')), findsOneWidget);
        expect(
          find.textContaining(
            'Đã đối soát với hệ thống: chuyển sang nhóm CS10_02',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'when timeout AND reconciliation fails offline, blocks blind resubmit and offers read-only reconcile button',
      (tester) async {
        var failReconcileContext = false;
        var backendCommitted = false;
        final initial = _enrollment(enrollmentId: 5001, section: currentSec);
        final updated = _enrollment(enrollmentId: 5077, section: otherOpenSec);

        final repo = FakeSwitchRepository()
          ..contextLoader = (() {
            if (failReconcileContext) {
              throw TimeoutException('Still offline');
            }
            return _openContext(1, serverTime: instant);
          })
          ..resultsLoader = ((_) async => [
            backendCommitted ? updated : initial,
          ])
          ..sectionsLoader = ((_) async => [currentSec, otherOpenSec])
          ..switchHandler = (_, _) async {
            backendCommitted = true;
            failReconcileContext = true;
            throw TimeoutException('Lost switch response');
          };

        await tester.pumpWidget(
          MaterialApp(home: StudentRegistrationScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        final switchBtn2 = find.byKey(const ValueKey('f17-switch-btn-5001'));
        await tester.ensureVisible(switchBtn2);
        await tester.tap(switchBtn2);
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('f16-candidate-1002')),
        );
        await tester.tap(find.byKey(const ValueKey('f16-candidate-1002')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('f16-confirm-switch')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('f16-switch-uncertain')),
          findsOneWidget,
        );
        // Confirm button stays locked so user cannot blindly double-submit!
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('f16-confirm-switch')),
              )
              .onPressed,
          isNull,
        );
        expect(repo.switchCalls, hasLength(1));

        // Now network recovers; clicking read-only reconcile resolves actual state.
        failReconcileContext = false;
        await tester.tap(find.byKey(const ValueKey('f16-reconcile-btn')));
        await tester.pumpAndSettle();

        expect(repo.switchCalls, hasLength(1)); // Never retried!
        expect(find.text('Chuyển nhóm học phần'), findsNothing);
        expect(find.byKey(const ValueKey('f17-active-5077')), findsOneWidget);
      },
    );

    testWidgets(
      'window closing while sheet is open OR during transaction closes sheet and locks module',
      (tester) async {
        // 1) Expiry while sheet is open.
        var closed = false;
        final repo = FakeSwitchRepository()
          ..contextLoader = (() => closed
              ? _closedContext(
                  serverTime: instant.add(const Duration(seconds: 6)),
                )
              : _openContext(
                  1,
                  serverTime: instant,
                  windowEndAt: instant.add(const Duration(seconds: 5)),
                ))
          ..resultsLoader = ((_) async => [
            _enrollment(enrollmentId: 5001, section: currentSec),
          ])
          ..sectionsLoader = ((_) async => [currentSec, otherOpenSec]);

        await tester.pumpWidget(
          MaterialApp(home: StudentRegistrationScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        final switchBtn2 = find.byKey(const ValueKey('f17-switch-btn-5001'));
        await tester.ensureVisible(switchBtn2);
        await tester.tap(switchBtn2);
        await tester.pumpAndSettle();
        expect(find.text('Chuyển nhóm học phần'), findsOneWidget);

        closed = true;
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();

        expect(find.text('Chuyển nhóm học phần'), findsNothing);
        expect(find.byKey(const ValueKey('f17-window-closed')), findsOneWidget);

        // 2) REGISTRATION_CLOSED during switchSection submission.
        var contextCalls = 0;
        final repo2 = FakeSwitchRepository()
          ..contextLoader = (() => ++contextCalls <= 2
              ? _openContext(1, serverTime: instant)
              : _closedContext(serverTime: instant))
          ..resultsLoader = ((_) async => [
            _enrollment(enrollmentId: 5001, section: currentSec),
          ])
          ..sectionsLoader = ((_) async => [currentSec, otherOpenSec])
          ..switchHandler = (_, _) async => throw AppException(
            code: 'REGISTRATION_CLOSED',
            message: 'Window ended',
          );

        await tester.pumpWidget(
          MaterialApp(
            key: const ValueKey('closed-mid-submit'),
            home: StudentRegistrationScreen(repository: repo2),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(switchBtn2);
        await tester.tap(switchBtn2);
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('f16-candidate-1002')),
        );
        await tester.tap(find.byKey(const ValueKey('f16-candidate-1002')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('f16-confirm-switch')));
        await tester.pumpAndSettle();

        expect(find.text('Chuyển nhóm học phần'), findsNothing);
        expect(find.byKey(const ValueKey('f17-window-closed')), findsOneWidget);
      },
    );

    testWidgets(
      'logout / session change / dispose during pending switch discards late result safely',
      (tester) async {
        const studentA = F01User(
          accountId: 101,
          role: F01Role.student,
          status: 'STUDYING',
          studentCode: 'STUDENT-A',
        );
        final gateway = FakeSwitchAuthGateway(initialUser: studentA);
        final pendingSwitchA = Completer<StudentEnrollmentDto>();
        final repo = FakeSwitchRepository()
          ..contextLoader = (() => _openContext(1, serverTime: instant))
          ..resultsLoader = ((_) async => [
            _enrollment(
              enrollmentId: gateway.currentUser?.accountId == 202 ? 8002 : 5001,
              section: currentSec,
            ),
          ])
          ..sectionsLoader = ((_) async => [currentSec, otherOpenSec])
          ..switchHandler = (_, _) => pendingSwitchA.future;

        await tester.pumpWidget(
          StudentRegistrationRepositoryScope(
            repository: repo,
            child: SmartCourseApp(f01Gateway: gateway),
          ),
        );
        await tester.pumpAndSettle();
        await _openRegistrationDrawerItem(tester);

        final switchBtn2 = find.byKey(const ValueKey('f17-switch-btn-5001'));
        await tester.ensureVisible(switchBtn2);
        await tester.tap(switchBtn2);
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('f16-candidate-1002')),
        );
        await tester.tap(find.byKey(const ValueKey('f16-candidate-1002')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('f16-confirm-switch')));
        await tester.pump();
        await tester.pump();

        // Logout while switchSection is pending.
        final auth = F01AuthScope.maybeOf(
          tester.element(find.byType(StudentRegistrationScreen)),
        )!.authController!;
        await auth.signOut();
        await tester.pumpAndSettle();
        expect(find.byType(LoginDemoScreen), findsOneWidget);

        // Late auth error from A does not break logged-out or Student B state.
        await auth.signIn(email: 'b@example.test', password: 'test');
        await tester.pumpAndSettle();
        pendingSwitchA.completeError(
          AppException(code: 'AUTH_REQUIRED', message: 'Old session'),
        );
        await tester.pumpAndSettle();
        expect(gateway.currentUser?.accountId, 202);
        expect(gateway.signOutCalls, 1);
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'disposed RegistrationController ignores late candidate & switch responses',
      () async {
        final pendingCandidates = Completer<List<CourseSectionDto>>();
        final repo = FakeSwitchRepository()
          ..contextLoader = (() => _openContext(1, serverTime: instant))
          ..resultsLoader = ((_) async => [
            _enrollment(enrollmentId: 5001, section: currentSec),
          ])
          ..sectionsLoader = ((_) => pendingCandidates.future);

        final controller = RegistrationController(repo);
        await controller.loadContext();
        final current = controller.results!.active.single;
        final loadFuture = controller.loadSwitchCandidates(current);
        controller.dispose();
        pendingCandidates.complete([otherOpenSec]);
        await loadFuture;
        expect(controller.switchCandidates, isEmpty);
      },
    );

    for (final width in [320.0, 390.0, 900.0]) {
      testWidgets('F16 sheet fits without overflow at ${width.toInt()} px', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final longCourse = currentSec.copyWith(
          courseName:
              'Thiết kế và phát triển hệ thống phần mềm thông minh quy mô lớn',
        );
        final repo = FakeSwitchRepository()
          ..contextLoader = (() => _openContext(1, serverTime: instant))
          ..resultsLoader = ((_) async => [
            _enrollment(enrollmentId: 5001, section: longCourse),
          ])
          ..sectionsLoader = ((_) async => [longCourse, otherOpenSec, fullSec]);

        await tester.pumpWidget(
          MaterialApp(home: StudentRegistrationScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        final switchBtn2 = find.byKey(const ValueKey('f17-switch-btn-5001'));
        await tester.scrollUntilVisible(
          switchBtn2,
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(switchBtn2);
        await tester.pumpAndSettle();

        expect(find.text('Chuyển nhóm học phần'), findsOneWidget);
        expect(find.text('Xác nhận chuyển nhóm'), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const ValueKey('f16-candidate-1002')),
        );
        await tester.tap(find.byKey(const ValueKey('f16-candidate-1002')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('F16 Hotfix — uncertain transaction lock & lifecycle safety', () {
    testWidgets(
      'controlled timeout + reading old group stays locked across repeated reconciles, close/reopen sheet, refresh, resume, and screen re-entry',
      (tester) async {
        final pendingSwitch = Completer<StudentEnrollmentDto>();
        final initial = _enrollment(enrollmentId: 5001, section: currentSec);
        final updated = _enrollment(enrollmentId: 5090, section: otherOpenSec);
        var enrollments = [initial];

        final repo = FakeSwitchRepository()
          ..contextLoader = (() => _openContext(1, serverTime: instant))
          ..resultsLoader = ((_) async => enrollments)
          ..sectionsLoader = ((_) async => [currentSec, otherOpenSec])
          ..switchHandler = (_, _) => pendingSwitch.future;

        final ctrl = RegistrationController(
          repo,
          requestTimeout: const Duration(milliseconds: 20),
        );
        await ctrl.loadContext();
        final current = ctrl.results!.active.single;
        await ctrl.loadSwitchCandidates(current);

        // 1. Timeout while Backend returns old enrollment on reconcile read.
        final firstOutcomeFuture = ctrl.submitSectionSwitch(
          current: current,
          targetSectionId: otherOpenSec.id,
        );
        await tester.pump(const Duration(milliseconds: 25));
        await tester.pumpAndSettle();
        final firstOutcome = await firstOutcomeFuture;
        expect(
          firstOutcome.kind,
          SwitchSectionResultKind.uncertainNeedsRefresh,
        );
        expect(ctrl.switchOutcomeUncertain, isTrue);
        expect(repo.switchCalls, [(5001, 1002)]);

        // 2. Repeated manual reconciliations reading old group MUST NOT unlock.
        final secondOutcome = await ctrl.reconcileUncertainSwitch(current);
        final thirdOutcome = await ctrl.reconcileUncertainSwitch(current);
        expect(
          secondOutcome.kind,
          SwitchSectionResultKind.uncertainNeedsRefresh,
        );
        expect(
          thirdOutcome.kind,
          SwitchSectionResultKind.uncertainNeedsRefresh,
        );
        expect(ctrl.switchOutcomeUncertain, isTrue);

        // 3. Direct submit attempt while locked MUST be rejected without RPC.
        final blockedSubmit = await ctrl.submitSectionSwitch(
          current: current,
          targetSectionId: otherOpenSec.id,
        );
        expect(blockedSubmit.kind, SwitchSectionResultKind.cancelled);
        expect(repo.switchCalls, hasLength(1));

        // 4. Close/reopen sheet, refresh, and resume MUST NOT clear lock.
        ctrl.resetSwitchSheetState();
        expect(ctrl.switchOutcomeUncertain, isTrue);
        await ctrl.loadSwitchCandidates(current);
        expect(ctrl.switchOutcomeUncertain, isTrue);
        await ctrl.refresh();
        expect(ctrl.switchOutcomeUncertain, isTrue);
        ctrl.onResume();
        await tester.pumpAndSettle();
        expect(ctrl.switchOutcomeUncertain, isTrue);

        // 5. Navigating away (dispose) & reopening screen in same session
        // preserves lock while transaction remains unresolved.
        ctrl.dispose();
        await tester.pumpWidget(
          MaterialApp(home: StudentRegistrationScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        final switchBtn = find.byKey(const ValueKey('f17-switch-btn-5001'));
        await tester.ensureVisible(switchBtn);
        await tester.tap(switchBtn);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f16-switch-uncertain')),
          findsOneWidget,
        );
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('f16-confirm-switch')),
              )
              .onPressed,
          isNull,
        );
        expect(repo.switchCalls, hasLength(1));

        // Once old enrollment is removed and target group appears active,
        // read-only reconciliation confirms success and unlocks.
        enrollments = [updated];
        await tester.tap(find.byKey(const ValueKey('f16-reconcile-btn')));
        await tester.pumpAndSettle();
        expect(repo.switchCalls, hasLength(1));
        expect(find.byKey(const ValueKey('f17-active-5090')), findsOneWidget);
      },
    );

    testWidgets(
      'original RPC Future completing late with success resolves open sheet without retrying switchSection',
      (tester) async {
        final pendingSwitch = Completer<StudentEnrollmentDto>();
        final initial = _enrollment(enrollmentId: 5001, section: currentSec);
        final updated = _enrollment(enrollmentId: 5091, section: otherOpenSec);
        var currentList = [initial];

        final repo = FakeSwitchRepository()
          ..contextLoader = (() => _openContext(1, serverTime: instant))
          ..resultsLoader = ((_) async => currentList)
          ..sectionsLoader = ((_) async => [currentSec, otherOpenSec])
          ..switchHandler = (_, _) => pendingSwitch.future;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => _ShortTimeoutScreenHost(
                repository: repo,
                requestTimeout: const Duration(milliseconds: 20),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final switchBtn = find.byKey(const ValueKey('f17-switch-btn-5001'));
        await tester.ensureVisible(switchBtn);
        await tester.tap(switchBtn);
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('f16-candidate-1002')),
        );
        await tester.tap(find.byKey(const ValueKey('f16-candidate-1002')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('f16-confirm-switch')));

        // Wait past 20ms timeout.
        await tester.pump(const Duration(milliseconds: 40));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f16-switch-uncertain')),
          findsOneWidget,
        );
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('f16-confirm-switch')),
              )
              .onPressed,
          isNull,
        );
        expect(repo.switchCalls, hasLength(1));

        // Close and reopen sheet while uncertain: MUST stay locked in UI!
        await tester.tap(find.byKey(const ValueKey('f16-close')));
        await tester.pumpAndSettle();
        expect(find.text('Chuyển nhóm học phần'), findsNothing);
        await tester.ensureVisible(switchBtn);
        await tester.tap(switchBtn);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f16-switch-uncertain')),
          findsOneWidget,
        );
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('f16-confirm-switch')),
              )
              .onPressed,
          isNull,
        );

        // Original Backend RPC completes late with new enrollment.
        currentList = [updated];
        pendingSwitch.complete(updated);
        await tester.pumpAndSettle();

        expect(find.text('Chuyển nhóm học phần'), findsNothing);
        expect(find.byKey(const ValueKey('f17-active-5091')), findsOneWidget);
        expect(repo.switchCalls, hasLength(1));
      },
    );

    testWidgets(
      'original RPC Future failing late with trusted business AppException after timeout unlocks with rejection message',
      (tester) async {
        final pendingSwitch = Completer<StudentEnrollmentDto>();
        final initial = _enrollment(enrollmentId: 5001, section: currentSec);

        final repo = FakeSwitchRepository()
          ..contextLoader = (() => _openContext(1, serverTime: instant))
          ..resultsLoader = ((_) async => [initial])
          ..sectionsLoader = ((_) async => [currentSec, otherOpenSec])
          ..switchHandler = (_, _) => pendingSwitch.future;

        await tester.pumpWidget(
          MaterialApp(
            home: _ShortTimeoutScreenHost(
              repository: repo,
              requestTimeout: const Duration(milliseconds: 20),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final switchBtn = find.byKey(const ValueKey('f17-switch-btn-5001'));
        await tester.ensureVisible(switchBtn);
        await tester.tap(switchBtn);
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('f16-candidate-1002')),
        );
        await tester.tap(find.byKey(const ValueKey('f16-candidate-1002')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('f16-confirm-switch')));

        await tester.pump(const Duration(milliseconds: 40));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f16-switch-uncertain')),
          findsOneWidget,
        );

        // Original Future returns trusted TIMETABLE_CONFLICT after timeout.
        pendingSwitch.completeError(
          AppException(code: 'TIMETABLE_CONFLICT', message: 'Conflict'),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('f16-switch-error')), findsOneWidget);
        expect(find.textContaining('trùng thời khóa biểu'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('f16-switch-uncertain')),
          findsNothing,
        );
        expect(repo.switchCalls, hasLength(1));
      },
    );

    test(
      'disposed controller during pending timed-out switch ignores late UI updates safely without unhandled error',
      () async {
        final pendingSwitch = Completer<StudentEnrollmentDto>();
        final initial = _enrollment(enrollmentId: 5001, section: currentSec);
        final updated = _enrollment(enrollmentId: 5092, section: otherOpenSec);

        final repo = FakeSwitchRepository()
          ..contextLoader = (() => _openContext(1, serverTime: instant))
          ..resultsLoader = ((_) async => [initial])
          ..sectionsLoader = ((_) async => [currentSec, otherOpenSec])
          ..switchHandler = (_, _) => pendingSwitch.future;

        final controller = RegistrationController(
          repo,
          requestTimeout: const Duration(milliseconds: 20),
        );
        await controller.loadContext();
        final current = controller.results!.active.single;
        await controller.loadSwitchCandidates(current);
        final outcome = await controller.submitSectionSwitch(
          current: current,
          targetSectionId: otherOpenSec.id,
        );
        expect(outcome.kind, SwitchSectionResultKind.uncertainNeedsRefresh);
        expect(controller.switchOutcomeUncertain, isTrue);

        controller.dispose();
        pendingSwitch.complete(updated);
        await Future<void>.delayed(Duration.zero);
        // Should settle session state cleanly without throwing after dispose.
        final nextController = RegistrationController(repo);
        expect(nextController.switchOutcomeUncertain, isFalse);
        nextController.dispose();
      },
    );

    testWidgets(
      'uncertain lock for Student A is completely isolated from Student B after logout/account switch',
      (tester) async {
        const studentA = F01User(
          accountId: 101,
          role: F01Role.student,
          status: 'STUDYING',
          studentCode: 'STUDENT-A',
        );
        final gateway = FakeSwitchAuthGateway(initialUser: studentA);
        final pendingSwitchA = Completer<StudentEnrollmentDto>();
        final initialA = _enrollment(enrollmentId: 5001, section: currentSec);
        final initialB = _enrollment(enrollmentId: 8002, section: currentSec);

        final repo = FakeSwitchRepository()
          ..contextLoader = (() => _openContext(1, serverTime: instant))
          ..resultsLoader = ((_) async => [
            gateway.currentUser?.accountId == 202 ? initialB : initialA,
          ])
          ..sectionsLoader = ((_) async => [currentSec, otherOpenSec])
          ..switchHandler = (_, _) => pendingSwitchA.future;

        await tester.pumpWidget(
          StudentRegistrationRepositoryScope(
            repository: repo,
            child: SmartCourseApp(f01Gateway: gateway),
          ),
        );
        await tester.pumpAndSettle();

        await _openRegistrationDrawerItem(tester);

        final btnA = find.byKey(const ValueKey('f17-switch-btn-5001'));
        await tester.ensureVisible(btnA);
        await tester.tap(btnA);
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('f16-candidate-1002')),
        );
        await tester.tap(find.byKey(const ValueKey('f16-candidate-1002')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('f16-confirm-switch')));
        await tester.pump(const Duration(seconds: 21));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f16-switch-uncertain')),
          findsOneWidget,
        );

        // Logout Student A and sign in as Student B.
        final auth = F01AuthScope.maybeOf(
          tester.element(find.byType(StudentRegistrationScreen)),
        )!.authController!;
        await auth.signOut();
        await tester.pumpAndSettle();
        await auth.signIn(email: 'b@example.test', password: 'test');
        await tester.pumpAndSettle();

        await _openRegistrationDrawerItem(tester);

        final btnB = find.byKey(const ValueKey('f17-switch-btn-8002'));
        await tester.ensureVisible(btnB);
        await tester.tap(btnB);
        await tester.pumpAndSettle();

        // Student B is NOT blocked by Student A's uncertain transaction.
        expect(
          find.byKey(const ValueKey('f16-switch-uncertain')),
          findsNothing,
        );
        await tester.ensureVisible(
          find.byKey(const ValueKey('f16-candidate-1002')),
        );
        await tester.tap(find.byKey(const ValueKey('f16-candidate-1002')));
        await tester.pump();
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('f16-confirm-switch')),
              )
              .onPressed,
          isNotNull,
        );
      },
    );
  });
}

class _ShortTimeoutScreenHost extends StatefulWidget {
  const _ShortTimeoutScreenHost({
    required this.repository,
    required this.requestTimeout,
  });

  final StudentRegistrationRepository repository;
  final Duration requestTimeout;

  @override
  State<_ShortTimeoutScreenHost> createState() =>
      _ShortTimeoutScreenHostState();
}

class _ShortTimeoutScreenHostState extends State<_ShortTimeoutScreenHost> {
  late final RegistrationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        RegistrationController(
          widget.repository,
          requestTimeout: widget.requestTimeout,
        )..addListener(() {
          if (mounted) setState(() {});
        });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.loadContext();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = _controller.results;
    return Scaffold(
      body: model == null
          ? const SizedBox.shrink()
          : Column(
              children: [
                for (final item in model.active)
                  RegistrationResultCard(
                    key: ValueKey('f17-active-${item.enrollmentId}'),
                    enrollment: item,
                    onSwitchSection: () {
                      _controller.resetSwitchSheetState();
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => SwitchSectionSheet(
                          controller: _controller,
                          enrollment: item,
                        ),
                      );
                    },
                  ),
              ],
            ),
    );
  }
}
