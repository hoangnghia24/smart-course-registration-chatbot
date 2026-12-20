import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'app_errors.dart';
import 'course_facts_service.dart';
import 'lecturer_load_service.dart';
import 'schedule_book.dart';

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

  /// Giang vien dang hoat dong duoc day mon [courseId], it tiet/tuan truoc
  /// roi ma giang vien (R15). Mon co gan bo mon thi chi tra giang vien dung bo
  /// mon. [teachingPhase] null: chua biet dot nen so theo tong hai dot.
  static Future<List<EligibleLecturerDto>> eligibleLecturers(
    Session session, {
    required int courseId,
    required int termId,
    int? teachingPhase,
  }) async {
    final term = await requireTerm(session, termId);
    final facts = (await CourseFactsService.load(session, {
      courseId,
    }))[courseId]!;
    final loads = await LecturerLoads.load(
      session,
      await ScheduleBook.load(session, term),
    );
    final result = [
      for (final l in await loadActiveLecturers(session))
        if (facts.canTeach(l.departmentId))
          EligibleLecturerDto(
            lecturerId: l.id,
            lecturerCode: l.code,
            fullName: l.fullName,
            departmentCode: l.departmentCode,
            departmentName: l.departmentName,
            matchesCourseDepartment: facts.departmentIds.contains(
              l.departmentId,
            ),
            sectionCountInTerm:
                loads.of(l.id, 1).sections + loads.of(l.id, 2).sections,
            weeklyPeriodsPhase1: loads.of(l.id, 1).periods,
            weeklyPeriodsPhase2: loads.of(l.id, 2).periods,
          ),
    ];
    int load(EligibleLecturerDto l) => switch (teachingPhase) {
      1 => l.weeklyPeriodsPhase1,
      2 => l.weeklyPeriodsPhase2,
      _ => l.weeklyPeriodsPhase1 + l.weeklyPeriodsPhase2,
    };
    result.sort((a, b) {
      final byLoad = load(a).compareTo(load(b));
      return byLoad != 0 ? byLoad : a.lecturerCode.compareTo(b.lecturerCode);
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
