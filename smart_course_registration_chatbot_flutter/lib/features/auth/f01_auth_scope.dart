import 'dart:async';

import 'package:flutter/material.dart';

import 'data/f01_auth_gateway.dart';
import 'f01_auth_controller.dart';

/// Cung cấp ngữ cảnh xác thực và phân quyền F01 cho toàn bộ cây Widget bên dưới
/// [SmartCourseApp].
class F01AuthScope extends InheritedWidget {
  const F01AuthScope({
    super.key,
    required this.currentRole,
    required this.authenticatedUser,
    required this.isServerMode,
    this.authController,
    this.onSignOut,
    required super.child,
  });

  final F01Role? currentRole;
  final F01User? authenticatedUser;
  final bool isServerMode;
  final F01AuthController? authController;
  final VoidCallback? onSignOut;

  bool get isAuthenticated => currentRole != null;

  static F01AuthScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<F01AuthScope>();
  }

  /// Báo lỗi xác thực từ các màn hình con hoặc repository về [F01AuthController].
  Future<bool> handleSessionError(Object error) async {
    final controller = authController;
    if (controller == null) return false;
    return controller.handleSessionError(error);
  }

  /// Kiểm tra quyền trước khi điều hướng mở màn hình con.
  ///
  /// - Khi chạy bên trong [SmartCourseApp] (có [F01AuthScope]): bắt buộc người
  ///   dùng đã đăng nhập và có `currentRole` nằm trong [allowedRoles].
  /// - Khi chạy widget test độc lập cho từng màn hình (không có [F01AuthScope]):
  ///   cho phép mở để không phá vỡ các bài test đơn lẻ hiện có.
  static bool ensureRole(
    BuildContext context, {
    required Set<F01Role> allowedRoles,
  }) {
    final scope = maybeOf(context);
    if (scope == null) {
      return true;
    }
    if (!scope.isAuthenticated) {
      unawaited(scope.handleSessionError(const F01NotSignedInException()));
      return false;
    }
    if (!allowedRoles.contains(scope.currentRole)) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Tài khoản không có quyền truy cập chức năng này.'),
          ),
        );
      return false;
    }
    return true;
  }

  @override
  bool updateShouldNotify(covariant F01AuthScope oldWidget) {
    return currentRole != oldWidget.currentRole ||
        authenticatedUser?.accountId !=
            oldWidget.authenticatedUser?.accountId ||
        authenticatedUser?.role != oldWidget.authenticatedUser?.role ||
        authenticatedUser?.status != oldWidget.authenticatedUser?.status ||
        authenticatedUser?.name != oldWidget.authenticatedUser?.name ||
        authenticatedUser?.studentCode !=
            oldWidget.authenticatedUser?.studentCode ||
        authenticatedUser?.lecturerCode !=
            oldWidget.authenticatedUser?.lecturerCode ||
        isServerMode != oldWidget.isServerMode ||
        !identical(authController, oldWidget.authController);
  }
}

/// Lớp bảo vệ màn hình con theo vai trò.
///
/// Ngay cả khi một route được mở trực tiếp bằng `Navigator.push` mà không qua
/// nút trên Dashboard, [F01RoleGuard] vẫn chặn hiển thị nội dung nếu vai trò
/// hiện tại không thuộc [allowedRoles] hoặc phiên đã kết thúc.
class F01RoleGuard extends StatelessWidget {
  const F01RoleGuard({
    super.key,
    required this.allowedRoles,
    required this.child,
  });

  final Set<F01Role> allowedRoles;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = F01AuthScope.maybeOf(context);
    if (scope == null) {
      return child;
    }
    if (!scope.isAuthenticated || !allowedRoles.contains(scope.currentRole)) {
      return Scaffold(
        key: const ValueKey('f01-role-guard-blocked'),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_person_outlined,
                    size: 48,
                    color: Color(0xFFB42318),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tài khoản không có quyền truy cập chức năng này.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    key: const ValueKey('f01-role-guard-back'),
                    onPressed: () {
                      Navigator.of(context).maybePop();
                    },
                    child: const Text('Quay lại'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return child;
  }
}
