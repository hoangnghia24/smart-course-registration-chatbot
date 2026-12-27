import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/registration_plan_rules.dart';
import 'package:smart_course_registration_chatbot_server/src/services/schedule_book.dart';
import 'package:smart_course_registration_chatbot_server/src/services/teaching_schedule_rules.dart';
import 'package:smart_course_registration_chatbot_server/src/services/term_planning_rules.dart';
import 'package:smart_course_registration_chatbot_server/src/services/term_section_scheduler.dart';
import 'package:test/test.dart';

SectionToSchedule _section(
  String key, {
  int phase = 1,
  int index = 1,
  int sessionPeriods = 3,
  int sessions = 1,
  int capacity = 40,
  bool online = false,
  Set<String> streams = const {'K26#1'},
  int? lecturer = 1,
}) => SectionToSchedule(
  planKey: key,
  courseCode: key,
  phase: phase,
  index: index,
  sessionPeriods: sessionPeriods,
  sessions: sessions,
  capacity: capacity,
  isOnline: online,
  streams: streams,
  lecturerId: lecturer,
);

TermSectionScheduler _scheduler({List<Room>? rooms}) => TermSectionScheduler(
  rooms:
      rooms ??
      [
        Room(code: 'A1-101', capacity: 60),
        Room(code: 'A1-102', capacity: 45),
      ],
);

