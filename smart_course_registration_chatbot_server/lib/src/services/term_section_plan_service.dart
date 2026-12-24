import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'app_errors.dart';
import 'cohort_demand_service.dart';
import 'course_facts_service.dart';
import 'course_section_service.dart';
import 'db_utils.dart';
import 'lecturer_load_service.dart';
import 'previous_term_grades.dart';
import 'schedule_book.dart';
import 'section_open_rules.dart';
import 'teaching_schedule_rules.dart';
import 'term_planning_rules.dart';
import 'term_section_scheduler.dart';

/// Tao lop cho ca hoc ky: xem truoc (xep lich, phong, giang vien), kiem tra
/// ban nhap da sua, goi y doi giang vien va ghi vao DB.
///
/// Ban nhap nam o client. [create] khong chay lai thuat toan: no kiem tra bang
/// du lieu hien tai roi ghi dung nhung gi Admin da thay.
class TermSectionPlanService {
  TermSectionPlanService._();

  static const maxSections = 500;

  // ---------------------------------------------------------------- preview

  static Future<TermSectionPlanResult> preview(
    Session session,
    TermSectionPlanInput input,
  ) async {
    _validatePlan(input);
    final items = [
      for (final i in input.items)
        if (i.sectionCount > 0) i,
    ];
    final ctx = await _PlanContext.load(session, input.termId, {
      for (final i in items) i.courseId,
    });
    final demand = await CohortDemandService.load(session, ctx.term);
    for (final item in items) {
      _validateItem(ctx, demand, item);
    }
    if (input.autoSchedule &&
        ctx.rules.rooms.isEmpty &&
        items.any((i) => i.sectionCount > i.onlineSectionCount)) {
      failWith(
        'NO_ACTIVE_ROOM',
        'Chưa có phòng học nào để xếp lịch cho lớp trực tiếp.',
      );
    }

    final streams = _StreamMap(ctx, demand, items);
    final usedCodes = {...ctx.usedCodes};
    final counters = <(int, int), int>{};
    final drafts = <(PlannedSectionDto, SectionToSchedule)>[];
    for (final item in items) {
      final facts = ctx.facts(item.courseId);
      final range = ctx.range(item.teachingPhase);
      final eligible = ctx.eligible(facts);
      final codes = nextSectionCodes(
        usedCodes,
        prefix: facts.course.code.trim().toUpperCase(),
        count: item.sectionCount,
      );
      for (var i = 0; i < item.sectionCount; i++) {
        final key = (item.courseId, item.teachingPhase);
        final number = counters[key] = (counters[key] ?? 0) + 1;
        final planKey = '${item.courseId}-${item.teachingPhase}-$number';
        final isOnline = i >= item.sectionCount - item.onlineSectionCount;
        final fixed = item.lecturerIds.isEmpty
            ? null
            : item.lecturerIds[i % item.lecturerIds.length];
        drafts.add((
          PlannedSectionDto(
            planKey: planKey,
            sectionCode: codes[i],
            courseId: item.courseId,
            courseCode: facts.course.code,
            courseName: facts.course.name,
            teachingPhase: item.teachingPhase,
            sessionPeriods: item.sessionPeriods,
            capacity: item.capacity,
            reservedSeats: item.reservedSeats,
            minimumEnrollment: item.minimumEnrollment,
            deliveryMode: isOnline ? kDeliveryOnline : kDeliveryOnsite,
            lecturerSource: fixed == null ? 'AUTO' : 'MANUAL',
            weeklyPeriods: 0,
            timetable: [],
          ),
          SectionToSchedule(
            planKey: planKey,
            courseCode: facts.course.code,
            phase: item.teachingPhase,
            index: number,
            sessionPeriods: item.sessionPeriods,
            sessions: facts.sessionsPerWeek(range, item.sessionPeriods),
            capacity: item.capacity,
            isOnline: isOnline,
            streams: streams.ofNew(item.courseId, item.teachingPhase, number),
            sharedStreams: streams.ofNew(
              item.courseId,
              item.teachingPhase,
              number,
              shared: true,
            ),
            candidates: fixed == null ? eligible : [ctx.lecturers[fixed]!],
            fixedLecturerId: fixed,
          ),
        ));
      }
    }

    final scheduler = TermSectionScheduler(
      rooms: ctx.rules.rooms.values.toList(),
      loads: await ctx.existingLoads(session),
    );
    final toSchedule = [for (final (_, s) in drafts) s];
    if (input.autoSchedule) {
      _occupyExisting(scheduler, ctx, streams);
      scheduler.scheduleAll(toSchedule);
    } else {
      scheduler.assignLecturersOnly(toSchedule);
    }
    return _evaluate(session, ctx, [
      for (final (dto, s) in drafts)
        dto.copyWith(
          lecturerId: s.lecturerId,
          scheduleReasonCode: s.reasonCode,
          timetable: [
            for (final (:slot, :room) in s.slots)
              TimetableSlotDto(
                dayOfWeek: slot.day,
                startPeriod: slot.start,
                endPeriod: slot.end,
                room: room,
              ),
          ],
        ),
    ]);
  }

