import '../generated/protocol.dart';
import 'lecturer_load_service.dart';
import 'schedule_book.dart';
import 'teaching_schedule_rules.dart';
import 'term_planning_rules.dart';

/// Ly do mot lop trong ban nhap thieu lich, phong hoac giang vien.
const kNoFreeSlot = 'NO_FREE_SLOT_COHORT';
const kNoFreeRoom = 'NO_FREE_ROOM';
const kNoFreeLecturer = 'NO_FREE_LECTURER';
const kNoEligibleLecturer = 'NO_ELIGIBLE_LECTURER';
const kLecturerNotSelected = 'LECTURER_NOT_SELECTED';
const kScheduleSkipped = 'SCHEDULE_SKIPPED';

/// Mot lop can xep lich; ket qua ghi vao [slots], [lecturerId], [reasonCode].
class SectionToSchedule {
  SectionToSchedule({
    required this.planKey,
    required this.courseCode,
    required this.phase,
    required this.index,
    required this.sessionPeriods,
    required this.sessions,
    required this.capacity,
    required this.isOnline,
    required this.streams,
    this.sharedStreams = const {},
    required this.candidates,
    this.fixedLecturerId,
  });

  final String planKey;
  final String courseCode;
  final int phase;
  final int index;

  /// So tiet mot buoi (3 hoac 5) va so buoi moi tuan.
  final int sessionPeriods;
  final int sessions;
  final int capacity;
  final bool isOnline;

  /// Luong cua cac khoa ma lop thuoc ve; hai lop cung luong, cung dot khong
  /// duoc trung gio.
  final Set<String> streams;

  /// Luong khac cung dung lop nay vi mon co it lop hon so luong: tranh trung gio
  /// neu con ca, khong con thi chi can tranh [streams].
  final Set<String> sharedStreams;

  /// Giang vien duoc phep day; chi gom nguoi Admin chi dinh neu co.
  final List<LecturerProfile> candidates;
  final int? fixedLecturerId;

  /// Rong = chua co lich. Phong rong = truc tuyen hoac het phong.
  List<RoomSlot> slots = const [];

  /// null = khong co nguoi day phu hop.
  int? lecturerId;

  /// Vi sao [slots] rong.
  String? reasonCode;
}

/// Xep ca hoc, phong va giang vien cho cac lop trong bo nho. On dinh: cung
/// dau vao cho cung ket qua.
class TermSectionScheduler {
  TermSectionScheduler({required List<Room> rooms, required this.loads})
    : _rooms = [...rooms]
        ..sort((a, b) {
          final bySize = a.capacity.compareTo(b.capacity);
          return bySize != 0 ? bySize : a.code.compareTo(b.code);
        });

  final List<Room> _rooms;

  /// Khoi luong hien tai; tang dan theo tung lop duoc giao.
  final LecturerLoads loads;

  final _streamBusy = <(String, int), List<WeeklySlot>>{};
  final _roomBusy = <(String, int), List<WeeklySlot>>{};
  final _lecturerBusy = <(int, int), List<WeeklySlot>>{};

  /// Danh dau gio da ban o dot [phase] (dung cho lop da co trong DB).
  void occupyStream(String stream, int phase, Iterable<WeeklySlot> slots) =>
      _streamBusy.putIfAbsent((stream, phase), () => []).addAll(slots);

  void occupyRoom(String room, int phase, WeeklySlot slot) =>
      _roomBusy.putIfAbsent((room, phase), () => []).add(slot);

  void occupyLecturer(int id, int phase, Iterable<WeeklySlot> slots) =>
      _lecturerBusy.putIfAbsent((id, phase), () => []).addAll(slots);

  /// Ca hoc thu 2-7 (day 1-6): ca 3 tiet 1-3, 4-6, 7-9, 10-12; ca 5 tiet
  /// 1-5, 7-11. Duyet het cac ngay cua ca som roi moi den ca muon hon.
  static List<WeeklySlot> slotGrid(int sessionPeriods) => [
    for (final start
        in sessionPeriods == 5 ? const [1, 7] : const [1, 4, 7, 10])
      for (var day = 1; day <= 6; day++)
        (day: day, start: start, end: start + sessionPeriods - 1),
  ];

  /// Lop kho xep truoc: ca 5 tiet, nhieu buoi, it giang vien day duoc.
  static int _hardestFirst(SectionToSchedule a, SectionToSchedule b) {
    for (final order in [
      b.sessionPeriods.compareTo(a.sessionPeriods),
      b.sessions.compareTo(a.sessions),
      a.candidates.length.compareTo(b.candidates.length),
      a.courseCode.compareTo(b.courseCode),
      a.phase.compareTo(b.phase),
    ]) {
      if (order != 0) return order;
    }
    return a.index.compareTo(b.index);
  }

