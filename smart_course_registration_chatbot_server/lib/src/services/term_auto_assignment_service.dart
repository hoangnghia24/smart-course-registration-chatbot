import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'app_errors.dart';
import 'cohort_demand_service.dart';
import 'db_utils.dart';
import 'enrollment_rules.dart';
import 'previous_term_grades.dart';
import 'schedule_book.dart';
import 'section_open_rules.dart';
import 'teaching_schedule_rules.dart';

/// Phan lop tu dong cho ca hoc ky: moi sinh vien dung tien do vao moi mon bat
/// buoc thuoc hoc ky ke hoach cua khoa. Tu chon, hoc lai, hoc bu, hoc vuot va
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
    final prerequisites = await _prerequisites(
      session,
      demand.courseIds,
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

    for (final cohort in demand.cohorts) {
      for (final student in cohort.students) {
        final items = [...cohort.itemsByStudent[student.id]!]
          ..sort(byTightness);
        if (items.isEmpty) continue;
        students[student.id!] = student;
        final state = history.of(student.id!, plan);
        for (final item in items) {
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
          final (:section, :reason) = _choose(
            state,
            plan,
            item,
            course,
            prerequisites[item.courseId] ?? const [],
            cohort.version.id!,
          );
          if (section == null) {
            row.unassignedStudents++;
            unassigned.add(
              TermAutoAssignmentUnassigned(
                studentId: student.id!,
                studentCode: student.studentCode,
                courseId: item.courseId,
                courseCode: course.code,
                reasonCode: reason!.code,
                reason: reason.message,
              ),
            );
            continue;
          }
          row.assignedStudents++;
          section.assigned++;
          state.add(section, course.credits);
          enrollments.add(
            newEnrollment(
              studentId: student.id!,
              sectionId: section.row.id!,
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

  static ({_PoolSection? section, SectionProblem? reason}) _choose(
    _StudentState state,
    _SectionPool plan,
    CurriculumItem item,
    Course course,
    List<Prerequisite> prerequisites,
    int versionId,
  ) {
    ({_PoolSection? section, SectionProblem? reason}) fail(
      String code,
      String message,
    ) => (section: null, reason: (code: code, message: message));

    final missing = prerequisites.any(
      (p) =>
          (p.curriculumVersionId == null ||
              p.curriculumVersionId == versionId) &&
          !state.passed.contains(p.prerequisiteCourseId),
    );
    if (missing) {
      return fail(
        'PREREQUISITE_NOT_MET',
        'Chưa đáp ứng điều kiện tiên quyết.',
      );
    }
    if (state.credits + course.credits > kMaxCreditsPerTerm) {
      return fail(
        'CREDIT_LIMIT',
        'Vượt giới hạn ${kMaxCreditsPerTerm.toInt()} tín chỉ học kỳ.',
      );
    }
    final sections = plan.of(item.courseId);
    if (sections.isEmpty) {
      return fail('NO_SECTION', 'Môn chưa có lớp đủ điều kiện phân lớp.');
    }
    final available = [
      for (final s in sections)
        if (s.freeSeats > 0) s,
    ];
    if (available.isEmpty) {
      return fail('NO_AUTO_SEAT', 'Không còn chỗ phân lớp tự động.');
    }
    // Dung dot ghi trong CTDT, roi cung luong voi cac lop da xep, roi lop it
    // nguoi nhat.
    int preference(_PoolSection s) =>
        (item.teachingPhase == null || s.row.teachingPhase == item.teachingPhase
            ? 0
            : 2) +
        (state.streams.isEmpty || state.streams.contains(s.index) ? 0 : 1);
    available.sort((a, b) {
      final byPreference = preference(a).compareTo(preference(b));
      if (byPreference != 0) return byPreference;
      final byCount = a.count.compareTo(b.count);
      return byCount != 0
          ? byCount
          : a.row.sectionCode.compareTo(b.row.sectionCode);
    });
    for (final s in available) {
      if (!state.conflictsWith(s)) return (section: s, reason: null);
    }
    return fail('SCHEDULE_CONFLICT', 'Trùng lịch với các lớp đang học.');
  }

  static Future<Map<int, List<Prerequisite>>> _prerequisites(
    Session session,
    Set<int> courseIds,
    Transaction? transaction,
  ) async {
    final result = <int, List<Prerequisite>>{};
    if (courseIds.isEmpty) return result;
    for (final p in await Prerequisite.db.find(
      session,
      where: (t) =>
          t.courseId.inSet(courseIds) & t.relationType.equals('PREREQUISITE'),
      transaction: transaction,
    )) {
      result.putIfAbsent(p.courseId, () => []).add(p);
    }
    return result;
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

/// Mot lop nhan phan lop tu dong, kem so nguoi da co va vua xep.
class _PoolSection {
  _PoolSection(this.booked, this.index, this.enrolled);

  final BookedSection booked;

  /// Thu tu lop trong mon va dot (tu 1): lop cung so thuoc cung luong.
  final int index;
  final int enrolled;
  int assigned = 0;

  CourseSection get row => booked.section;
  int get count => enrolled + assigned;
  int get _autoCapacity => row.capacity - row.reservedSeats;
  int get freeSeats => _autoCapacity - count;

  AutoAssignmentSectionResult toDto() => AutoAssignmentSectionResult(
    sectionId: row.id!,
    sectionCode: row.sectionCode,
    assignedCount: assigned,
    currentEnrollment: enrolled,
    autoAssignmentCapacity: _autoCapacity,
    remainingAutoCapacity: max(0, freeSeats),
    availableSeats: max(0, row.capacity - count),
  );
}

class _SectionPool {
  _SectionPool(this._byCourse, this._indexById, this.skipped);

  final Map<int, List<_PoolSection>> _byCourse;
  final Map<int, int> _indexById;
  final List<AutoAssignmentSkippedSection> skipped;

  List<_PoolSection> of(int courseId) => _byCourse[courseId] ?? const [];

  /// Luong cua lop trong hoc ky; null neu mon chi co mot lop (khong phan biet
  /// duoc luong) hoac lop khong thuoc mon ke hoach.
  int? streamOf(CourseSection section) =>
      of(section.courseId).length > 1 ? _indexById[section.id] : null;

  static Future<_SectionPool> load(
    Session session,
    SectionOpenRules rules,
    Set<int> courseIds,
    Set<int>? onlySectionIds,
    Transaction? transaction,
  ) async {
    final indexById = <int, int>{};
    final counters = <(int, int), int>{};
    final usable = <BookedSection>[];
    final skipped = <AutoAssignmentSkippedSection>[];
    for (final s in rules.book.ofTerm) {
      final row = s.section;
      if (!courseIds.contains(row.courseId)) continue;
      final key = (row.courseId, row.teachingPhase);
      indexById[s.id] = counters[key] = (counters[key] ?? 0) + 1;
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
    final byCourse = <int, List<_PoolSection>>{};
    for (final s in usable) {
      byCourse
          .putIfAbsent(s.section.courseId, () => [])
          .add(_PoolSection(s, indexById[s.id]!, enrolled[s.id] ?? 0));
    }
    return _SectionPool(byCourse, indexById, skipped);
  }
}

typedef _Busy = ({TeachingPhaseRange range, List<RoomSlot> slots});

/// Tinh trang mot sinh vien trong lan chay, gom ca lop vua xep.
class _StudentState {
  _StudentState(this.passed, this.credits, this.busy, this.streams);

  final Set<int> passed;
  num credits;
  final List<_Busy> busy;
  final Set<int> streams;
  late final _SectionPool _pool;

  void add(_PoolSection s, int courseCredits) {
    credits += courseCredits;
    busy.add((range: s.booked.range, slots: s.booked.slots));
    if (_pool.streamOf(s.row) case final stream?) streams.add(stream);
  }

  bool conflictsWith(_PoolSection s) => busy.any(
    (b) =>
        teachingPhasesOverlap(b.range, s.booked.range) &&
        b.slots.any(
          (x) => s.booked.slots.any((y) => weeklySlotsOverlap(x.slot, y.slot)),
        ),
  );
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

  _StudentState of(int studentId, _SectionPool pool) {
    final enrollments = _demand.enrollmentsByStudent[studentId] ?? const [];
    var credits = 0;
    final busy = <_Busy>[];
    final streams = <int>{};
    for (final e in enrollments) {
      // Lop da huy khong nam trong lich.
      final booked = _booked[e.sectionId];
      if (e.status != 'ENROLLED' || booked == null) continue;
      busy.add((range: booked.range, slots: booked.slots));
      if (booked.section.termId != _termId) continue;
      credits += _credits[booked.section.courseId] ?? 0;
      if (pool.streamOf(booked.section) case final stream?) streams.add(stream);
    }
    return _StudentState(
      passedCourseIds(enrollments, _demand.sectionsById),
      credits,
      busy,
      streams,
    ).._pool = pool;
  }
}