  static void _validatePlan(TermSectionPlanInput input) {
    final keys = <(int, int)>{};
    var total = 0;
    for (final i in input.items) {
      if (i.teachingPhase != 1 && i.teachingPhase != 2) {
        failWith(
          'INVALID_TEACHING_PHASE',
          'Đợt giảng dạy chỉ nhận 1 hoặc 2.',
        );
      }
      if (!keys.add((i.courseId, i.teachingPhase)) ||
          i.sectionCount < 0 ||
          i.onlineSectionCount < 0 ||
          i.onlineSectionCount > i.sectionCount ||
          (i.sessionPeriods != 3 && i.sessionPeriods != 5)) {
        failWith('INVALID_TERM_PLAN', 'Kế hoạch tạo lớp không hợp lệ.');
      }
      _requireValidCapacity(i.capacity, i.reservedSeats, i.minimumEnrollment);
      total += i.sectionCount;
    }
    if (total == 0) _failEmpty();
    if (total > maxSections) _failTooMany();
  }

  static void _requireValidCapacity(int capacity, int reserved, int minimum) {
    if (capacity <= 0 ||
        reserved < 0 ||
        reserved > capacity ||
        minimum < 0 ||
        minimum > capacity) {
      failWith(
        'INVALID_CAPACITY',
        'Cấu hình sĩ số hoặc chỗ dự phòng không hợp lệ.',
      );
    }
  }

  static Never _failEmpty() =>
      failWith('TERM_PLAN_EMPTY', 'Không có lớp nào để tạo.');

  static Never _failTooMany() => failWith(
    'INVALID_BATCH_COUNT',
    'Mỗi lần chỉ tạo tối đa $maxSections lớp.',
  );

  static void _validateItem(
    _PlanContext ctx,
    TermDemand demand,
    TermSectionPlanItem item,
  ) {
    final facts = ctx.facts(item.courseId);
    final code = facts.course.code;
    throwIfProblem(ctx.offeringProblem(facts.course));
    if (item.onlineSectionCount > 0) {
      throwIfProblem(ctx.rules.onlineProblem(item.courseId));
    }
    if (!item.phaseConfirmed &&
        resolvePhase(demand.plannedByPhase(item.courseId)).conflict) {
      failWith(
        'PHASE_CONFLICT_UNRESOLVED',
        'Các CTĐT ghi đợt giảng dạy khác nhau cho môn $code; '
            'hãy chọn gộp một đợt hoặc tách hai đợt.',
      );
    }
    for (final id in item.lecturerIds) {
      throwIfProblem(ctx.lecturerProblem(id, facts));
    }
    ctx.range(item.teachingPhase);
  }

  /// Gio da ban boi cac lop dang co trong DB.
  static void _occupyExisting(
    TermSectionScheduler scheduler,
    _PlanContext ctx,
    _StreamMap streams,
  ) {
    for (final phase in const [1, 2]) {
      final range = ScheduleBook.phaseRange(ctx.term, phase);
      if (range == null) continue;
      for (final s in ctx.rules.book.sections) {
        if (!teachingPhasesOverlap(range, s.range)) continue;
        scheduler.occupyLecturer(s.section.lecturerId, phase, [
          for (final x in s.slots) x.slot,
        ]);
        if (s.section.termId != ctx.term.id ||
            s.section.teachingPhase != phase) {
          continue;
        }
        for (final (:slot, :room) in s.slots) {
          if (room.isNotEmpty) scheduler.occupyRoom(room, phase, slot);
        }
        for (final stream in streams.ofExisting(s.id)) {
          scheduler.occupyStream(stream, phase, [
            for (final x in s.slots) x.slot,
          ]);
        }
      }
    }
  }

