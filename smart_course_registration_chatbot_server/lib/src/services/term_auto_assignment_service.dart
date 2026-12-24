import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'app_errors.dart';
import 'assignment_groups.dart';
import 'cohort_demand_service.dart';
import 'db_utils.dart';
import 'enrollment_rules.dart';
import 'prerequisite_rules.dart';
import 'previous_term_grades.dart';
import 'schedule_book.dart';
import 'section_open_rules.dart';

/// Phan lop tu dong cho ca hoc ky: moi sinh vien dung tien do vao moi mon bat
/// buoc thuoc hoc ky ke hoach cua khoa. Sinh vien cung khoa duoc xep theo nhom,
/// ca nhom hoc chung mot bo lop ([assignGroups]); chi mon chua dat tien quyet moi
/// khong xep. Sau do sinh vien tu dieu chinh trong dot dang ky. Tu chon, hoc lai, hoc bu, hoc vuot va
/// cai thien do sinh vien tu dang ky.
class TermAutoAssignmentService {
  TermAutoAssignmentService._();

  static const _sectionStatuses = {'DRAFT', 'OPEN', 'CLOSED'};
  static const _insertChunk = 500;

  static Future<TermAutoAssignmentResult> preview(
    Session session,
    int termId,
  ) async {
    final term = await requireTerm(session, termId);
    return (await _build(session, term)).result;
  }

  /// Ghi dang ky va `autoAssignmentConfirmedAt` trong mot transaction. Chay
  /// lai chi xep sinh vien chua co lop.
  static Future<TermAutoAssignmentResult> confirm(
    Session session,
    int termId,
  ) async {
    requireAutoAssignmentOpen(await requireTerm(session, termId));
    return session.db.transaction((tx) async {
      // Thu tu khoa chung: sinh vien -> lop -> hoc ky, id tang dan.
      final studentIds = {
        for (final s in await CohortDemandService.studyingStudents(
          session,
          transaction: tx,
        ))
          s.id!,
      };
      await lockStudentRows(session, tx, studentIds);
      final sectionIds = {
        for (final s in await CourseSection.db.find(
          session,
          where: (t) =>
              t.termId.equals(termId) & t.status.inSet(_sectionStatuses),
          transaction: tx,
        ))
          s.id!,
      };
      await lockSectionRows(session, tx, sectionIds);
      await lockTermRow(session, tx, termId);
      final term = await requireTerm(session, termId, transaction: tx);
      requireAutoAssignmentOpen(term);

      final (:result, :enrollments) = await _build(
        session,
        term,
        onlyStudentIds: studentIds,
        onlySectionIds: sectionIds,
        transaction: tx,
      );
      for (var i = 0; i < enrollments.length; i += _insertChunk) {
        await Enrollment.db.insert(
          session,
          enrollments.sublist(i, min(i + _insertChunk, enrollments.length)),
          transaction: tx,
        );
      }
      await AcademicTerm.db.updateById(
        session,
        termId,
        columnValues: (t) => [
          t.autoAssignmentConfirmedAt(DateTime.now().toUtc()),
        ],
        transaction: tx,
      );
      return result.copyWith(confirmed: true);
    });
  }

