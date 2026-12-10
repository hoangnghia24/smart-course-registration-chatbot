import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/core/widgets/shared_app_header.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer/lecturer_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/data/lecturer_timetable_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/domain/lecturer_timetable_entry.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/domain/lecturer_timetable_filter.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/domain/lecturer_timetable_week.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/presentation/lecturer_timetable_controller.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/presentation/lecturer_timetable_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/lecturer_timetable_repository_scope.dart';

AcademicTerm term(int id, DateTime start, DateTime end) => AcademicTerm(
  id: id,
  academicYear: '2026–2027',
  termName: 'Học kỳ $id',
  status: 'ACTIVE',
  maxCreditsPerTerm: 24,
  startAt: start,
  endAt: end,
  phase1StartAt: DateTime.utc(2026, 12, 1),
  phase1EndAt: DateTime.utc(2026, 12, 31),
  phase2StartAt: DateTime.utc(2027, 1, 1),
  phase2EndAt: DateTime.utc(2027, 1, 31),
);

CourseSectionDto section({
  int id = 1,
  int termId = 1,
  int phase = 1,
  String status = 'OPEN',
  List<TimetableSlotDto>? slots,
}) => CourseSectionDto(
  id: id,
  sectionCode: 'MOBI3301-0$id',
  courseId: id,
  courseCode: 'MOBI3301',
  courseName: 'Lập trình Di động',
  credits: 3,
  termId: termId,
  academicYear: '2026–2027',
  termName: 'Học kỳ $termId',
  teachingPhase: phase,
  lecturerId: 10,
  lecturerCode: 'GV10',
  lecturerName: 'Giảng viên',
  capacity: 40,
  minimumEnrollment: 0,
  reservedSeats: 0,
  currentEnrollment: 0,
  availableSeats: 40,
  autoAssignmentCapacity: 40,
  status: status,
  timetable:
      slots ??
      [
        TimetableSlotDto(
          dayOfWeek: 2,
          startPeriod: 1,
          endPeriod: 3,
          room: 'A5-301',
        ),
      ],
);

class FakeRepository implements LecturerTimetableRepository {
  FakeRepository(this.terms, this.sections);
  final List<AcademicTerm> terms;
  final List<CourseSectionDto> sections;
  Completer<List<CourseSectionDto>>? pending;
  bool fail = false;
  int termsCalls = 0;
  int sectionCalls = 0;

  @override
  Future<List<AcademicTerm>> getTerms() async {
    termsCalls++;
    if (fail) throw StateError('offline');
    return terms;
  }

  @override
  Future<List<CourseSectionDto>> getMyTeachingSections() async {
    sectionCalls++;
    if (fail) throw StateError('offline');
    return pending?.future ?? sections;
  }
}

