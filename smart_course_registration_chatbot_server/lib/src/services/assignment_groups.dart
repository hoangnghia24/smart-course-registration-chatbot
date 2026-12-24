import 'dart:math';

import '../generated/protocol.dart';
import 'schedule_book.dart';
import 'section_open_rules.dart';
import 'teaching_schedule_rules.dart';

/// Một lớp nhận phân lớp tự động, kèm số người đã có và vừa xếp.
class PoolSection {
  PoolSection(this.booked, this.index, this.enrolled);

  final BookedSection booked;

  /// Thứ tự lớp trong môn và đợt (từ 1): lớp cùng số thuộc cùng luồng, không
  /// trùng giờ nhau khi lịch được lập theo luồng.
  final int index;
  final int enrolled;
  int assigned = 0;

  int get id => booked.id;
  CourseSection get row => booked.section;
  int get count => enrolled + assigned;
  int get autoCapacity => row.capacity - row.reservedSeats;
  int get freeSeats => autoCapacity - count;

  bool overlaps(BusyTime other) =>
      teachingPhasesOverlap(other.range, booked.range) &&
      other.slots.any(
        (x) => booked.slots.any((y) => weeklySlotsOverlap(x.slot, y.slot)),
      );

  AutoAssignmentSectionResult toDto() => AutoAssignmentSectionResult(
    sectionId: id,
    sectionCode: row.sectionCode,
    assignedCount: assigned,
    currentEnrollment: enrolled,
    autoAssignmentCapacity: autoCapacity,
    remainingAutoCapacity: max(0, freeSeats),
    availableSeats: max(0, row.capacity - count),
  );
}

typedef BusyTime = ({TeachingPhaseRange range, List<RoomSlot> slots});

/// Số thứ tự luồng của mỗi lớp thuộc [courseIds] trong học kỳ, đếm riêng theo
/// môn và đợt.
Map<int, int> streamIndexes(ScheduleBook book, Set<int> courseIds) {
  final counters = <(int, int), int>{};
  return {
    for (final s in book.ofTerm)
      if (courseIds.contains(s.section.courseId))
        s.id: counters.update(
          (s.section.courseId, s.section.teachingPhase),
          (n) => n + 1,
          ifAbsent: () => 1,
        ),
  };
}

/// Một sinh viên cần xếp lớp.
class GroupMember {
  GroupMember({
    required this.studentId,
    required this.needs,
    this.fixed = const {},
  });

  final int studentId;

  /// Môn cần xếp trong lần chạy này. Môn chưa đạt tiên quyết không nằm ở đây.
  final Set<int> needs;

  /// Môn kế hoạch đã có lớp trong học kỳ.
  final Map<int, PoolSection> fixed;
}

const SectionProblem noSectionProblem = (
  code: 'NO_SECTION',
  message: 'Môn chưa có lớp đủ điều kiện phân lớp.',
);
const SectionProblem noSeatProblem = (
  code: 'NO_AUTO_SEAT',
  message: 'Không còn chỗ phân lớp tự động.',
);
const SectionProblem scheduleProblem = (
  code: 'SCHEDULE_CONFLICT',
  message: 'Các lớp còn chỗ của môn đều trùng lịch với lớp khác của nhóm.',
);

/// Kết quả xếp một môn: lớp, hoặc lý do không xếp được.
typedef GroupSeat = ({PoolSection? section, SectionProblem? problem});

/// Xếp lớp theo nhóm: mọi sinh viên trong một nhóm học cùng một bộ lớp, nên
/// lịch học ban đầu giống nhau; chỉ môn chưa đạt tiên quyết mới bị bỏ ra.
///
/// [members] là sinh viên cùng khóa và cùng chuyên ngành, sắp theo mã. Họ được
/// giữ chung một nhóm nếu đủ chỗ, nếu không thì chia đều thành ít nhóm nhất.
/// Không có sinh viên nào bị ghép riêng lớp từ nhiều nhóm: khi không tìm được
/// bộ lớp cho đủ môn, môn đó được báo thiếu cho cả nhóm để Admin xử lý.
///
/// Sinh viên đã có một phần lớp được gom lại theo các lớp đó, để lần chạy sau
/// vẫn giữ nhóm cũ. Số người vừa xếp được cộng vào [PoolSection.assigned].
Map<int, Map<int, GroupSeat>> assignGroups(
  List<GroupMember> members, {
  required List<PoolSection> Function(int courseId) sectionsOf,
  required int? Function(int courseId) phaseOf,
}) => _GroupPlanner(sectionsOf, phaseOf).run(members);

