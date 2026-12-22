import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

/// Formats the lecturer line shown in F17/F16 using only the fields
/// currently provided by the Backend contract (`lecturerName`, `lecturerCode`).
String formatRegistrationLecturerLine(CourseSectionDto section) {
  final name = section.lecturerName?.trim();
  if (name != null && name.isNotEmpty) {
    return name.contains('@') ? 'Email giảng viên: $name' : 'GV: $name';
  }
  final code = section.lecturerCode.trim();
  if (code.isNotEmpty) {
    return 'Mã giảng viên: $code';
  }
  return 'Chưa có thông tin giảng viên';
}

/// Formats a single timetable slot consistently across F17 cards and F16 sheet.
String formatRegistrationSchedule(
  TimetableSlotDto slot, {
  bool isOnline = false,
}) {
  const weekdays = [
    'Thứ Hai',
    'Thứ Ba',
    'Thứ Tư',
    'Thứ Năm',
    'Thứ Sáu',
    'Thứ Bảy',
    'Chủ Nhật',
  ];
  final day = slot.dayOfWeek >= 1 && slot.dayOfWeek <= 7
      ? weekdays[slot.dayOfWeek - 1]
      : 'Thứ ${slot.dayOfWeek}';
  final place = isOnline ? 'Trực tuyến' : 'Phòng ${slot.room}';
  return '$day · Tiết ${slot.startPeriod}–${slot.endPeriod} · $place';
}

/// Filters candidate sections for F16 section switching:
/// same course, same open term, `OPEN` status, and excluding current section.
/// Never blocks sections on client-side timetable inference; backend is authoritative.
List<CourseSectionDto> filterSwitchCandidates(
  List<CourseSectionDto> sections, {
  required StudentEnrollmentDto current,
  required int activeTermId,
}) {
  return List.unmodifiable(
    sections.where(
      (section) =>
          section.termId == activeTermId &&
          section.courseId == current.section.courseId &&
          section.status.toUpperCase() == 'OPEN' &&
          section.id != current.section.id,
    ),
  );
}

bool isSectionFull(CourseSectionDto section) =>
    section.availableSeats <= 0 ||
    section.currentEnrollment >= section.capacity;
