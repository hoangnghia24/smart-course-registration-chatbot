import 'package:serverpod/serverpod.dart';

import 'course_facts_service.dart';
import 'schedule_book.dart';
import 'term_planning_rules.dart';

/// Giang vien dang day va tai khoan dang hoat dong.
typedef LecturerProfile = ({
  int id,
  String code,
  String fullName,
  int? departmentId,
  String? departmentCode,
  String? departmentName,
});

/// Khoi luong o mot dot: [estimated] la phan cua [periods] uoc luong cho lop
/// chua co lich.
class PhaseLoad {
  int periods = 0;
  int estimated = 0;
  int sections = 0;

  void add(int weeklyPeriods, {required bool isEstimate}) {
    periods += weeklyPeriods;
    if (isEstimate) estimated += weeklyPeriods;
    sections++;
  }
}

/// Khoi luong giang day theo (giang vien, dot). Hai dot tinh rieng vi khong
/// dien ra cung luc.
class LecturerLoads {
  final _loads = <(int, int), PhaseLoad>{};

  PhaseLoad of(int lecturerId, int phase) =>
      _loads.putIfAbsent((lecturerId, phase), PhaseLoad.new);

  /// Khoi luong cua cac lop da co trong hoc ky cua [book].
  static Future<LecturerLoads> load(
    Session session,
    ScheduleBook book, {
    Transaction? transaction,
  }) async {
    final unscheduled = {
      for (final s in book.ofTerm)
        if (s.slots.isEmpty) s.section.courseId,
    };
    final facts = await CourseFactsService.load(
      session,
      unscheduled,
      transaction: transaction,
    );
    final loads = LecturerLoads();
    for (final s in book.ofTerm) {
      final isEstimate = s.slots.isEmpty;
      loads
          .of(s.section.lecturerId, s.section.teachingPhase)
          .add(
            isEstimate
                ? facts[s.section.courseId]!.estimatedWeeklyPeriods(s.range)
                : weeklyPeriodsOf(s.slots.map((x) => x.slot)),
            isEstimate: isEstimate,
          );
    }
    return loads;
  }

  /// R15: it tiet/tuan nhat o dot cua lop truoc, roi ma giang vien.
  /// Khong uu tien nguoi da tung day mon.
  List<LecturerProfile> rank(Iterable<LecturerProfile> lecturers, int phase) =>
      lecturers.toList()..sort((a, b) {
        final byLoad = of(a.id, phase).periods.compareTo(
          of(b.id, phase).periods,
        );
        return byLoad != 0 ? byLoad : a.code.compareTo(b.code);
      });
}

/// Moi giang vien dang day co tai khoan giang vien hoat dong, theo ma.
Future<List<LecturerProfile>> loadActiveLecturers(
  Session session, {
  Transaction? transaction,
}) async {
  final rows = await session.db.unsafeQuery(
    '''
    SELECT l.id, l."lecturerCode", COALESCE(u.name, u."schoolEmail"),
           d.id, d.code, d.name
    FROM app_lecturer l
    JOIN app_user_account u ON u.id = l."userAccountId"
    LEFT JOIN app_department d ON d.id = l."departmentId"
    WHERE l."teachingStatus" = 'active' AND u.status = 'active'
      AND u.role = 'lecturer'
    ''',
    transaction: transaction,
  );
  return [
    for (final row in rows)
      (
        id: row[0] as int,
        code: row[1] as String,
        fullName: row[2] as String,
        departmentId: row[3] as int?,
        departmentCode: row[4] as String?,
        departmentName: row[5] as String?,
      ),
  ]..sort((a, b) => a.code.compareTo(b.code));
}
