import 'package:serverpod/serverpod.dart';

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

/// So tiet trong mot ngay hoc: sang 1-6, chieu 7-12 (cung luoi ca hoc cua
/// `TermSectionScheduler.slotGrid`).
const kPeriodsPerDay = 12;

/// Buoi hoc co ngay (thu 2 - chu nhat) va tiet ton tai trong ngay.
bool isValidWeeklySlot(WeeklySlot slot) =>
    slot.day >= 1 &&
    slot.day <= 7 &&
    slot.start >= 1 &&
    slot.start <= slot.end &&
    slot.end <= kPeriodsPerDay;

/// Thong bao cua loi INVALID_TIMETABLE.
const kInvalidTimetableMessage =
    'Ngày hoặc tiết học không hợp lệ. Mỗi ngày có $kPeriodsPerDay tiết.';

bool weeklySlotsOverlap(WeeklySlot a, WeeklySlot b) =>
    a.day == b.day && a.start <= b.end && b.start <= a.end;

/// Lop dau tien trong [others] trung lich voi lich hoc [slots] o dot hoc
/// [range]: hai dot giang day giao nhau va co buoi hoc trung tiet.
/// Lop da huy va lop cua hoc ky khong con ton tai duoc bo qua.
Future<CourseSection?> findScheduleConflict(
  Session session, {
  required TeachingPhaseRange range,
  required List<WeeklySlot> slots,
  required Iterable<CourseSection> others,
  Transaction? transaction,
}) async {
  if (slots.isEmpty) return null;
  for (final other in others) {
    if (other.status == 'CANCELLED') continue;
    final otherTerm = await AcademicTerm.db.findById(
      session,
      other.termId,
      transaction: transaction,
    );
    if (otherTerm == null ||
        !teachingPhasesOverlap(
          range,
          requireTeachingPhaseRange(otherTerm, other.teachingPhase),
        )) {
      continue;
    }
    final otherSlots = await TimetableSlot.db.find(
      session,
      where: (t) => t.courseSectionId.equals(other.id!),
      transaction: transaction,
    );
    for (final a in slots) {
      for (final b in otherSlots) {
        if (weeklySlotsOverlap(a, timetableSlot(b))) return other;
      }
    }
  }
  return null;
}
