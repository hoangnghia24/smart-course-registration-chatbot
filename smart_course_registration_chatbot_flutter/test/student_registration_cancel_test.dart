import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/data/student_registration_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/registration_controller.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/registration_result_card.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/student_registration_screen.dart';

import 'fixtures/f17_card_fixtures.dart';

final _now = DateTime.utc(2026, 12, 2, 12);

RegistrationContextDto _openContext() => RegistrationContextDto(
  status: 'OPEN',
  term: AcademicTerm(
    id: 1,
    academicYear: '2026-2027',
    termName: 'Học kỳ 1',
    status: 'ACTIVE',
    maxCreditsPerTerm: 24,
    startAt: DateTime.utc(2026, 9),
    endAt: DateTime.utc(2027, 1),
    round1SeniorStartAt: _now.subtract(const Duration(days: 1)),
    round1JuniorStartAt: _now.subtract(const Duration(days: 1)),
    round1EndAt: _now.add(const Duration(days: 1)),
  ),
  serverTime: _now,
  roundNumber: 1,
  editablePhases: const [1, 2],
  windowStartAt: _now.subtract(const Duration(hours: 1)),
  windowEndAt: _now.add(const Duration(hours: 1)),
);

class _CancelRepository implements StudentRegistrationRepository {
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
  List<StudentEnrollmentDto> records = f17CardFixtures().take(2).toList();
  RegistrationContextDto Function()? contextOverride;
  Future<StudentEnrollmentDto> Function(int)? onCancel;
  int contextCalls = 0;
  int readCalls = 0;
  bool failReads = false;
  final cancelCalls = <int>[];

  @override
  Future<RegistrationContextDto> getRegistrationContext() async {
    contextCalls++;
    return contextOverride?.call() ?? _openContext();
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
    readCalls++;
    if (failReads) throw StateError('read failed');
    return List.of(records);
  }

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) async => [];

  @override
  Future<StudentRegistrationPlanDto> getRegistrationPlan(int termId) async =>
      StudentRegistrationPlanDto(
        term: _openContext().term!,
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
  ) => throw UnimplementedError();

  @override
  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId) {
    cancelCalls.add(enrollmentId);
    return onCancel!(enrollmentId);
  }
}