  // --------------------------------------------------------------- validate

  static Future<TermSectionPlanResult> validate(
    Session session,
    TermSectionDraftInput draft,
  ) async {
    _validateDraft(draft);
    final ctx = await _PlanContext.load(session, draft.termId, {
      for (final s in draft.sections) s.courseId,
    });
    return _evaluate(session, ctx, draft.sections);
  }

  /// Ban nhap sai cau truc (khong phai do du lieu thay doi) thi nem loi.
  static void _validateDraft(TermSectionDraftInput draft) {
    if (draft.sections.isEmpty) _failEmpty();
    if (draft.sections.length > maxSections) _failTooMany();
    final keys = <String>{};
    for (final s in draft.sections) {
      if (!keys.add(s.planKey) ||
          (s.teachingPhase != 1 && s.teachingPhase != 2) ||
          (s.sessionPeriods != 3 && s.sessionPeriods != 5)) {
        failWith('INVALID_TERM_PLAN', 'Bản nháp tạo lớp không hợp lệ.');
      }
      requireDeliveryMode(s.deliveryMode);
      _requireValidCapacity(s.capacity, s.reservedSeats, s.minimumEnrollment);
      final slots = s.timetable.map(timetableSlotDto).toList();
      for (var i = 0; i < slots.length; i++) {
        final slot = slots[i];
        if (!isValidWeeklySlot(slot) ||
            slots.take(i).any((x) => weeklySlotsOverlap(x, slot))) {
          failWith('INVALID_TIMETABLE', kInvalidTimetableMessage);
        }
      }
    }
  }

  /// Kiem tra ban nhap bang du lieu hien tai. Ten, ma, so tiet do server tra
  /// lai theo id; khong dung cac truong hien thi client gui.
  static Future<TermSectionPlanResult> _evaluate(
    Session session,
    _PlanContext ctx,
    List<PlannedSectionDto> sections,
  ) async {
    final rows = [for (final s in sections) _DraftRow(ctx, s)];
    final existing = await ctx.existingLoads(session);
    // Van tao duoc lop, nhung so sinh vien du kien chua tinh nguoi dang hoc
    // mon tien quyet nen co the thieu.
    final gradesProblem = await previousTermGradesProblem(
      session,
      ctx.term,
      transaction: ctx.transaction,
    );
    return TermSectionPlanResult(
      committed: false,
      sections: [for (final r in rows) r.toDto()],
      createdSectionIds: [],
      skippedPlanKeys: [
        for (final r in rows)
          if (!r.willCreate) r.planKey,
      ],
      incompleteSections: [for (final r in rows) ?_incomplete(ctx, rows, r)],
      lecturerWorkloads: _workloads(ctx, rows, existing),
      issues: [
        if (gradesProblem != null)
          TermPlanIssueDto(
            severity: 'WARNING',
            code: gradesProblem.code,
            message:
                '${gradesProblem.message} Vẫn tạo được lớp, nhưng số lớp gợi ý '
                'có thể ít hơn thực tế vì chưa tính sinh viên đang học môn '
                'tiên quyết.',
          ),
        ..._issues(ctx, rows),
      ],
    );
  }