  /// [onlyStudentIds], [onlySectionIds]: cac dong da khoa; dong xuat hien sau
  /// khi khoa khong duoc xet.
  static Future<
    ({TermAutoAssignmentResult result, List<Enrollment> enrollments})
  >
  _build(
    Session session,
    AcademicTerm term, {
    Set<int>? onlyStudentIds,
    Set<int>? onlySectionIds,
    Transaction? transaction,
  }) async {
    await requirePreviousTermGrades(session, term, transaction: transaction);
    final demand = await CohortDemandService.load(
      session,
      term,
      onlyStudentIds: onlyStudentIds,
      transaction: transaction,
    );
    final rules = await SectionOpenRules.load(
      session,
      term,
      demand.courseIds,
      transaction: transaction,
    );

    final plan = await _SectionPool.load(
      session,
      rules,
      demand.courseIds,
      onlySectionIds,
      transaction,
    );
    final history = await _StudentHistory.load(
      session,
      demand,
      rules,
      transaction,
    );
    final rows = {
      for (final id in demand.courseIds)
        id: TermAutoAssignmentCourseRow(
          courseId: id,
          courseCode: rules.facts[id]!.course.code,
          courseName: rules.facts[id]!.course.name,
          expectedStudents: 0,
          assignedStudents: 0,
          alreadyEnrolledStudents: 0,
          unassignedStudents: 0,
          sections: [],
        ),
    };
    final enrollments = <Enrollment>[];
    final unassigned = <TermAutoAssignmentUnassigned>[];
    final students = <int, Student>{};

    /// Mon it lop nhat truoc (rang buoc chat nhat), roi ma mon.
    int byTightness(CurriculumItem a, CurriculumItem b) {
      final bySections = plan
          .of(a.courseId)
          .length
          .compareTo(plan.of(b.courseId).length);
      return bySections != 0
          ? bySections
          : rows[a.courseId]!.courseCode.compareTo(
              rows[b.courseId]!.courseCode,
            );
    }

    void leaveOut(Student student, CurriculumItem item, SectionProblem why) {
      final row = rows[item.courseId]!;
      row.unassignedStudents++;
      unassigned.add(
        TermAutoAssignmentUnassigned(
          studentId: student.id!,
          studentCode: student.studentCode,
          courseId: item.courseId,
          courseCode: row.courseCode,
          reasonCode: why.code,
          reason: why.message,
        ),
      );
    }

    for (final cohort in demand.cohorts) {
      final versionId = cohort.version.id!;
      final waiting = <int, List<CurriculumItem>>{};
      // Nhom chi gom sinh vien cung chuyen nganh.
      final members = <int?, List<GroupMember>>{};
      final phases = <int, int?>{};
      for (final student in cohort.students) {
        final items = parallelPrerequisitesFirst(
          [...cohort.itemsByStudent[student.id]!]..sort(byTightness),
          courseIdOf: (i) => i.courseId,
          rulesOf: (i) => demand.prerequisites.of(versionId, i.courseId),
        );
        if (items.isEmpty) continue;
        students[student.id!] = student;
        final state = history.of(student.id!);
        final expected = {...state.current};
        var credits = state.credits;
        final open = <CurriculumItem>[];
        for (final item in items) {
          phases[item.courseId] = item.teachingPhase;
          final row = rows[item.courseId]!;
          row.expectedStudents++;
          if (hasActiveEnrollmentForCourse(
            demand.enrollmentsByStudent[student.id] ?? const [],
            demand.sectionsById,
            courseId: item.courseId,
            termId: term.id!,
          )) {
            row.alreadyEnrolledStudents++;
            continue;
          }
          final course = rules.facts[item.courseId]!.course;
          final problem =
              _prerequisiteProblem(
                demand,
                versionId,
                item.courseId,
                state.passed,
                expected,
              ) ??
              (credits + course.credits > kMaxCreditsPerTerm
                  ? _creditProblem
                  : plan.of(item.courseId).isEmpty
                  ? noSectionProblem
                  : null);
          if (problem != null) {
            leaveOut(student, item, problem);
            continue;
          }
          expected.add(item.courseId);
          credits += course.credits;
          open.add(item);
        }
        if (open.isEmpty) continue;
        waiting[student.id!] = open;
        (members[student.specializationId] ??= []).add(
          GroupMember(
            studentId: student.id!,
            needs: {for (final item in open) item.courseId},
            fixed: {
              for (final id in state.sectionIds)
                ?plan.byId[id]?.row.courseId: ?plan.byId[id],
            },
          ),
        );
      }

      final seats = {
        for (final group in members.values)
          ...assignGroups(
            group,
            sectionsOf: plan.of,
            phaseOf: (courseId) => phases[courseId],
          ),
      };
      for (final student in cohort.students) {
        final open = waiting[student.id];
        if (open == null) continue;
        final state = history.of(student.id!);
        for (final item in open) {
          final (:section, :problem) = seats[student.id]![item.courseId]!;
          // Mon hoc song song khong xep duoc thi mon can no cung khong xep.
          final reason =
              problem ??
              _prerequisiteProblem(
                demand,
                versionId,
                item.courseId,
                state.passed,
                state.current,
              ) ??
              (state.busy.any(section!.overlaps) ? _ownScheduleProblem : null);
          if (reason != null) {
            section?.assigned--;
            leaveOut(student, item, reason);
            continue;
          }
          rows[item.courseId]!.assignedStudents++;
          state.add(section!);
          enrollments.add(
            newEnrollment(
              studentId: student.id!,
              sectionId: section.id,
              enrollmentType: 'REGULAR',
              registrationOrigin: RegistrationOrigin.initial,
              source: EnrollmentSource.autoAssigned,
            ),
          );
        }
      }
    }

    for (final MapEntry(key: courseId, value: row) in rows.entries) {
      row.sections = [for (final s in plan.of(courseId)) s.toDto()];
    }
    final names = await _studentNames(session, {
      for (final u in unassigned) students[u.studentId]!.userAccountId,
    }, transaction);
    for (final u in unassigned) {
      u.studentName = names[students[u.studentId]!.userAccountId];
    }
    final courses = rows.values.toList()
      ..sort((a, b) => a.courseCode.compareTo(b.courseCode));
    return (
      enrollments: enrollments,
      result: TermAutoAssignmentResult(
        termId: term.id!,
        confirmed: false,
        totalStudents: students.length,
        assignedEnrollments: enrollments.length,
        alreadyEnrolledEnrollments: courses.fold(
          0,
          (sum, c) => sum + c.alreadyEnrolledStudents,
        ),
        unassignedEnrollments: unassigned.length,
        unassignedStudents: {for (final u in unassigned) u.studentId}.length,
        courses: courses,
        unassigned: unassigned,
        skippedSections: plan.skipped,
      ),
    );
  }

