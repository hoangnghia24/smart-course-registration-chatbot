import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

/// Gửi mã xác minh khi đăng ký tài khoản.
Future<void> sendRegistrationCode(
  Session session, {
  required String email,
  required UuidValue accountRequestId,
  required String verificationCode,
  required Transaction? transaction,
}) async {
  // Không ghi verificationCode vào log.
  final serviceUrl = Platform.environment['SCHOOL_EMAIL_SERVICE_URL'];
  final serviceToken = Platform.environment['SCHOOL_EMAIL_SERVICE_TOKEN'];
  final uri = serviceUrl == null ? null : Uri.tryParse(serviceUrl);
  if (uri == null ||
      !uri.hasAuthority ||
      (uri.scheme != 'https' &&
          !(uri.scheme == 'http' &&
              (uri.host == 'localhost' || uri.host == '127.0.0.1'))) ||
      serviceToken == null ||
      serviceToken.isEmpty) {
    throw StateError('Chưa cấu hình dịch vụ gửi email của nhà trường.');
  }

  final response = await http
      .post(
        uri,
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $serviceToken',
          HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8',
        },
        body: jsonEncode({
          'to': email,
          'subject': 'Mã xác minh đăng ký tài khoản',
          'text': 'Mã xác minh đăng ký tài khoản của bạn là: $verificationCode',
        }),
      )
      .timeout(const Duration(seconds: 10));

  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw StateError(
      'Dịch vụ gửi email của nhà trường không gửi được mã xác minh.',
    );
  }
}

/// Gửi mã xác minh khi đặt lại mật khẩu.
Future<void> sendPasswordResetCode(
  Session session, {
  required String email,
  required UuidValue passwordResetRequestId,
  required String verificationCode,
  required Transaction? transaction,
}) async {
  // TODO: Tích hợp dịch vụ gửi email đặt lại mật khẩu.
  // Không ghi verificationCode vào log.

  throw UnimplementedError(
    'Chưa cấu hình dịch vụ gửi email đặt lại mật khẩu.',
  );
}
