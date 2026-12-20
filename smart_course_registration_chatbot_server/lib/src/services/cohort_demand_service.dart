import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart';
import 'enrollment_rules.dart';
import 'registration_plan_rules.dart';

/// Mot khoa: sinh vien STUDYING cung phien ban CTDT va cung nam nhap hoc.
class TermCohort {
  TermCohort({
    required this.version,
    required this.programCode,
    required this.admissionYear,
    required this.plannedSemester,
    required this.students,
  });

  final CurriculumVersion version;
  final String programCode;
  final int admissionYear;

  /// null = khong xac dinh duoc hoc ky ke hoach trong ky dang xet.
  final int? plannedSemester;

  /// Sap theo ma sinh vien.
  final List<Student> students;

  /// Mon ke hoach tung sinh vien con phai hoc lan dau (chua dat, khong thuoc
  /// dien hoc lai).
  final itemsByStudent = <int, List<CurriculumItem>>{};

  /// So sinh vien du kien va dot ghi trong CTDT, theo mon.
  final expectedByCourse = <int, int>{};
  final phaseByCourse = <int, int?>{};

  String get key => '${version.id}-$admissionYear';

  /// [courseId] null: tra ve tong so sinh vien cua khoa.
  TermOfferingCohortDto toDto({int? courseId}) => TermOfferingCohortDto(
    curriculumVersionId: version.id!,
    programCode: programCode,
    admissionYear: admissionYear,
    plannedSemester: plannedSemester,
    teachingPhase: courseId == null ? null : phaseByCourse[courseId],
    expectedStudents: courseId == null
        ? students.length
        : expectedByCourse[courseId] ?? 0,
  );
}

/// Khoa nao hoc mon nao trong hoc ky: dung chung cho goi y mo lop, xep lich
/// va phan lop tu dong ca ky.
///
/// Chi tinh sinh vien dung tien do: hoc lai, hoc bu, hoc vuot khong nam trong
/// nhu cau nay, vi cac truong hop do sinh vien tu dang ky.
class TermDemand {
  TermDemand({
    required this.cohorts,
    required this.unresolved,
    required this.enrollmentsByStudent,
    required this.sectionsById,
  });

  final List<TermCohort> cohorts;
  final List<TermCohort> unresolved;
  final Map<int, List<Enrollment>> enrollmentsByStudent;

  /// Moi lop xuat hien trong [enrollmentsByStudent].
  final Map<int, CourseSection> sectionsById;

  /// Khoa co it nhat mot sinh vien can hoc mon [courseId].
  Iterable<TermCohort> cohortsOf(int courseId) =>
      cohorts.where((c) => c.expectedByCourse.containsKey(courseId));

  Set<int> get courseIds => {
    for (final c in cohorts) ...c.expectedByCourse.keys,
  };

  /// So sinh vien du kien theo dot ghi trong CTDT cua khoa.
  Map<int?, int> studentsByPhase(int courseId) {
    final result = <int?, int>{};
    for (final cohort in cohortsOf(courseId)) {
      final phase = cohort.phaseByCourse[courseId];
      result[phase] = (result[phase] ?? 0) + cohort.expectedByCourse[courseId]!;
    }
    return result;
  }
}

/// Vi sao mon trong CTDT khong thuoc dien phan lop tu dong (R2); null = thuoc.
/// Dung chung cho phan lop tung mon, ca ky va goi y mo lop.
String? autoAssignmentItemProblem(CurriculumItem item) {
  if (!item.isRequired) return 'Không tự động phân lớp môn tự chọn.';
  if (!item.isScheduled) {
    return 'Môn không xếp lịch học nên không phân lớp tự động.';
  }
  if (!item.countsTowardDegree) {
    return 'Môn không tính vào tốt nghiệp nên không phân lớp tự động.';
  }
  return null;
}

/// Mon chung hoac dung chuyen nganh cua sinh vien (R2).
class SpecializationFilter {
  SpecializationFilter._(this._memberships, this._groups);

  final Map<int, List<CurriculumItemMembership>> _memberships;
  final Map<int, CurriculumGroup> _groups;

  static Future<SpecializationFilter> load(
    Session session,
    List<CurriculumItem> items, {
    Transaction? transaction,
  }) async {
    final memberships = <int, List<CurriculumItemMembership>>{};
    if (items.isEmpty) return SpecializationFilter._(memberships, const {});
    final versionIds = {for (final i in items) i.curriculumVersionId};
    final itemIds = {for (final i in items) i.id!};
    for (final m in await CurriculumItemMembership.db.find(
      session,
      where: (t) => t.curriculumItemId.inSet(itemIds),
      transaction: transaction,
    )) {
      memberships.putIfAbsent(m.curriculumItemId, () => []).add(m);
    }
    return SpecializationFilter._(memberships, {
      for (final g in await CurriculumGroup.db.find(
        session,
        where: (t) => t.curriculumVersionId.inSet(versionIds),
        transaction: transaction,
      ))
        g.id!: g,
    });
  }

  bool allows(CurriculumItem item, Student student) => belongsToSpecialization(
    item,
    _memberships[item.id] ?? const [],
    _groups,
    student.specializationId,
  );
}

class CohortDemandService {
  CohortDemandService._();

