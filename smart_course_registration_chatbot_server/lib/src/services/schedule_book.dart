import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'teaching_schedule_rules.dart';
import 'term_planning_rules.dart';

/// Mot buoi hoc kem ma phong da chuan hoa (rong = chua co phong/truc tuyen).
typedef RoomSlot = ({WeeklySlot slot, String room});

/// Mot lop chua huy cung lich cua no, da tai vao bo nho.
class BookedSection {
  BookedSection({
    required this.section,
    required this.range,
    required this.slots,
  });

  CourseSection section;
  final TeachingPhaseRange range;
  final List<RoomSlot> slots;

  int get id => section.id!;
  bool get isDraft => section.status == 'DRAFT';
}

/// Lich cua moi lop chua huy co the trung thoi gian voi hoc ky [term]: lop
/// cua chinh hoc ky va lop cua hoc ky khac co dot giang day giao nhau.
///
/// Tai mot lan bang vai truy van roi so trong bo nho.
class ScheduleBook {
  ScheduleBook(this.term, this.sections);

  final AcademicTerm term;

  /// Sap theo ma lop.
  final List<BookedSection> sections;

  static Future<ScheduleBook> load(
    Session session,
    AcademicTerm term, {
    Transaction? transaction,
  }) async {
    final own = _phaseRanges(term);
    final terms = {
      for (final other in await AcademicTerm.db.find(
        session,
        transaction: transaction,
      ))
        if (other.id == term.id ||
            _phaseRanges(
              other,
            ).any((r) => own.any((mine) => teachingPhasesOverlap(mine, r))))
          other.id!: other,
    };
    final termIds = terms.keys.toSet();
    final booked = <int, BookedSection>{};
    for (final row in await CourseSection.db.find(
      session,
      where: (t) => t.termId.inSet(termIds) & t.status.notEquals('CANCELLED'),
      orderByList: (t) => [Order(column: t.sectionCode), Order(column: t.id)],
      transaction: transaction,
    )) {
      final range = phaseRange(terms[row.termId]!, row.teachingPhase);
      if (range == null) continue;
      booked[row.id!] = BookedSection(section: row, range: range, slots: []);
    }
    final ids = booked.keys.toSet();
    if (ids.isNotEmpty) {
      for (final slot in await TimetableSlot.db.find(
        session,
        where: (t) => t.courseSectionId.inSet(ids),
        orderByList: (t) => [
          Order(column: t.dayOfWeek),
          Order(column: t.startPeriod),
        ],
        transaction: transaction,
      )) {
        booked[slot.courseSectionId]!.slots.add((
          slot: timetableSlot(slot),
          room: normalizeRoom(slot.room),
        ));
      }
    }
    return ScheduleBook(term, booked.values.toList());
  }

  /// Khoang ngay cua dot; null neu hoc ky chua cau hinh dot.
  static TeachingPhaseRange? phaseRange(AcademicTerm term, int phase) {
    final start = phase == 1 ? term.phase1StartAt : term.phase2StartAt;
    final end = phase == 1 ? term.phase1EndAt : term.phase2EndAt;
    return start == null || end == null ? null : (start: start, end: end);
  }

  static List<TeachingPhaseRange> _phaseRanges(AcademicTerm term) => [
    ?phaseRange(term, 1),
    ?phaseRange(term, 2),
  ];

  Iterable<BookedSection> get ofTerm =>
      sections.where((s) => s.section.termId == term.id);

  /// Lop dau tien lam giang vien [lecturerId] trung gio voi [slots].
  CourseSection? lecturerConflict({
    required int lecturerId,
    required TeachingPhaseRange range,
    required Iterable<WeeklySlot> slots,
    int? exceptSectionId,
    bool ignoreDrafts = false,
  }) {
    for (final other in sections) {
      if (other.section.lecturerId != lecturerId ||
          other.id == exceptSectionId ||
          (ignoreDrafts && other.isDraft) ||
          !teachingPhasesOverlap(range, other.range)) {
        continue;
      }
      for (final taken in other.slots) {
        if (slots.any((s) => weeklySlotsOverlap(s, taken.slot))) {
          return other.section;
        }
      }
    }
    return null;
  }

  /// Lop dau tien cung hoc ky, cung dot dang dung mot trong cac phong cua
  /// [slots] vao gio bi trung (R11).
  ({CourseSection section, String room})? roomConflict({
    required int teachingPhase,
    required Iterable<RoomSlot> slots,
    int? exceptSectionId,
    bool ignoreDrafts = false,
  }) {
    for (final other in ofTerm) {
      if (other.section.teachingPhase != teachingPhase ||
          other.id == exceptSectionId ||
          (ignoreDrafts && other.isDraft)) {
        continue;
      }
      for (final taken in other.slots) {
        if (taken.room.isEmpty) continue;
        for (final s in slots) {
          if (s.room == taken.room && weeklySlotsOverlap(s.slot, taken.slot)) {
            return (section: other.section, room: s.room);
          }
        }
      }
    }
    return null;
  }
}