  static List<TermPlanIssueDto> _issues(
    _PlanContext ctx,
    List<_DraftRow> rows,
  ) {
    final issues = <TermPlanIssueDto>[];
    void add(
      _DraftRow row,
      SectionProblem? problem, {
      bool blocking = true,
      int? lecturerId,
    }) {
      if (problem == null) return;
      issues.add(
        TermPlanIssueDto(
          severity: blocking ? 'BLOCKING' : 'WARNING',
          code: problem.code,
          message: '${row.sectionCode}: ${problem.message}',
          planKey: row.planKey,
          courseId: row.courseId,
          lecturerId: lecturerId,
        ),
      );
    }

    final codes = {...ctx.usedCodes};
    for (final row in rows) {
      if (row.isOnline) add(row, ctx.rules.onlineProblem(row.courseId));
      if (!row.willCreate) {
        add(row, (
          code: 'SECTION_SKIPPED',
          message: 'lớp sẽ không được tạo vì chưa có giảng viên.',
        ), blocking: false);
        continue;
      }
      add(row, ctx.offeringProblem(row.facts.course));
      if (!_validCode(row)) {
        add(row, (
          code: 'INVALID_SECTION_CODE',
          message: 'mã lớp phải có dạng ${row.facts.course.code}-NN.',
        ));
      } else if (!codes.add(row.sectionCode)) {
        add(row, (
          code: 'SECTION_CODE_EXISTS',
          message: 'mã lớp đã tồn tại trong học kỳ.',
        ));
      }
      final lecturerId = row.lecturerId!;
      add(
        row,
        ctx.lecturerProblem(lecturerId, row.facts),
        lecturerId: lecturerId,
      );
      if (!row.keepsSchedule) {
        add(row, (
          code: 'SCHEDULE_MISSING',
          message: 'lớp sẽ được tạo nhưng chưa có lịch học.',
        ), blocking: false);
        continue;
      }
      final busy = _lecturerBusyAt(
        ctx,
        rows.where((r) => r.willCreate && r.keepsSchedule),
        row,
        lecturerId,
      );
      if (busy != null) {
        add(
          row,
          SectionOpenRules.lecturerConflict(busy),
          lecturerId: lecturerId,
        );
      }
      if (row.isOnline) continue;
      add(row, _roomConflict(ctx, rows, row));
      for (final s in row.slots) {
        final problem = ctx.rules.roomFitProblem(s.room, row.capacity);
        if (problem == null) continue;
        // Lop van la DRAFT nen khong chan, nhung chua mo duoc.
        add(row, problem, blocking: false);
        break;
      }
    }
    return issues;
  }

  static bool _validCode(_DraftRow row) => RegExp(
    '^${RegExp.escape(row.facts.course.code.trim().toUpperCase())}-\\d{2,}\$',
  ).hasMatch(row.sectionCode);

  static SectionProblem? _roomConflict(
    _PlanContext ctx,
    List<_DraftRow> rows,
    _DraftRow row,
  ) {
    final saved = ctx.rules.book.roomConflict(
      teachingPhase: row.phase,
      slots: row.slots,
    );
    if (saved != null) {
      return SectionOpenRules.roomConflict(
        saved.room,
        saved.section.sectionCode,
      );
    }
    for (final other in rows) {
      if (identical(other, row) ||
          other.phase != row.phase ||
          !other.willCreate ||
          !other.keepsSchedule) {
        continue;
      }
      for (final a in row.slots) {
        for (final b in other.slots) {
          if (a.room == b.room && weeklySlotsOverlap(a.slot, b.slot)) {
            return SectionOpenRules.roomConflict(a.room, other.sectionCode);
          }
        }
      }
    }
    return null;
  }

  /// Ma lop dang lam giang vien ban vao gio cua [row], xet ca lop trong DB va
  /// cac lop khac trong ban nhap; null = ranh.
  static String? _lecturerBusyAt(
    _PlanContext ctx,
    Iterable<_DraftRow> others,
    _DraftRow row,
    int lecturerId,
  ) {
    final slots = [for (final s in row.slots) s.slot];
    if (slots.isEmpty) return null;
    final saved = ctx.rules.book.lecturerConflict(
      lecturerId: lecturerId,
      range: ctx.range(row.phase),
      slots: slots,
    );
    if (saved != null) return saved.sectionCode;
    for (final other in others) {
      if (identical(other, row) ||
          other.phase != row.phase ||
          other.lecturerId != lecturerId) {
        continue;
      }
      if (other.slots.any(
        (b) => slots.any((a) => weeklySlotsOverlap(a, b.slot)),
      )) {
        return other.sectionCode;
      }
    }
    return null;
  }

  static IncompleteSectionDto? _incomplete(
    _PlanContext ctx,
    List<_DraftRow> rows,
    _DraftRow row,
  ) {
    if (row.willCreate && row.keepsSchedule) return null;
    final eligible = ctx.eligible(row.facts);
    final reasons = [
      if (row.slots.isEmpty)
        row.scheduleReason
      else if (!row.keepsSchedule)
        kNoFreeRoom,
      if (!row.willCreate)
        if (eligible.isEmpty)
          kNoEligibleLecturer
        else if (row.slots.isNotEmpty &&
            eligible.every(
              (l) => _lecturerBusyAt(ctx, rows, row, l.id) != null,
            ))
          kNoFreeLecturer
        else
          kLecturerNotSelected,
    ];
    return IncompleteSectionDto(
      planKey: row.planKey,
      sectionCode: row.sectionCode,
      courseId: row.courseId,
      missingSchedule: !row.keepsSchedule,
      missingLecturer: !row.willCreate,
      reasonCodes: reasons,
      message: [
        for (final reason in reasons)
          row.willCreate && reason == kNoFreeLecturer
              ? 'Giảng viên được chỉ định không có ca học phù hợp.'
              : _reasonMessage(reason, eligible.length),
      ].join(' '),
    );
  }

