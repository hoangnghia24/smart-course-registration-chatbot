import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_flutter/core/time/academic_time.dart';

void main() {
  group('AcademicTime UTC+7 calendar boundaries', () {
    test('converts instants to Vietnam academic dates and times', () {
      expect(AcademicTime.date(DateTime.utc(2026, 11, 30, 17)), '01/12/2026');
      expect(
        AcademicTime.dateTime(DateTime.utc(2026, 11, 30, 17)),
        '01/12/2026 00:00',
      );
      expect(
        AcademicTime.dateTime(DateTime.utc(2026, 12, 1, 16, 59, 59)),
        '01/12/2026 23:59',
      );
      expect(
        AcademicTime.dateTime(DateTime.utc(2026, 12, 1, 17)),
        '02/12/2026 00:00',
      );
    });

    test('calendar date does not depend on the input DateTime offset', () {
      final utc = AcademicTime.calendarDate(DateTime.utc(2026, 12, 1, 17));
      final offset = AcademicTime.calendarDate(
        DateTime.parse('2026-12-02T02:00:00+09:00'),
      );
      expect((utc.year, utc.month, utc.day), (2026, 12, 2));
      expect((offset.year, offset.month, offset.day), (2026, 12, 2));
    });

    test('round trip and date boundaries remain UTC instants', () {
      final civil = DateTime(2026, 12, 1, 9, 30, 12, 345, 678);
      expect(
        AcademicTime.fromVietnam(civil),
        DateTime.utc(2026, 12, 1, 2, 30, 12, 345, 678),
      );
      expect(
        AcademicTime.dateBoundary(DateTime(2026, 12, 1), end: false),
        DateTime.utc(2026, 11, 30, 17),
      );
      expect(
        AcademicTime.dateBoundary(DateTime(2026, 12, 1), end: true),
        DateTime.utc(2026, 12, 1, 16, 59, 59, 999),
      );
    });

    test('week boundaries use the academic calendar', () {
      expect(
        (
          AcademicTime.mondayOf(DateTime.utc(2026, 12, 6, 17)).year,
          AcademicTime.mondayOf(DateTime.utc(2026, 12, 6, 17)).month,
          AcademicTime.mondayOf(DateTime.utc(2026, 12, 6, 17)).day,
        ),
        (2026, 12, 7),
      );
      expect(
        (
          AcademicTime.sundayOf(DateTime.utc(2026, 12, 6, 17)).year,
          AcademicTime.sundayOf(DateTime.utc(2026, 12, 6, 17)).month,
          AcademicTime.sundayOf(DateTime.utc(2026, 12, 6, 17)).day,
        ),
        (2026, 12, 13),
      );
    });
  });
}