void main() {
  test('đợt 2 khóa hủy phase 1 trước khi gửi RPC', () async {
    final repo = _CancelRepository();
    repo.records.first.section.teachingPhase = 1;
    final controller = RegistrationController(repo);
    addTearDown(controller.dispose);
    await controller.loadContext();
    repo.contextOverride = () => _openContext()
      ..roundNumber = 2
      ..editablePhases = [2];
    final result = await controller.cancelRegistration(repo.records.first);
    expect(result.kind, CancelRegistrationResultKind.rejected);
    expect(repo.cancelCalls, isEmpty);
  });

  test(
    'confirmed cancellation reloads context, registrations and credits',
    () async {
      final repo = _CancelRepository();
      final controller = RegistrationController(repo);
      addTearDown(controller.dispose);
      await controller.loadContext();
      expect(controller.results!.activeCredits, 6);
      final record = repo.records.first;
      repo.onCancel = (_) async {
        repo.records = [
          record.copyWith(status: 'CANCELLED', isOfficial: false),
          repo.records.last,
        ];
        return repo.records.first;
      };

      final result = await controller.cancelRegistration(record);
      expect(result.kind, CancelRegistrationResultKind.succeeded);
      expect(repo.cancelCalls, [101]);
      expect(repo.contextCalls, 3);
      expect(repo.readCalls, 2);
      expect(controller.results!.active.map((e) => e.enrollmentId), [102]);
      expect(controller.results!.activeCredits, 3);
    },
  );

  for (final code in ['REGISTRATION_CLOSED', 'ENROLLMENT_NOT_FOUND']) {
    test('$code keeps old result and maps Backend error', () async {
      final repo = _CancelRepository();
      final controller = RegistrationController(repo);
      addTearDown(controller.dispose);
      await controller.loadContext();
      repo.onCancel = (_) async =>
          throw AppException(code: code, message: code);

      final result = await controller.cancelRegistration(repo.records.first);
      expect(result.kind, CancelRegistrationResultKind.rejected);
      expect(result.message, isNot(contains(code)));
      expect(controller.results!.activeCredits, 6);
      expect(repo.readCalls, 1);
    });
  }

  test('in-flight duplicate is ignored and only one RPC is sent', () async {
    final repo = _CancelRepository();
    final completer = Completer<StudentEnrollmentDto>();
    repo.onCancel = (_) => completer.future;
    final controller = RegistrationController(repo);
    addTearDown(controller.dispose);
    await controller.loadContext();

    final first = controller.cancelRegistration(repo.records.first);
    final duplicate = await controller.cancelRegistration(repo.records.first);
    expect(duplicate.kind, CancelRegistrationResultKind.ignored);
    expect(controller.cancelSubmittingIds, contains(101));
    expect(repo.cancelCalls, [101]);
    repo.records = [repo.records.last];
    completer.complete(
      f17CardFixtures().first.copyWith(status: 'CANCELLED', isOfficial: false),
    );
    expect((await first).kind, CancelRegistrationResultKind.succeeded);
  });

  test(
    'confirmed write with failed refresh stays locked until read verifies it',
    () async {
      final repo = _CancelRepository();
      final record = repo.records.first;
      final controller = RegistrationController(repo);
      addTearDown(controller.dispose);
      await controller.loadContext();
      repo.onCancel = (_) async {
        repo.records = [repo.records.last];
        repo.failReads = true;
        return record.copyWith(status: 'CANCELLED', isOfficial: false);
      };

      final result = await controller.cancelRegistration(record);
      expect(result.kind, CancelRegistrationResultKind.succeededUnsynced);
      expect(result.message, contains('chưa đồng bộ'));
      expect(controller.resultsError, isNotNull);
      expect(controller.isCancelUncertain(record.enrollmentId), isTrue);
      expect(
        (await controller.cancelRegistration(record)).kind,
        CancelRegistrationResultKind.ignored,
      );
      expect(repo.cancelCalls, [record.enrollmentId]);

      repo.failReads = false;
      await controller.refresh();
      expect(controller.results!.activeCredits, 3);
      expect(controller.isCancelUncertain(record.enrollmentId), isFalse);
    },
  );

  test('timeout verifies by read without another write', () async {
    final repo = _CancelRepository();
    final pending = Completer<StudentEnrollmentDto>();
    repo.onCancel = (_) => pending.future;
    final record = repo.records.first;
    final controller = RegistrationController(
      repo,
      requestTimeout: const Duration(milliseconds: 20),
    );
    addTearDown(controller.dispose);
    await controller.loadContext();
    repo.records = [repo.records.last];

    final result = await controller.cancelRegistration(record);
    expect(result.kind, CancelRegistrationResultKind.succeeded);
    expect(repo.cancelCalls, [record.enrollmentId]);
    expect(controller.results!.activeCredits, 3);
    pending.complete(record.copyWith(status: 'CANCELLED', isOfficial: false));
  });

  test(
    'timeout stays uncertain until a read confirms the record is gone',
    () async {
      final repo = _CancelRepository();
      final pending = Completer<StudentEnrollmentDto>();
      repo.onCancel = (_) => pending.future;
      final controller = RegistrationController(
        repo,
        requestTimeout: const Duration(milliseconds: 20),
      );
      addTearDown(controller.dispose);
      await controller.loadContext();

      final result = await controller.cancelRegistration(repo.records.first);
      expect(result.kind, CancelRegistrationResultKind.uncertain);
      expect(controller.isCancelUncertain(101), isTrue);
      await controller.refresh();
      expect(controller.isCancelUncertain(101), isTrue);
      expect(
        (await controller.cancelRegistration(repo.records.first)).kind,
        CancelRegistrationResultKind.ignored,
      );
      expect(repo.cancelCalls, [101]);

      repo.records = [repo.records.last];
      await controller.refresh();
      expect(controller.isCancelUncertain(101), isFalse);
      expect(controller.results!.activeCredits, 3);
      pending.complete(
        repo.records.first.copyWith(status: 'CANCELLED', isOfficial: false),
      );
    },
  );

  test('disposed controller ignores late cancellation response', () async {
    final repo = _CancelRepository();
    final pending = Completer<StudentEnrollmentDto>();
    repo.onCancel = (_) => pending.future;
    final controller = RegistrationController(repo);
    await controller.loadContext();
    final operation = controller.cancelRegistration(repo.records.first);
    controller.dispose();
    pending.complete(
      repo.records.first.copyWith(status: 'CANCELLED', isOfficial: false),
    );
    expect((await operation).kind, CancelRegistrationResultKind.ignored);
  });

  test('old account response cannot alter a new account controller', () async {
    final oldRepo = _CancelRepository();
    final pending = Completer<StudentEnrollmentDto>();
    oldRepo.onCancel = (_) => pending.future;
    final oldController = RegistrationController(oldRepo);
    await oldController.loadContext();
    final operation = oldController.cancelRegistration(oldRepo.records.first);
    oldController.dispose();

    final newRepo = _CancelRepository()..records = [f17CardFixtures().last];
    final newController = RegistrationController(newRepo);
    addTearDown(newController.dispose);
    await newController.loadContext();
    pending.complete(
      oldRepo.records.first.copyWith(
        status: 'CANCELLED',
        isOfficial: false,
      ),
    );
    expect((await operation).kind, CancelRegistrationResultKind.ignored);
    expect(newController.results!.active.single.enrollmentId, 104);
    expect(newRepo.readCalls, 1);
  });

  test(
    'reopening in the same session keeps a pending cancellation locked',
    () async {
      final repo = _CancelRepository();
      final pending = Completer<StudentEnrollmentDto>();
      repo.onCancel = (_) => pending.future;
      final oldController = RegistrationController(repo);
      await oldController.loadContext();
      final operation = oldController.cancelRegistration(repo.records.first);
      await Future<void>.delayed(Duration.zero);
      expect(repo.cancelCalls, [101]);
      oldController.dispose();

      final nextController = RegistrationController(repo);
      addTearDown(nextController.dispose);
      await nextController.loadContext();
      expect(nextController.isCancelUncertain(101), isTrue);
      expect(
        (await nextController.cancelRegistration(repo.records.first)).kind,
        CancelRegistrationResultKind.ignored,
      );
      expect(repo.cancelCalls, [101]);

      final cancelled = repo.records.first.copyWith(
        status: 'CANCELLED',
        isOfficial: false,
      );
      repo.records = [cancelled, repo.records.last];
      pending.complete(cancelled);
      expect((await operation).kind, CancelRegistrationResultKind.ignored);
      await nextController.refresh();
      expect(nextController.isCancelUncertain(101), isFalse);
      expect(nextController.results!.activeCredits, 3);
    },
  );

  testWidgets(
    'button appears only for official ENROLLED records, including auto assigned',
    (tester) async {
      final official = f17CardFixtures().first;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  RegistrationResultCard(enrollment: official, onCancel: () {}),
                  RegistrationResultCard(
                    enrollment: official.copyWith(
                      status: 'CANCELLED',
                      isOfficial: false,
                    ),
                    onCancel: () {},
                  ),
                  RegistrationResultCard(
                    enrollment: official.copyWith(status: 'COMPLETED'),
                    onCancel: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.text('Hủy đăng ký'), findsOneWidget);
    },
  );

  for (final width in [320.0, 390.0]) {
    testWidgets('dialog and cancellation fit ${width.toInt()} px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = _CancelRepository();
      final pending = Completer<StudentEnrollmentDto>();
      repo.onCancel = (_) => pending.future;
      await tester.pumpWidget(
        MaterialApp(
          home: StudentRegistrationScreen(repository: repo),
        ),
      );
      await tester.pump();
      await tester.pump();
      final cancelButton = find.byKey(const ValueKey('f17-cancel-btn-101'));
      await tester.ensureVisible(cancelButton);
      await tester.pumpAndSettle();
      await tester.tap(cancelButton);
      await tester.pump();
      expect(find.text('Các công nghệ phần mềm mới'), findsOneWidget);
      expect(find.textContaining('MTSE431179_02CLC'), findsWidgets);
      await tester.tap(find.text('Quay lại'));
      await tester.pump();
      expect(repo.cancelCalls, isEmpty);

      await tester.tap(cancelButton);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('f17-confirm-cancel-101')));
      await tester.pump();
      expect(repo.cancelCalls, [101]);
      expect(find.text('Đang xử lý...'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('f17-confirm-cancel-101')),
            )
            .onPressed,
        isNull,
      );

      repo.records = [repo.records.last];
      pending.complete(
        f17CardFixtures().first.copyWith(
          status: 'CANCELLED',
          isOfficial: false,
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('3 tín chỉ'), findsOneWidget);
      expect(find.byKey(const ValueKey('f17-active-101')), findsNothing);
      expect(
        find.textContaining('Đã hủy đăng ký học phần thành công.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Backend rejection keeps the card and shows a Vietnamese message',
    (tester) async {
      final repo = _CancelRepository();
      repo.onCancel = (_) async => throw AppException(
        code: 'ENROLLMENT_NOT_FOUND',
        message: 'ENROLLMENT_NOT_FOUND',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: StudentRegistrationScreen(repository: repo),
        ),
      );
      await tester.pump();
      await tester.pump();
      final button = find.byKey(const ValueKey('f17-cancel-btn-101'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('f17-confirm-cancel-101')));
      await tester.pump();
      await tester.pump();
      expect(repo.cancelCalls, [101]);
      expect(find.byKey(const ValueKey('f17-active-101')), findsOneWidget);
      expect(find.text('6 tín chỉ'), findsOneWidget);
      expect(
        find.textContaining('Đăng ký hiện tại không còn hiệu lực.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
