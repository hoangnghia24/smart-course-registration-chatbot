import 'timetable_week.dart';

/// A meeting's lane within one connected group of overlapping periods.
/// Period endpoints are inclusive, so [1, 3] overlaps [3, 5].
class TimetablePlacement {
  const TimetablePlacement({
    required this.meeting,
    required this.lane,
    required this.laneCount,
  });

  final TimetableMeeting meeting;
  final int lane;
  final int laneCount;
}

/// Assigns the lowest available lane for each day. Disjoint overlap groups
/// reuse their lanes; all members of a group share its maximum lane count.
/// Sorting by time and stable backend identifiers makes the result independent
/// of the input order returned by the RPC.
List<TimetablePlacement> placeTimetableMeetings(
  List<TimetableMeeting> meetings,
) {
  final byDay = <int, List<TimetableMeeting>>{};
  for (final meeting in meetings) {
    byDay.putIfAbsent(meeting.date.weekday, () => []).add(meeting);
  }

  final result = <TimetablePlacement>[];
  for (var day = 1; day <= 7; day++) {
    final dayMeetings = byDay[day];
    if (dayMeetings == null) continue;
    dayMeetings.sort(_compareMeetings);

    final group = <TimetableMeeting>[];
    var groupEnd = 0;
    void finishGroup() {
      if (group.isEmpty) return;
      final laneEnds = <int>[];
      final assigned = <(TimetableMeeting, int)>[];
      for (final meeting in group) {
        final start = meeting.slot.startPeriod;
        var lane = laneEnds.indexWhere((end) => end < start);
        if (lane == -1) {
          lane = laneEnds.length;
          laneEnds.add(meeting.slot.endPeriod);
        } else {
          laneEnds[lane] = meeting.slot.endPeriod;
        }
        assigned.add((meeting, lane));
      }
      for (final (meeting, lane) in assigned) {
        result.add(
          TimetablePlacement(
            meeting: meeting,
            lane: lane,
            laneCount: laneEnds.length,
          ),
        );
      }
      group.clear();
    }

    for (final meeting in dayMeetings) {
      if (group.isNotEmpty && meeting.slot.startPeriod > groupEnd) {
        finishGroup();
        groupEnd = 0;
      }
      group.add(meeting);
      if (meeting.slot.endPeriod > groupEnd) {
        groupEnd = meeting.slot.endPeriod;
      }
    }
    finishGroup();
  }
  return List.unmodifiable(result);
}

int _compareMeetings(TimetableMeeting a, TimetableMeeting b) {
  var comparison = a.slot.startPeriod.compareTo(b.slot.startPeriod);
  if (comparison != 0) return comparison;
  comparison = a.slot.endPeriod.compareTo(b.slot.endPeriod);
  if (comparison != 0) return comparison;
  comparison = a.section.id.compareTo(b.section.id);
  if (comparison != 0) return comparison;
  comparison = (a.slot.id ?? 0).compareTo(b.slot.id ?? 0);
  if (comparison != 0) return comparison;
  return a.section.sectionCode.compareTo(b.section.sectionCode);
}
