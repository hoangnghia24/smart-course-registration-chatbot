import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

bool isCurriculumRevisionConflict(Object error) =>
    error is AppException &&
    error.code.trim().toUpperCase() == 'VERSION_CONFLICT';

String curriculumErrorMessage(Object error) {
  if (error is AppException) {
    final code = error.code.trim().toUpperCase();
    final message = error.message.trim();
    return switch (code) {
      'VERSION_CONFLICT' =>
        'Phiên bản này đã được người khác cập nhật. Vui lòng tải lại dữ liệu mới nhất trước khi chỉnh sửa tiếp.',
      'VERSION_LOCKED' =>
        'Phiên bản đã công bố hoặc lưu trữ, không thể chỉnh sửa.',
      'VERSION_NOT_FOUND' => 'Không tìm thấy phiên bản chương trình đào tạo.',
      'CURRICULUM_NOT_FOUND' => 'Không tìm thấy chương trình đào tạo.',
      'INVALID_SEARCH_QUERY' => 'Từ khóa tìm kiếm quá dài (tối đa 64 ký tự).',
      'INVALID_VERSION_ID' => 'ID phiên bản không hợp lệ.',
      'INVALID_VERSION_CODE' => 'Mã phiên bản không hợp lệ.',
      'INVALID_EFFECTIVE_YEAR' => 'Niên khóa áp dụng không hợp lệ.',
      'INVALID_TOTAL_CREDITS' => 'Tổng tín chỉ yêu cầu không hợp lệ.',
      'INVALID_GROUP_CODE' =>
        message.isNotEmpty ? message : 'Mã khối kiến thức không hợp lệ.',
      'INVALID_GROUP_NAME' =>
        message.isNotEmpty ? message : 'Tên khối kiến thức không hợp lệ.',
      'DUPLICATE_GROUP' =>
        message.isNotEmpty ? message : 'Mã khối kiến thức bị trùng.',
      'INVALID_GROUP_ORDER' => 'Thứ tự khối kiến thức không hợp lệ.',
      'TOO_MANY_GROUPS' =>
        'Số lượng khối kiến thức vượt quá giới hạn cho phép.',
      'TOO_MANY_ITEMS' => 'Số lượng học phần vượt quá giới hạn cho phép.',
      'DUPLICATE_COURSE' =>
        'Một học phần chỉ được xuất hiện một lần trong CTĐT.',
      'COURSE_NOT_FOUND' =>
        message.isNotEmpty
            ? message
            : 'Có học phần không tồn tại trong hệ thống.',
      'UNKNOWN_GROUP' =>
        message.isNotEmpty
            ? message
            : 'Học phần tham chiếu khối kiến thức không tồn tại.',
      'AUTH_REQUIRED' => 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      'FORBIDDEN' ||
      'ADMIN_NOT_FOUND' ||
      'ACCOUNT_INACTIVE' ||
      'ACCOUNT_NOT_PROVISIONED' =>
        'Tài khoản không có quyền quản lý chương trình đào tạo.',
      _ =>
        message.isNotEmpty
            ? message
            : 'Không thể xử lý yêu cầu chương trình đào tạo. Vui lòng thử lại.',
    };
  }
  return 'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng và thử lại.';
}
