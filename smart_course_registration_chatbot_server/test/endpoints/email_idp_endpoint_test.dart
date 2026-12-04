import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/email_idp_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:test/test.dart';

class _UnusedSession implements Session {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final endpoint = EmailIdpEndpoint();
  final session = _UnusedSession();
  final requestId = UuidValue.fromString(
    '00000000-0000-4000-8000-000000000001',
  );

  Future<void> expectPolicy(
    Future<Object?> Function() call,
    String code,
  ) async {
    await expectLater(
      call(),
      throwsA(
        isA<AppException>()
            .having((error) => error.code, 'code', code)
            .having(
              (error) => error.message,
              'message',
              contains('Phòng Đào tạo'),
            ),
      ),
    );
  }

  test('all self-registration steps reject direct requests', () async {
    const code = 'SELF_REGISTRATION_DISABLED';
    await expectPolicy(
      () => endpoint.startRegistration(session, email: 'student@example.com'),
      code,
    );
    await expectPolicy(
      () => endpoint.verifyRegistrationCode(
        session,
        accountRequestId: requestId,
        verificationCode: '123456',
      ),
      code,
    );
    await expectPolicy(
      () => endpoint.finishRegistration(
        session,
        registrationToken: 'old-token',
        password: 'some-password',
      ),
      code,
    );
  });

  test(
    'all self-service password reset steps direct users to the office',
    () async {
      const code = 'PASSWORD_RESET_CONTACT_TRAINING_DEPARTMENT';
      await expectPolicy(
        () =>
            endpoint.startPasswordReset(session, email: 'student@example.com'),
        code,
      );
      await expectPolicy(
        () => endpoint.verifyPasswordResetCode(
          session,
          passwordResetRequestId: requestId,
          verificationCode: '123456',
        ),
        code,
      );
      await expectPolicy(
        () => endpoint.finishPasswordReset(
          session,
          finishPasswordResetToken: 'old-token',
          newPassword: 'new-password',
        ),
        code,
      );
    },
  );
}
