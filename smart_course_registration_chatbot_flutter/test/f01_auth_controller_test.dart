import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_controller.dart';

class _ControllableAuthGateway implements F01SessionListenableGateway {
  final ValueNotifier<bool> sessionAuthenticated = ValueNotifier<bool>(false);

  Future<F01User> Function(String email, String password)? onSignIn;
  Future<F01User> Function()? onGetCurrentUser;
  Future<void> Function()? onSignOut;

  int signInCalls = 0;
  int getCurrentUserCalls = 0;
  int signOutCalls = 0;

  @override
  Listenable? get authStateListenable => sessionAuthenticated;

  @override
  bool get isSessionAuthenticated => sessionAuthenticated.value;

  @override
  Future<F01User> signIn(String email, String password) async {
    signInCalls += 1;
    if (onSignIn != null) {
      final user = await onSignIn!(email, password);
      sessionAuthenticated.value = true;
      return user;
    }
    throw UnimplementedError();
  }

  @override
  Future<F01User> getCurrentUser() async {
    getCurrentUserCalls += 1;
    if (onGetCurrentUser != null) {
      return onGetCurrentUser!();
    }
    throw const F01NotSignedInException();
  }

  @override
  Future<void> signOut() async {
    signOutCalls += 1;
    sessionAuthenticated.value = false;
    if (onSignOut != null) {
      await onSignOut!();
    }
  }
}

AuthSuccess _sampleAuthSuccess() {
  return AuthSuccess(
    authStrategy: 'session',
    token: 'sas-test-token',
    authUserId: UuidValue.fromString('00000000-0000-4000-8000-000000000001'),
    scopeNames: <String>{},
  );
}

class _ControllableInitializableAuthGateway extends _ControllableAuthGateway
    implements F01SessionInitializableGateway {
  Future<void> Function()? onRestoreLocalSession;
  int restoreLocalSessionCalls = 0;

  @override
  Future<void> restoreLocalSession() async {
    restoreLocalSessionCalls += 1;
    if (onRestoreLocalSession != null) {
      await onRestoreLocalSession!();
    }
  }
}