class _GroupPlanner {
  _GroupPlanner(this._sectionsOf, this._phaseOf);

  /// Giới hạn số bước dò cho một bộ lớp, để lịch quá rối không treo máy chủ.
  static const _maxSteps = 4000;

  final List<PoolSection> Function(int courseId) _sectionsOf;
  final int? Function(int courseId) _phaseOf;

  final _result = <int, Map<int, GroupSeat>>{};
  final _conflicts = <(int, int), bool>{};

  /// Bộ lớp các nhóm trước đã dùng: người đến sau ưu tiên vào nhóm có sẵn.
  final _used = <Map<int, PoolSection>>[];

  Map<int, Map<int, GroupSeat>> run(List<GroupMember> members) {
    final groups = <({Map<int, PoolSection> fixed, List<GroupMember> own})>[];
    final placed = members.where((m) => m.fixed.isNotEmpty).toList();
    // Người có nhiều lớp nhất định hình nhóm (List.sort không giữ thứ tự nên
    // so thêm vị trí ban đầu).
    final order = {for (final (i, m) in placed.indexed) m.studentId: i};
    placed.sort((a, b) {
      final bySize = b.fixed.length.compareTo(a.fixed.length);
      return bySize != 0
          ? bySize
          : order[a.studentId]!.compareTo(order[b.studentId]!);
    });
    for (final member in placed) {
      var best = -1;
      var bestShared = 0;
      for (final (i, group) in groups.indexed) {
        var shared = 0;
        var differs = false;
        for (final MapEntry(:key, :value) in member.fixed.entries) {
          final other = group.fixed[key];
          if (other == null) continue;
          other.id == value.id ? shared++ : differs = true;
        }
        if (!differs && shared > bestShared) {
          best = i;
          bestShared = shared;
        }
      }
      if (best < 0) {
        groups.add((fixed: {...member.fixed}, own: [member]));
      } else {
        groups[best].fixed.addAll(member.fixed);
        groups[best].own.add(member);
      }
    }
    for (final group in groups) {
      _place(group.own, group.fixed);
      if (group.own.every((m) => m.needs.isEmpty)) _used.add(group.fixed);
    }
    _place([
      for (final m in members)
        if (m.fixed.isEmpty) m,
    ], const {});
    return _result;
  }

  /// Xếp [members], vốn đã cùng có các lớp [fixed].
  void _place(List<GroupMember> members, Map<int, PoolSection> fixed) {
    var rest = [
      for (final m in members)
        if (m.needs.isNotEmpty) m,
    ];
    final dropped = <int>{};
    while (true) {
      rest = [
        for (final m in rest)
          if (m.needs.any((c) => !dropped.contains(c))) m,
      ];
      if (rest.isEmpty) return;

      // Môn không thể xếp cho dù chỉ một người: báo thiếu cho cả nhóm.
      final all = _seatsNeeded(rest, dropped);
      final single = _search({for (final c in all.keys) c: 1}, fixed);
      if (single.length < all.length) {
        for (final courseId in all.keys) {
          if (single.containsKey(courseId)) continue;
          final sections = _sectionsOf(courseId);
          final problem = sections.isEmpty
              ? noSectionProblem
              : sections.every((s) => s.freeSeats <= 0)
              ? noSeatProblem
              : scheduleProblem;
          dropped.add(courseId);
          for (final m in rest) {
            if (!m.needs.contains(courseId)) continue;
            (_result[m.studentId] ??= {})[courseId] = (
              section: null,
              problem: problem,
            );
          }
        }
        continue;
      }

      if (_placeEvenly(rest, dropped, fixed)) return;

      // Không chia đều được: nhóm này nhận nhiều người nhất có thể.
      var low = 1;
      var high = rest.length;
      while (low < high) {
        final middle = (low + high + 1) ~/ 2;
        final seats = _seatsNeeded(rest.sublist(0, middle), dropped);
        _search(seats, fixed).length == seats.length
            ? low = middle
            : high = middle - 1;
      }
      final block = rest.sublist(0, low);
      final seats = _seatsNeeded(block, dropped);
      _commit(block, dropped, _search(seats, fixed), fixed);
      rest = rest.sublist(low);
      // Nhóm sau được xét lại từ đầu: môn nhóm trước phải bỏ vì trùng giờ có
      // thể xếp được khi môn kia đã hết chỗ.
      dropped.clear();
    }
  }

