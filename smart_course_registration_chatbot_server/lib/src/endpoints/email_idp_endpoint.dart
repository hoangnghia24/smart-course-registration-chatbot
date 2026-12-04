import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import '../generated/protocol.dart';

/// Only accounts provisioned by the school may use email/password login.
/// Keep the inherited RPC signatures so older clients receive a clear error.
class EmailIdpEndpoint extends EmailIdpBaseEndpoint {
  static AppException _registrationDisabled() => AppException(
    code: 'SELF_REGISTRATION_DISABLED',
    message: 'Tài khoản do nhà trường cấp. Vui lòng liên hệ Phòng Đào tạo.',
  );

  static AppException _passwordResetDisabled() => AppException(
    code: 'PASSWORD_RESET_CONTACT_TRAINING_DEPARTMENT',
    message: 'Quên mật khẩu? Vui lòng liên hệ Phòng Đào tạo để được hỗ trợ.',
  );

  @override
  Future<UuidValue> startRegistration(
    Session session, {
    required String email,
  }) async => throw _registrationDisabled();

  @override
  Future<String> verifyRegistrationCode(
    Session session, {
    required UuidValue accountRequestId,
    required String verificationCode,
  }) async => throw _registrationDisabled();

  @override
  Future<AuthSuccess> finishRegistration(
    Session session, {
    required String registrationToken,
    required String password,
  }) async => throw _registrationDisabled();

  @override
  Future<UuidValue> startPasswordReset(
    Session session, {
    required String email,
  }) async => throw _passwordResetDisabled();

  @override
  Future<String> verifyPasswordResetCode(
    Session session, {
    required UuidValue passwordResetRequestId,
    required String verificationCode,
  }) async => throw _passwordResetDisabled();

  @override
  Future<void> finishPasswordReset(
    Session session, {
    required String finishPasswordResetToken,
    required String newPassword,
  }) async => throw _passwordResetDisabled();
}
