import 'package:flutter/material.dart';

import '../domain/lecturer_timetable_week.dart';

String lecturerWeekday(int day) => switch (day) {
  1 => 'Thứ Hai',
  2 => 'Thứ Ba',
  3 => 'Thứ Tư',
  4 => 'Thứ Năm',
  5 => 'Thứ Sáu',
  6 => 'Thứ Bảy',
  7 => 'Chủ Nhật',
  _ => '',
};

String lecturerDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

String lecturerRoom(String room) => room.isEmpty ? 'Chưa xếp phòng' : room;
String lecturerPhase(int phase) => phase == 1
    ? 'Đợt 1'
    : phase == 2
    ? 'Đợt 2'
    : 'Chưa xác định đợt';

class LecturerTimetableList extends StatelessWidget {
  const LecturerTimetableList({super.key, required this.meetings});
  final List<LecturerMeeting> meetings;

  @override
  Widget build(BuildContext context) {
    final groups = <DateTime, List<LecturerMeeting>>{};
    for (final meeting in meetings) {
      groups.putIfAbsent(meeting.date, () => []).add(meeting);
    }
    return Column(
      key: const ValueKey('f18-lecturer-list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in groups.entries) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  lecturerWeekday(group.key.weekday).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF164C96),
                  ),
                ),
              ),
              Text(
                lecturerDate(group.key),
                style: const TextStyle(fontSize: 10, color: Color(0xFF8290A4)),
              ),
            ],
          ),
          const Divider(color: Color(0xFFDDE5EF)),
          const SizedBox(height: 10),
          for (final meeting in group.value) ...[
            Container(
              key: ValueKey(
                'f18-lecturer-card-${meeting.entry.sectionId}-${meeting.slot.dayOfWeek}-${meeting.slot.startPeriod}',
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
                border: const Border(
                  left: BorderSide(color: Color(0xFF164C96), width: 5),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10193B68),
                    blurRadius: 9,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meeting.entry.courseName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${meeting.entry.courseCode} · Lớp ${meeting.entry.sectionCode}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF748399),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _chip(
                          '${meeting.entry.credits} tín chỉ',
                          const Color(0xFFEAF1FC),
                          const Color(0xFF164C96),
                        ),
                        _chip(
                          'Tiết ${meeting.slot.startPeriod}–${meeting.slot.endPeriod}',
                          const Color(0xFFEAF1FC),
                          const Color(0xFF164C96),
                        ),
                        _chip(
                          meeting.entry.isOnline
                              ? 'Trực tuyến'
                              : 'Phòng ${lecturerRoom(meeting.slot.room)}',
                          meeting.entry.isOnline
                              ? const Color(0xFFE0F6EB)
                              : const Color(0xFFF1F4F8),
                          meeting.entry.isOnline
                              ? const Color(0xFF087B52)
                              : const Color(0xFF586A80),
                        ),
                        _chip(
                          lecturerPhase(meeting.entry.phase),
                          const Color(0xFFFFF3E5),
                          const Color(0xFFA9651D),
                        ),
                      ],
                    ),
                    if (meeting.entry.lecturerName case final name?)
                      if (name.isNotEmpty && !name.contains('@')) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Giảng viên: $name',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF748399),
                          ),
                        ),
                      ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _chip(String label, Color background, Color foreground) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: foreground,
      ),
    ),
  );
}
