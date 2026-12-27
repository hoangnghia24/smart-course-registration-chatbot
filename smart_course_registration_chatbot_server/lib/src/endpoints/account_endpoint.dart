import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';

/// API dành cho người dùng đang đăng nhập.
class AccountEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Lấy thông tin người dùng từ session.
  Future<CurrentUserDto> me(Session session) async {
    final account = await AccountGuard.requireAuthenticatedAccount(session);

    String? studentCode;
    int? admissionYear;
    String? lecturerCode;

    // Lấy thông tin Student.
    if (account.role == AccountRole.student) {
      final student = await AccountGuard.findStudentByAccount(
        session,
        account.id!,
      );

      studentCode = student?.studentCode;
      // Nam nhap hoc lay truc tiep tu ho so, khong suy ra tu CTDT.
      admissionYear = student?.admissionYear;
    }

    // Lấy thông tin Lecturer.
    if (account.role == AccountRole.lecturer) {
      final lecturer = await AccountGuard.findLecturerByAccount(
        session,
        account.id!,
      );

      lecturerCode = lecturer?.lecturerCode;
    }

    return CurrentUserDto(
      accountId: account.id!,
      name: account.name,
      role: account.role,
      status: account.status,
      studentCode: studentCode,
      admissionYear: admissionYear,
      lecturerCode: lecturerCode,
      adminCode: account.role == AccountRole.admin ? account.adminCode : null,
    );
  }

  /// Đăng xuất tài khoản khỏi tất cả các thiết bị.
  Future<bool> logoutAll(Session session) async {
    await AccountGuard.requireAuthenticatedAccount(session);

    final authUserId = session.authenticated?.authUserId;

    if (authUserId == null) {
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Vui lòng đăng nhập.',
      );
    }

    await AuthServices.instance.tokenManager.revokeAllTokens(
      session,
      authUserId: authUserId,
    );

    return true;
  }
}