  static String _reasonMessage(String reason, int eligible) => switch (reason) {
    kNoFreeSlot => 'Không còn ca học nào không trùng với môn khác của khóa.',
    kNoFreeRoom => 'Hết phòng đủ chỗ ở ca học này.',
    kNoFreeLecturer =>
      eligible == 1
          ? 'Giảng viên được phép dạy môn này đều bận ở các ca phù hợp.'
          : 'Cả $eligible giảng viên được phép dạy môn này đều bận '
                'ở các ca phù hợp.',
    kNoEligibleLecturer =>
      'Không có giảng viên đang hoạt động thuộc bộ môn của môn này.',
    kLecturerNotSelected => 'Chưa chọn giảng viên.',
    _ => 'Chưa xếp lịch học.',
  };

  /// Giang vien cua cac bo mon co mon trong ke hoach (ke ca nguoi 0 tiet) va
  /// bat ky ai dang duoc giao lop trong ban nhap.
  static List<LecturerWorkloadDto> _workloads(
    _PlanContext ctx,
    List<_DraftRow> rows,
    LecturerLoads existing,
  ) {
    final planned = _plannedLoads(rows);
    final departments = {for (final r in rows) ...r.facts.departmentIds};
    final assigned = {for (final r in rows) ?r.lecturerId};
    LecturerPhaseLoadDto phase(int id, int phase) {
      final (before, added) = (existing.of(id, phase), planned.of(id, phase));
      return LecturerPhaseLoadDto(
        existingPeriods: before.periods,
        plannedPeriods: added.periods,
        totalPeriods: before.periods + added.periods,
        estimatedPeriods: before.estimated + added.estimated,
        sectionCount: before.sections + added.sections,
      );
    }

    final shown = [
      for (final l in ctx.lecturers.values)
        if (departments.contains(l.departmentId) || assigned.contains(l.id)) l,
    ];
    shown.sort((a, b) {
      final (x, y) = (a.departmentCode, b.departmentCode);
      if ((x == null) != (y == null)) return x == null ? 1 : -1;
      final byDepartment = (x ?? '').compareTo(y ?? '');
      return byDepartment != 0 ? byDepartment : a.code.compareTo(b.code);
    });
    return [
      for (final l in shown)
        LecturerWorkloadDto(
          lecturerId: l.id,
          lecturerCode: l.code,
          fullName: l.fullName,
          departmentCode: l.departmentCode,
          phase1: phase(l.id, 1),
          phase2: phase(l.id, 2),
        ),
    ];
  }

  static LecturerLoads _plannedLoads(Iterable<_DraftRow> rows) {
    final loads = LecturerLoads();
    for (final r in rows) {
      if (r.lecturerId case final id?) {
        loads.of(id, r.phase).add(r.weeklyPeriods, isEstimate: r.slots.isEmpty);
      }
    }
    return loads;
  }

  // ------------------------------------------------------- lecturer options

  static Future<DraftLecturerOptionsDto> lecturerOptions(
    Session session,
    TermSectionDraftInput draft,
    String planKey,
  ) async {
    _validateDraft(draft);
    final ctx = await _PlanContext.load(session, draft.termId, {
      for (final s in draft.sections) s.courseId,
    });
    final rows = [for (final s in draft.sections) _DraftRow(ctx, s)];
    final row = rows.where((r) => r.planKey == planKey).firstOrNull;
    if (row == null) {
      failWith('INVALID_TERM_PLAN', 'Không tìm thấy lớp trong bản nháp.');
    }
    final existing = await ctx.existingLoads(session);
    final planned = _plannedLoads(rows.where((r) => !identical(r, row)));
    final options = <DraftLecturerOptionDto>[];
    final busy = <BusyLecturerDto>[];
    for (final l in ctx.eligible(row.facts)) {
      final conflict = _lecturerBusyAt(ctx, rows, row, l.id);
      if (conflict != null) {
        busy.add(
          BusyLecturerDto(
            lecturerId: l.id,
            lecturerCode: l.code,
            fullName: l.fullName,
            conflictSectionCode: conflict,
          ),
        );
        continue;
      }
      final before =
          existing.of(l.id, row.phase).periods +
          planned.of(l.id, row.phase).periods;
      options.add(
        DraftLecturerOptionDto(
          lecturerId: l.id,
          lecturerCode: l.code,
          fullName: l.fullName,
          departmentCode: l.departmentCode,
          isCurrent: l.id == row.lecturerId,
          weeklyPeriodsBefore: before,
          weeklyPeriodsAfter: before + row.weeklyPeriods,
        ),
      );
    }
    options.sort((a, b) {
      final byLoad = a.weeklyPeriodsBefore.compareTo(b.weeklyPeriodsBefore);
      return byLoad != 0 ? byLoad : a.lecturerCode.compareTo(b.lecturerCode);
    });
    return DraftLecturerOptionsDto(
      planKey: planKey,
      scheduleKnown: row.slots.isNotEmpty,
      options: options,
      busyLecturers: busy,
    );
  }

