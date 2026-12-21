import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/timetable_lanes.dart';
import '../domain/timetable_week.dart';

const _timetablePalette = [
  (Color(0xFFDCEAFF), Color(0xFF164C96)),
  (Color(0xFFDDF2E9), Color(0xFF197653)),
  (Color(0xFFFCEBD5), Color(0xFFA76412)),
];

(Color, Color) meetingColors(int courseId) =>
    _timetablePalette[courseId.abs() % _timetablePalette.length];

class TimetableWeekGrid extends StatelessWidget {
  const TimetableWeekGrid({
    super.key,
    required this.monday,
    required this.meetings,
  });

  final DateTime monday;
  final List<TimetableMeeting> meetings;

  @override
  Widget build(BuildContext context) {
    const axisWidth = 30.0;
    const headerHeight = 43.0;
    const periodHeight = 42.0;
    const minimumLaneWidth = 80.0;
    final placements = placeTimetableMeetings(meetings);
    final dayLaneCounts = List<int>.filled(7, 1);
    for (final placement in placements) {
      final day = placement.meeting.date.weekday - 1;
      dayLaneCounts[day] = math.max(dayLaneCounts[day], placement.laneCount);
    }
    final totalLanes = dayLaneCounts.reduce((a, b) => a + b);
    final maxPeriod = math.max(
      6,
      meetings.fold<int>(
        0,
        (value, meeting) => math.max(value, meeting.slot.endPeriod),
      ),
    );
    final gridHeight = headerHeight + maxPeriod * periodHeight;

    return Container(
      key: const ValueKey('f18-week-grid'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE1E7F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final viewportWidth = math.max(0, constraints.maxWidth - axisWidth);
          final laneWidth = math.max(
            minimumLaneWidth,
            viewportWidth / totalLanes,
          );
          final gridWidth = laneWidth * totalLanes;
          final dayOffsets = <double>[];
          var offset = 0.0;
          for (final count in dayLaneCounts) {
            dayOffsets.add(offset);
            offset += count * laneWidth;
          }

          return SizedBox(
            height: gridHeight,
            child: Row(
              children: [
                SizedBox(
                  key: const ValueKey('f18-period-axis'),
                  width: axisWidth,
                  height: gridHeight,
                  child: Column(
                    children: [
                      const SizedBox(height: headerHeight),
                      for (var period = 1; period <= maxPeriod; period++)
                        SizedBox(
                          height: periodHeight,
                          child: Center(
                            child: Text(
                              '$period',
                              key: ValueKey('f18-period-$period'),
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF8290A3),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    key: const ValueKey('f18-grid-horizontal-scroll'),
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: gridWidth,
                      height: gridHeight,
                      child: Stack(
                        children: [
                          for (var day = 0; day < 7; day++)
                            Positioned(
                              left: dayOffsets[day],
                              top: 0,
                              width: dayLaneCounts[day] * laneWidth,
                              height: headerHeight,
                              child: Column(
                                key: ValueKey('f18-day-${day + 1}'),
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    day == 6 ? 'CN' : 'T${day + 2}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${monday.add(Duration(days: day)).day}',
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: Color(0xFF8290A3),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          for (var period = 1; period <= maxPeriod; period++)
                            Positioned(
                              left: 0,
                              right: 0,
                              top: headerHeight + (period - 1) * periodHeight,
                              child: const Divider(
                                height: 1,
                                color: Color(0xFFE9EDF3),
                              ),
                            ),
                          for (var day = 0; day < 7; day++)
                            Positioned(
                              left: dayOffsets[day],
                              top: headerHeight,
                              bottom: 0,
                              child: const VerticalDivider(
                                width: 1,
                                color: Color(0xFFE9EDF3),
                              ),
                            ),
                          for (final placement in placements)
                            _positionedMeeting(
                              placement,
                              dayOffsets,
                              dayLaneCounts,
                              laneWidth,
                              headerHeight,
                              periodHeight,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _positionedMeeting(
    TimetablePlacement placement,
    List<double> dayOffsets,
    List<int> dayLaneCounts,
    double laneWidth,
    double headerHeight,
    double periodHeight,
  ) {
    final meeting = placement.meeting;
    final day = meeting.date.weekday - 1;
    final blockLaneWidth = dayLaneCounts[day] * laneWidth / placement.laneCount;
    return Positioned(
      left: dayOffsets[day] + placement.lane * blockLaneWidth + 2,
      top: headerHeight + (meeting.slot.startPeriod - 1) * periodHeight + 2,
      width: blockLaneWidth - 4,
      height:
          (meeting.slot.endPeriod - meeting.slot.startPeriod + 1) *
              periodHeight -
          4,
      child: _MeetingBlock(meeting: meeting),
    );
  }
}

class _MeetingBlock extends StatelessWidget {
  const _MeetingBlock({required this.meeting});

  final TimetableMeeting meeting;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = meetingColors(meeting.section.courseId);
    final isOnline = meeting.section.deliveryMode.toUpperCase() == 'ONLINE';
    final roomLabel = isOnline ? 'Trực tuyến' : meeting.slot.room;
    return Semantics(
      label: [
        meeting.section.courseName,
        if (meeting.section.teachingPhase == 1 ||
            meeting.section.teachingPhase == 2)
          'Đợt ${meeting.section.teachingPhase}',
        roomLabel,
        if (meeting.lecturerName != null) meeting.lecturerName!,
      ].join(', '),
      child: Container(
        key: ValueKey(
          'f18-grid-${meeting.section.id}-${meeting.slot.id ?? meeting.slot.startPeriod}',
        ),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 3, color: foreground),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final showRoom = constraints.maxHeight >= 35;
                  final showPhase = constraints.maxHeight >= 58;
                  final showLecturer =
                      meeting.lecturerName != null &&
                      constraints.maxHeight >= 94 &&
                      constraints.maxWidth >= 72;
                  return Padding(
                    padding: const EdgeInsets.all(3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Text(
                            meeting.section.courseName,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9,
                              height: 1.15,
                              fontWeight: FontWeight.w700,
                              color: foreground,
                            ),
                          ),
                        ),
                        if (showRoom)
                          Text(
                            roomLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 8,
                              color: Color(0xFF536A88),
                            ),
                          ),
                        if (showPhase &&
                            (meeting.section.teachingPhase == 1 ||
                                meeting.section.teachingPhase == 2))
                          Text(
                            'Đợt ${meeting.section.teachingPhase}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 8,
                              color: Color(0xFF536A88),
                            ),
                          ),
                        if (showLecturer)
                          Text(
                            meeting.lecturerName!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 8,
                              color: Color(0xFF536A88),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
