import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

class LecturerTimetableEntry {
  const LecturerTimetableEntry({
    required this.sectionId,
    required this.sectionCode,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.lecturerName,
    required this.termId,
    required this.phase,
    required this.status,
    this.deliveryMode = 'ONSITE',
    required this.slots,
  });

  factory LecturerTimetableEntry.fromDto(CourseSectionDto dto) =>
      LecturerTimetableEntry(
        sectionId: dto.id,
        sectionCode: dto.sectionCode,
        courseCode: dto.courseCode,
        courseName: dto.courseName,
        credits: dto.credits,
        lecturerName: dto.lecturerName?.trim(),
        termId: dto.termId,
        phase: dto.teachingPhase,
        status: dto.status,
        deliveryMode: dto.deliveryMode,
        slots: List.unmodifiable(dto.timetable.map(LecturerSlot.fromDto)),
      );

  final int sectionId;
  final String sectionCode;
  final String courseCode;
  final String courseName;
  final int credits;
  final String? lecturerName;
  final int termId;
  final int phase;
  final String status;
  final String deliveryMode;
  final List<LecturerSlot> slots;

  bool get isOnline => deliveryMode.toUpperCase() == 'ONLINE';
}

class LecturerSlot {
  const LecturerSlot({
    required this.dayOfWeek,
    required this.startPeriod,
    required this.endPeriod,
    required this.room,
  });
  factory LecturerSlot.fromDto(TimetableSlotDto dto) => LecturerSlot(
    dayOfWeek: dto.dayOfWeek,
    startPeriod: dto.startPeriod,
    endPeriod: dto.endPeriod,
    room: dto.room.trim(),
  );
  final int dayOfWeek;
  final int startPeriod;
  final int endPeriod;
  final String room;
}
