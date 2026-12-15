import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/time/academic_time.dart';
import 'lecturer_timetable_entry.dart';
import 'lecturer_timetable_filter.dart';

class LecturerMeeting {
  const LecturerMeeting(this.date, this.entry, this.slot);
  final DateTime date;
  final LecturerTimetableEntry entry;
  final LecturerSlot slot;
}

({DateTime start, DateTime end})? lecturerPhaseRange(
  AcademicTerm term,
  int phase,
) {
  final start = phase == 1
      ? term.phase1StartAt
      : phase == 2
      ? term.phase2StartAt
      : null;
  final end = phase == 1
      ? term.phase1EndAt
      : phase == 2
      ? term.phase2EndAt
      : null;
  if (start == null || end == null) return null;
  final first = AcademicTime.calendarDate(start);
  final last = AcademicTime.calendarDate(end);
  return last.isBefore(first) ? null : (start: first, end: last);
}

List<LecturerMeeting> lecturerMeetingsForWeek(
  AcademicTerm term,
  List<LecturerTimetableEntry> entries,
  DateTime monday,
  DateTime now,
) {
  final result = <LecturerMeeting>[];
  for (final entry in entries) {
    if (!isVisibleSection(entry, term, now)) continue;
    final range = lecturerPhaseRange(term, entry.phase);
    if (range == null) continue;
    for (final slot in entry.slots) {
      if (slot.dayOfWeek < 1 ||
          slot.dayOfWeek > 7 ||
          slot.startPeriod < 1 ||
          slot.endPeriod < slot.startPeriod) {
        continue;
      }
      final date = monday.add(Duration(days: slot.dayOfWeek - 1));
      if (!date.isBefore(range.start) && !date.isAfter(range.end)) {
        result.add(LecturerMeeting(date, entry, slot));
      }
    }
  }
  result.sort((a, b) {
    var value = a.date.compareTo(b.date);
    if (value != 0) return value;
    value = a.slot.startPeriod.compareTo(b.slot.startPeriod);
    if (value != 0) return value;
    return a.entry.sectionId.compareTo(b.entry.sectionId);
  });
  return List.unmodifiable(result);
}

class LecturerPlacement {
  const LecturerPlacement(this.meeting, this.lane, this.laneCount);
  final LecturerMeeting meeting;
  final int lane;
  final int laneCount;
}

List<LecturerPlacement> placeLecturerMeetings(List<LecturerMeeting> meetings) {
  final result = <LecturerPlacement>[];
  for (var day = 1; day <= 7; day++) {
    final items = meetings.where((item) => item.date.weekday == day).toList()
      ..sort((a, b) {
        var value = a.slot.startPeriod.compareTo(b.slot.startPeriod);
        if (value != 0) return value;
        value = a.slot.endPeriod.compareTo(b.slot.endPeriod);
        return value != 0
            ? value
            : a.entry.sectionId.compareTo(b.entry.sectionId);
      });
    final group = <LecturerMeeting>[];
    var groupEnd = 0;
    void flush() {
      final laneEnds = <int>[];
      final assigned = <(LecturerMeeting, int)>[];
      for (final meeting in group) {
        var lane = laneEnds.indexWhere((end) => end < meeting.slot.startPeriod);
        if (lane < 0) {
          lane = laneEnds.length;
          laneEnds.add(meeting.slot.endPeriod);
        } else {
          laneEnds[lane] = meeting.slot.endPeriod;
        }
        assigned.add((meeting, lane));
      }
      for (final (meeting, lane) in assigned) {
        result.add(LecturerPlacement(meeting, lane, laneEnds.length));
      }
      group.clear();
    }

    for (final item in items) {
      if (group.isNotEmpty && item.slot.startPeriod > groupEnd) {
        flush();
        groupEnd = 0;
      }
      group.add(item);
      if (item.slot.endPeriod > groupEnd) groupEnd = item.slot.endPeriod;
    }
    flush();
  }
  return List.unmodifiable(result);
}
