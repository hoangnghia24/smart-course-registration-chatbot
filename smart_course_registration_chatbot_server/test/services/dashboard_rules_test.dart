import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/dashboard_rules.dart';
import 'package:test/test.dart';

void main() {
  test('empty roster is not a completed grade entry', () {
    expect(gradeState(0, 0), 'NOT_STARTED');
    expect(gradeState(3, 0), 'NOT_STARTED');
    expect(gradeState(3, 1), 'IN_PROGRESS');
    expect(gradeState(3, 3), 'COMPLETED');
  });

  test('registration window follows server time and term status', () {
    final now = DateTime.utc(2026, 12, 13, 12);
    AcademicTerm term({
      String status = 'ACTIVE',
      DateTime? start,
      DateTime? end,
      DateTime? adjustmentStart,
      DateTime? adjustmentEnd,
    }) => AcademicTerm(
      academicYear: '2026-2027',
      termName: 'HK1',
      status: status,
      maxCreditsPerTerm: 28,
      startAt: now,
      endAt: now.add(const Duration(days: 90)),
      round1SeniorStartAt: start,
      round1JuniorStartAt: start,
      round1EndAt: end,
      round2SeniorStartAt: adjustmentStart,
      round2JuniorStartAt: adjustmentStart,
      round2EndAt: adjustmentEnd,
    );

    expect(registrationWindow(term(), now).status, 'NOT_CONFIGURED');
    expect(
      registrationWindow(
        term(
          start: now.add(const Duration(hours: 1)),
          end: now.add(const Duration(hours: 2)),
        ),
        now,
      ).status,
      'NOT_YET_OPEN',
    );
    expect(
      registrationWindow(
        term(
          start: now,
          end: now.add(const Duration(hours: 1)),
        ),
        now,
      ).status,
      'OPEN',
    );
    expect(
      registrationWindow(
        term(
          start: now.subtract(const Duration(days: 2)),
          end: now.subtract(const Duration(days: 1)),
          adjustmentStart: now,
          adjustmentEnd: now.add(const Duration(days: 1)),
        ),
        now,
      ).status,
      'OPEN',
    );
    expect(
      registrationWindow(
        term(
          status: 'CLOSED',
          start: now,
          end: now.add(const Duration(days: 1)),
        ),
        now,
      ).status,
      'ENDED',
    );
    expect(
      registrationWindow(
        term(
          start: now.subtract(const Duration(days: 2)),
          end: now.subtract(const Duration(days: 1)),
        ),
        now,
      ).status,
      'ENDED',
    );
  });
}