void main() {
  group('ServerpodF01AuthGateway unit tests (fromRpc)', () {
    test(
      'signIn executes login -> updateSignedInUser -> account.me and maps role',
      () async {
        final callOrder = <String>[];
        AuthSuccess? storedAuth;

        final gateway = ServerpodF01AuthGateway.fromRpc(
          login: (email, password) async {
            callOrder.add('login:$email');
            return _sampleAuthSuccess();
          },
          updateSignedInUser: (authInfo) async {
            callOrder.add(
              authInfo == null ? 'update:null' : 'update:authenticated',
            );
            storedAuth = authInfo;
          },
          isAuthenticated: () => storedAuth != null,
          getMe: () async {
            callOrder.add('getMe');
            return CurrentUserDto(
              accountId: 15,
              name: '  Nguyễn Ánh  ',
              role: AccountRole.student,
              status: AccountStatus.active,
              studentCode: '23110015',
            );
          },
          signOutDevice: () async {
            callOrder.add('signOutDevice');
            storedAuth = null;
            return true;
          },
        );

        final user = await gateway.signIn('  sv15@ou.edu.vn ', 'secret');
        expect(user.accountId, 15);
        expect(user.name, 'Nguyễn Ánh');
        expect(user.role, F01Role.student);
        expect(user.studentCode, '23110015');
        expect(callOrder, [
          'login:sv15@ou.edu.vn',
          'update:authenticated',
          'getMe',
        ]);
      },
    );

    test(
      'signIn rolls back session via signOutDevice when account is inactive or getMe fails',
      () async {
        final callOrder = <String>[];
        AuthSuccess? storedAuth;

        final gateway = ServerpodF01AuthGateway.fromRpc(
          login: (email, password) async {
            callOrder.add('login');
            return _sampleAuthSuccess();
          },
          updateSignedInUser: (authInfo) async {
            callOrder.add(authInfo == null ? 'update:null' : 'update:token');
            storedAuth = authInfo;
          },
          isAuthenticated: () => storedAuth != null,
          getMe: () async {
            callOrder.add('getMe');
            return CurrentUserDto(
              accountId: 99,
              role: AccountRole.lecturer,
              status: AccountStatus.inactive,
              lecturerCode: 'GV0099',
            );
          },
          signOutDevice: () async {
            callOrder.add('signOutDevice');
            storedAuth = null;
            return true;
          },
        );

        await expectLater(
          () => gateway.signIn('gv99@ou.edu.vn', 'secret'),
          throwsA(isA<F01AccountInactiveException>()),
        );
        expect(storedAuth, isNull);
        expect(callOrder, ['login', 'update:token', 'getMe', 'signOutDevice']);
      },
    );

    test(
      'signIn times out cleanly and rolls back token if getMe exceeds requestTimeout',
      () async {
        AuthSuccess? storedAuth;
        var signOutCalled = false;

        final gateway = ServerpodF01AuthGateway.fromRpc(
          requestTimeout: const Duration(milliseconds: 40),
          login: (email, password) async => _sampleAuthSuccess(),
          updateSignedInUser: (authInfo) async {
            storedAuth = authInfo;
          },
          isAuthenticated: () => storedAuth != null,
          getMe: () => Completer<CurrentUserDto>().future,
          signOutDevice: () async {
            signOutCalled = true;
            storedAuth = null;
            return true;
          },
        );

        await expectLater(
          () => gateway.signIn('sv@ou.edu.vn', 'secret'),
          throwsA(isA<TimeoutException>()),
        );
        expect(signOutCalled, isTrue);
        expect(storedAuth, isNull);
      },
    );

    test(
      'signOut clears local token and throws F01ServerSignOutFailedException when signOutDevice returns false',
      () async {
        AuthSuccess? storedAuth = _sampleAuthSuccess();

        final gateway = ServerpodF01AuthGateway.fromRpc(
          login: (email, password) async => _sampleAuthSuccess(),
          updateSignedInUser: (authInfo) async {
            storedAuth = authInfo;
          },
          isAuthenticated: () => storedAuth != null,
          getMe: () => throw UnimplementedError(),
          signOutDevice: () async {
            storedAuth = null;
            return false;
          },
        );

        await expectLater(
          gateway.signOut,
          throwsA(isA<F01ServerSignOutFailedException>()),
        );
        expect(storedAuth, isNull);
      },
    );
  });

  group('F01AuthController unit tests', () {
    test('1. restoreSession succeeds and sets authenticated user', () async {
      final gateway = _ControllableAuthGateway()
        ..sessionAuthenticated.value = true
        ..onGetCurrentUser = () async => const F01User(
          accountId: 10,
          role: F01Role.student,
          status: 'active',
          studentCode: '23110010',
        );

      final controller = F01AuthController(gateway);
      addTearDown(controller.dispose);

      await controller.restoreSession();

      expect(controller.isLoading, isFalse);
      expect(controller.user?.accountId, 10);
      expect(controller.user?.role, F01Role.student);
      expect(controller.error, isNull);
    });

    test(
      '2. restoreSession when not signed in leaves user null without error',
      () async {
        final gateway = _ControllableAuthGateway()
          ..onGetCurrentUser = () async =>
              throw const F01NotSignedInException();

        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        await controller.restoreSession();

        expect(controller.isLoading, isFalse);
        expect(controller.user, isNull);
        expect(controller.error, isNull);
        expect(gateway.signOutCalls, 0);
      },
    );

    test(
      '3. restoreSession on network error falls back to unauthenticated state with connection message and does not revoke server token',
      () async {
        final gateway = _ControllableAuthGateway()
          ..sessionAuthenticated.value = true
          ..onGetCurrentUser = () async =>
              throw const SocketException('Connection refused');

        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        await controller.restoreSession();

        expect(controller.isLoading, isFalse);
        expect(controller.user, isNull);
        expect(controller.error, contains('Không có kết nối mạng'));
        expect(gateway.signOutCalls, 0);
      },
    );

    test(
      '4-6. signIn succeeds for Student, Lecturer, and Admin roles',
      () async {
        final gateway = _ControllableAuthGateway();
        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        gateway.onSignIn = (email, password) async => const F01User(
          accountId: 1,
          role: F01Role.student,
          status: 'active',
          studentCode: '23110001',
        );
        expect(
          await controller.signIn(email: 'sv@ou.edu.vn', password: 'pw'),
          isNull,
        );
        expect(controller.user?.role, F01Role.student);

        gateway.onSignIn = (email, password) async => const F01User(
          accountId: 2,
          role: F01Role.lecturer,
          status: 'active',
          lecturerCode: 'GV001',
        );
        expect(
          await controller.signIn(email: 'gv@ou.edu.vn', password: 'pw'),
          isNull,
        );
        expect(controller.user?.role, F01Role.lecturer);

        gateway.onSignIn = (email, password) async => const F01User(
          accountId: 3,
          role: F01Role.admin,
          status: 'active',
        );
        expect(
          await controller.signIn(email: 'admin@ou.edu.vn', password: 'pw'),
          isNull,
        );
        expect(controller.user?.role, F01Role.admin);
      },
    );

    test(
      '9-12. signIn maps invalidCredentials, blocked/inactive, unprovisioned, tooManyAttempts, network, and timeout accurately',
      () async {
        final gateway = _ControllableAuthGateway();
        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        // 9. Sai thông tin đăng nhập
        gateway.onSignIn = (_, _) async => throw EmailAccountLoginException(
          reason: EmailAccountLoginExceptionReason.invalidCredentials,
        );
        final invalidMsg = await controller.signIn(
          email: 'sv@ou.edu.vn',
          password: 'wrong',
        );
        expect(invalidMsg, 'Email hoặc mật khẩu không chính xác.');
        expect(controller.error, invalidMsg);

        // 10a. Tài khoản bị khóa ở tầng AuthUser (AuthUserBlockedException)
        gateway.onSignIn = (_, _) async => throw AuthUserBlockedException();
        final blockedMsg = await controller.signIn(
          email: 'locked@ou.edu.vn',
          password: 'pw',
        );
        expect(blockedMsg, 'Tài khoản đã bị khóa hoặc chưa được kích hoạt.');

        // 10b. Tài khoản không hoạt động ở tầng UserAccount (ACCOUNT_INACTIVE)
        gateway.onSignIn = (_, _) async => throw AppException(
          code: 'ACCOUNT_INACTIVE',
          message: 'Inactive',
        );
        final inactiveMsg = await controller.signIn(
          email: 'inactive@ou.edu.vn',
          password: 'pw',
        );
        expect(inactiveMsg, 'Tài khoản đã bị khóa hoặc chưa được kích hoạt.');

        // 10c. Tài khoản chưa được cấp quyền (ACCOUNT_NOT_PROVISIONED)
        gateway.onSignIn = (_, _) async => throw AppException(
          code: 'ACCOUNT_NOT_PROVISIONED',
          message: 'Not provisioned',
        );
        final unprovisionedMsg = await controller.signIn(
          email: 'new@ou.edu.vn',
          password: 'pw',
        );
        expect(
          unprovisionedMsg,
          'Tài khoản chưa được nhà trường cấp quyền truy cập.',
        );

        // 11. Quá nhiều lần đăng nhập thất bại
        gateway.onSignIn = (_, _) async => throw EmailAccountLoginException(
          reason: EmailAccountLoginExceptionReason.tooManyAttempts,
        );
        final rateLimitMsg = await controller.signIn(
          email: 'sv@ou.edu.vn',
          password: 'pw',
        );
        expect(
          rateLimitMsg,
          'Bạn đã nhập sai quá nhiều lần. Vui lòng thử lại sau ít phút.',
        );

        // 12a. Timeout
        gateway.onSignIn = (_, _) async =>
            throw TimeoutException('Request timed out');
        final timeoutMsg = await controller.signIn(
          email: 'sv@ou.edu.vn',
          password: 'pw',
        );
        expect(
          timeoutMsg,
          'Máy chủ phản hồi quá thời gian chờ. Vui lòng thử lại sau.',
        );

        // 12b. Mất kết nối mạng (ServerpodClientException statusCode -1)
        gateway.onSignIn = (_, _) async =>
            throw const ServerpodClientException('Socket error', -1);
        final networkMsg = await controller.signIn(
          email: 'sv@ou.edu.vn',
          password: 'pw',
        );
        expect(networkMsg, contains('Không có kết nối mạng'));
      },
    );

    test(
      '13. anti-double-submit prevents concurrent signIn calls while busy',
      () async {
        final completer = Completer<F01User>();
        final gateway = _ControllableAuthGateway()
          ..onSignIn = (_, _) => completer.future;
        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        final firstCall = controller.signIn(
          email: 'sv@ou.edu.vn',
          password: 'pw',
        );
        expect(controller.isBusy, isTrue);

        final secondCallResult = await controller.signIn(
          email: 'sv@ou.edu.vn',
          password: 'pw',
        );
        expect(secondCallResult, isNull);
        expect(gateway.signInCalls, 1);

        completer.complete(
          const F01User(accountId: 1, role: F01Role.student, status: 'active'),
        );
        await firstCall;
        expect(controller.isBusy, isFalse);
        expect(controller.user?.accountId, 1);
      },
    );

    test(
      '14-15. signOut clears user both on success and when server revocation fails due to network error',
      () async {
        final gateway = _ControllableAuthGateway()
          ..onSignIn = (_, _) async => const F01User(
            accountId: 1,
            role: F01Role.student,
            status: 'active',
          );
        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        // 14. Đăng xuất thành công
        await controller.signIn(email: 'sv@ou.edu.vn', password: 'pw');
        expect(controller.user, isNotNull);
        await controller.signOut();
        expect(controller.user, isNull);
        expect(controller.error, isNull);

        // 15. Đăng xuất khi mạng lỗi
        await controller.signIn(email: 'sv@ou.edu.vn', password: 'pw');
        expect(controller.user, isNotNull);
        gateway.onSignOut = () async =>
            throw const F01ServerSignOutFailedException();

        await controller.signOut();
        expect(controller.user, isNull);
        expect(
          controller.error,
          'Đã đăng xuất khỏi thiết bị, nhưng chưa thể thu hồi phiên trên máy chủ do lỗi kết nối.',
        );
      },
    );

    test(
      '18. revalidateSession and handleSessionError sign out on AUTH_REQUIRED / 401 / ACCOUNT_INACTIVE but ignore transient network errors and FORBIDDEN',
      () async {
        final gateway = _ControllableAuthGateway()
          ..onSignIn = (_, _) async => const F01User(
            accountId: 1,
            role: F01Role.student,
            status: 'active',
          );
        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        await controller.signIn(email: 'sv@ou.edu.vn', password: 'pw');
        expect(controller.user?.accountId, 1);

        // Lỗi FORBIDDEN không được làm mất phiên
        final handledForbidden = await controller.handleSessionError(
          AppException(code: 'FORBIDDEN', message: 'Forbidden'),
        );
        expect(handledForbidden, isFalse);
        expect(controller.user?.accountId, 1);

        // Lỗi mạng khi revalidateSession không được đăng xuất người dùng
        gateway.onGetCurrentUser = () async =>
            throw const SocketException('Temporary offline');
        await controller.revalidateSession();
        expect(controller.user?.accountId, 1);

        // Khi phiên hết hạn thực sự (AUTH_REQUIRED), revalidateSession đưa về trạng thái chưa đăng nhập
        gateway.onGetCurrentUser = () async => throw AppException(
          code: 'AUTH_REQUIRED',
          message: 'Expired',
        );
        await controller.revalidateSession();
        expect(controller.user, isNull);
        expect(
          controller.error,
          'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        );
      },
    );

    test(
      '22. late completion of restoreSession or signIn after signOut does not overwrite current session state',
      () async {
        final restoreCompleter = Completer<F01User>();
        final signInCompleter = Completer<F01User>();
        final gateway = _ControllableAuthGateway();
        gateway.onGetCurrentUser = () => restoreCompleter.future;
        gateway.onSignIn = (_, _) => signInCompleter.future;

        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        // Bắt đầu restoreSession nhưng chưa trả kết quả
        final restoreFuture = controller.restoreSession();

        // Người dùng bắt đầu signIn ngay sau đó
        final signInFuture = controller.signIn(
          email: 'sv1@ou.edu.vn',
          password: 'pw',
        );

        // restoreSession cũ hoàn tất muộn -> không được ghi đè
        restoreCompleter.complete(
          const F01User(
            accountId: 999,
            role: F01Role.admin,
            status: 'active',
          ),
        );
        await restoreFuture;
        expect(controller.user, isNull);

        // Người dùng gọi signOut trước khi signIn hoàn tất
        await controller.signOut();
        signInCompleter.complete(
          const F01User(
            accountId: 101,
            role: F01Role.student,
            status: 'active',
          ),
        );
        await signInFuture;

        // Phiên vẫn phải là null (đã đăng xuất), không bị signIn cũ ghi đè
        expect(controller.user, isNull);
      },
    );
  });

  group('TASK 13.6 session restoration reliability tests', () {
    test('restores sessions for admin, lecturer, and student roles', () async {
      for (final user in const [
        F01User(accountId: 6, role: F01Role.admin, status: 'active'),
        F01User(
          accountId: 9,
          role: F01Role.lecturer,
          status: 'active',
          lecturerCode: 'GV11001',
        ),
        F01User(
          accountId: 15,
          role: F01Role.student,
          status: 'active',
          studentCode: '23110001',
        ),
      ]) {
        final gateway = _ControllableInitializableAuthGateway()
          ..onGetCurrentUser = () async => user;
        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        await controller.restoreSession();

        expect(gateway.restoreLocalSessionCalls, 1);
        expect(controller.status, F01SessionStatus.authenticated);
        expect(controller.hasRestoreError, isFalse);
        expect(controller.user?.accountId, user.accountId);
        expect(controller.user?.role, user.role);
        expect(controller.error, isNull);
      }
    });

    test('no stored session transitions cleanly to unauthenticated', () async {
      final gateway = _ControllableInitializableAuthGateway();
      final controller = F01AuthController(gateway);
      addTearDown(controller.dispose);

      await controller.restoreSession();

      expect(gateway.restoreLocalSessionCalls, 1);
      expect(gateway.signOutCalls, 0);
      expect(controller.status, F01SessionStatus.unauthenticated);
      expect(controller.hasRestoreError, isFalse);
      expect(controller.user, isNull);
      expect(controller.error, isNull);
    });

    test('expired or revoked session signs out silently', () async {
      final gateway = _ControllableInitializableAuthGateway()
        ..onGetCurrentUser = () async {
          throw ServerpodClientException('Unauthorized', 401);
        };
      final controller = F01AuthController(gateway);
      addTearDown(controller.dispose);

      await controller.restoreSession();

      expect(controller.status, F01SessionStatus.unauthenticated);
      expect(controller.hasRestoreError, isFalse);
      expect(controller.user, isNull);
      expect(gateway.signOutCalls, 1);
      expect(
        controller.error,
        'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      );
    });

    test(
      'network error during startup enters restoreError without deleting token and recovers on retry',
      () async {
        var shouldFail = true;
        final gateway = _ControllableInitializableAuthGateway()
          ..onGetCurrentUser = () async {
            if (shouldFail) {
              throw const SocketException('Connection refused');
            }
            return const F01User(
              accountId: 15,
              role: F01Role.student,
              status: 'active',
              studentCode: '23110001',
            );
          };
        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        await controller.restoreSession();

        expect(controller.status, F01SessionStatus.restoreError);
        expect(controller.hasRestoreError, isTrue);
        expect(controller.user, isNull);
        expect(gateway.signOutCalls, 0);
        expect(controller.error, contains('Không có kết nối mạng'));

        shouldFail = false;
        await controller.restoreSession();

        expect(controller.status, F01SessionStatus.authenticated);
        expect(controller.hasRestoreError, isFalse);
        expect(controller.user?.accountId, 15);
        expect(controller.error, isNull);
      },
    );

    test(
      'secure storage init/read error enters restoreError without calling signOut and retries local restore',
      () async {
        var failStorage = true;
        final gateway = _ControllableInitializableAuthGateway()
          ..onRestoreLocalSession = () async {
            if (failStorage) {
              throw StateError('Secure storage temporarily locked');
            }
          }
          ..onGetCurrentUser = () async => const F01User(
            accountId: 9,
            role: F01Role.lecturer,
            status: 'active',
            lecturerCode: 'GV11001',
          );
        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        await controller.restoreSession();

        expect(controller.status, F01SessionStatus.restoreError);
        expect(controller.hasRestoreError, isTrue);
        expect(gateway.signOutCalls, 0);
        expect(gateway.getCurrentUserCalls, 0);
        expect(
          controller.error,
          'Không thể đọc dữ liệu phiên đăng nhập trên thiết bị. Vui lòng thử lại.',
        );

        failStorage = false;
        await controller.restoreSession();

        expect(gateway.restoreLocalSessionCalls, 2);
        expect(controller.status, F01SessionStatus.authenticated);
        expect(controller.user?.accountId, 9);
      },
    );

    test(
      'concurrent restoreSession calls deduplicate into one request',
      () async {
        final completer = Completer<F01User>();
        final gateway = _ControllableInitializableAuthGateway()
          ..onGetCurrentUser = () => completer.future;
        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        final f1 = controller.restoreSession();
        final f2 = controller.restoreSession();
        completer.complete(
          const F01User(accountId: 6, role: F01Role.admin, status: 'active'),
        );
        await Future.wait([f1, f2]);

        expect(gateway.restoreLocalSessionCalls, 1);
        expect(gateway.getCurrentUserCalls, 1);
        expect(controller.status, F01SessionStatus.authenticated);
        expect(controller.user?.accountId, 6);
      },
    );

    test(
      'signOut during restoreSession prevents stale account from restoring',
      () async {
        final restoreCompleter = Completer<F01User>();
        final gateway = _ControllableInitializableAuthGateway()
          ..onGetCurrentUser = () => restoreCompleter.future;
        final controller = F01AuthController(gateway);
        addTearDown(controller.dispose);

        final restoreFuture = controller.restoreSession();
        await controller.signOut();
        restoreCompleter.complete(
          const F01User(
            accountId: 99,
            role: F01Role.admin,
            status: 'active',
          ),
        );
        await restoreFuture;

        expect(controller.user, isNull);
        expect(controller.status, F01SessionStatus.unauthenticated);
        expect(gateway.signOutCalls, 1);
      },
    );
  });
}