  // ----------------------------------------------------------------- create

  /// Ghi cac lop co giang vien cua ban nhap trong mot transaction. Tra ve
  /// `committed = false` va khong ghi gi khi con loi chan, hoac con canh bao
  /// ma Admin chua chap nhan.
  static Future<TermSectionPlanResult> create(
    Session session,
    TermSectionDraftInput draft,
  ) {
    _validateDraft(draft);
    return session.db.transaction((tx) async {
      await lockTermRow(session, tx, draft.termId);
      final ctx = await _PlanContext.load(session, draft.termId, {
        for (final s in draft.sections) s.courseId,
      }, transaction: tx);
      final rows = [
        for (final s in draft.sections)
          if (_DraftRow(ctx, s) case final row when row.willCreate) row,
      ];
      if (rows.isEmpty) _failEmpty();
      final result = await _evaluate(session, ctx, draft.sections);
      final hasBlocking = result.issues.any((i) => i.severity == 'BLOCKING');
      if (hasBlocking || (result.issues.isNotEmpty && !draft.acceptWarnings)) {
        return result;
      }

      final now = DateTime.now().toUtc();
      final saved = await CourseSection.db.insert(session, [
        for (final r in rows)
          CourseSection(
            courseId: r.courseId,
            termId: draft.termId,
            teachingPhase: r.phase,
            lecturerId: r.lecturerId!,
            sectionCode: r.sectionCode,
            capacity: r.capacity,
            minimumEnrollment: r.dto.minimumEnrollment,
            reservedSeats: r.dto.reservedSeats,
            deliveryMode: r.isOnline ? kDeliveryOnline : kDeliveryOnsite,
            status: 'DRAFT',
            createdAt: now,
            updatedAt: now,
          ),
      ], transaction: tx);
      final idByCode = {for (final s in saved) s.sectionCode: s.id!};
      final slots = [
        for (final r in rows)
          if (r.keepsSchedule)
            for (final (:slot, :room) in r.slots)
              TimetableSlot(
                courseSectionId: idByCode[r.sectionCode]!,
                dayOfWeek: slot.day,
                startPeriod: slot.start,
                endPeriod: slot.end,
                room: room,
              ),
      ];
      if (slots.isNotEmpty) {
        await TimetableSlot.db.insert(session, slots, transaction: tx);
      }
      return result.copyWith(
        committed: true,
        createdSectionIds: [for (final r in rows) idByCode[r.sectionCode]!],
      );
    });
  }
}

/// Du lieu cua hoc ky tai mot lan, dung cho ca xem truoc, kiem tra va tao lop.
class _PlanContext {
  _PlanContext({
    required this.term,
    required this.rules,
    required this.lecturers,
    required this.offered,
    required this.usedCodes,
    this.transaction,
  });

  final AcademicTerm term;

  /// Lich, phong va thong tin cac mon trong ke hoach.
  final SectionOpenRules rules;

  /// Giang vien dang hoat dong, theo thu tu ma.
  final Map<int, LecturerProfile> lecturers;
  final Set<int> offered;
  final Set<String> usedCodes;
  final Transaction? transaction;

