import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
// ignore: depend_on_referenced_packages
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../chat/data/chatbot_data_source_exception.dart';
import '../chat/domain/chatbot_repository_exception.dart';
import 'data/f01_auth_gateway.dart';

/// Trạng thái khôi phục và xác thực phiên của F01.
enum F01SessionStatus {
  restoring,
  unauthenticated,
  authenticated,
  restoreError,
}

/// Trạng thái F01 không phụ thuộc Widget, dễ unit test.
class F01AuthController extends ChangeNotifier {
  F01AuthController(this._gateway) {
    final gateway = _gateway;
    if (gateway is F01SessionListenableGateway) {
      _authStateListenable = gateway.authStateListenable;
      _authStateListenable?.addListener(_onGatewayAuthStateChanged);
    }
  }

  final F01AuthGateway _gateway;
  Listenable? _authStateListenable;

  F01User? _user;
  F01SessionStatus _status = F01SessionStatus.restoring;
  Future<void>? _activeRestoreFuture;
  bool _isLoading = true;
  bool _isBusy = false;
  bool _isSigningOut = false;
  bool _isHandlingSessionExpiry = false;
  bool _disposed = false;
  int _operationEpoch = 0;
  String? _error;

  F01User? get user => _user;
  F01SessionStatus get status => _status;
  bool get hasRestoreError => _status == F01SessionStatus.restoreError;
  bool get isLoading => _isLoading;
  bool get isBusy => _isBusy;
  String? get error => _error;

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _onGatewayAuthStateChanged() {
    if (_disposed ||
        _user == null ||
        _isBusy ||
        _isSigningOut ||
        _isHandlingSessionExpiry) {
      return;
    }
    final gateway = _gateway;
    if (gateway is F01SessionListenableGateway &&
        !gateway.isSessionAuthenticated) {
      unawaited(handleSessionError(const F01NotSignedInException()));
    }
  }

  Future<void> restoreSession() {
    if (_disposed || _isSigningOut || _isBusy) {
      return Future<void>.value();
    }
    final active = _activeRestoreFuture;
    if (active != null) {
      return active;
    }
    late final Future<void> restoreFuture;
    restoreFuture = _performRestoreSession().whenComplete(() {
      if (identical(_activeRestoreFuture, restoreFuture)) {
        _activeRestoreFuture = null;
      }
    });
    _activeRestoreFuture = restoreFuture;
    return restoreFuture;
  }

  Future<void> _performRestoreSession() async {
    final epoch = ++_operationEpoch;
    _isLoading = true;
    _status = F01SessionStatus.restoring;
    _notifySafely();
    try {
      final gateway = _gateway;
      if (gateway is F01SessionInitializableGateway) {
        await gateway.restoreLocalSession();
        if (_disposed || epoch != _operationEpoch) return;
      }
      final restoredUser = await _gateway.getCurrentUser();
      if (_disposed || epoch != _operationEpoch) return;
      _user = restoredUser;
      _error = null;
      _status = F01SessionStatus.authenticated;
    } on F01NotSignedInException {
      if (_disposed || epoch != _operationEpoch) return;
      // Khởi động khi chưa đăng nhập là trạng thái bình thường.
      _user = null;
      _error = null;
      _status = F01SessionStatus.unauthenticated;
    } catch (error) {
      if (_disposed || epoch != _operationEpoch) return;
      _user = null;
      if (isSessionInvalidError(error)) {
        _error = mapSessionExpiredError(error);
        _status = F01SessionStatus.unauthenticated;
        unawaited(_silentGatewaySignOut());
      } else {
        // Lỗi mạng/timeout hoặc lỗi đọc kho lưu bảo mật khi khởi động là lỗi
        // tạm thời: không xóa token, không gọi signOut và cho phép thử lại.
        _error = mapRestoreError(error);
        _status = F01SessionStatus.restoreError;
      }
    } finally {
      if (!_disposed && epoch == _operationEpoch) {
        _isLoading = false;
        _notifySafely();
      }
    }
  }

