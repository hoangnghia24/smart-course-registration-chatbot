import 'dart:async';

import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

String termErrorMessage(Object error) {
  if (error is TimeoutException) {
    return 'Máy chủ phản hồi quá thời gian chờ. Vui lòng kiểm tra lại dữ liệu trước khi thử lại.';
  }
  if (error is AppException) {
    return switch (error.code) {
      'INVALID_ID' ||
      'ID_REQUIRED' ||
      'TERM_NOT_FOUND' => 'Không tìm thấy học kỳ. Vui lòng tải lại danh sách.',
      'INVALID_TERM' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Vui lòng nhập năm học và tên học kỳ.',
      'TERM_DATES_OVERLAP' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Thời gian học kỳ trùng với học kỳ khác.',
      'INVALID_TERM_STATUS' => 'Trạng thái học kỳ không hợp lệ.',
      'INVALID_MAX_CREDITS' => 'Giới hạn tín chỉ phải lớn hơn 0.',
      'INVALID_TIME_RANGE' =>
        'Thời gian bắt đầu phải trước thời gian kết thúc.',
      'INVALID_REGISTRATION_ROUND' =>
        'Năm 1–2 không được mở đăng ký trước năm 3 trở lên.',
      'REGISTRATION_ROUNDS_OVERLAP' =>
        'Đợt đăng ký 1 phải kết thúc trước khi đợt đăng ký 2 mở.',
      'TEACHING_PHASES_OVERLAP' =>
        'Đợt 1 phải kết thúc trước khi đợt 2 bắt đầu.',
      'PHASE_OUTSIDE_TERM' =>
        'Hai đợt giảng dạy phải nằm trong phạm vi học kỳ.',
      'TERM_EXISTS' => 'Học kỳ đã tồn tại trong năm học này.',
      'INVALID_COURSE_ID' || 'INVALID_COURSE_IDS' =>
        'Danh sách ID môn học không hợp lệ hoặc vượt quá giới hạn cho phép.',
      'COURSE_NOT_FOUND' => 'Một hoặc nhiều môn học không tồn tại.',
      'COURSE_INACTIVE' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Chỉ được chọn mới môn học đang hoạt động.',
      'COURSE_HAS_SECTIONS' =>
        error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Không thể bỏ chọn môn học vì đã có lớp học phần trong học kỳ.',
      'INVALID_PAGINATION' => 'Tham số phân trang không hợp lệ.',
      'INVALID_SEARCH_QUERY' => 'Từ khóa tìm kiếm quá dài.',
      'ADMIN_NOT_FOUND' ||
      'ACCOUNT_INACTIVE' ||
      'ACCOUNT_NOT_PROVISIONED' ||
      'FORBIDDEN' => 'Tài khoản không có quyền quản lý học kỳ.',
      'AUTH_REQUIRED' => 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      _ => 'Không thể thực hiện yêu cầu. Vui lòng thử lại.',
    };
  }
  return 'Không thể kết nối hoặc máy chủ chưa phản hồi. Vui lòng kiểm tra mạng và thử lại.';
}