  void scheduleAll(List<SectionToSchedule> sections) =>
      ([...sections]..sort(_hardestFirst)).forEach(_schedule);

  /// Chi giao giang vien, khong xep lich (Admin tat xep lich tu dong).
  void assignLecturersOnly(List<SectionToSchedule> sections) {
    for (final s in [...sections]..sort(_hardestFirst)) {
      _leaveUnscheduled(s, kScheduleSkipped);
    }
  }

  void _schedule(SectionToSchedule s) {
    List<WeeklySlot> openFor(Set<String> streams) => [
      for (final slot in slotGrid(s.sessionPeriods))
        if (!streams.any((x) => _busy(_streamBusy[(x, s.phase)], slot))) slot,
    ];
    var open = openFor({...s.streams, ...s.sharedStreams});
    if (_combinations(open, s.sessions).isEmpty) open = openFor(s.streams);
    final rooms = {
      if (!s.isOnline)
        for (final slot in open) slot: ?_freeRoom(s, slot),
    };
    // Het phong thi van tim gio va nguoi day, de Admin chuyen truc tuyen
    // hoac doi phong bo sung.
    var usable = s.isOnline ? open : [...open.where(rooms.containsKey)];
    var first = _combinations(usable, s.sessions).firstOrNull;
    if (first == null && !s.isOnline) {
      rooms.clear();
      usable = open;
      first = _combinations(usable, s.sessions).firstOrNull;
    }
    if (first == null) {
      _leaveUnscheduled(s, kNoFreeSlot);
      return;
    }

    final ranked = loads.rank(s.candidates, s.phase);
    final freeAt = {
      for (final l in ranked)
        l.id: {
          for (final slot in usable)
            if (!_busy(_lecturerBusy[(l.id, s.phase)], slot)) slot,
        },
    };
    for (final combination in _combinations(usable, s.sessions)) {
      for (final l in ranked) {
        if (!freeAt[l.id]!.containsAll(combination)) continue;
        _place(s, combination, rooms, lecturerId: l.id);
        return;
      }
    }
    if (s.fixedLecturerId != null) {
      // Khong tu doi sang nguoi khac khi Admin da chi dinh.
      _leaveUnscheduled(s, kNoFreeLecturer);
      return;
    }
    _place(s, first, rooms, lecturerId: null);
  }

  void _place(
    SectionToSchedule s,
    List<WeeklySlot> combination,
    Map<WeeklySlot, String> rooms, {
    required int? lecturerId,
  }) {
    s.slots = [
      for (final slot in combination) (slot: slot, room: rooms[slot] ?? ''),
    ]..sort((a, b) => a.slot.day.compareTo(b.slot.day));
    s.lecturerId = lecturerId;
    for (final stream in {...s.streams, ...s.sharedStreams}) {
      occupyStream(stream, s.phase, combination);
    }
    for (final (:slot, :room) in s.slots) {
      if (room.isNotEmpty) occupyRoom(room, s.phase, slot);
    }
    if (lecturerId == null) return;
    occupyLecturer(lecturerId, s.phase, combination);
    loads
        .of(lecturerId, s.phase)
        .add(weeklyPeriodsOf(combination), isEstimate: false);
  }

  void _leaveUnscheduled(SectionToSchedule s, String reason) {
    s.reasonCode = reason;
    s.lecturerId =
        s.fixedLecturerId ?? loads.rank(s.candidates, s.phase).firstOrNull?.id;
    if (s.lecturerId case final id?) {
      loads
          .of(id, s.phase)
          .add(s.sessions * s.sessionPeriods, isEstimate: true);
    }
  }

  /// Phong trong nho nhat du cho.
  String? _freeRoom(SectionToSchedule s, WeeklySlot slot) {
    for (final room in _rooms) {
      final code = normalizeRoom(room.code);
      if (room.capacity >= s.capacity &&
          !_busy(_roomBusy[(code, s.phase)], slot)) {
        return code;
      }
    }
    return null;
  }

  static bool _busy(List<WeeklySlot>? taken, WeeklySlot slot) =>
      taken != null && taken.any((t) => weeklySlotsOverlap(t, slot));

  /// Moi cach chon [count] buoi khong trung nhau; moi ngay mot buoi neu so
  /// buoi khong qua 6.
  static Iterable<List<WeeklySlot>> _combinations(
    List<WeeklySlot> slots,
    int count, [
    int from = 0,
    List<WeeklySlot> chosen = const [],
  ]) sync* {
    if (chosen.length == count) {
      yield chosen;
      return;
    }
    for (var i = from; i <= slots.length - (count - chosen.length); i++) {
      final next = slots[i];
      final clashes = chosen.any(
        (c) => count <= 6 ? c.day == next.day : weeklySlotsOverlap(c, next),
      );
      if (clashes) continue;
      yield* _combinations(slots, count, i + 1, [...chosen, next]);
    }
  }
}
