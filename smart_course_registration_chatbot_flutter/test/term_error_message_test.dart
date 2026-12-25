import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_error_message.dart';

void main() {
  test('mọi mã lỗi học kỳ và tài khoản đều có thông báo an toàn', () {
    for (final code in [
      'INVALID_ID',
      'ID_REQUIRED',
      'INVALID_TERM_STATUS',
      'INVALID_MAX_CREDITS',
      'INVALID_TIME_RANGE',
      'INVALID_REGISTRATION_ROUND',
      'REGISTRATION_ROUNDS_OVERLAP',
      'TEACHING_PHASES_OVERLAP',
      'PHASE_OUTSIDE_TERM',
      'TERM_EXISTS',
      'TERM_NOT_FOUND',
      'INVALID_COURSE_ID',
      'INVALID_COURSE_IDS',
      'COURSE_NOT_FOUND',
      'INVALID_PAGINATION',
      'INVALID_SEARCH_QUERY',
      'ADMIN_NOT_FOUND',
      'FORBIDDEN',
      'AUTH_REQUIRED',
      'ACCOUNT_INACTIVE',
      'ACCOUNT_NOT_PROVISIONED',
    ]) {
      final message = termErrorMessage(
        AppException(code: code, message: 'secret stack trace'),
      );
      expect(message, isNotEmpty);
      expect(message, isNot(contains('secret')));
    }
    expect(
      termErrorMessage(TimeoutException('timed out')),
      contains('quá thời gian chờ'),
    );
    expect(
      termErrorMessage(
        AppException(
          code: 'INVALID_TERM',
          message: 'Năm học phải có dạng YYYY-YYYY.',
        ),
      ),
      'Năm học phải có dạng YYYY-YYYY.',
    );
    expect(
      termErrorMessage(
        AppException(
          code: 'TERM_DATES_OVERLAP',
          message: 'Thời gian học kỳ trùng với HK1 2026-2027.',
        ),
      ),
      contains('HK1 2026-2027'),
    );
    expect(
      termErrorMessage(
        AppException(
          code: 'COURSE_HAS_SECTIONS',
          message:
              'Không thể bỏ chọn môn đã có lớp học phần trong học kỳ: CS101.',
        ),
      ),
      contains('CS101'),
    );
    expect(
      termErrorMessage(AppException(code: 'COURSE_INACTIVE', message: '')),
      'Chỉ được chọn mới môn học đang hoạt động.',
    );
  });

  test(
    'ACCOUNT_INACTIVE và ACCOUNT_NOT_PROVISIONED trả về thông báo quyền truy cập, không phải fallback chung',
    () {
      final inactiveMsg = termErrorMessage(
        AppException(code: 'ACCOUNT_INACTIVE', message: 'internal detail'),
      );
      final unprovisionedMsg = termErrorMessage(
        AppException(
          code: 'ACCOUNT_NOT_PROVISIONED',
          message: 'internal detail',
        ),
      );
      final unknownMsg = termErrorMessage(
        AppException(code: 'UNKNOWN_CODE', message: 'internal detail'),
      );

      expect(inactiveMsg, 'Tài khoản không có quyền quản lý học kỳ.');
      expect(unprovisionedMsg, 'Tài khoản không có quyền quản lý học kỳ.');
      expect(inactiveMsg, isNot(equals(unknownMsg)));
      expect(inactiveMsg, isNot(contains('internal')));
      expect(unprovisionedMsg, isNot(contains('internal')));
    },
  );

  test('lỗi mạng và máy chủ không làm lộ chi tiết nội bộ', () {
    expect(termErrorMessage(StateError('secret')), isNot(contains('secret')));
    expect(
      termErrorMessage(
        AppException(code: 'UNEXPECTED', message: 'secret db error'),
      ),
      isNot(contains('secret')),
    );
  });
}
