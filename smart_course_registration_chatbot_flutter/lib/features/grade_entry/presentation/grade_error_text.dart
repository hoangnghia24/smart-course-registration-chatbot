import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

/// Câu báo lỗi cho người dùng, không để lộ lỗi kỹ thuật.
String gradeErrorText(Object error) => switch (error) {
  AppException(:final message) => message,
  StateError(:final message) => message,
  _ => 'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng và thử lại.',
};
