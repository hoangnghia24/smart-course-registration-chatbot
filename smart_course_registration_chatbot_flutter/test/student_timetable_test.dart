import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/data/student_timetable_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/domain/timetable_week.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/domain/timetable_lanes.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/presentation/student_timetable_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/presentation/timetable_controller.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/student_timetable_changes.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student/student_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/student_timetable_repository_scope.dart';

AcademicTerm fixtureTerm(int id, {DateTime? start, DateTime? end}) =>
    AcademicTerm(
      id: id,
      academicYear: id == 1 ? '2026–2027' : '2027–2028',
      termName: 'Học kỳ $id',
      status: 'ACTIVE',
      maxCreditsPerTerm: 24,
      startAt: start ?? DateTime.utc(2026, 11, 30),
      endAt: end ?? DateTime.utc(2027, 1, 31),
      phase1StartAt: start ?? DateTime.utc(2026, 12, 1),
      phase1EndAt: end ?? DateTime.utc(2026, 12, 31),
      phase2StartAt: DateTime.utc(2027, 1, 1),
      phase2EndAt: DateTime.utc(2027, 1, 31),
    );

StudentEnrollmentDto fixtureEnrollment({
  int id = 1,
  int termId = 1,
  String name = 'Lập trình Di động',
  String? lecturer = 'Trần Minh Khoa',
  int day = 2,
  int startPeriod = 1,
  int endPeriod = 3,
  int phase = 1,
  String status = 'ENROLLED',
}) => StudentEnrollmentDto(
  enrollmentId: id,
  section: CourseSectionDto(
    id: id,
    sectionCode: 'MOBI3301-0$id',
    courseId: id,
    courseCode: 'MOBI3301',
    courseName: name,
    credits: 3,
    termId: termId,
    academicYear: '2026–2027',
    termName: 'Học kỳ 1',
    teachingPhase: phase,
    lecturerId: id,
    lecturerCode: 'GV$id',
    lecturerName: lecturer,
    capacity: 40,
    minimumEnrollment: 0,
    reservedSeats: 0,
    currentEnrollment: 1,
    availableSeats: 39,
    autoAssignmentCapacity: 40,
    status: 'OPEN',
    timetable: [
      TimetableSlotDto(
        id: id,
        dayOfWeek: day,
        startPeriod: startPeriod,
        endPeriod: endPeriod,
        room: 'A5-301',
      ),
    ],
  ),
  status: status,
  isOfficial: status == 'ENROLLED',
  enrollmentType: 'REGULAR',
  source: EnrollmentSource.selfRegistered,
  registrationOrigin: RegistrationOrigin.initial,
  registeredAt: DateTime.utc(2026, 11, 20),
);

class FakeTimetableRepository implements StudentTimetableRepository {
  FakeTimetableRepository(this.terms, this.schedule);

  final List<AcademicTerm> terms;
  final Map<int, List<StudentEnrollmentDto>> schedule;
  final Map<int, Completer<List<StudentEnrollmentDto>>> pending = {};
  bool failTerms = false;
  bool failTimetable = false;

  @override
  Future<List<AcademicTerm>> getTerms() async {
    if (failTerms) throw StateError('offline');
    return terms;
  }

  @override
  Future<List<StudentEnrollmentDto>> getMyTimetable(int termId) async {
    if (failTimetable) throw StateError('offline');
    final completer = pending[termId];
    if (completer != null) return completer.future;
    return schedule[termId] ?? [];
  }
}

