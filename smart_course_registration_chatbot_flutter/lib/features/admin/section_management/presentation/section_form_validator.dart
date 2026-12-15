import '../domain/admin_course_section.dart';

abstract final class SectionFormValidator {
  static const validStatuses = <String>{
    'DRAFT',
    'OPEN',
    'CLOSED',
    'IN_PROGRESS',
    'COMPLETED',
    'CANCELLED',
  };

  static bool slotsOverlap(AdminTimetableSlot a, AdminTimetableSlot b) {
    if (a.dayOfWeek != b.dayOfWeek) return false;
    return a.startPeriod <= b.endPeriod && b.startPeriod <= a.endPeriod;
  }

  static String? validate(AdminCourseSection section) {
    if (section.courseId <= 0) {
      return 'Vui lòng chọn môn học.';
    }
    if (section.termId <= 0) {
      return 'Vui lòng chọn học kỳ.';
    }
    if (section.teachingPhase != 1 && section.teachingPhase != 2) {
      return 'Đợt giảng dạy chỉ nhận Đợt 1 hoặc Đợt 2.';
    }
    if (section.lecturerId <= 0) {
      return 'Vui lòng chọn giảng viên phụ trách.';
    }
    final code = section.sectionCode.trim();
    if (code.isEmpty || code.length > 50) {
      return 'Mã lớp học phần không được rỗng và tối đa 50 ký tự.';
    }
    if (section.capacity <= 0) {
      return 'Sĩ số tối đa phải lớn hơn 0.';
    }
    if (section.minimumEnrollment < 0 ||
        section.minimumEnrollment > section.capacity) {
      return 'Sĩ số tối thiểu phải từ 0 đến sĩ số tối đa.';
    }
    if (section.reservedSeats < 0 || section.reservedSeats > section.capacity) {
      return 'Chỗ dự phòng phải từ 0 đến sĩ số tối đa.';
    }
    final status = section.status.trim().toUpperCase();
    if (!validStatuses.contains(status)) {
      return 'Trạng thái lớp học phần không hợp lệ.';
    }
    if (status == 'OPEN' && section.timetable.isEmpty) {
      return 'Lớp ở trạng thái Đang mở cần ít nhất một lịch học.';
    }
    for (final slot in section.timetable) {
      if (slot.dayOfWeek < 1 ||
          slot.dayOfWeek > 7 ||
          slot.startPeriod < 1 ||
          slot.endPeriod < slot.startPeriod) {
        return 'Thứ (1–7) hoặc tiết học (bắt đầu <= kết thúc) không hợp lệ.';
      }
      if (slot.room.trim().isEmpty) {
        return 'Vui lòng nhập phòng học cho tất cả các buổi học.';
      }
    }
    for (var i = 0; i < section.timetable.length; i++) {
      for (var j = i + 1; j < section.timetable.length; j++) {
        if (slotsOverlap(section.timetable[i], section.timetable[j])) {
          return 'Các buổi học trong cùng lớp đang bị trùng lịch.';
        }
      }
    }
    return null;
  }
}
