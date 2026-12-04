import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/enrollment_rules.dart';
import 'package:smart_course_registration_chatbot_server/src/services/teaching_schedule_rules.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime.utc(2026, 9);
  final term = AcademicTerm(
    academicYear: '2026-2027',
    termName: 'HK1',
    status: 'PLANNED',
    maxCreditsPerTerm: 40,
    startAt: now,
    endAt: DateTime.utc(2027, 1),
    phase1StartAt: now,
    phase1EndAt: DateTime.utc(2026, 10),
    phase2StartAt: DateTime.utc(2026, 11),
    phase2EndAt: DateTime.utc(2026, 12),
  );

  test('credit limit honors the term and the absolute cap of 28', () {
    expect(maxAllowedCredits(term), 28);
    expect(maxAllowedCredits(term.copyWith(maxCreditsPerTerm: 18)), 18);
  });

  test(
    'only published, non-cancelled passed courses satisfy prerequisites',
    () {
      Enrollment result(
        int sectionId, {
        String status = 'COMPLETED',
        String gradeStatus = 'PUBLISHED',
        String resultStatus = 'PASSED',
        DateTime? publishedAt,
      }) => Enrollment(
        studentId: 1,
        sectionId: sectionId,
        enrollmentType: 'REGULAR',
        status: status,
        registrationOrigin: RegistrationOrigin.initial,
        registeredAt: now,
        gradeStatus: gradeStatus,
        resultStatus: resultStatus,
        publishedAt: publishedAt,
      );

      CourseSection section(int id, String status) => CourseSection(
        id: id,
        courseId: id * 10,
        termId: 1,
        teachingPhase: 1,
        lecturerId: 1,
        sectionCode: 'L$id',
        capacity: 30,
        status: status,
        createdAt: now,
      );

      final enrollments = [
        result(1, publishedAt: now),
        result(2, publishedAt: now, status: 'CANCELLED'),
        result(3, publishedAt: now),
        result(4, publishedAt: null),
        result(5, publishedAt: now, resultStatus: 'FAILED'),
        result(6, publishedAt: now, gradeStatus: 'DRAFT'),
      ];
      final sections = {
        for (var id = 1; id <= 6; id++)
          id: section(id, id == 3 ? 'CANCELLED' : 'COMPLETED'),
      };

      expect(passedCourseIds(enrollments, sections), {10});
      expect(isOfficialResult(enrollments[4]), isTrue);
      expect(isOfficiallyPassed(enrollments[4]), isFalse);
    },
  );

  test('phase and timetable overlap includes shared endpoints', () {
    final first = requireTeachingPhaseRange(term, 1);
    final second = requireTeachingPhaseRange(term, 2);
    expect(teachingPhasesOverlap(first, second), isFalse);
    expect(
      teachingPhasesOverlap(
        first,
        (start: first.end, end: first.end.add(const Duration(days: 1))),
      ),
      isTrue,
    );
    expect(
      weeklySlotsOverlap(
        (day: 2, start: 1, end: 3),
        (day: 2, start: 3, end: 5),
      ),
      isTrue,
    );
    expect(
      weeklySlotsOverlap(
        (day: 2, start: 1, end: 3),
        (day: 3, start: 1, end: 3),
      ),
      isFalse,
    );
  });

  test('missing teaching phase keeps the existing error code', () {
    expect(
      () => requireTeachingPhaseRange(term.copyWith(phase1EndAt: null), 1),
      throwsA(
        isA<AppException>().having(
          (error) => error.code,
          'code',
          'TERM_PHASE_NOT_CONFIGURED',
        ),
      ),
    );
  });
}
