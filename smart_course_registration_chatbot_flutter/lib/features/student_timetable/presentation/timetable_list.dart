import 'package:flutter/material.dart';

import '../domain/timetable_week.dart';
import 'timetable_week_grid.dart';

class TimetableList extends StatelessWidget {
  const TimetableList({super.key, required this.meetings});

  final List<TimetableMeeting> meetings;

  @override
  Widget build(BuildContext context) {
    final groups = <DateTime, List<TimetableMeeting>>{};
    for (final meeting in meetings) {
      groups.putIfAbsent(meeting.date, () => []).add(meeting);
    }
    return Column(
      key: const ValueKey('f18-list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in groups.entries) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F0FF),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              '${weekdayLabel(entry.key.weekday).toUpperCase()} · ${fullDate(entry.key)}',
              style: const TextStyle(
                color: Color(0xFF164C96),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          for (final meeting in entry.value) ...[
            _MeetingCard(meeting: meeting),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}

class _MeetingCard extends StatelessWidget {
  const _MeetingCard({required this.meeting});

  final TimetableMeeting meeting;

  @override
  Widget build(BuildContext context) {
    final (_, foreground) = meetingColors(meeting.section.courseId);
    final lecturer = meeting.lecturerName;
    return Container(
      key: ValueKey(
        'f18-list-${meeting.section.id}-${meeting.slot.id ?? meeting.slot.startPeriod}',
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: foreground, width: 4)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  meeting.section.courseName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${meeting.section.credits} TC',
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Mã lớp: ${meeting.section.sectionCode}',
            style: const TextStyle(color: Color(0xFF66758A), fontSize: 12),
          ),
          if (meeting.section.teachingPhase == 1 ||
              meeting.section.teachingPhase == 2) ...[
            const SizedBox(height: 6),
            Text(
              'Đợt ${meeting.section.teachingPhase}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
          if (lecturer != null) ...[
            const SizedBox(height: 10),
            Text('Giảng viên: $lecturer', style: const TextStyle(fontSize: 12)),
          ],
          const SizedBox(height: 6),
          Text(
            meeting.section.deliveryMode.toUpperCase() == 'ONLINE'
                ? 'Tiết ${meeting.slot.startPeriod}–${meeting.slot.endPeriod} · Trực tuyến'
                : 'Tiết ${meeting.slot.startPeriod}–${meeting.slot.endPeriod} · Phòng ${meeting.slot.room}',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
