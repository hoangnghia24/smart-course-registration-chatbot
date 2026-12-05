import '../generated/protocol.dart';

typedef TeachingPhaseRange = ({DateTime start, DateTime end});
typedef WeeklySlot = ({int day, int start, int end});

TeachingPhaseRange requireTeachingPhaseRange(AcademicTerm term, int phase) {
  final start = phase == 1 ? term.phase1StartAt : term.phase2StartAt;
  final end = phase == 1 ? term.phase1EndAt : term.phase2EndAt;
  if (start == null || end == null) {
    throw AppException(
      code: 'TERM_PHASE_NOT_CONFIGURED',
      message: 'Học kỳ chưa cấu hình đợt học.',
    );
  }
  return (start: start, end: end);
}

bool teachingPhasesOverlap(TeachingPhaseRange a, TeachingPhaseRange b) =>
    !a.end.isBefore(b.start) && !b.end.isBefore(a.start);

WeeklySlot timetableSlot(TimetableSlot slot) => (
  day: slot.dayOfWeek,
  start: slot.startPeriod,
  end: slot.endPeriod,
);

WeeklySlot timetableSlotDto(TimetableSlotDto slot) => (
  day: slot.dayOfWeek,
  start: slot.startPeriod,
  end: slot.endPeriod,
);

bool weeklySlotsOverlap(WeeklySlot a, WeeklySlot b) =>
    a.day == b.day && a.start <= b.end && b.start <= a.end;
