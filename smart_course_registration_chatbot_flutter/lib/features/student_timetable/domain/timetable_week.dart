import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import '../../../core/time/academic_time.dart';

/// Calendar dates are compared without a time component. The server's term
/// boundaries are instants; their local calendar dates are inclusive.
DateTime calendarDate(DateTime value) {
  return AcademicTime.calendarDate(value);
}

DateTime mondayOf(DateTime value) => AcademicTime.mondayOf(value);

DateTime sundayOf(DateTime value) => AcademicTime.sundayOf(value);

DateTime shiftWeek(DateTime monday, int weeks) =>
    AcademicTime.shiftWeek(monday, weeks);

String shortDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';

String fullDate(DateTime date) => '${shortDate(date)}/${date.year}';

String weekLabel(DateTime monday) {
  final sunday = sundayOf(monday);
  return '${shortDate(monday)} – ${fullDate(sunday)}';
}

String weekdayLabel(int weekday) => switch (weekday) {
  1 => 'Thứ Hai',
  2 => 'Thứ Ba',
  3 => 'Thứ Tư',
  4 => 'Thứ Năm',
  5 => 'Thứ Sáu',
  6 => 'Thứ Bảy',
  7 => 'Chủ Nhật',
  _ => '',
};

class TimetableMeeting {
  const TimetableMeeting({
    required this.date,
    required this.section,
    required this.slot,
  });

  final DateTime date;
  final CourseSectionDto section;
  final TimetableSlotDto slot;

  String? get lecturerName {
    final name = section.lecturerName?.trim();
    return name == null || name.isEmpty || name.contains('@') ? null : name;
  }
}

({DateTime start, DateTime end})? teachingRange(
  AcademicTerm term,
  int phase,
) {
  final start = switch (phase) {
    1 => term.phase1StartAt,
    2 => term.phase2StartAt,
    _ => null,
  };
  final end = switch (phase) {
    1 => term.phase1EndAt,
    2 => term.phase2EndAt,
    _ => null,
  };
  if (start == null || end == null) return null;
  final startDate = calendarDate(start);
  final endDate = calendarDate(end);
  if (endDate.isBefore(startDate)) return null;
  return (start: startDate, end: endDate);
}

List<TimetableMeeting> meetingsForWeek(
  AcademicTerm term,
  List<StudentEnrollmentDto> enrollments,
  DateTime weekStart,
) {
  final monday = mondayOf(weekStart);
  final meetings = <TimetableMeeting>[];
  for (final enrollment in enrollments) {
    final section = enrollment.section;
    if (enrollment.status.toUpperCase() != 'ENROLLED' ||
        section.status.toUpperCase() == 'CANCELLED' ||
        section.termId != term.id) {
      continue;
    }
    final range = teachingRange(term, section.teachingPhase);
    if (range == null) continue;
    for (final slot in section.timetable) {
      if (slot.dayOfWeek < 1 ||
          slot.dayOfWeek > 7 ||
          slot.startPeriod < 1 ||
          slot.endPeriod < slot.startPeriod) {
        continue;
      }
      final date = monday.add(Duration(days: slot.dayOfWeek - 1));
      if (date.isBefore(range.start) || date.isAfter(range.end)) continue;
      meetings.add(TimetableMeeting(date: date, section: section, slot: slot));
    }
  }
  meetings.sort((a, b) {
    final day = a.date.compareTo(b.date);
    if (day != 0) return day;
    final period = a.slot.startPeriod.compareTo(b.slot.startPeriod);
    if (period != 0) return period;
    return a.section.sectionCode.compareTo(b.section.sectionCode);
  });
  return List.unmodifiable(meetings);
}
