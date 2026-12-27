import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'teaching_schedule_rules.dart';
import 'term_planning_rules.dart' as rules;

/// Thong tin mon can cho viec mo lop: thuc hanh, so tiet, bo mon.
class CourseFacts {
  const CourseFacts({
    required this.course,
    required this.hasPractice,
    required this.totalPeriods,
    required this.departmentIds,
  });

  final Course course;

  /// Co tin chi thuc hanh trong it nhat mot CTDT da cong bo.
  final bool hasPractice;

  /// So tiet ca mon: lay tu CTDT, thieu thi tin chi x 15.
  final int totalPeriods;

  /// Rong = moi giang vien deu duoc day.
  final Set<int> departmentIds;

  int get suggestedSessionPeriods => rules.suggestedSessionPeriods(
    hasPractice: hasPractice,
    courseCode: course.code,
  );

  /// R21: khong co thuc hanh o bat ky CTDT nao va khong bi danh dau chi hoc
  /// truc tiep.
  bool get canOpenOnline => !hasPractice && course.onlineAllowed;

  bool canTeach(int? departmentId) =>
      departmentIds.isEmpty || departmentIds.contains(departmentId);

  int sessionsPerWeek(TeachingPhaseRange range, int sessionPeriods) =>
      rules.sessionsPerWeek(
        totalPeriods: totalPeriods,
        weeks: rules.teachingWeeks(range),
        sessionPeriods: sessionPeriods,
      );

  /// So tiet/tuan uoc luong cho lop chua co lich.
  int estimatedWeeklyPeriods(TeachingPhaseRange range, {int? sessionPeriods}) {
    final periods = sessionPeriods ?? suggestedSessionPeriods;
    return periods * sessionsPerWeek(range, periods);
  }
}

class CourseFactsService {
  CourseFactsService._();

  /// Mon khong ton tai thi khong co trong ket qua.
  static Future<Map<int, CourseFacts>> load(
    Session session,
    Set<int> courseIds, {
    Transaction? transaction,
  }) async {
    if (courseIds.isEmpty) return {};
    final courses = await Course.db.find(
      session,
      where: (t) => t.id.inSet(courseIds),
      transaction: transaction,
    );
    final published = {
      for (final v in await CurriculumVersion.db.find(
        session,
        where: (t) => t.status.equals('PUBLISHED'),
        transaction: transaction,
      ))
        v.id!,
    };
    final practice = <int>{};
    final periods = <int, int>{};
    for (final item in await CurriculumItem.db.find(
      session,
      where: (t) => t.courseId.inSet(courseIds),
      transaction: transaction,
    )) {
      if (!published.contains(item.curriculumVersionId)) continue;
      if ((item.practiceCredits ?? 0) > 0) practice.add(item.courseId);
      final total = (item.theoryPeriods ?? 0) + (item.practicePeriods ?? 0);
      if (total > (periods[item.courseId] ?? 0)) {
        periods[item.courseId] = total;
      }
    }
    final departments = <int, Set<int>>{};
    for (final link in await CourseDepartment.db.find(
      session,
      where: (t) => t.courseId.inSet(courseIds),
      transaction: transaction,
    )) {
      departments.putIfAbsent(link.courseId, () => {}).add(link.departmentId);
    }
    return {
      for (final course in courses)
        course.id!: CourseFacts(
          course: course,
          hasPractice: practice.contains(course.id),
          totalPeriods: periods[course.id] ?? course.credits * 15,
          departmentIds: departments[course.id] ?? const {},
        ),
    };
  }
}