  /// Sinh vien dang hoc co du CTDT va nam nhap hoc de xep vao mot khoa.
  static Future<List<Student>> studyingStudents(
    Session session, {
    Transaction? transaction,
  }) => Student.db.find(
    session,
    where: (t) =>
        t.academicStatus.equals('STUDYING') &
        t.curriculumVersionId.notEquals(null) &
        t.admissionYear.notEquals(null),
    orderBy: (t) => t.studentCode,
    transaction: transaction,
  );

  /// [onlyStudentIds]: chi xet cac sinh vien nay (da khoa dong truoc do).
  static Future<TermDemand> load(
    Session session,
    AcademicTerm term, {
    Set<int>? onlyStudentIds,
    Transaction? transaction,
  }) async {
    final students = [
      for (final s in await studyingStudents(session, transaction: transaction))
        if (onlyStudentIds == null || onlyStudentIds.contains(s.id)) s,
    ];
    final versionIds = {for (final s in students) s.curriculumVersionId!};
    final versions = {
      if (versionIds.isNotEmpty)
        for (final v in await CurriculumVersion.db.find(
          session,
          where: (t) => t.id.inSet(versionIds),
          transaction: transaction,
        ))
          v.id!: v,
    };
    final programs = {
      for (final c in await Curriculum.db.find(
        session,
        transaction: transaction,
      ))
        c.id!: c.code,
    };

    final grouped = <(int, int), List<Student>>{};
    for (final s in students) {
      grouped
          .putIfAbsent((s.curriculumVersionId!, s.admissionYear!), () => [])
          .add(s);
    }
    final cohorts = <TermCohort>[];
    final unresolved = <TermCohort>[];
    for (final MapEntry(key: (versionId, year), value: members)
        in grouped.entries) {
      final version = versions[versionId]!;
      final planned = resolveCohortPlannedSemester(year, version, term);
      (planned == null ? unresolved : cohorts).add(
        TermCohort(
          version: version,
          programCode: programs[version.curriculumId] ?? '',
          admissionYear: year,
          plannedSemester: planned,
          students: members,
        ),
      );
    }
    cohorts.sort(_byProgramThenYear);
    unresolved.sort(_byProgramThenYear);

    final (:byStudent, :sections) = await _loadHistory(session, {
      for (final c in cohorts)
        for (final s in c.students) s.id!,
    }, transaction);
    await _fillPlannedCourses(
      session,
      cohorts,
      (studentId) {
        final enrollments = byStudent[studentId] ?? const <Enrollment>[];
        return passedCourseIds(
          enrollments,
          sections,
        ).union(retakeCourseIds(enrollments, sections));
      },
      transaction,
    );
    return TermDemand(
      cohorts: cohorts,
      unresolved: unresolved,
      enrollmentsByStudent: byStudent,
      sectionsById: sections,
    );
  }

  static int _byProgramThenYear(TermCohort a, TermCohort b) {
    final program = a.programCode.compareTo(b.programCode);
    if (program != 0) return program;
    final year = a.admissionYear.compareTo(b.admissionYear);
    return year != 0 ? year : a.version.id!.compareTo(b.version.id!);
  }

  static Future<
    ({Map<int, List<Enrollment>> byStudent, Map<int, CourseSection> sections})
  >
  _loadHistory(
    Session session,
    Set<int> studentIds,
    Transaction? transaction,
  ) async {
    final byStudent = <int, List<Enrollment>>{};
    final sectionIds = <int>{};
    if (studentIds.isNotEmpty) {
      for (final e in await Enrollment.db.find(
        session,
        where: (t) => t.studentId.inSet(studentIds),
        transaction: transaction,
      )) {
        byStudent.putIfAbsent(e.studentId, () => []).add(e);
        sectionIds.add(e.sectionId);
      }
    }
    return (
      byStudent: byStudent,
      sections: {
        if (sectionIds.isNotEmpty)
          for (final s in await CourseSection.db.find(
            session,
            where: (t) => t.id.inSet(sectionIds),
            transaction: transaction,
          ))
            s.id!: s,
      },
    );
  }

  static Future<void> _fillPlannedCourses(
    Session session,
    List<TermCohort> cohorts,
    Set<int> Function(int studentId) studiedBy,
    Transaction? transaction,
  ) async {
    final versionIds = {for (final c in cohorts) c.version.id!};
    if (versionIds.isEmpty) return;
    final items = [
      for (final i in await CurriculumItem.db.find(
        session,
        where: (t) =>
            t.curriculumVersionId.inSet(versionIds) & t.isRequired.equals(true),
        orderBy: (t) => t.id,
        transaction: transaction,
      ))
        if (autoAssignmentItemProblem(i) == null) i,
    ];
    final specializations = await SpecializationFilter.load(
      session,
      items,
      transaction: transaction,
    );

    for (final cohort in cohorts) {
      final planned = [
        for (final i in items)
          if (i.curriculumVersionId == cohort.version.id &&
              i.semester == cohort.plannedSemester)
            i,
      ];
      for (final student in cohort.students) {
        final studied = studiedBy(student.id!);
        final own = [
          for (final item in planned)
            if (!studied.contains(item.courseId) &&
                specializations.allows(item, student))
              item,
        ];
        cohort.itemsByStudent[student.id!] = own;
        for (final item in own) {
          cohort.expectedByCourse[item.courseId] =
              (cohort.expectedByCourse[item.courseId] ?? 0) + 1;
          cohort.phaseByCourse[item.courseId] = item.teachingPhase;
        }
      }
    }
  }
}