  /// Chuyển từ màn hình thử lại về màn hình đăng nhập mà không xóa token cục bộ.
  void dismissRestoreError() {
    if (_disposed || _status != F01SessionStatus.restoreError) return;
    _operationEpoch++;
    _activeRestoreFuture = null;
    _status = F01SessionStatus.unauthenticated;
    _notifySafely();
  }

  /// Kiểm tra lại tính hợp lệ của phiên hiện tại (ví dụ khi đang ở Dashboard
  /// hoặc khi ứng dụng quay lại foreground). Không đăng xuất nếu chỉ gặp lỗi
  /// mạng tạm thời hoặc lỗi phân quyền FORBIDDEN.
  Future<void> revalidateSession() async {
    if (_disposed ||
        _user == null ||
        _isLoading ||
        _isBusy ||
        _isSigningOut ||
        _isHandlingSessionExpiry) {
      return;
    }
    final epoch = _operationEpoch;
    try {
      final refreshedUser = await _gateway.getCurrentUser();
      if (_disposed || epoch != _operationEpoch || _user == null) return;
      final previous = _user!;
      final changed =
          previous.accountId != refreshedUser.accountId ||
          previous.role != refreshedUser.role ||
          previous.status != refreshedUser.status ||
          previous.name != refreshedUser.name ||
          previous.studentCode != refreshedUser.studentCode ||
          previous.lecturerCode != refreshedUser.lecturerCode;
      _user = refreshedUser;
      if (changed) {
        _notifySafely();
      }
    } catch (error) {
      if (_disposed || epoch != _operationEpoch || _user == null) return;
      if (isSessionInvalidError(error)) {
        await handleSessionError(error);
      }
      // Lỗi mạng tạm thời khi đang dùng app sẽ được bỏ qua để không đăng xuất oan.
    }
  }