void main() {
  test('weeks, sessions per week and section length follow R22', () {
    final tenWeeks = (
      start: DateTime.utc(2026, 8, 24),
      end: DateTime.utc(2026, 11, 2),
    );
    expect(teachingWeeks(tenWeeks), 10);
    int sessions(int credits, int periods) => sessionsPerWeek(
      totalPeriods: credits * 15,
      weeks: 10,
      sessionPeriods: periods,
    );
    expect(sessions(3, 3), 2);
    expect(sessions(3, 5), 1);
    expect(sessions(2, 3), 1);
    expect(sessions(4, 5), 2);
    expect(
      suggestedSessionPeriods(hasPractice: true, courseCode: 'X'),
      5,
    );
    expect(
      suggestedSessionPeriods(hasPractice: false, courseCode: 'PHYS111202'),
      5,
    );
    expect(
      suggestedSessionPeriods(hasPractice: false, courseCode: 'PHED110513'),
      3,
    );
    expect(kOnsiteOnlyCourseCodes, hasLength(20));
  });

  test('phase conflict only exists when both phases have students', () {
    expect(resolvePhase({1: 10, null: 5}), (phase: 1, conflict: false));
    expect(resolvePhase({null: 5}), (phase: null, conflict: false));
    expect(resolvePhase({1: 10, 2: 20}), (phase: 2, conflict: true));
    expect(resolvePhase({1: 10, 2: 10}), (phase: 1, conflict: true));
  });

  test('section codes continue after the largest number in use', () {
    final used = {'CS-01', 'CS-07', 'CSX-09'};
    expect(nextSectionCodes(used, prefix: 'CS', count: 2), ['CS-08', 'CS-09']);
    expect(nextSectionCodes(used, prefix: 'CS', count: 1), ['CS-10']);
  });

  test('planned semester of a cohort', () {
    AcademicTerm term(String name) => AcademicTerm(
      academicYear: '2026-2027',
      termName: name,
      status: 'PLANNED',
      maxCreditsPerTerm: 28,
      startAt: DateTime.utc(2026, 9),
      endAt: DateTime.utc(2027, 1),
    );
    CurriculumVersion version(String status) => CurriculumVersion(
      curriculumId: 1,
      versionCode: 'V',
      effectiveYear: 2023,
      status: status,
    );
    final published = version('PUBLISHED');
    expect(resolveCohortPlannedSemester(2024, published, term('HK1')), 5);
    expect(resolveCohortPlannedSemester(2024, published, term('HK2')), 6);
    expect(resolveCohortPlannedSemester(2027, published, term('HK1')), isNull);
    expect(
      resolveCohortPlannedSemester(2024, version('DRAFT'), term('HK1')),
      isNull,
    );
  });

  test('five-period slots overlap both morning three-period slots', () {
    final long = TermSectionScheduler.slotGrid(5).first;
    expect(long, (day: 1, start: 1, end: 5));
    final monday = [
      for (final s in TermSectionScheduler.slotGrid(3))
        if (s.day == 1) weeklySlotsOverlap(long, s),
    ];
    expect(monday, [true, true, false, false]);
    expect(
      TermSectionScheduler.slotGrid(3).every((s) => s.day <= 6),
      isTrue,
    );
  });

  group('room conflict', () {
    final term = AcademicTerm(
      id: 1,
      academicYear: '2026-2027',
      termName: 'HK1',
      status: 'PLANNED',
      maxCreditsPerTerm: 28,
      startAt: DateTime.utc(2026, 9),
      endAt: DateTime.utc(2027, 1),
    );
    ScheduleBook book(String status) => ScheduleBook(term, [
      BookedSection(
        section: CourseSection(
          id: 5,
          courseId: 1,
          termId: 1,
          teachingPhase: 1,
          lecturerId: 1,
          sectionCode: 'CS-01',
          capacity: 40,
          status: status,
          createdAt: DateTime.utc(2026),
        ),
        range: (start: DateTime.utc(2026, 9), end: DateTime.utc(2026, 11)),
        slots: [(slot: (day: 2, start: 1, end: 3), room: 'A1-101')],
      ),
    ]);
    const partly = [(slot: (day: 2, start: 3, end: 5), room: 'A1-101')];

    test('partial overlap in the same phase conflicts', () {
      expect(
        book('OPEN').roomConflict(teachingPhase: 1, slots: partly)?.room,
        'A1-101',
      );
      expect(
        book('OPEN').roomConflict(teachingPhase: 2, slots: partly),
        isNull,
      );
      expect(
        book(
          'OPEN',
        ).roomConflict(teachingPhase: 1, slots: partly, exceptSectionId: 5),
        isNull,
      );
    });
    test('drafts can be ignored when opening', () {
      expect(
        book('DRAFT').roomConflict(
          teachingPhase: 1,
          slots: partly,
          ignoreDrafts: true,
        ),
        isNull,
      );
    });
  });

  group('scheduler', () {
    test('keeps one stream free of clashes and picks the smallest room', () {
      final sections = [
        _section('LAB', sessionPeriods: 5),
        _section('MATH', sessions: 2),
        _section('PHYS', sessions: 2),
      ];
      _scheduler().scheduleAll(sections);
      final taken = <WeeklySlot>[];
      for (final s in sections) {
        expect(s.reasonCode, isNull);
        expect(s.lecturerId, isNotNull);
        expect(s.slots, hasLength(s.sessions));
        expect(s.slots.map((x) => x.room).toSet(), {'A1-102'});
        for (final x in s.slots) {
          expect(taken.any((t) => weeklySlotsOverlap(t, x.slot)), isFalse);
          taken.add(x.slot);
        }
        expect({for (final x in s.slots) x.slot.day}, hasLength(s.sessions));
      }
    });

    test(
      'different streams share a slot only with other room and lecturer',
      () {
        final one = _section('X', streams: {'K26#1'});
        final two = _section(
          'X',
          index: 2,
          streams: {'K26#2'},
          lecturer: 2,
        );
        _scheduler().scheduleAll([one, two]);
        expect(one.slots.single.slot, two.slots.single.slot);
        expect(one.slots.single.room, isNot(two.slots.single.room));
        expect(one.lecturerId, isNot(two.lecturerId));
      },
    );

    test('is stable across runs', () {
      List<SectionToSchedule> run() {
        final s = [
          for (var i = 1; i <= 6; i++)
            _section('C$i', sessions: 2, streams: {'K#${i % 2}'}),
        ];
        _scheduler().scheduleAll(s);
        return s;
      }

      final (first, second) = (run(), run());
      for (var i = 0; i < first.length; i++) {
        expect(second[i].slots, first[i].slots);
        expect(second[i].lecturerId, first[i].lecturerId);
      }
    });

    test('no chosen lecturer keeps the schedule and stays without one', () {
      final s = _section('X', lecturer: null);
      _scheduler()
        ..occupyLecturer(1, 1, TermSectionScheduler.slotGrid(3))
        ..scheduleAll([s]);
      expect(s.slots.single.room, isNotEmpty);
      expect(s.lecturerId, isNull);
      expect(s.reasonCode, isNull);
    });

    test('a chosen lecturer is never double booked', () {
      final sections = [
        for (var i = 1; i <= 2; i++)
          _section('X', index: i, streams: {'K26#$i'}),
      ];
      _scheduler().scheduleAll(sections);
      expect(
        weeklySlotsOverlap(
          sections[0].slots.single.slot,
          sections[1].slots.single.slot,
        ),
        isFalse,
      );
    });

    test('a chosen lecturer without a free slot is kept, unscheduled', () {
      final s = _section('X');
      _scheduler()
        ..occupyLecturer(1, 1, TermSectionScheduler.slotGrid(3))
        ..scheduleAll([s]);
      expect(s.slots, isEmpty);
      expect(s.lecturerId, 1);
      expect(s.reasonCode, kNoFreeLecturer);
    });

    test('a full stream leaves the section unscheduled', () {
      final s = _section('X');
      _scheduler()
        ..occupyStream('K26#1', 1, TermSectionScheduler.slotGrid(3))
        ..scheduleAll([s]);
      expect(s.slots, isEmpty);
      expect(s.reasonCode, kNoFreeSlot);
    });

    test('no room keeps slots and lecturer with an empty room', () {
      final onsite = _section('X', capacity: 100);
      final online = _section('Y', capacity: 100, online: true);
      _scheduler().scheduleAll([onsite, online]);
      expect(onsite.slots.single.room, isEmpty);
      expect(onsite.lecturerId, isNotNull);
      expect(online.slots.single.room, isEmpty);
      expect(online.lecturerId, isNotNull);
    });
  });
}
