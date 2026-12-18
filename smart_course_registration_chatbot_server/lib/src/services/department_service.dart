import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Quy tac phan cong giang vien theo bo mon.
///
/// - Mon co gan bo mon: chi giang vien thuoc mot trong cac bo mon do duoc day.
/// - Mon khong gan bo mon nao (dai cuong, co so nganh dung chung): giang vien
///   nao dang hoat dong cung duoc day.
class DepartmentService {
  DepartmentService._();

  /// Bo mon phu trach mon [courseId].
  static Future<List<Department>> courseDepartments(
    Session session,
    int courseId, {
    Transaction? transaction,
  }) async {
    final links = await CourseDepartment.db.find(
      session,
      where: (t) => t.courseId.equals(courseId),
      transaction: transaction,
    );
    if (links.isEmpty) return [];
    return Department.db.find(
      session,
      where: (t) => t.id.inSet(<int>{for (final l in links) l.departmentId}),
      orderBy: (t) => t.code,
      transaction: transaction,
    );
  }

  /// Giang vien [lecturer] co duoc day mon co danh sach bo mon [departments].
  static bool canTeach(Lecturer lecturer, List<Department> departments) =>
      departments.isEmpty ||
      departments.any((d) => d.id == lecturer.departmentId);

  /// Nem `LECTURER_DEPARTMENT_MISMATCH` neu giang vien khong thuoc bo mon
  /// phu trach mon [course].
  static Future<void> requireCanTeach(
    Session session, {
    required Lecturer lecturer,
    required Course course,
    Transaction? transaction,
  }) async {
    final departments = await courseDepartments(
      session,
      course.id!,
      transaction: transaction,
    );
    if (canTeach(lecturer, departments)) return;
    final own = lecturer.departmentId == null
        ? null
        : await Department.db.findById(
            session,
            lecturer.departmentId!,
            transaction: transaction,
          );
    final names = departments.map((d) => d.name).join(', ');
    throw AppException(
      code: 'LECTURER_DEPARTMENT_MISMATCH',
      message:
          'Giảng viên ${lecturer.lecturerCode} '
          '${own == null ? 'chưa thuộc bộ môn nào' : 'thuộc bộ môn ${own.name}'}'
          ', không được dạy môn ${course.code} (bộ môn $names).',
    );
  }

  /// Giang vien dang hoat dong duoc day mon [courseId], theo thu tu uu tien:
  /// dung bo mon truoc, it lop trong hoc ky [termId] truoc, roi ma giang vien.
  /// Mon co gan bo mon thi chi tra giang vien dung bo mon.
  static Future<List<EligibleLecturerDto>> eligibleLecturers(
    Session session, {
    required int courseId,
    required int termId,
    Transaction? transaction,
  }) async {
    final departments = await courseDepartments(
      session,
      courseId,
      transaction: transaction,
    );
    final departmentIds = {for (final d in departments) d.id!};
    final rows = await session.db.unsafeQuery(
      '''
      SELECT l.id, l."lecturerCode", COALESCE(u.name, u."schoolEmail"),
             d.id, d.code, d.name,
             (SELECT COUNT(*) FROM app_course_section s
               WHERE s."lecturerId" = l.id AND s."termId" = @termId
                 AND s.status <> 'CANCELLED')
      FROM app_lecturer l
      JOIN app_user_account u ON u.id = l."userAccountId"
      LEFT JOIN app_department d ON d.id = l."departmentId"
      WHERE l."teachingStatus" = 'active' AND u.status = 'active'
        AND u.role = 'lecturer'
      ''',
      parameters: QueryParameters.named({'termId': termId}),
      transaction: transaction,
    );
    final result = <EligibleLecturerDto>[];
    for (final row in rows) {
      final departmentId = row[3] as int?;
      final matches =
          departmentId != null && departmentIds.contains(departmentId);
      if (departmentIds.isNotEmpty && !matches) continue;
      result.add(
        EligibleLecturerDto(
          lecturerId: row[0] as int,
          lecturerCode: row[1] as String,
          fullName: row[2] as String,
          departmentCode: row[4] as String?,
          departmentName: row[5] as String?,
          matchesCourseDepartment: matches,
          sectionCountInTerm: row[6] as int,
        ),
      );
    }
    result.sort((a, b) {
      if (a.matchesCourseDepartment != b.matchesCourseDepartment) {
        return a.matchesCourseDepartment ? -1 : 1;
      }
      final byLoad = a.sectionCountInTerm.compareTo(b.sectionCountInTerm);
      if (byLoad != 0) return byLoad;
      return a.lecturerCode.compareTo(b.lecturerCode);
    });
    return result;
  }

  static Future<List<DepartmentDto>> list(Session session) async {
    final rows = await session.db.unsafeQuery('''
      SELECT d.id, d.code, d.name,
             (SELECT COUNT(*) FROM app_lecturer l WHERE l."departmentId" = d.id),
             (SELECT COUNT(*) FROM app_course_department c
               WHERE c."departmentId" = d.id)
      FROM app_department d ORDER BY d.code
      ''');
    return [
      for (final row in rows)
        DepartmentDto(
          id: row[0] as int,
          code: row[1] as String,
          name: row[2] as String,
          lecturerCount: row[3] as int,
          courseCount: row[4] as int,
        ),
    ];
  }

  static Future<DepartmentDto> toDto(
    Session session,
    Department department,
  ) async => (await list(
    session,
  )).firstWhere((d) => d.id == department.id);
}