  /// Trả null nếu thành công; ngược lại trả thông báo để hiển thị ngay trên UI.
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    if (_isBusy || _disposed) return null;
    final epoch = ++_operationEpoch;
    _activeRestoreFuture = null;
    _isBusy = true;
    _isLoading = false;
    _error = null;
    _notifySafely();
    try {
      final current = await _gateway.signIn(email, password);
      if (_disposed || epoch != _operationEpoch) {
        return _error;
      }
      _user = current;
      _error = null;
      _status = F01SessionStatus.authenticated;
      return null;
    } catch (error) {
      if (_disposed || epoch != _operationEpoch) {
        return _error;
      }
      _user = null;
      _error = mapAuthError(error);
      _status = F01SessionStatus.unauthenticated;
      return _error;
    } finally {
      if (!_disposed && epoch == _operationEpoch) {
        _isBusy = false;
        _notifySafely();
      }
    }
  }

  Future<void> signOut() async {
    if (_isSigningOut || _disposed) return;
    final epoch = ++_operationEpoch;
    _activeRestoreFuture = null;
    _isSigningOut = true;
    _isBusy = true;
    _isLoading = false;
    // Xóa trạng thái người dùng cục bộ ngay lập tức để đóng các màn hình được
    // bảo vệ và hủy phiên Chatbot, không giữ dữ liệu phiên cũ.
    _user = null;
    _error = null;
    _status = F01SessionStatus.unauthenticated;
    _notifySafely();
    try {
      await _gateway.signOut();
    } catch (_) {
      if (!_disposed && epoch == _operationEpoch) {
        _error =
            'Đã đăng xuất khỏi thiết bị, nhưng chưa thể thu hồi phiên trên máy chủ do lỗi kết nối.';
      }
    } finally {
      _isSigningOut = false;
      if (!_disposed && epoch == _operationEpoch) {
        _isBusy = false;
        _notifySafely();
      }
    }
  }

  /// Xử lý lỗi xác thực phát sinh từ bất kỳ màn hình/API nào trong lúc sử dụng.
  /// Trả về `true` nếu lỗi là hết phiên / tài khoản bị khóa và đã chuyển về
  /// trạng thái chưa đăng nhập; trả về `false` nếu là lỗi mạng hoặc `FORBIDDEN`.
  Future<bool> handleSessionError(Object error) async {
    if (_disposed || !isSessionInvalidError(error)) {
      return false;
    }
    if (_user == null || _isHandlingSessionExpiry) {
      return true;
    }
    final epoch = ++_operationEpoch;
    _isHandlingSessionExpiry = true;
    _isLoading = false;
    _isBusy = false;
    _activeRestoreFuture = null;
    _user = null;
    _error = mapSessionExpiredError(error);
    _status = F01SessionStatus.unauthenticated;
    _notifySafely();
    try {
      await _silentGatewaySignOut();
    } finally {
      _isHandlingSessionExpiry = false;
      if (!_disposed && epoch == _operationEpoch) {
        _notifySafely();
      }
    }
    return true;
  }

  Future<void> _silentGatewaySignOut() async {
    try {
      await _gateway.signOut();
    } catch (_) {
      // Đã xóa trạng thái phiên cục bộ; bỏ qua lỗi mạng khi dọn phiên hết hạn.
    }
  }

  /// Kiểm tra xem ngoại lệ có phải do phiên hết hạn/thu hồi hoặc tài khoản bị
  /// vô hiệu hóa hay không. Tuyệt đối KHÔNG coi lỗi mạng hoặc `FORBIDDEN` là hết phiên.
  static bool isSessionInvalidError(Object error) {
    if (error is F01NotSignedInException ||
        error is F01AccountInactiveException ||
        error is AuthUserBlockedException ||
        error is ServerpodClientUnauthorized) {
      return true;
    }
    if (error is SocketException || error is TimeoutException) {
      return false;
    }
    if (error is AppException) {
      final code = error.code.trim().toUpperCase();
      if (code == 'FORBIDDEN') return false;
      return code == 'AUTH_REQUIRED' ||
          code == 'UNAUTHENTICATED' ||
          code == 'SESSION_EXPIRED' ||
          code == 'INVALID_TOKEN' ||
          code == 'ACCOUNT_INACTIVE' ||
          code == 'ACCOUNT_BLOCKED' ||
          code == 'ACCOUNT_NOT_PROVISIONED';
    }
    if (error is ServerpodClientException) {
      if (error.statusCode == HttpStatus.forbidden) return false;
      return error.statusCode == HttpStatus.unauthorized;
    }
    if (error is ChatbotDataSourceException) {
      return error.code == ChatbotFailureCode.unauthenticated;
    }
    if (error is ChatbotRepositoryException) {
      return error.code == ChatbotFailureCode.unauthenticated;
    }
    final text = error.toString().toUpperCase();
    if (text.contains('FORBIDDEN')) {
      return false;
    }
    return text.contains('AUTH_REQUIRED') ||
        text.contains('UNAUTHENTICATED') ||
        text.contains('ACCOUNT_INACTIVE') ||
        text.contains('ACCOUNT_NOT_PROVISIONED') ||
        text.contains('AUTHUSERBLOCKEDEXCEPTION');
  }

  static String mapSessionExpiredError(Object error) {
    if (error is F01AccountInactiveException ||
        error is AuthUserBlockedException) {
      return 'Tài khoản đã bị khóa hoặc chưa được kích hoạt.';
    }
    if (error is AppException) {
      final code = error.code.trim().toUpperCase();
      if (code == 'ACCOUNT_INACTIVE' || code == 'ACCOUNT_BLOCKED') {
        return 'Tài khoản đã bị khóa hoặc chưa được kích hoạt.';
      }
      if (code == 'ACCOUNT_NOT_PROVISIONED') {
        return 'Tài khoản chưa được nhà trường cấp quyền truy cập.';
      }
    }
    final text = error.toString().toUpperCase();
    if (text.contains('ACCOUNT_INACTIVE') ||
        text.contains('AUTHUSERBLOCKEDEXCEPTION')) {
      return 'Tài khoản đã bị khóa hoặc chưa được kích hoạt.';
    }
    if (text.contains('ACCOUNT_NOT_PROVISIONED')) {
      return 'Tài khoản chưa được nhà trường cấp quyền truy cập.';
    }
    return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
  }

  /// Ánh xạ lỗi tạm thời khi khôi phục phiên (mạng/timeout/kho lưu cục bộ).
  static String mapRestoreError(Object error) {
    if (error is SocketException ||
        error is TimeoutException ||
        error is ServerpodClientException ||
        error is AppException ||
        error is F01AccountInactiveException ||
        error is AuthUserBlockedException ||
        error is EmailAccountLoginException) {
      return mapAuthError(error);
    }
    return 'Không thể đọc dữ liệu phiên đăng nhập trên thiết bị. Vui lòng thử lại.';
  }

  /// Ánh xạ ngoại lệ đăng nhập sang thông báo tiếng Việt thân thiện, an toàn.
  static String mapAuthError(Object error) {
    if (error is F01AccountInactiveException ||
        error is AuthUserBlockedException) {
      return 'Tài khoản đã bị khóa hoặc chưa được kích hoạt.';
    }
    if (error is EmailAccountLoginException) {
      return switch (error.reason) {
        EmailAccountLoginExceptionReason.invalidCredentials =>
          'Email hoặc mật khẩu không chính xác.',
        EmailAccountLoginExceptionReason.tooManyAttempts =>
          'Bạn đã nhập sai quá nhiều lần. Vui lòng thử lại sau ít phút.',
        EmailAccountLoginExceptionReason.unknown =>
          'Lỗi máy chủ hoặc không thể xử lý yêu cầu đăng nhập. Vui lòng thử lại sau.',
      };
    }
    if (error is F01NotSignedInException ||
        error is ServerpodClientUnauthorized) {
      return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
    }
    if (error is AppException) {
      return switch (error.code.trim().toUpperCase()) {
        'INVALID_CREDENTIALS' => 'Email hoặc mật khẩu không chính xác.',
        'ACCOUNT_INACTIVE' ||
        'ACCOUNT_BLOCKED' => 'Tài khoản đã bị khóa hoặc chưa được kích hoạt.',
        'ACCOUNT_NOT_PROVISIONED' =>
          'Tài khoản chưa được nhà trường cấp quyền truy cập.',
        'TOO_MANY_ATTEMPTS' || 'RATE_LIMITED' =>
          'Bạn đã nhập sai quá nhiều lần. Vui lòng thử lại sau ít phút.',
        'AUTH_REQUIRED' ||
        'UNAUTHENTICATED' ||
        'SESSION_EXPIRED' ||
        'INVALID_TOKEN' =>
          'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        'FORBIDDEN' => 'Tài khoản không có quyền truy cập.',
        _ =>
          'Lỗi máy chủ hoặc không thể xử lý yêu cầu đăng nhập. Vui lòng thử lại sau.',
      };
    }
    if (error is TimeoutException) {
      return 'Máy chủ phản hồi quá thời gian chờ. Vui lòng thử lại sau.';
    }
    if (error is SocketException) {
      return 'Không có kết nối mạng hoặc không thể kết nối tới máy chủ. Vui lòng kiểm tra mạng và thử lại.';
    }
    if (error is ServerpodClientException) {
      if (error.statusCode == HttpStatus.unauthorized) {
        return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
      }
      if (error.statusCode == HttpStatus.forbidden) {
        return 'Tài khoản không có quyền truy cập.';
      }
      if (error.statusCode == HttpStatus.requestTimeout ||
          error.statusCode == HttpStatus.gatewayTimeout ||
          error.message.toLowerCase().contains('timeout') ||
          error.message.toLowerCase().contains('timed out')) {
        return 'Máy chủ phản hồi quá thời gian chờ. Vui lòng thử lại sau.';
      }
      if (error.statusCode <= 0) {
        return 'Không có kết nối mạng hoặc không thể kết nối tới máy chủ. Vui lòng kiểm tra mạng và thử lại.';
      }
      return 'Lỗi máy chủ hoặc không thể xử lý yêu cầu đăng nhập. Vui lòng thử lại sau.';
    }
    return 'Lỗi máy chủ hoặc không thể xử lý yêu cầu đăng nhập. Vui lòng thử lại sau.';
  }

  @override
  void dispose() {
    _disposed = true;
    _authStateListenable?.removeListener(_onGatewayAuthStateChanged);
    super.dispose();
  }
}
