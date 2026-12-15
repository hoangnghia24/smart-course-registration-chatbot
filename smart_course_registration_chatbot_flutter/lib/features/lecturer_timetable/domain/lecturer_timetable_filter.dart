import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/time/academic_time.dart';
import 'lecturer_timetable_entry.dart';

AcademicTerm? currentOrNearestTerm(List<AcademicTerm> terms, DateTime now) {
  if (terms.isEmpty) return null;
  final today = AcademicTime.calendarDate(now);
  final ordered = [...terms]..sort((a, b) => a.startAt.compareTo(b.startAt));
  for (final term in ordered) {
    if (!today.isBefore(AcademicTime.calendarDate(term.startAt)) &&
        !today.isAfter(AcademicTime.calendarDate(term.endAt))) {
      return term;
    }
  }
  final upcoming = ordered.where(
    (term) => !AcademicTime.calendarDate(term.startAt).isBefore(today),
  );
  return upcoming.isNotEmpty ? upcoming.first : ordered.last;
}

bool isVisibleSection(
  LecturerTimetableEntry entry,
  AcademicTerm term,
  DateTime now,
) {
  if (entry.termId != term.id) return false;
  return switch (entry.status.toUpperCase()) {
    'OPEN' || 'CLOSED' || 'IN_PROGRESS' => true,
    'COMPLETED' => AcademicTime.calendarDate(
      term.endAt,
    ).isBefore(AcademicTime.calendarDate(now)),
    _ => false,
  };
}
