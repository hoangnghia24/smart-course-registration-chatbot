import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

String sectionErrorMessage(Object error) {
  if (error is AppException) {
    return switch (error.code.toUpperCase()) {
      'INVALID_ID' => 'ID lớp học phần không hợp lệ.',
      'INVALID_PAGINATION' => 'Thông số phân trang không hợp lệ.',
      'INVALID_TEACHING_PHASE' => 'Đợt giảng dạy chỉ nhận Đợt 1 hoặc Đợt 2.',
      'INVALID_SECTION_CODE' =>
        'Mã lớp học phần không hợp lệ (tối đa 50 ký tự).',
      'INVALID_CAPACITY' =>
        'Cấu hình sĩ số tối đa, tối thiểu hoặc chỗ dự phòng không hợp lệ.',
      'INVALID_SECTION_STATUS' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Trạng thái lớp học phần không hợp lệ.',
      'INVALID_CANCEL_REASON' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Lý do hủy lớp không được vượt quá 500 ký tự.',
      'SECTION_INCOMPLETE' =>
        'Lớp học phần phải có ít nhất một lịch học trước khi mở.',
      'ROOM_CONFLICT' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Phòng học bị trùng lịch với lớp học phần khác.',
      'ROOM_NOT_AVAILABLE' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Phòng học không tồn tại trong danh mục hoặc đã ngừng sử dụng.',
      'ROOM_CAPACITY_EXCEEDED' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Sức chứa của phòng học nhỏ hơn sĩ số tối đa của lớp.',
      'ONLINE_NOT_ALLOWED' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Môn học này chỉ được học trực tiếp, không được mở lớp trực tuyến.',
      'NO_ACTIVE_ROOM' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Chưa có phòng học đang hoạt động trong hệ thống.',
      'INVALID_DELIVERY_MODE' =>
        'Hình thức giảng dạy không hợp lệ (chỉ nhận Trực tiếp hoặc Trực tuyến).',
      'SECTION_NOT_OPENED' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Lớp còn là bản nháp, cần mở lớp trước khi phân lớp.',
      'PREVIOUS_GRADES_NOT_FINAL' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Học kỳ trước còn lớp chưa công bố hết điểm nên chưa thể tạo lớp hoặc phân lớp.',
      'INVALID_SEARCH_QUERY' => 'Từ khóa tìm kiếm quá dài (tối đa 64 ký tự).',
      'INVALID_TIMETABLE' => 'Thứ hoặc tiết học không hợp lệ.',
      'INVALID_ROOM' => 'Phòng học là bắt buộc cho từng buổi học.',
      'SECTION_TIMETABLE_CONFLICT' =>
        'Các buổi học trong cùng lớp đang bị trùng lịch.',
      'LECTURER_TIMETABLE_CONFLICT' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Giảng viên phụ trách bị trùng lịch với lớp học phần khác.',
      'SECTION_CODE_EXISTS' => 'Mã lớp học phần đã tồn tại trong học kỳ này.',
      'SECTION_NOT_FOUND' => 'Không tìm thấy lớp học phần.',
      'COURSE_NOT_FOUND' => 'Môn học không tồn tại.',
      'COURSE_INACTIVE' =>
        'Môn học đã ngừng hoạt động, không thể tạo lớp mới hoặc đổi sang môn này.',
      'COURSE_NOT_OFFERED_IN_TERM' =>
        'Môn học chưa được cấu hình mở trong học kỳ này. Vui lòng cập nhật học kỳ tại Quản lý học kỳ (F10).',
      'TERM_NOT_FOUND' => 'Không tìm thấy học kỳ đã chọn.',
      'INVALID_BATCH_COUNT' => 'Số lớp cần tạo trong một lần phải từ 1 đến 50.',
      'LECTURER_DEPARTMENT_MISMATCH' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Giảng viên không thuộc bộ môn phụ trách môn học này.',
      'NO_ELIGIBLE_LECTURER' =>
        'Không có giảng viên đang hoạt động thuộc bộ môn phụ trách môn học này.',
      'DEPARTMENT_NOT_FOUND' => 'Không tìm thấy bộ môn.',
      'LECTURER_NOT_FOUND' => 'Không tìm thấy giảng viên.',
      'LECTURER_NOT_AVAILABLE' =>
        'Giảng viên không tồn tại hoặc không ở trạng thái giảng dạy.',
      'TEACHING_PHASE_NOT_CONFIGURED' || 'TERM_PHASE_NOT_CONFIGURED' =>
        'Học kỳ chưa cấu hình thời gian cho đợt giảng dạy đã chọn.',
      'AUTH_REQUIRED' => 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      'FORBIDDEN' ||
      'ADMIN_NOT_FOUND' ||
      'ACCOUNT_INACTIVE' ||
      'ACCOUNT_NOT_PROVISIONED' =>
        'Tài khoản không có quyền quản lý lớp học phần.',
      _ => 'Không thể xử lý yêu cầu lớp học phần. Vui lòng thử lại.',
    };
  }
  return 'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng và thử lại.';
}
