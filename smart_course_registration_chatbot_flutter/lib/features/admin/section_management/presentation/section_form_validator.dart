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

  static const maxBatchCount = 50;
  static const maxSectionCodePrefixLength = 40;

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
      if (!section.isOnline && slot.room.trim().isEmpty) {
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

  static String? validateBatch(
    AdminSectionBatchInput input, {
    required bool manualLecturerSelection,
  }) {
    if (input.termId <= 0) {
      return 'Vui lòng chọn học kỳ.';
    }
    if (input.courseId <= 0) {
      return 'Vui lòng chọn môn học.';
    }
    if (input.teachingPhase != 1 && input.teachingPhase != 2) {
      return 'Đợt giảng dạy chỉ nhận Đợt 1 hoặc Đợt 2.';
    }
    if (input.count < 1 || input.count > maxBatchCount) {
      return 'Số lớp cần tạo phải từ 1 đến $maxBatchCount.';
    }
    if (input.capacity <= 0) {
      return 'Sĩ số tối đa phải lớn hơn 0.';
    }
    if (input.minimumEnrollment < 0 ||
        input.minimumEnrollment > input.capacity) {
      return 'Sĩ số tối thiểu phải từ 0 đến sĩ số tối đa.';
    }
    if (input.reservedSeats < 0 || input.reservedSeats > input.capacity) {
      return 'Chỗ dự phòng phải từ 0 đến sĩ số tối đa.';
    }
    final prefix = input.sectionCodePrefix?.trim() ?? '';
    if (prefix.length > maxSectionCodePrefixLength) {
      return 'Tiền tố mã lớp tối đa $maxSectionCodePrefixLength ký tự.';
    }
    if (manualLecturerSelection && input.lecturerIds.isEmpty) {
      return 'Vui lòng chọn ít nhất một giảng viên hoặc chọn chế độ phân công tự động.';
    }
    if (!manualLecturerSelection && input.lecturerIds.isNotEmpty) {
      return 'Chế độ phân công tự động không nhận danh sách giảng viên thủ công.';
    }
    if (input.lecturerIds.any((id) => id <= 0)) {
      return 'Danh sách giảng viên đã chọn không hợp lệ.';
    }
    final delivery = input.deliveryMode.trim().toUpperCase();
    if (delivery != 'ONSITE' && delivery != 'ONLINE') {
      return 'Hình thức giảng dạy không hợp lệ (chỉ nhận Trực tiếp hoặc Trực tuyến).';
    }
    return null;
  }
}
