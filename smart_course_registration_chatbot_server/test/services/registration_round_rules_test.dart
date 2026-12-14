import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/registration_round_rules.dart';
import 'package:test/test.dart';

void main() {
  final round1Senior = DateTime.utc(2026, 8, 10);
  final round1End = DateTime.utc(2026, 8, 20);
  final round2Senior = DateTime.utc(2026, 10, 1);
  final round2End = DateTime.utc(2026, 10, 10);

  AcademicTerm term({String status = 'PLANNED'}) => AcademicTerm(
    academicYear: '2026-2027',
    termName: 'HK1',
    status: status,
    maxCreditsPerTerm: 28,
    startAt: DateTime.utc(2026, 9, 1),
    endAt: DateTime.utc(2027, 1, 31),
    round1SeniorStartAt: round1Senior,
    round1JuniorStartAt: round1Senior.add(const Duration(days: 1)),
    round1EndAt: round1End,
    round2SeniorStartAt: round2Senior,
    round2JuniorStartAt: round2Senior.add(const Duration(days: 1)),
    round2EndAt: round2End,
  );

  test('studyYear counts the admission year as year 1', () {
    expect(studyYear(2026, term()), 1);
    expect(studyYear(2024, term()), 3);
    expect(studyYear(2021, term()), 6);
    expect(studyYear(null, term()), isNull);
    expect(studyYear(2027, term()), isNull);
  });

  test(
    'year 3 and above (including 5+) open early; missing data opens late',
    () {
      expect(isSeniorGroup(1), isFalse);
      expect(isSeniorGroup(2), isFalse);
      expect(isSeniorGroup(3), isTrue);
      expect(isSeniorGroup(5), isTrue);
      expect(isSeniorGroup(null), isFalse);
    },
  );

  test('juniors open one day later and both groups end together', () {
    final firstDay = round1Senior.add(const Duration(hours: 2));
    expect(openRound(term(), firstDay, senior: true)?.round, 1);
    expect(openRound(term(), firstDay, senior: false), isNull);

    final secondDay = round1Senior.add(const Duration(days: 1));
    expect(openRound(term(), secondDay, senior: false)?.round, 1);

    expect(openRound(term(), round1End, senior: true)?.round, 1);
    expect(openRound(term(), round1End, senior: false)?.round, 1);
    final after = round1End.add(const Duration(seconds: 1));
    expect(openRound(term(), after, senior: true), isNull);
    expect(openRound(term(), after, senior: false), isNull);
  });

  test('round 1 edits both teaching phases, round 2 only phase 2', () {
    final round1 = openRound(term(), round1End, senior: true)!;
    final round2 = openRound(term(), round2End, senior: true)!;
    expect(round1.editablePhases, [1, 2]);
    expect(round1.origin, RegistrationOrigin.round_1);
    expect(round2.editablePhases, [2]);
    expect(round2.origin, RegistrationOrigin.round_2);
  });

  test('closed terms never open', () {
    expect(openRound(term(status: 'CLOSED'), round1End, senior: true), isNull);
  });
}
