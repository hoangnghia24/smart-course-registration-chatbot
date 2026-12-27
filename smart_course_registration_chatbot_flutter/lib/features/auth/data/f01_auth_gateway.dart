import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

/// Dữ liệu F01 tối thiểu do server xác thực và trả về.
/// Không lấy role từ màn hình hoặc scopeNames trong AuthSuccess.
class F01User {
  const F01User({
    required this.accountId,
    required this.role,
    required this.status,
    this.name,
    this.studentCode,
    this.lecturerCode,
    this.adminCode,
  });

  final int accountId;
  final F01Role role;
  final String status;
  final String? name;
  final String? studentCode;
  final String? lecturerCode;
  final String? adminCode;

  String get displayName {
    final value = name?.trim();
    return value == null || value.isEmpty ? 'Chưa cập nhật họ tên' : value;
  }
}

enum F01Role { student, lecturer, admin }

/// Ranh giới gọi API: có thể giả lập trong widget/unit tests.
abstract class F01AuthGateway {
  Future<F01User> signIn(String email, String password);
  Future<F01User> getCurrentUser();
  Future<void> signOut();
}

/// Giao diện mở rộng tùy chọn cho gateway có khả năng phát thông báo thay đổi
/// trạng thái phiên xác thực cục bộ (ví dụ [FlutterAuthSessionManager]).
abstract interface class F01SessionListenableGateway implements F01AuthGateway {
  Listenable? get authStateListenable;
  bool get isSessionAuthenticated;
}

/// Giao diện mở rộng tùy chọn cho gateway cần nạp dữ liệu phiên từ kho lưu cục
/// bộ trước khi xác thực với máy chủ.
abstract interface class F01SessionInitializableGateway
    implements F01AuthGateway {
  Future<void> restoreLocalSession();
}

