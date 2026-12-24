import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'app_errors.dart';
import 'cohort_demand_service.dart';
import 'course_facts_service.dart';
import 'term_planning_rules.dart';

/// Goi y mon mo trong hoc ky theo ke hoach dao tao cua cac khoa. Chi doc.
class TermOfferingService {
  TermOfferingService._();

  static Future<TermOfferingSuggestionDto> suggest(
    Session session,
    int termId,
  ) async {
    final term = await requireTerm(session, termId);
    final demand = await CohortDemandService.load(session, term);
    final offered = {
      for (final link in await AcademicTermCourse.db.find(
        session,
        where: (t) => t.termId.equals(termId),
      ))
        link.courseId,
    };
    final facts = await CourseFactsService.load(session, {
      ...demand.courseIds,
      ...offered,
    });
    // So lop chua huy cua tung mon theo dot.
    final existing = <(int, int), int>{};
    for (final s in await CourseSection.db.find(
      session,
      where: (t) => t.termId.equals(termId) & t.status.notEquals('CANCELLED'),
    )) {
      final key = (s.courseId, s.teachingPhase);
      existing[key] = (existing[key] ?? 0) + 1;
    }

    final items = [
      for (final MapEntry(key: courseId, value: fact) in facts.entries)
        _item(
          fact,
          demand,
          alreadyOffered: offered.contains(courseId),
          phase1Sections: existing[(courseId, 1)] ?? 0,
          phase2Sections: existing[(courseId, 2)] ?? 0,
        ),
    ];
    items.sort(_byProgramSemesterCode);
    return TermOfferingSuggestionDto(
      termId: termId,
      items: items,
      unresolvedCohorts: [for (final c in demand.unresolved) c.toDto()],
    );
  }

  static TermOfferingItemDto _item(
    CourseFacts fact,
    TermDemand demand, {
    required bool alreadyOffered,
    required int phase1Sections,
    required int phase2Sections,
  }) {
    final courseId = fact.course.id!;
    final cohorts = [
      for (final c in demand.cohortsOf(courseId)) c.toDto(courseId: courseId),
    ];
    final byPhase = demand.studentsByPhase(courseId);
    final resolved = resolvePhase(demand.plannedByPhase(courseId));
    return TermOfferingItemDto(
      courseId: courseId,
      code: fact.course.code,
      name: fact.course.name,
      credits: fact.course.credits,
      teachingPhase: resolved.phase,
      phaseConflict: resolved.conflict,
      phaseOptions: [
        for (final phase in const [1, 2, null])
          if (byPhase[phase] case final students?)
            TermOfferingPhaseDto(
              teachingPhase: phase,
              expectedStudents: students,
              cohorts: [
                for (final c in cohorts)
                  if (c.teachingPhase == phase) c,
              ],
            ),
      ],
      expectedStudents: byPhase.values.fold(0, (a, b) => a + b),
      cohorts: cohorts,
      alreadyOffered: alreadyOffered,
      existingSectionCount: phase1Sections + phase2Sections,
      existingSectionCountPhase1: phase1Sections,
      existingSectionCountPhase2: phase2Sections,
      suggestedSessionPeriods: fact.suggestedSessionPeriods,
      canOpenOnline: fact.canOpenOnline,
    );
  }

  /// Theo nganh va hoc ky ke hoach cua khoa dau tien, roi ma mon; mon khong
  /// khoa nao hoc xep cuoi.
  static int _byProgramSemesterCode(
    TermOfferingItemDto a,
    TermOfferingItemDto b,
  ) {
    if (a.cohorts.isEmpty != b.cohorts.isEmpty) {
      return a.cohorts.isEmpty ? 1 : -1;
    }
    if (a.cohorts.isNotEmpty) {
      final (first, second) = (a.cohorts.first, b.cohorts.first);
      final program = first.programCode.compareTo(second.programCode);
      if (program != 0) return program;
      final semester = first.plannedSemester!.compareTo(
        second.plannedSemester!,
      );
      if (semester != 0) return semester;
    }
    return a.code.compareTo(b.code);
  }
}