void main() {
  final monday = DateTime(2026, 11, 30);
  final current = DateTime(2026, 12, 3);

  group('F18 calendar domain', () {
    test('Monday to Sunday and adjacent weeks', () {
      expect(mondayOf(DateTime(2026, 12, 6)), monday);
      expect(sundayOf(current), DateTime(2026, 12, 6));
      expect(shiftWeek(monday, -1), DateTime(2026, 11, 23));
      expect(shiftWeek(monday, 1), DateTime(2026, 12, 7));
      expect(weekLabel(monday), '30/11 – 06/12/2026');
    });

    test('phase boundaries include only actual teaching dates', () {
      final term = fixtureTerm(1);
      final enrollment = fixtureEnrollment();
      expect(
        meetingsForWeek(term, [enrollment], monday).single.date,
        DateTime(2026, 12, 1),
      );
      expect(
        meetingsForWeek(term, [enrollment], DateTime(2026, 11, 23)),
        isEmpty,
      );
      expect(
        meetingsForWeek(term, [enrollment], DateTime(2027, 1, 4)),
        isEmpty,
      );
      expect(
        meetingsForWeek(term, [
          fixtureEnrollment(phase: 2),
        ], DateTime(2027, 1, 4)),
        hasLength(1),
      );
      expect(
        meetingsForWeek(term, [fixtureEnrollment(status: 'CANCELLED')], monday),
        isEmpty,
      );
    });

    test('multiple classes on one day and multi-period durations', () {
      final meetings = meetingsForWeek(fixtureTerm(1), [
        fixtureEnrollment(),
        fixtureEnrollment(
          id: 2,
          name: 'Cơ sở dữ liệu',
          startPeriod: 4,
          endPeriod: 6,
        ),
      ], monday);
      expect(meetings, hasLength(2));
      expect(meetings.map((item) => item.date).toSet(), hasLength(1));
      expect(
        meetings.first.slot.endPeriod - meetings.first.slot.startPeriod + 1,
        3,
      );
    });

    test('email is never used as a lecturer name', () {
      final meeting = meetingsForWeek(
        fixtureTerm(1),
        [fixtureEnrollment(lecturer: 'teacher@example.edu')],
        monday,
      ).single;
      expect(meeting.lecturerName, isNull);
    });
  });

  List<TimetablePlacement> lanes(List<StudentEnrollmentDto> records) =>
      placeTimetableMeetings(
        meetingsForWeek(fixtureTerm(1), records, monday),
      );

  group('F18 overlap lanes', () {
    test('identical intervals occupy separate stable lanes', () {
      final first = fixtureEnrollment(id: 1);
      final second = fixtureEnrollment(id: 2);
      final forward = lanes([first, second]);
      final reverse = lanes([second, first]);
      expect(
        forward.map(
          (item) => (item.meeting.section.id, item.lane, item.laneCount),
        ),
        [(1, 0, 2), (2, 1, 2)],
      );
      expect(
        reverse.map(
          (item) => (item.meeting.section.id, item.lane, item.laneCount),
        ),
        [(1, 0, 2), (2, 1, 2)],
      );
    });

    test('partial overlap shares a group without changing periods', () {
      final placed = lanes([
        fixtureEnrollment(id: 1, startPeriod: 1, endPeriod: 3),
        fixtureEnrollment(id: 2, startPeriod: 3, endPeriod: 5),
      ]);
      expect(placed.map((item) => item.lane), [0, 1]);
      expect(placed.map((item) => item.meeting.slot.startPeriod), [1, 3]);
      expect(placed.map((item) => item.meeting.slot.endPeriod), [3, 5]);
    });

    test('contained meeting and three-way overlap get distinct lanes', () {
      final placed = lanes([
        fixtureEnrollment(id: 1, startPeriod: 1, endPeriod: 6),
        fixtureEnrollment(id: 2, startPeriod: 2, endPeriod: 3),
        fixtureEnrollment(id: 3, startPeriod: 2, endPeriod: 4),
      ]);
      expect(placed.map((item) => item.lane), [0, 1, 2]);
      expect(placed.map((item) => item.laneCount), [3, 3, 3]);
    });

    test('overlap chain reuses free lane but stays one group', () {
      final placed = lanes([
        fixtureEnrollment(id: 1, startPeriod: 1, endPeriod: 3),
        fixtureEnrollment(id: 2, startPeriod: 3, endPeriod: 5),
        fixtureEnrollment(id: 3, startPeriod: 5, endPeriod: 7),
      ]);
      expect(placed.map((item) => item.lane), [0, 1, 0]);
      expect(placed.map((item) => item.laneCount), [2, 2, 2]);
    });

    test('adjacent nonoverlapping periods reuse the full day lane', () {
      final placed = lanes([
        fixtureEnrollment(id: 1, startPeriod: 1, endPeriod: 3),
        fixtureEnrollment(id: 2, startPeriod: 4, endPeriod: 5),
      ]);
      expect(placed.map((item) => item.lane), [0, 0]);
      expect(placed.map((item) => item.laneCount), [1, 1]);
    });
  });

  group('F18 controller', () {
    test(
      'switching view preserves week and term; old response is ignored',
      () async {
        final repository = FakeTimetableRepository([
          fixtureTerm(1),
          fixtureTerm(2),
        ], {});
        repository.pending[1] = Completer();
        repository.pending[2] = Completer();
        final controller = TimetableController(repository, now: () => current);
        final load = controller.loadTerms();
        await Future<void>.delayed(Duration.zero);
        expect(controller.selectedTerm?.id, 1);
        controller.shift(1);
        controller.setView(TimetableView.list);
        expect(controller.weekStart, DateTime(2026, 12, 7));
        expect(controller.view, TimetableView.list);
        final second = controller.selectTerm(fixtureTerm(2));
        repository.pending[2]!.complete([fixtureEnrollment(id: 2, termId: 2)]);
        await second;
        repository.pending[1]!.complete([fixtureEnrollment()]);
        await load;
        expect(controller.selectedTerm?.id, 2);
        expect(controller.enrollments.single.section.termId, 2);
        controller.dispose();
      },
    );

    test('fast week navigation keeps the final week', () async {
      final controller = TimetableController(
        FakeTimetableRepository(
          [fixtureTerm(1)],
          {
            1: [fixtureEnrollment()],
          },
        ),
        now: () => current,
      );
      await controller.loadTerms();
      controller.shift(1);
      controller.shift(1);
      controller.shift(-1);
      expect(controller.weekStart, DateTime(2026, 12, 7));
      controller.dispose();
    });

    test('refresh keeps term, week and view; failure offers retry', () async {
      final repository = FakeTimetableRepository(
        [fixtureTerm(1), fixtureTerm(2)],
        {
          1: [fixtureEnrollment()],
        },
      );
      final controller = TimetableController(repository, now: () => current);
      addTearDown(controller.dispose);
      await controller.loadTerms();
      controller.shift(1);
      controller.setView(TimetableView.list);
      repository.schedule[1] = [];
      await controller.refresh();
      expect(controller.selectedTerm?.id, 1);
      expect(controller.weekStart, DateTime(2026, 12, 7));
      expect(controller.view, TimetableView.list);
      expect(controller.enrollments, isEmpty);
      repository.failTimetable = true;
      await controller.refresh();
      expect(controller.timetableError, isNotNull);
      repository.failTimetable = false;
      await controller.retry();
      expect(controller.timetableError, isNull);
      expect(controller.weekStart, DateTime(2026, 12, 7));
    });
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    FakeTimetableRepository repository, {
    double width = 390,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: StudentTimetableScreen(
          repository: repository,
          now: () => current,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('F18 widget', () {
    testWidgets('confirmed registration change refreshes official timetable', (
      tester,
    ) async {
      final repository = FakeTimetableRepository(
        [fixtureTerm(1)],
        {
          1: [fixtureEnrollment(id: 215)],
        },
      );
      await pumpScreen(tester, repository);
      await tester.tap(find.byKey(const ValueKey('f18-view-list')));
      await tester.pumpAndSettle();
      expect(find.text('Đợt 1'), findsOneWidget);
      expect(find.byKey(const ValueKey('f18-list-215-215')), findsOneWidget);
      repository.schedule[1] = [];
      notifyStudentTimetableChanged();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f18-list-215-215')), findsNothing);
      expect(
        find.text('Chưa có thời khóa biểu trong học kỳ này.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
    testWidgets('three overlapping blocks stay visible in separate lanes', (
      tester,
    ) async {
      final repository = FakeTimetableRepository(
        [fixtureTerm(1)],
        {
          1: [
            fixtureEnrollment(id: 1, startPeriod: 1, endPeriod: 4),
            fixtureEnrollment(id: 2, startPeriod: 2, endPeriod: 4),
            fixtureEnrollment(id: 3, startPeriod: 2, endPeriod: 5),
          ],
        },
      );
      await pumpScreen(tester, repository, width: 320);
      final rectangles = [1, 2, 3]
          .map((id) => tester.getRect(find.byKey(ValueKey('f18-grid-$id-$id'))))
          .toList();
      for (var i = 0; i < rectangles.length; i++) {
        for (var j = i + 1; j < rectangles.length; j++) {
          expect(rectangles[i].overlaps(rectangles[j]), isFalse);
        }
      }
      expect(find.text('Tiết 1–4'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('block position and height follow inclusive period range', (
      tester,
    ) async {
      final repository = FakeTimetableRepository(
        [fixtureTerm(1)],
        {
          1: [
            fixtureEnrollment(id: 1, startPeriod: 1, endPeriod: 3),
            fixtureEnrollment(id: 2, startPeriod: 4, endPeriod: 5),
          ],
        },
      );
      await pumpScreen(tester, repository);
      final first = tester.getRect(find.byKey(const ValueKey('f18-grid-1-1')));
      final second = tester.getRect(find.byKey(const ValueKey('f18-grid-2-2')));
      expect(first.height, 3 * 42 - 4);
      expect(second.height, 2 * 42 - 4);
      expect(second.top - first.top, 3 * 42);
      expect(first.left, second.left);
    });

    testWidgets(
      'weekend header and blocks scroll together while axis stays fixed',
      (tester) async {
        final repository = FakeTimetableRepository(
          [fixtureTerm(1)],
          {
            1: [
              fixtureEnrollment(id: 1, day: 6),
              fixtureEnrollment(id: 2, day: 7),
            ],
          },
        );
        await pumpScreen(tester, repository, width: 320);
        final axisBefore = tester.getRect(
          find.byKey(const ValueKey('f18-period-axis')),
        );
        final sundayBefore = tester.getRect(
          find.byKey(const ValueKey('f18-day-7')),
        );
        final blockBefore = tester.getRect(
          find.byKey(const ValueKey('f18-grid-2-2')),
        );
        await tester.drag(
          find.byKey(const ValueKey('f18-grid-horizontal-scroll')),
          const Offset(-600, 0),
        );
        await tester.pumpAndSettle();
        final axisAfter = tester.getRect(
          find.byKey(const ValueKey('f18-period-axis')),
        );
        final sundayAfter = tester.getRect(
          find.byKey(const ValueKey('f18-day-7')),
        );
        final blockAfter = tester.getRect(
          find.byKey(const ValueKey('f18-grid-2-2')),
        );
        expect(axisAfter.left, axisBefore.left);
        expect(sundayAfter.left, lessThan(sundayBefore.left));
        expect(
          blockAfter.left - blockBefore.left,
          closeTo(sundayAfter.left - sundayBefore.left, 0.01),
        );
        expect(sundayAfter.left, lessThan(320));
        expect(find.text('T7'), findsOneWidget);
        expect(find.text('CN'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('periods beyond SVG range scroll vertically with the axis', (
      tester,
    ) async {
      final repository = FakeTimetableRepository(
        [fixtureTerm(1)],
        {
          1: [fixtureEnrollment(endPeriod: 10)],
        },
      );
      await pumpScreen(tester, repository, width: 320);
      expect(find.byKey(const ValueKey('f18-period-10')), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('f18-week-grid'))).height,
        greaterThan(43 + 6 * 42),
      );
      await tester.ensureVisible(find.byKey(const ValueKey('f18-period-10')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('lecturer appears in a tall block; email never appears', (
      tester,
    ) async {
      final repository = FakeTimetableRepository(
        [fixtureTerm(1)],
        {
          1: [
            fixtureEnrollment(),
            fixtureEnrollment(id: 2, day: 4, lecturer: 'teacher@example.edu'),
          ],
        },
      );
      await pumpScreen(tester, repository, width: 320);
      expect(find.text('Trần Minh Khoa'), findsOneWidget);
      expect(find.textContaining('teacher@example.edu'), findsNothing);
      expect(tester.takeException(), isNull);
    });
    testWidgets('week grid, list, navigation and same-day classes', (
      tester,
    ) async {
      final repository = FakeTimetableRepository(
        [fixtureTerm(1)],
        {
          1: [
            fixtureEnrollment(),
            fixtureEnrollment(
              id: 2,
              name: 'Cơ sở dữ liệu',
              startPeriod: 4,
              endPeriod: 6,
            ),
          ],
        },
      );
      await pumpScreen(tester, repository);
      expect(find.byKey(const ValueKey('f18-week-grid')), findsOneWidget);
      expect(find.byKey(const ValueKey('f18-grid-1-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('f18-grid-2-2')), findsOneWidget);
      expect(find.text('Tiết 1–3'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('f18-view-list')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f18-list')), findsOneWidget);
      expect(find.text('THỨ BA · 01/12/2026'), findsOneWidget);
      expect(find.byKey(const ValueKey('f18-list-1-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('f18-list-2-2')), findsOneWidget);
      expect(find.text('Tiết 1–3 · Phòng A5-301'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('f18-next-week')));
      await tester.pumpAndSettle();
      expect(find.text('07/12 – 13/12/2026'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('f18-view-week')));
      await tester.pumpAndSettle();
      expect(find.text('07/12 – 13/12/2026'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('f18-previous-week')));
      await tester.pumpAndSettle();
      expect(find.text('30/11 – 06/12/2026'), findsOneWidget);
    });

    testWidgets('term change reloads the timetable', (tester) async {
      final repository = FakeTimetableRepository(
        [fixtureTerm(1), fixtureTerm(2)],
        {
          1: [fixtureEnrollment()],
          2: [fixtureEnrollment(id: 2, termId: 2, name: 'Mạng máy tính')],
        },
      );
      await pumpScreen(tester, repository);
      await tester.tap(find.byKey(const ValueKey('f18-term-selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2027–2028 · Học kỳ 2').last);
      await tester.pumpAndSettle();
      expect(find.text('Mạng máy tính'), findsOneWidget);
      expect(find.text('Lập trình Di động'), findsNothing);
    });

    testWidgets('empty and backend error states', (tester) async {
      final repository = FakeTimetableRepository([fixtureTerm(1)], {});
      await pumpScreen(tester, repository);
      expect(
        find.text('Chưa có thời khóa biểu trong học kỳ này.'),
        findsOneWidget,
      );
      repository.failTimetable = true;
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester, repository);
      expect(find.text('Không tải được thời khóa biểu.'), findsOneWidget);
      repository.failTimetable = false;
      await tester.tap(find.byKey(const ValueKey('f18-retry')));
      await tester.pumpAndSettle();
      expect(
        find.text('Chưa có thời khóa biểu trong học kỳ này.'),
        findsOneWidget,
      );
    });

    testWidgets('last list card is reachable above the bottom navigation', (
      tester,
    ) async {
      final repository = FakeTimetableRepository(
        [fixtureTerm(1)],
        {
          1: [
            for (var id = 1; id <= 12; id++)
              fixtureEnrollment(id: id, day: 2, startPeriod: 1, endPeriod: 1),
          ],
        },
      );
      await pumpScreen(tester, repository, width: 320);
      await tester.tap(find.byKey(const ValueKey('f18-view-list')));
      await tester.pumpAndSettle();

      final last = find.byKey(const ValueKey('f18-list-12-12'));
      expect(last, findsOneWidget);
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();

      final lastRect = tester.getRect(last);
      final navigationRect = tester.getRect(find.byType(NavigationBar));
      expect(lastRect.top, greaterThanOrEqualTo(0));
      expect(lastRect.bottom, lessThanOrEqualTo(navigationRect.top));
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.byKey(const ValueKey('f18-view-week')));
      await tester.tap(find.byKey(const ValueKey('f18-view-week')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f18-week-grid')), findsOneWidget);
    });

    testWidgets('no terms and term loading error have visible states', (
      tester,
    ) async {
      final repository = FakeTimetableRepository([], {});
      await pumpScreen(tester, repository);
      expect(find.text('Không có học kỳ phù hợp.'), findsOneWidget);
      repository.failTerms = true;
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester, repository);
      expect(find.text('Không tải được danh sách học kỳ.'), findsOneWidget);
      repository.failTerms = false;
      await tester.tap(find.byKey(const ValueKey('f18-retry')));
      await tester.pumpAndSettle();
      expect(find.text('Không có học kỳ phù hợp.'), findsOneWidget);
    });

    testWidgets('week outside teaching phase shows weekly empty state', (
      tester,
    ) async {
      final repository = FakeTimetableRepository(
        [fixtureTerm(1)],
        {
          1: [fixtureEnrollment()],
        },
      );
      await pumpScreen(tester, repository);
      await tester.tap(find.byKey(const ValueKey('f18-next-week')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byKey(const ValueKey('f18-next-week')));
        await tester.pumpAndSettle();
      }
      expect(find.text('Không có lịch học trong tuần này.'), findsOneWidget);
    });

    testWidgets('dashboard shows today schedule using the shared scope', (
      tester,
    ) async {
      final repository = FakeTimetableRepository(
        [fixtureTerm(1)],
        {
          1: [fixtureEnrollment()],
        },
      );
      await tester.pumpWidget(
        StudentTimetableRepositoryScope(
          repository: repository,
          child: MaterialApp(
            home: StudentDashboard(
              authenticatedUser: const F01User(
                accountId: 1,
                role: F01Role.student,
                status: 'ACTIVE',
                studentCode: '23110001',
              ),
              now: () => DateTime(2026, 12, 1),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Lịch học hôm nay'), findsOneWidget);
      expect(find.text('Lập trình Di động'), findsOneWidget);
      expect(find.textContaining('A5-301'), findsOneWidget);
      expect(find.text('Giảng viên: Trần Minh Khoa'), findsOneWidget);
    });

    for (final width in [320.0, 390.0]) {
      testWidgets('long title fits ${width.toInt()} px', (tester) async {
        final repository = FakeTimetableRepository(
          [fixtureTerm(1)],
          {
            1: [
              fixtureEnrollment(
                name:
                    'Thiết kế và phát triển hệ thống phần mềm phân tán nâng cao',
              ),
            ],
          },
        );
        await pumpScreen(tester, repository, width: width);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('f18-view-list')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