  static final SectionProblem _creditProblem = (
    code: 'CREDIT_LIMIT',
    message: 'Vượt giới hạn ${kMaxCreditsPerTerm.toInt()} tín chỉ học kỳ.',
  );
  static const SectionProblem _ownScheduleProblem = (
    code: 'SCHEDULE_CONFLICT',
    message: 'Trùng lịch với các lớp đang học.',
  );

  static SectionProblem? _prerequisiteProblem(
    TermDemand demand,
    int versionId,
    int courseId,
    Set<int> passed,
    Set<int> current,
  ) {
    if (missingPrerequisites(
      demand.prerequisites.of(versionId, courseId),
      passed: passed,
      current: current,
    ).isNotEmpty) {
      return (
        code: 'PREREQUISITE_NOT_MET',
        message: 'Chưa đáp ứng điều kiện tiên quyết.',
      );
    }
    final thesis = demand.thesis.problem(courseId, versionId, passed);
    return thesis == null
        ? null
        : (code: 'PREREQUISITE_NOT_MET', message: thesis);
  }

  static Future<Map<int, String?>> _studentNames(
    Session session,
    Set<int> accountIds,
    Transaction? transaction,
  ) async => {
    if (accountIds.isNotEmpty)
      for (final a in await UserAccount.db.find(
        session,
        where: (t) => t.id.inSet(accountIds),
        transaction: transaction,
      ))
        a.id!: a.name,
  };
}

/// R6: phan lop tu dong phai xong truoc khi dot dang ky 1 mo (gio cua nam 3+).
void requireAutoAssignmentOpen(AcademicTerm term) {
  final start = term.round1SeniorStartAt;
  if (start != null && !DateTime.now().toUtc().isBefore(start)) {
    failWith(
      'AUTO_ASSIGNMENT_CLOSED',
      'Chỉ được phân lớp tự động trước khi đợt đăng ký 1 mở.',
    );
  }
}

class _SectionPool {
  _SectionPool(this._byCourse, this.byId, this.skipped);

  final Map<int, List<PoolSection>> _byCourse;

  /// Moi lop chua huy cua mon ke hoach, ke ca lop khong nhan phan lop.
  final Map<int, PoolSection> byId;
  final List<AutoAssignmentSkippedSection> skipped;