  static Future<_PlanContext> load(
    Session session,
    int termId,
    Set<int> courseIds, {
    Transaction? transaction,
  }) async {
    final term = await requireTerm(session, termId, transaction: transaction);
    return _PlanContext(
      term: term,
      rules: await SectionOpenRules.load(
        session,
        term,
        courseIds,
        transaction: transaction,
      ),
      lecturers: {
        for (final l in await loadActiveLecturers(
          session,
          transaction: transaction,
        ))
          l.id: l,
      },
      offered: {
        for (final link in await AcademicTermCourse.db.find(
          session,
          where: (t) => t.termId.equals(termId),
          transaction: transaction,
        ))
          link.courseId,
      },
      usedCodes: await CourseSectionService.sectionCodesInTerm(
        session,
        termId,
        transaction: transaction,
      ),
      transaction: transaction,
    );
  }

  CourseFacts facts(int courseId) =>
      rules.facts[courseId] ??
      failWith('COURSE_NOT_FOUND', 'Môn học không tồn tại.');

  TeachingPhaseRange range(int phase) => requireTeachingPhaseRange(term, phase);

  List<LecturerProfile> eligible(CourseFacts facts) => [
    for (final l in lecturers.values)
      if (facts.canTeach(l.departmentId)) l,
  ];

  /// Khoi luong cua cac lop da co trong DB (moi lan goi la mot ban moi, vi
  /// bo xep lich cong them vao do).
  Future<LecturerLoads> existingLoads(Session session) =>
      LecturerLoads.load(session, rules.book, transaction: transaction);

  SectionProblem? offeringProblem(Course course) {
    if (!course.isActive) {
      return (
        code: 'COURSE_INACTIVE',
        message: 'Môn ${course.code} đã ngừng hoạt động.',
      );
    }
    if (!offered.contains(course.id)) {
      return (
        code: 'COURSE_NOT_OFFERED_IN_TERM',
        message: 'Môn ${course.code} chưa được chọn mở trong học kỳ này.',
      );
    }
    return null;
  }

  SectionProblem? lecturerProblem(int lecturerId, CourseFacts facts) {
    final lecturer = lecturers[lecturerId];
    if (lecturer == null) {
      return (
        code: 'LECTURER_NOT_AVAILABLE',
        message: 'Giảng viên không tồn tại hoặc không hoạt động.',
      );
    }
    return facts.canTeach(lecturer.departmentId)
        ? null
        : (
            code: 'LECTURER_DEPARTMENT_MISMATCH',
            message:
                'Giảng viên ${lecturer.code} không thuộc bộ môn phụ trách '
                'môn ${facts.course.code}.',
          );
  }
}

/// Mot dong cua ban nhap da tra cuu lai theo du lieu hien tai.
class _DraftRow {
  _DraftRow(_PlanContext ctx, this.dto)
    : facts = ctx.facts(dto.courseId),
      lecturer = ctx.lecturers[dto.lecturerId],
      sectionCode = dto.sectionCode.trim().toUpperCase(),
      isOnline = requireDeliveryMode(dto.deliveryMode) == kDeliveryOnline {
    slots = [
      for (final s in dto.timetable)
        (
          slot: timetableSlotDto(s),
          room: isOnline ? '' : normalizeRoom(s.room),
        ),
    ];
    final range = ctx.range(dto.teachingPhase);
    weeklyPeriods = slots.isEmpty
        ? facts.estimatedWeeklyPeriods(
            range,
            sessionPeriods: dto.sessionPeriods,
          )
        : weeklyPeriodsOf(slots.map((s) => s.slot));
  }

  final PlannedSectionDto dto;
  final CourseFacts facts;
  final LecturerProfile? lecturer;
  final String sectionCode;
  final bool isOnline;
  late final List<RoomSlot> slots;
  late final int weeklyPeriods;

  String get planKey => dto.planKey;
  int get courseId => dto.courseId;
  int get phase => dto.teachingPhase;
  int get capacity => dto.capacity;
  int? get lecturerId => dto.lecturerId;

  /// R16: lop chua co giang vien khong duoc ghi vao DB.
  bool get willCreate => lecturerId != null;

  /// Lich duoc luu cung lop: lop truc tiep phai co phong o moi buoi.
  bool get keepsSchedule =>
      slots.isNotEmpty && (isOnline || slots.every((s) => s.room.isNotEmpty));

  /// Ly do chua co lich; gia tri la tu client duoc coi nhu chua xep lich.
  String get scheduleReason => switch (dto.scheduleReasonCode) {
    final code? when const {kNoFreeSlot, kNoFreeLecturer}.contains(code) =>
      code,
    _ => kScheduleSkipped,
  };