  /// Chia [members] thành ít nhóm bằng nhau nhất sao cho nhóm nào cũng có đủ
  /// bộ lớp; false nếu không có cách chia nào.
  bool _placeEvenly(
    List<GroupMember> members,
    Set<int> dropped,
    Map<int, PoolSection> fixed,
  ) {
    final maxGroups = min(
      members.length,
      _seatsNeeded(
        members,
        dropped,
      ).keys.map((c) => _sectionsOf(c).length).reduce(max),
    );
    for (var count = 1; count <= maxGroups; count++) {
      final done =
          <({List<GroupMember> block, Map<int, PoolSection> sections})>[];
      var start = 0;
      for (var i = 0; i < count; i++) {
        final end =
            start +
            members.length ~/ count +
            (i < members.length % count ? 1 : 0);
        final block = members.sublist(start, end);
        start = end;
        final seats = _seatsNeeded(block, dropped);
        final sections = _search(seats, fixed);
        if (sections.length < seats.length) break;
        _count(block, dropped, sections, 1);
        done.add((block: block, sections: sections));
      }
      for (final d in done) {
        _count(d.block, dropped, d.sections, -1);
      }
      if (done.length < count) continue;
      for (final d in done) {
        _commit(d.block, dropped, d.sections, fixed);
      }
      return true;
    }
    return false;
  }

  Map<int, int> _seatsNeeded(List<GroupMember> members, Set<int> dropped) {
    final seats = <int, int>{};
    for (final m in members) {
      for (final courseId in m.needs) {
        if (dropped.contains(courseId)) continue;
        seats[courseId] = (seats[courseId] ?? 0) + 1;
      }
    }
    return seats;
  }

  void _count(
    List<GroupMember> block,
    Set<int> dropped,
    Map<int, PoolSection> sections,
    int step,
  ) => _seatsNeeded(block, dropped).forEach(
    (courseId, seats) => sections[courseId]!.assigned += seats * step,
  );

  void _commit(
    List<GroupMember> block,
    Set<int> dropped,
    Map<int, PoolSection> sections,
    Map<int, PoolSection> fixed,
  ) {
    _count(block, dropped, sections, 1);
    _used.add({...fixed, ...sections});
    for (final m in block) {
      for (final courseId in m.needs) {
        if (dropped.contains(courseId)) continue;
        (_result[m.studentId] ??= {})[courseId] = (
          section: sections[courseId],
          problem: null,
        );
      }
    }
  }

  /// Bộ lớp không trùng giờ có đủ [seats] chỗ cho mỗi môn, không trùng giờ với
  /// [fixed]. Thiếu môn nào trong kết quả tức là không có bộ lớp cho đủ môn;
  /// khi đó trả về bộ được nhiều môn nhất.
  Map<int, PoolSection> _search(
    Map<int, int> seats,
    Map<int, PoolSection> fixed,
  ) {
    final candidates = <int, List<PoolSection>>{
      for (final MapEntry(key: courseId, value: count) in seats.entries)
        courseId: _candidates(courseId, count, fixed),
    };
    // Môn ít lựa chọn nhất trước.
    final courses = seats.keys.toList()
      ..sort((a, b) {
        final bySections = candidates[a]!.length.compareTo(
          candidates[b]!.length,
        );
        return bySections != 0 ? bySections : a.compareTo(b);
      });

    Map<int, PoolSection>? best;
    var bestPenalty = 0;
    for (final prefers in _preferences(
      courses,
      candidates,
      fixed,
    )) {
      int penalty(int courseId, PoolSection s) {
        final phase = _phaseOf(courseId);
        return (phase == null || s.row.teachingPhase == phase ? 0 : 2) +
            (prefers(courseId, s) ? 0 : 1);
      }

      final found = _searchOne(courses, candidates, penalty);
      final total = found.entries.fold(
        0,
        (sum, e) => sum + penalty(e.key, e.value),
      );
      if (best == null ||
          found.length > best.length ||
          (found.length == best.length && total < bestPenalty)) {
        best = found;
        bestPenalty = total;
      }
    }
    return best ?? const {};
  }

