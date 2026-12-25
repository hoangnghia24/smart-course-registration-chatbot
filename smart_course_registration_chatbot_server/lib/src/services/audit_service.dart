import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// F35 - Nhật ký quản trị.
///
/// Mỗi thao tác quan trọng (đăng ký/hủy, điểm, thay đổi dữ liệu, hủy lớp,
/// cấu hình) gọi [AuditService.log] một lần sau khi thao tác thành công.
class AuditService {
  // Mã hành động. Đặt tên theo dạng ĐỐI_TƯỢNG_HÀNH_ĐỘNG.

  // Đăng ký học phần (sinh viên)
  static const registrationCreated = 'REGISTRATION_CREATED';
  static const registrationCancelled = 'REGISTRATION_CANCELLED';
  static const registrationSwitched = 'REGISTRATION_SWITCHED';

  // Môn học (admin)
  static const courseCreated = 'COURSE_CREATED';
  static const courseUpdated = 'COURSE_UPDATED';
  static const courseDeactivated = 'COURSE_DEACTIVATED';

  // Lớp học phần (admin)
  static const sectionCreated = 'SECTION_CREATED';
  static const sectionUpdated = 'SECTION_UPDATED';
  static const sectionOpened = 'SECTION_OPENED';
  static const sectionClosed = 'SECTION_CLOSED';
  static const sectionCancelled = 'SECTION_CANCELLED';
  static const autoAssignmentConfirmed = 'AUTO_ASSIGNMENT_EXECUTED';

  // Bộ môn (admin)
  static const lecturerDepartmentSet = 'LECTURER_DEPARTMENT_SET';
  static const courseDepartmentsSet = 'COURSE_DEPARTMENTS_SET';

  // Điểm
  static const gradeWindowSet = 'GRADE_WINDOW_UPDATED';
  static const gradeExtensionActivated = 'GRADE_EXTENSION_ACTIVATED';
  static const gradesUploaded = 'GRADE_IMPORTED';
  static const gradesLocked = 'GRADE_LOCKED';
  static const gradeReopenApproved = 'GRADE_REOPEN_APPROVED';
  static const gradeReopenDenied = 'GRADE_REOPEN_REJECTED';

  // Cấu hình học kỳ / cửa sổ đăng ký (admin)
  static const termCreated = 'TERM_CREATED';
  static const termUpdated = 'TERM_UPDATED';
  static const termCoursesUpdated = 'TERM_COURSES_UPDATED';

  // Tài khoản (admin)
  static const accountActivated = 'ACCOUNT_ACTIVATED';
  static const accountLocked = 'ACCOUNT_LOCKED';

  /// Mã đã lưu trước đây -> mã hiện tại (mã mà ứng dụng có nhãn tiếng Việt).
  static const _legacyActions = {
    'AUTO_ASSIGNMENT_CONFIRMED': autoAssignmentConfirmed,
    'GRADE_WINDOW_SET': gradeWindowSet,
    'GRADES_UPLOADED': gradesUploaded,
    'GRADE_REOPEN_DENIED': gradeReopenDenied,
  };

  /// Mã hiện tại của [action]; dòng nhật ký cũ được đọc như dòng mới.
  static String currentAction(String action) =>
      _legacyActions[action] ?? action;

  /// Mọi mã có thể đã lưu cho [action], để lọc được cả nhật ký cũ.
  static Set<String> storedActions(String action) {
    final current = currentAction(action);
    return {
      current,
      for (final entry in _legacyActions.entries)
        if (entry.value == current) entry.key,
    };
  }

  /// Tên trạng thái lớp học phần để ghi vào nhật ký.
  static String sectionStatusLabel(String status) => switch (status) {
    'DRAFT' => 'Nháp',
    'OPEN' => 'Đang mở',
    'CLOSED' => 'Đã đóng',
    'IN_PROGRESS' => 'Đang học',
    'COMPLETED' => 'Đã hoàn thành',
    'CANCELLED' => 'Đã hủy',
    _ => status,
  };

  /// Tên trạng thái học kỳ để ghi vào nhật ký.
  static String termStatusLabel(String status) => switch (status) {
    'PLANNED' => 'Dự kiến',
    'ACTIVE' => 'Đang diễn ra',
    'CLOSED' => 'Đã đóng',
    'COMPLETED' => 'Hoàn thành',
    _ => status,
  };

  /// Ghi một dòng nhật ký cho người đang đăng nhập.
  ///
  /// [details]: mô tả ngắn để Admin đọc, ví dụ "Lớp CS101_01".
  /// [targetUserAccountId]: tài khoản bị tác động (nếu có).
  ///
  /// Nếu ghi nhật ký bị lỗi thì chỉ ghi ra log server, không làm hỏng
  /// thao tác chính của người dùng (vì thao tác đó đã thành công).
  static Future<void> log(
    Session session, {
    required String action,
    String? details,
    int? targetUserAccountId,
  }) async {
    try {
      // 1. Tìm tài khoản của người đang thao tác.
      final authUserId = session.authenticated?.userIdentifier;
      if (authUserId == null) return;
      final actor = await UserAccount.db.findFirstRow(
        session,
        where: (t) => t.authUserId.equals(authUserId),
      );
      if (actor == null) return;

      // 2. Lưu nhật ký.
      await AuditLog.db.insertRow(
        session,
        AuditLog(
          actorUserAccountId: actor.id!,
          targetUserAccountId: targetUserAccountId,
          action: action,
          createdAt: DateTime.now().toUtc(),
          details: details,
        ),
      );
    } catch (error) {
      session.log(
        'Không ghi được nhật ký $action: $error',
        level: LogLevel.warning,
      );
    }
  }
}
