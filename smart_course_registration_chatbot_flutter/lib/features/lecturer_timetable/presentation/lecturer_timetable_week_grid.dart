import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/lecturer_timetable_week.dart';
import 'lecturer_timetable_list.dart';

class LecturerTimetableWeekGrid extends StatelessWidget {
  const LecturerTimetableWeekGrid({
    super.key,
    required this.monday,
    required this.meetings,
  });
  final DateTime monday;
  final List<LecturerMeeting> meetings;

  @override
  Widget build(BuildContext context) {
    const axis = 32.0;
    const header = 44.0;
    const period = 52.0;
    const laneWidth = 68.0;
    final placements = placeLecturerMeetings(meetings);
    final counts = List<int>.filled(7, 1);
    for (final item in placements) {
      final day = item.meeting.date.weekday - 1;
      counts[day] = math.max(counts[day], item.laneCount);
    }
    final offsets = <double>[];
    var width = 0.0;
    for (final count in counts) {
      offsets.add(width);
      width += count * laneWidth;
    }
    final maxPeriod = math.max(
      8,
      meetings.fold<int>(
        0,
        (value, item) => math.max(value, item.slot.endPeriod),
      ),
    );
    final height = header + maxPeriod * period;
    return Container(
      key: const ValueKey('f18-lecturer-week-grid'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE1E7F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      height: height + 2,
      child: Row(
        children: [
          SizedBox(
            key: const ValueKey('f18-lecturer-period-axis'),
            width: axis,
            child: Column(
              children: [
                const SizedBox(height: header),
                for (var p = 1; p <= maxPeriod; p++)
                  SizedBox(
                    height: period,
                    child: Center(
                      child: Text(
                        '$p',
                        key: ValueKey('f18-lecturer-period-$p'),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              key: const ValueKey('f18-lecturer-horizontal-scroll'),
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: width,
                height: height,
                child: Stack(
                  children: [
                    for (var day = 0; day < 7; day++)
                      Positioned(
                        left: offsets[day],
                        top: 0,
                        width: counts[day] * laneWidth,
                        height: header,
                        child: Center(
                          key: ValueKey('f18-lecturer-day-${day + 1}'),
                          child: Text(
                            '${day == 6 ? 'CN' : 'T${day + 2}'} · ${monday.add(Duration(days: day)).day}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    for (var p = 0; p <= maxPeriod; p++)
                      Positioned(
                        left: 0,
                        right: 0,
                        top: header + p * period,
                        child: const Divider(
                          height: 1,
                          color: Color(0xFFE9EDF3),
                        ),
                      ),
                    for (final item in placements)
                      Positioned(
                        left:
                            offsets[item.meeting.date.weekday - 1] +
                            item.lane * laneWidth +
                            2,
                        top:
                            header +
                            (item.meeting.slot.startPeriod - 1) * period +
                            2,
                        width: laneWidth - 4,
                        height:
                            (item.meeting.slot.endPeriod -
                                    item.meeting.slot.startPeriod +
                                    1) *
                                period -
                            4,
                        child: _Block(meeting: item.meeting),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.meeting});
  final LecturerMeeting meeting;

  @override
  Widget build(BuildContext context) => Container(
    key: ValueKey(
      'f18-lecturer-block-${meeting.entry.sectionId}-${meeting.slot.dayOfWeek}-${meeting.slot.startPeriod}',
    ),
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: const Color(0xFFDCEAFF),
      borderRadius: BorderRadius.circular(6),
      border: const Border(
        left: BorderSide(color: Color(0xFF164C96), width: 3),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            meeting.entry.courseName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF164C96),
            ),
          ),
        ),
        Text(
          meeting.entry.isOnline
              ? 'Trực tuyến'
              : lecturerRoom(meeting.slot.room),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 8),
        ),
      ],
    ),
  );
}