/// Sử dụng đúng Dart client do Serverpod sinh ra; KHÔNG gọi REST tự đoán.
///
/// Yêu cầu generated client chứa emailIdp.login() và account.me().
class ServerpodF01AuthGateway
    implements F01SessionListenableGateway, F01SessionInitializableGateway {
  const ServerpodF01AuthGateway(
    Client this.client, {
    this.requestTimeout = defaultRequestTimeout,
  }) : _loginRpc = null,
       _updateSignedInUserRpc = null,
       _isAuthenticatedReader = null,
       _getMeRpc = null,
       _signOutDeviceRpc = null,
       _restoreLocalSessionRpc = null,
       _customAuthStateListenable = null;

  /// Cho phép kiểm thử đơn vị toàn bộ trình tự xác thực và rollback của
  /// [ServerpodF01AuthGateway] mà không cần mở kết nối mạng thật.
  const ServerpodF01AuthGateway.fromRpc({
    required Future<AuthSuccess> Function(String email, String password) login,
    required Future<void> Function(AuthSuccess? authInfo) updateSignedInUser,
    required bool Function() isAuthenticated,
    required Future<CurrentUserDto> Function() getMe,
    required Future<bool> Function() signOutDevice,
    Future<void> Function()? restoreLocalSession,
    Listenable? authStateListenable,
    this.requestTimeout = defaultRequestTimeout,
  }) : client = null,
       _loginRpc = login,
       _updateSignedInUserRpc = updateSignedInUser,
       _isAuthenticatedReader = isAuthenticated,
       _getMeRpc = getMe,
       _signOutDeviceRpc = signOutDevice,
       _restoreLocalSessionRpc = restoreLocalSession,
       _customAuthStateListenable = authStateListenable;

  static const Duration defaultRequestTimeout = Duration(seconds: 15);

  final Client? client;
  final Duration requestTimeout;

  final Future<AuthSuccess> Function(String email, String password)? _loginRpc;
  final Future<void> Function(AuthSuccess? authInfo)? _updateSignedInUserRpc;
  final bool Function()? _isAuthenticatedReader;
  final Future<CurrentUserDto> Function()? _getMeRpc;
  final Future<bool> Function()? _signOutDeviceRpc;
  final Future<void> Function()? _restoreLocalSessionRpc;
  final Listenable? _customAuthStateListenable;

  @override
  Future<void> restoreLocalSession() async {
    final activeClient = client;
    if (activeClient != null) {
      await activeClient.auth.restore();
      return;
    }
    final restoreRpc = _restoreLocalSessionRpc;
    if (restoreRpc != null) {
      await restoreRpc();
    }
  }

  @override
  Listenable? get authStateListenable =>
      client?.auth.authInfoListenable ?? _customAuthStateListenable;

  @override
  bool get isSessionAuthenticated =>
      client != null ? client!.auth.isAuthenticated : _isAuthenticatedReader!();

  Future<AuthSuccess> _performLogin(String email, String password) {
    final activeClient = client;
    final future = activeClient != null
        ? activeClient.emailIdp.login(email: email, password: password)
        : _loginRpc!(email, password);
    return future.timeout(requestTimeout);
  }

  Future<void> _performUpdateSignedInUser(AuthSuccess? authInfo) {
    final activeClient = client;
    if (activeClient != null) {
      return activeClient.auth.updateSignedInUser(authInfo);
    }
    return _updateSignedInUserRpc!(authInfo);
  }

  Future<CurrentUserDto> _performGetMe() {
    final activeClient = client;
    final future = activeClient != null
        ? activeClient.account.me()
        : _getMeRpc!();
    return future.timeout(requestTimeout);
  }

  Future<bool> _performSignOutDevice() {
    final activeClient = client;
    if (activeClient != null) {
      return activeClient.auth.signOutDevice();
    }
    return _signOutDeviceRpc!();
  }

  @override
  Future<F01User> signIn(String email, String password) async {
    final authInfo = await _performLogin(email.trim(), password);
    await _performUpdateSignedInUser(authInfo);
    try {
      return await getCurrentUser();
    } catch (_) {
      // Không giữ phiên đăng nhập dở dang nếu không lấy được hồ sơ/vai trò
      // hoặc tài khoản không hoạt động.
      try {
        await _performSignOutDevice();
      } catch (_) {
        // Giữ nguyên lỗi gốc, tránh vô tình làm lộ chi tiết sign-out.
      }
      if (isSessionAuthenticated) {
        try {
          await _performUpdateSignedInUser(null);
        } catch (_) {}
      }
      rethrow;
    }
  }

  @override
  Future<F01User> getCurrentUser() async {
    if (!isSessionAuthenticated) {
      throw const F01NotSignedInException();
    }
    final me = await _performGetMe();
    final role = switch (me.role) {
      AccountRole.student => F01Role.student,
      AccountRole.lecturer => F01Role.lecturer,
      AccountRole.admin => F01Role.admin,
    };
    if (me.status != AccountStatus.active) {
      throw const F01AccountInactiveException();
    }
    return F01User(
      accountId: me.accountId,
      role: role,
      status: 'active',
      name: me.name?.trim(),
      studentCode: me.studentCode,
      lecturerCode: me.lecturerCode,
      adminCode: me.adminCode,
    );
  }

  @override
  Future<void> signOut() async {
    var revokedOnServer = false;
    try {
      revokedOnServer = await _performSignOutDevice().timeout(requestTimeout);
    } finally {
      // Đảm bảo token cục bộ luôn bị xóa ngay cả khi signOutDevice ném lỗi.
      if (isSessionAuthenticated) {
        try {
          await _performUpdateSignedInUser(null);
        } catch (_) {}
      }
    }
    if (!revokedOnServer) {
      throw const F01ServerSignOutFailedException();
    }
  }
}

class F01AccountInactiveException implements Exception {
  const F01AccountInactiveException();

  @override
  String toString() => 'Tài khoản đã bị khóa hoặc chưa được kích hoạt.';
}

class F01NotSignedInException implements Exception {
  const F01NotSignedInException();
}

/// Ném ra khi dữ liệu phiên cục bộ đã được xóa nhưng lệnh thu hồi phiên trên
/// máy chủ chưa hoàn tất (ví dụ mất kết nối mạng khi đăng xuất).
class F01ServerSignOutFailedException implements Exception {
  const F01ServerSignOutFailedException();

  @override
  String toString() =>
      'Đã đăng xuất khỏi thiết bị, nhưng chưa thể thu hồi phiên trên máy chủ do lỗi kết nối.';
}