  int _streamCount(int courseId, PoolSection section) => _sectionsOf(courseId)
      .where((s) => s.row.teachingPhase == section.row.teachingPhase)
      .fold(section.index, (count, s) => max(count, s.index));

  List<PoolSection> _candidates(
    int courseId,
    int seats,
    Map<int, PoolSection> fixed,
  ) {
    // Cả nhóm đã học một lớp của môn này: người còn thiếu vào đúng lớp đó.
    final own = fixed[courseId];
    final usable = [
      for (final s in _sectionsOf(courseId))
        if (s.freeSeats >= seats &&
            !fixed.entries.any(
              (f) => f.key != courseId && _conflict(f.value, s),
            ))
          s,
    ];
    final same = usable.where((s) => s.id == own?.id).toList();
    return same.isEmpty ? usable : same;
  }

  /// Các bộ lớp nên thử, tốt nhất trước: nhóm đã có sẵn, rồi từng luồng từ ít
  /// người đến nhiều người.
  List<bool Function(int courseId, PoolSection s)> _preferences(
    List<int> courses,
    Map<int, List<PoolSection>> candidates,
    Map<int, PoolSection> fixed,
  ) {
    final load = <int, int>{};
    for (final courseId in courses) {
      for (final s in _sectionsOf(courseId)) {
        load[s.index] = (load[s.index] ?? 0) + s.count;
      }
    }
    // Luồng của các lớp nhóm đã có được thử trước.
    int own(int stream) => fixed.values
        .where(
          (s) => s.index == stream && _sectionsOf(s.row.courseId).length > 1,
        )
        .length;
    final streams = load.keys.toList()
      ..sort((a, b) {
        final byOwn = own(b).compareTo(own(a));
        if (byOwn != 0) return byOwn;
        final byLoad = load[a]!.compareTo(load[b]!);
        return byLoad != 0 ? byLoad : a.compareTo(b);
      });
    return [
      if (fixed.isEmpty)
        for (final used in _used)
          (courseId, s) => used[courseId] == null || used[courseId]!.id == s.id,
      for (final stream in streams)
        // Môn có ít lớp hơn số luồng: mỗi lớp phục vụ nhiều luồng, lần lượt
        // theo thứ tự (cùng quy ước với khi lập kế hoạch mở lớp).
        (courseId, s) =>
            s.index == (stream - 1) % _streamCount(courseId, s) + 1,
    ];
  }

  /// Dò lần lượt từng môn, dừng ở bộ lớp đủ môn đầu tiên.
  Map<int, PoolSection> _searchOne(
    List<int> courses,
    Map<int, List<PoolSection>> candidates,
    int Function(int courseId, PoolSection s) penalty,
  ) {
    final sorted = {
      for (final courseId in courses)
        courseId: [...candidates[courseId]!]
          ..sort((a, b) {
            final byPenalty = penalty(
              courseId,
              a,
            ).compareTo(penalty(courseId, b));
            if (byPenalty != 0) return byPenalty;
            final byCount = a.count.compareTo(b.count);
            return byCount != 0
                ? byCount
                : a.row.sectionCode.compareTo(b.row.sectionCode);
          }),
    };
    final chosen = <int, PoolSection>{};
    var best = <int, PoolSection>{};
    var steps = 0;

    bool visit(int position) {
      if (chosen.length > best.length) best = {...chosen};
      if (position == courses.length) return chosen.length == courses.length;
      if (chosen.length + courses.length - position <= best.length ||
          ++steps > _maxSteps) {
        return false;
      }
      final courseId = courses[position];
      for (final s in sorted[courseId]!) {
        if (chosen.values.any((c) => _conflict(c, s))) continue;
        chosen[courseId] = s;
        if (visit(position + 1)) return true;
        chosen.remove(courseId);
      }
      return visit(position + 1);
    }

    visit(0);
    return best;
  }

  bool _conflict(PoolSection a, PoolSection b) =>
      _conflicts[a.id < b.id ? (a.id, b.id) : (b.id, a.id)] ??= b.overlaps((
        range: a.booked.range,
        slots: a.booked.slots,
      ));
}