void main() {
  final first = term(1, DateTime.utc(2026, 11, 30), DateTime.utc(2027, 1, 31));
  final next = term(2, DateTime.utc(2027, 2, 1), DateTime.utc(2027, 5, 31));
  final now = DateTime.utc(2026, 12, 2, 17); // 03/12 in UTC+7.

  test('current term and nearest upcoming/past term use UTC+7 dates', () {
    expect(currentOrNearestTerm([next, first], now)?.id, 1);
    expect(
      currentOrNearestTerm([next, first], DateTime.utc(2027, 1, 31, 17))?.id,
      2,
    );
    expect(currentOrNearestTerm([next, first], DateTime.utc(2028))?.id, 2);
  });

  test('status allowlist and completed only for a past term', () {
    for (final status in ['OPEN', 'CLOSED', 'IN_PROGRESS']) {
      expect(
        isVisibleSection(
          LecturerTimetableEntry.fromDto(section(status: status)),
          first,
          now,
        ),
        isTrue,
      );
    }
    for (final status in ['DRAFT', 'CANCELLED', 'SURPRISE', 'COMPLETED']) {
      expect(
        isVisibleSection(
          LecturerTimetableEntry.fromDto(section(status: status)),
          first,
          now,
        ),
        isFalse,
      );
    }
    expect(
      isVisibleSection(
        LecturerTimetableEntry.fromDto(section(status: 'COMPLETED')),
        first,
        DateTime.utc(2027, 2, 2),
      ),
      isTrue,
    );
  });

  test('phase boundaries, multiple slots and deterministic ordering', () {
    final entries = [
      LecturerTimetableEntry.fromDto(
        section(
          id: 2,
          slots: [
            TimetableSlotDto(
              dayOfWeek: 2,
              startPeriod: 2,
              endPeriod: 4,
              room: '',
            ),
            TimetableSlotDto(
              dayOfWeek: 3,
              startPeriod: 1,
              endPeriod: 2,
              room: 'B1',
            ),
          ],
        ),
      ),
      LecturerTimetableEntry.fromDto(section(id: 1)),
    ];
    final meetings = lecturerMeetingsForWeek(
      first,
      entries,
      DateTime(2026, 11, 30),
      now,
    );
    expect(meetings, hasLength(3));
    expect(meetings.map((item) => item.slot.dayOfWeek), [2, 2, 3]);
    final placed = placeLecturerMeetings(meetings);
    expect(
      placed
          .where((item) => item.meeting.slot.dayOfWeek == 2)
          .map((item) => item.lane),
      [0, 1],
    );
    expect(
      placed
          .where((item) => item.meeting.slot.dayOfWeek == 2)
          .map((item) => item.laneCount),
      [2, 2],
    );
    expect(
      lecturerMeetingsForWeek(first, entries, DateTime(2026, 11, 23), now),
      isEmpty,
    );
    expect(
      lecturerMeetingsForWeek(
        first,
        [LecturerTimetableEntry.fromDto(section(phase: 2))],
        DateTime(2027, 1, 4),
        DateTime.utc(2027, 1, 5),
      ),
      hasLength(1),
    );
    final missingPhase = term(
      3,
      DateTime.utc(2026, 11, 30),
      DateTime.utc(2027, 1, 31),
    )..phase1StartAt = null;
    final matching = [LecturerTimetableEntry.fromDto(section(termId: 3))];
    expect(
      lecturerMeetingsForWeek(
        missingPhase,
        matching,
        DateTime(2026, 11, 30),
        now,
      ),
      isEmpty,
    );
  });

  test(
    'controller loads once and filters terms without another section RPC',
    () async {
      final repo = FakeRepository(
        [first, next],
        [section(), section(id: 2, termId: 2)],
      );
      final controller = LecturerTimetableController(repo, now: () => now);
      await controller.load();
      expect(controller.selectedTerm?.id, 1);
      expect(controller.termEntries, hasLength(1));
      controller.selectTerm(next);
      expect(controller.termEntries, hasLength(1));
      expect(repo.sectionCalls, 1);
      controller.setView(LecturerTimetableView.list);
      expect(controller.view, LecturerTimetableView.list);
      controller.shift(1);
      expect(controller.weekStart, DateTime(2027, 2, 8));
      controller.dispose();
    },
  );

  test('controller error, retry and stale response', () async {
    final repo = FakeRepository([first], [section()])..fail = true;
    final controller = LecturerTimetableController(repo, now: () => now);
    await controller.load();
    expect(controller.error, isNotNull);
    repo.fail = false;
    await controller.retry();
    expect(controller.error, isNull);
    final old = Completer<List<CourseSectionDto>>();
    repo.pending = old;
    final obsolete = controller.load();
    await Future<void>.delayed(Duration.zero);
    repo.pending = null;
    await controller.load();
    old.complete([section(id: 99)]);
    await obsolete;
    expect(controller.entries.single.sectionId, 1);
    controller.dispose();
  });

  for (final width in [320.0, 390.0]) {
    testWidgets('week/list and shared chrome at ${width.toInt()}dp', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = FakeRepository([first], [section()]);
      await tester.pumpWidget(
        MaterialApp(
          home: LecturerTimetableScreen(repository: repo, now: () => now),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SharedAppHeader), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(
        find.byKey(const ValueKey('f18-lecturer-week-grid')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('f18-lecturer-view-list')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f18-lecturer-list')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('empty and error states remain visible', (tester) async {
    final repo = FakeRepository([first], []);
    await tester.pumpWidget(
      MaterialApp(
        home: LecturerTimetableScreen(repository: repo, now: () => now),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chưa có lớp học phần được phân công.'), findsOneWidget);
    final failing = FakeRepository([first], [])..fail = true;
    await tester.pumpWidget(
      MaterialApp(
        home: LecturerTimetableScreen(repository: failing, now: () => now),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f18-lecturer-retry')), findsOneWidget);
  });

  testWidgets('loading and retry replace an error with assigned classes', (
    tester,
  ) async {
    final pending = Completer<List<CourseSectionDto>>();
    final repo = FakeRepository([first], [section()])..pending = pending;
    await tester.pumpWidget(
      MaterialApp(
        home: LecturerTimetableScreen(repository: repo, now: () => now),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('f18-lecturer-loading')), findsOneWidget);
    pending.complete([section()]);
    await tester.pumpAndSettle();
    repo.fail = true;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      MaterialApp(
        home: LecturerTimetableScreen(repository: repo, now: () => now),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f18-lecturer-retry')), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.byKey(const ValueKey('f18-lecturer-retry')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('f18-lecturer-week-grid')),
      findsOneWidget,
    );
    expect(repo.sectionCalls, 2);
  });

  testWidgets('changing lecturer repository drops the previous class', (
    tester,
  ) async {
    final firstRepo = FakeRepository([first], [section(id: 1)]);
    final secondResponse = Completer<List<CourseSectionDto>>();
    final secondRepo = FakeRepository([first], [section(id: 2)])
      ..pending = secondResponse;
    await tester.pumpWidget(
      MaterialApp(
        home: LecturerTimetableScreen(repository: firstRepo, now: () => now),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('f18-lecturer-view-list')));
    await tester.pumpAndSettle();
    expect(find.textContaining('MOBI3301-01'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: LecturerTimetableScreen(repository: secondRepo, now: () => now),
      ),
    );
    await tester.pump();
    expect(find.textContaining('MOBI3301-01'), findsNothing);
    expect(find.byKey(const ValueKey('f18-lecturer-loading')), findsOneWidget);
    secondResponse.complete([section(id: 2)]);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('f18-lecturer-view-list')));
    await tester.pumpAndSettle();
    expect(find.textContaining('MOBI3301-01'), findsNothing);
    expect(find.textContaining('MOBI3301-02'), findsOneWidget);
  });

  testWidgets('lecturer dashboard opens the scoped timetable', (tester) async {
    final repo = FakeRepository([first], [section()]);
    await tester.pumpWidget(
      LecturerTimetableRepositoryScope(
        repository: repo,
        child: const MaterialApp(home: LecturerDashboard()),
      ),
    );
    await tester.ensureVisible(find.byKey(const ValueKey('f18-lecturer-open')));
    await tester.tap(find.byKey(const ValueKey('f18-lecturer-open')));
    await tester.pumpAndSettle();
    expect(find.byType(LecturerTimetableScreen), findsOneWidget);
    expect(repo.sectionCalls, 1);
  });

  testWidgets('role guard blocks non lecturer without fetching data', (
    tester,
  ) async {
    final repo = FakeRepository([first], [section()]);
    await tester.pumpWidget(
      F01AuthScope(
        currentRole: F01Role.student,
        authenticatedUser: const F01User(
          accountId: 7,
          role: F01Role.student,
          status: 'ACTIVE',
        ),
        isServerMode: true,
        child: MaterialApp(
          home: F01RoleGuard(
            allowedRoles: const {F01Role.lecturer},
            child: LecturerTimetableScreen(repository: repo),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('f01-role-guard-blocked')),
      findsOneWidget,
    );
    expect(repo.sectionCalls, 0);
  });

  testWidgets('long title in a single period does not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final longSection =
        section(
            slots: [
              TimetableSlotDto(
                dayOfWeek: 2,
                startPeriod: 1,
                endPeriod: 1,
                room: 'A5-301',
              ),
            ],
          )
          ..courseName =
              'Thiết kế và phát triển hệ thống phần mềm phân tán nâng cao';
    await tester.pumpWidget(
      MaterialApp(
        home: LecturerTimetableScreen(
          repository: FakeRepository([first], [longSection]),
          now: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('f18-lecturer-week-grid')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 390.0]) {
    testWidgets(
      '68dp days, fixed axis and reachable Sunday at ${width.toInt()}dp',
      (tester) async {
        tester.view.physicalSize = Size(width, 780);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            home: LecturerTimetableScreen(
              repository: FakeRepository([first], [section()]),
              now: () => now,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final scroll = find.byKey(
          const ValueKey('f18-lecturer-horizontal-scroll'),
        );
        await tester.ensureVisible(scroll);
        await tester.pumpAndSettle();
        final axis = find.byKey(const ValueKey('f18-lecturer-period-axis'));
        final monday = find.byKey(const ValueKey('f18-lecturer-day-1'));
        final tuesday = find.byKey(const ValueKey('f18-lecturer-day-2'));
        final sunday = find.byKey(const ValueKey('f18-lecturer-day-7'));
        expect(tester.getSize(monday).width, 68);
        expect(
          tester.getTopLeft(tuesday).dx - tester.getTopLeft(monday).dx,
          68,
        );
        for (var period = 1; period <= 8; period++) {
          expect(
            find.byKey(ValueKey('f18-lecturer-period-$period')),
            findsOneWidget,
          );
        }
        final initialAxisLeft = tester.getTopLeft(axis).dx;
        final viewport = tester.getRect(scroll);
        expect(
          tester
              .getRect(
                find.byKey(
                  ValueKey('f18-lecturer-day-${width == 320 ? 3 : 4}'),
                ),
              )
              .right,
          lessThanOrEqualTo(viewport.right),
        );
        expect(tester.getRect(sunday).left, greaterThan(viewport.right));
        await tester.drag(scroll, const Offset(-600, 0));
        await tester.pumpAndSettle();
        expect(tester.getRect(sunday).right, lessThanOrEqualTo(viewport.right));
        expect(
          tester.getRect(sunday).left,
          greaterThanOrEqualTo(viewport.left),
        );
        expect(tester.getTopLeft(axis).dx, initialAxisLeft);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'week blocks omit period text and overlapping blocks occupy separate lanes',
    (tester) async {
      final overlapping = [
        section(id: 1),
        section(
          id: 2,
          slots: [
            TimetableSlotDto(
              dayOfWeek: 2,
              startPeriod: 2,
              endPeriod: 4,
              room: 'B1',
            ),
          ],
        ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: LecturerTimetableScreen(
            repository: FakeRepository([first], overlapping),
            now: () => now,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final firstBlock = find.byKey(const ValueKey('f18-lecturer-block-1-2-1'));
      final secondBlock = find.byKey(
        const ValueKey('f18-lecturer-block-2-2-2'),
      );
      expect(firstBlock, findsOneWidget);
      expect(secondBlock, findsOneWidget);
      expect(
        find.descendant(of: firstBlock, matching: find.textContaining('Tiết')),
        findsNothing,
      );
      expect(
        find.descendant(of: secondBlock, matching: find.textContaining('Tiết')),
        findsNothing,
      );
      expect(
        tester.getRect(firstBlock).right,
        lessThanOrEqualTo(tester.getRect(secondBlock).left),
      );
      expect(tester.getSize(firstBlock).height, 3 * 52 - 4);
      expect(tester.getSize(secondBlock).height, 3 * 52 - 4);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('list card retains long room, codes, credits, phase and lecturer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const longRoom =
        'Tòa nhà thực hành chuyên ngành tầng mười phòng thí nghiệm mạng máy tính';
    final detailed = section(
      slots: [
        TimetableSlotDto(
          dayOfWeek: 2,
          startPeriod: 1,
          endPeriod: 1,
          room: longRoom,
        ),
      ],
    )..sectionCode = 'MOBI3301-CLASS-LECTURER-2026-VERY-LONG';
    await tester.pumpWidget(
      MaterialApp(
        home: LecturerTimetableScreen(
          repository: FakeRepository([first], [detailed]),
          now: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('f18-lecturer-view-list')));
    await tester.pumpAndSettle();
    expect(
      find.text('MOBI3301 · Lớp MOBI3301-CLASS-LECTURER-2026-VERY-LONG'),
      findsOneWidget,
    );
    expect(find.text('3 tín chỉ'), findsOneWidget);
    expect(find.text('Phòng $longRoom'), findsOneWidget);
    expect(find.text('Đợt 1'), findsOneWidget);
    expect(find.text('Giảng viên: Giảng viên'), findsOneWidget);
    await tester.ensureVisible(find.text('Phòng $longRoom'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Phòng $longRoom')).bottom,
      lessThan(tester.getRect(find.byType(NavigationBar)).top),
    );
    expect(tester.takeException(), isNull);
  });
}