  List<PoolSection> of(int courseId) => _byCourse[courseId] ?? const [];

  static Future<_SectionPool> load(
    Session session,
    SectionOpenRules rules,
    Set<int> courseIds,
    Set<int>? onlySectionIds,
    Transaction? transaction,
  ) async {
    final indexById = streamIndexes(rules.book, courseIds);
    final usable = <BookedSection>[];
    final skipped = <AutoAssignmentSkippedSection>[];
    for (final s in rules.book.ofTerm) {
      final row = s.section;
      if (!courseIds.contains(row.courseId)) continue;
      if (!TermAutoAssignmentService._sectionStatuses.contains(row.status) ||
          (onlySectionIds != null && !onlySectionIds.contains(s.id))) {
        continue;
      }
      final problem = rules.assignProblem(row, s.slots);
      if (problem == null) {
        usable.add(s);
      } else {
        skipped.add(
          AutoAssignmentSkippedSection(
            sectionId: s.id,
            sectionCode: row.sectionCode,
            reason: problem.message,
          ),
        );
      }
    }
    final enrolled = await countEnrolledBySection(session, {
      for (final s in usable) s.id,
    }, transaction: transaction);
    final byId = {
      for (final s in rules.book.ofTerm)
        if (indexById[s.id] case final index?)
          s.id: PoolSection(s, index, enrolled[s.id] ?? 0),
    };
    final byCourse = <int, List<PoolSection>>{};
    for (final s in usable) {
      byCourse.putIfAbsent(s.section.courseId, () => []).add(byId[s.id]!);
    }
    return _SectionPool(byCourse, byId, skipped);
  }
}

/// Tinh trang mot sinh vien trong lan chay, gom ca lop vua xep.
class _StudentState {
  _StudentState(
    this.passed,
    this.current,
    this.credits,
    this.busy,
    this.sectionIds,
  );

  final Set<int> passed;

  /// Mon da co lop trong hoc ky, ke ca vua xep.
  final Set<int> current;
  final int credits;
  final List<BusyTime> busy;

  /// Lop dang hoc trong hoc ky truoc lan chay nay.
  final Set<int> sectionIds;

  void add(PoolSection s) {
    current.add(s.row.courseId);
    busy.add((range: s.booked.range, slots: s.booked.slots));
  }
}

/// Lich su hoc va lop dang hoc cua moi sinh vien, tai mot lan.
class _StudentHistory {
  _StudentHistory(this._demand, this._booked, this._credits, this._termId);

  final TermDemand _demand;
  final Map<int, BookedSection> _booked;
  final Map<int, int> _credits;
  final int _termId;

  static Future<_StudentHistory> load(
    Session session,
    TermDemand demand,
    SectionOpenRules rules,
    Transaction? transaction,
  ) async {
    final termId = rules.book.term.id!;
    final courseIds = {
      for (final s in demand.sectionsById.values)
        if (s.termId == termId) s.courseId,
    };
    return _StudentHistory(
      demand,
      {for (final s in rules.book.sections) s.id: s},
      {
        if (courseIds.isNotEmpty)
          for (final c in await Course.db.find(
            session,
            where: (t) => t.id.inSet(courseIds),
            transaction: transaction,
          ))
            c.id!: c.credits,
      },
      termId,
    );
  }

  _StudentState of(int studentId) {
    final enrollments = _demand.enrollmentsByStudent[studentId] ?? const [];
    var credits = 0;
    final busy = <BusyTime>[];
    final sectionIds = <int>{};
    for (final e in enrollments) {
      // Lop da huy khong nam trong lich.
      final booked = _booked[e.sectionId];
      if (e.status != 'ENROLLED' || booked == null) continue;
      busy.add((range: booked.range, slots: booked.slots));
      if (booked.section.termId != _termId) continue;
      credits += _credits[booked.section.courseId] ?? 0;
      sectionIds.add(booked.id);
    }
    return _StudentState(
      passedCourseIds(enrollments, _demand.sectionsById),
      currentCourseIds(enrollments, _demand.sectionsById, _termId),
      credits,
      busy,
      sectionIds,
    );
  }
}
