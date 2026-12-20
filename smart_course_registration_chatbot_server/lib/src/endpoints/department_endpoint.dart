import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/app_errors.dart';
import '../services/audit_service.dart';
import '../services/department_service.dart';

/// Bo mon: gan giang vien va mon hoc vao bo mon de phan cong giang vien
/// dung chuyen mon khi mo lop (xem [DepartmentService]). Chi Admin.
class DepartmentEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Toan bo bo mon kem so giang vien va so mon.
  Future<List<DepartmentDto>> getDepartments(Session session) async {
    await AccountGuard.requireAdminId(session);
    return DepartmentService.list(session);
  }

  /// Gan giang vien vao bo mon; [departmentId] = null de bo phan bo mon.
  /// Khong doi cac lop da phan cong truoc do.
  Future<LecturerDto> setLecturerDepartment(
    Session session,
    int lecturerId,
    int? departmentId,
  ) async {
    await AccountGuard.requireAdminId(session);
    final lecturer = await Lecturer.db.findById(session, lecturerId);
    if (lecturer == null) {
      failWith('LECTURER_NOT_FOUND', 'Không tìm thấy giảng viên.');
    }
    final department = departmentId == null
        ? null
        : await Department.db.findById(session, departmentId);
    if (departmentId != null && department == null) {
      failWith('DEPARTMENT_NOT_FOUND', 'Không tìm thấy bộ môn.');
    }
    await Lecturer.db.updateRow(
      session,
      lecturer.copyWith(departmentId: departmentId),
    );
    await AuditService.log(
      session,
      action: AuditService.lecturerDepartmentSet,
      details:
          'Giảng viên ${lecturer.lecturerCode}: '
          '${department == null ? 'bỏ bộ môn' : 'bộ môn ${department.code}'}',
    );
    return _lecturerDto(session, lecturerId);
  }

  /// Bo mon phu trach mon hoc.
  Future<List<DepartmentDto>> getCourseDepartments(
    Session session,
    int courseId,
  ) async {
    await AccountGuard.requireAdminId(session);
    await _requireCourse(session, courseId);
    return _courseDepartmentDtos(session, courseId);
  }

  /// Dat lai danh sach bo mon phu trach mon. Danh sach rong = mon dung chung,
  /// giang vien nao cung duoc day. Khong doi cac lop da phan cong truoc do.
  Future<List<DepartmentDto>> setCourseDepartments(
    Session session,
    int courseId,
    List<int> departmentIds,
  ) async {
    await AccountGuard.requireAdminId(session);
    final course = await _requireCourse(session, courseId);
    final ids = departmentIds.toSet();
    final departments = ids.isEmpty
        ? <Department>[]
        : await Department.db.find(session, where: (t) => t.id.inSet(ids));
    if (departments.length != ids.length) {
      failWith('DEPARTMENT_NOT_FOUND', 'Không tìm thấy bộ môn.');
    }
    await session.db.transaction((tx) async {
      await CourseDepartment.db.deleteWhere(
        session,
        where: (t) => t.courseId.equals(courseId),
        transaction: tx,
      );
      if (ids.isNotEmpty) {
        await CourseDepartment.db.insert(session, [
          for (final id in ids)
            CourseDepartment(courseId: courseId, departmentId: id),
        ], transaction: tx);
      }
    });
    final codes = (departments.map((d) => d.code).toList()..sort()).join(', ');
    await AuditService.log(
      session,
      action: AuditService.courseDepartmentsSet,
      details:
          'Môn ${course.code}: '
          '${codes.isEmpty ? 'không gắn bộ môn' : 'bộ môn $codes'}',
    );
    return _courseDepartmentDtos(session, courseId);
  }

  /// Giang vien duoc phep day mon [courseId] trong hoc ky [termId], theo thu
  /// tu uu tien: it tiet/tuan nhat o dot [teachingPhase] (khong truyen thi tinh
  /// tong hai dot), roi ma giang vien.
  Future<List<EligibleLecturerDto>> getEligibleLecturers(
    Session session,
    int courseId,
    int termId, {
    int? teachingPhase,
  }) async {
    await AccountGuard.requireAdminId(session);
    await _requireCourse(session, courseId);
    await requireTerm(session, termId);
    return DepartmentService.eligibleLecturers(
      session,
      courseId: courseId,
      termId: termId,
      teachingPhase: teachingPhase,
    );
  }

  static Future<Course> _requireCourse(Session session, int courseId) async {
    final course = await Course.db.findById(session, courseId);
    if (course == null) {
      failWith('COURSE_NOT_FOUND', 'Môn học không tồn tại.');
    }
    return course;
  }

  static Future<List<DepartmentDto>> _courseDepartmentDtos(
    Session session,
    int courseId,
  ) async {
    final ids = {
      for (final d in await DepartmentService.courseDepartments(
        session,
        courseId,
      ))
        d.id!,
    };
    return [
      for (final dto in await DepartmentService.list(session))
        if (ids.contains(dto.id)) dto,
    ];
  }

  static Future<LecturerDto> _lecturerDto(
    Session session,
    int lecturerId,
  ) async {
    final rows = await session.db.unsafeQuery(
      '''
      SELECT l.id, l."lecturerCode", COALESCE(u.name, u."schoolEmail"),
             u."schoolEmail",
             (l."teachingStatus" = 'active' AND u.status = 'active'),
             d.code, d.name
      FROM app_lecturer l
      JOIN app_user_account u ON u.id = l."userAccountId"
      LEFT JOIN app_department d ON d.id = l."departmentId"
      WHERE l.id = @id
      ''',
      parameters: QueryParameters.named({'id': lecturerId}),
    );
    final row = rows.single;
    return LecturerDto(
      lecturerId: row[0] as int,
      lecturerCode: row[1] as String,
      fullName: row[2] as String,
      email: row[3] as String,
      isActive: row[4] as bool,
      departmentCode: row[5] as String?,
      departmentName: row[6] as String?,
    );
  }
}