  PlannedSectionDto toDto() => dto.copyWith(
    sectionCode: sectionCode,
    courseCode: facts.course.code,
    courseName: facts.course.name,
    deliveryMode: isOnline ? kDeliveryOnline : kDeliveryOnsite,
    lecturerCode: lecturer?.code,
    lecturerName: lecturer?.fullName,
    lecturerSource: lecturerId == null
        ? 'NONE'
        : dto.lecturerSource == 'AUTO'
        ? 'AUTO'
        : 'MANUAL',
    weeklyPeriods: weeklyPeriods,
    scheduleReasonCode: slots.isEmpty ? scheduleReason : null,
    timetable: [
      for (final (:slot, :room) in slots)
        TimetableSlotDto(
          dayOfWeek: slot.day,
          startPeriod: slot.start,
          endPeriod: slot.end,
          room: room,
        ),
    ],
  );
}

/// Luong song song theo khoa: lop thu i cua moi mon ke hoach thuoc khoa nam
/// trong luong i. Cac lop cung luong, cung dot khong trung gio, nen sinh vien
/// di theo mot luong co mot to hop lop khong trung lich.
///
/// Mon co it lop hon so luong cua khoa thi moi lop phuc vu nhieu luong, lan luot
/// theo thu tu: mon chi co mot lop phuc vu moi luong.
class _StreamMap {
  _StreamMap(_PlanContext ctx, this._demand, List<TermSectionPlanItem> items) {
    for (final s in ctx.rules.book.ofTerm) {
      final key = (s.section.courseId, s.section.teachingPhase);
      final index = _existingCount[key] = (_existingCount[key] ?? 0) + 1;
      _existingIndex[s.id] = (key.$1, key.$2, index);
      _phases.putIfAbsent(key.$1, () => {}).add(key.$2);
    }
    _total.addAll(_existingCount);
    for (final i in items) {
      _phases.putIfAbsent(i.courseId, () => {}).add(i.teachingPhase);
      final key = (i.courseId, i.teachingPhase);
      _total[key] = (_total[key] ?? 0) + i.sectionCount;
    }
    for (final MapEntry(key: (courseId, phase), value: count)
        in _total.entries) {
      for (final cohort in _cohortsIn(courseId, phase)) {
        if (count > (_width[cohort.key] ?? 0)) _width[cohort.key] = count;
      }
    }
  }

  final TermDemand _demand;
  final _existingCount = <(int, int), int>{};
  final _existingIndex = <int, (int, int, int)>{};

  /// So lop theo (mon, dot), ke ca lop sap tao.
  final _total = <(int, int), int>{};

  /// So luong cua moi khoa: so lop nhieu nhat trong cac mon cua khoa.
  final _width = <String, int>{};

  /// Cac dot co lop cua mon (da co hoac sap tao).
  final _phases = <int, Set<int>>{};

  /// Luong cua lop moi thu [number] (tu 1), noi tiep sau cac lop da co.
  /// [shared]: cac luong khac ma lop cung phuc vu.
  Set<String> ofNew(
    int courseId,
    int phase,
    int number, {
    bool shared = false,
  }) => _streams(
    courseId,
    phase,
    (_existingCount[(courseId, phase)] ?? 0) + number,
    shared: shared,
  );

  Set<String> ofExisting(int sectionId) {
    final (courseId, phase, index) = _existingIndex[sectionId]!;
    return {
      ..._streams(courseId, phase, index),
      ..._streams(courseId, phase, index, shared: true),
    };
  }

  Set<String> _streams(
    int courseId,
    int phase,
    int index, {
    bool shared = false,
  }) {
    final count = _total[(courseId, phase)]!;
    return {
      for (final cohort in _cohortsIn(courseId, phase))
        if (shared) ...[
          for (var i = index + count; i <= _width[cohort.key]!; i += count)
            '${cohort.key}#$i',
        ] else
          '${cohort.key}#$index',
    };
  }

  /// Khoa hoc mon o dot [phase]. Mon tach hai dot: khoa chi theo cac lop o dot
  /// cua minh.
  Iterable<TermCohort> _cohortsIn(int courseId, int phase) {
    final suggested = resolvePhase(_demand.plannedByPhase(courseId)).phase;
    return _demand
        .cohortsOf(courseId)
        .where(
          (cohort) =>
              _phases[courseId]!.length == 1 ||
              (cohort.phaseByCourse[courseId] ?? suggested ?? phase) == phase,
        );
  }
}
