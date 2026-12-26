import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Prerequisites ("học trước"/"tiên quyết") that block registration.
///
/// Each curriculum version carries its own list (the PDFs differ between
/// K23 and K26); rows without a version apply to every version.
/// Corequisites ("song hành") are informational and never block.
///
/// A course outside the student's curriculum takes its prerequisites from the
/// curricula that do contain it (see [_outsidePrerequisites]).
Future<List<Prerequisite>> blockingPrerequisites(
  Session session, {
  required Set<int> courseIds,
  required int? curriculumVersionId,
  Transaction? transaction,
}) async {
  if (courseIds.isEmpty) return const [];
  final own = await Prerequisite.db.find(
    session,
    where: (t) {
      final scope = curriculumVersionId == null
          ? t.curriculumVersionId.equals(null)
          : (t.curriculumVersionId.equals(curriculumVersionId) |
                t.curriculumVersionId.equals(null));
      return t.courseId.inSet(courseIds) &
          t.relationType.equals('PREREQUISITE') &
          scope;
    },
    transaction: transaction,
  );
  if (curriculumVersionId == null) return own;
  final inCurriculum = {
    for (final item in await CurriculumItem.db.find(
      session,
      where: (t) =>
          t.curriculumVersionId.equals(curriculumVersionId) &
          t.courseId.inSet(courseIds),
      transaction: transaction,
    ))
      item.courseId,
  };
  final outside = courseIds.difference(inCurriculum);
  if (outside.isEmpty) return own;
  return [
    ...own,
    ...await _outsidePrerequisites(
      session,
      outside,
      curriculumVersionId,
      transaction,
    ),
  ];
}

/// Một môn học trước của một môn. [parallel]: CTĐT xếp hai môn cùng học kỳ nên
/// được học song song, tức chỉ cần đang đăng ký môn học trước trong cùng học
/// kỳ, không phải đạt trước.
typedef PrerequisiteRule = ({int courseId, bool parallel});

/// Môn học trước còn thiếu khi đã đạt [passed] và đang đăng ký [current] trong
/// học kỳ xét.
List<PrerequisiteRule> missingPrerequisites(
  Iterable<PrerequisiteRule> rules, {
  required Set<int> passed,
  required Set<int> current,
}) => [
  for (final rule in rules)
    if (!passed.contains(rule.courseId) &&
        !(rule.parallel && current.contains(rule.courseId)))
      rule,
];

/// Môn trong [planned] mà sinh viên học được trong học kỳ: đã đạt mọi môn học
/// trước; môn học trước được học song song thì chỉ cần đang đăng ký hoặc cũng
/// nằm trong [planned] và học được.
Set<int> takeableCourseIds(
  Set<int> planned, {
  required Iterable<PrerequisiteRule> Function(int courseId) rulesOf,
  required Set<int> passed,
  required Set<int> current,
}) {
  final known = <int, bool>{for (final id in current) id: true};
  bool canTake(int courseId) {
    final result = known[courseId];
    if (result != null) return result;
    known[courseId] = false; // khai báo vòng: coi như chưa học được
    return known[courseId] = rulesOf(courseId).every(
      (rule) =>
          passed.contains(rule.courseId) ||
          (rule.parallel &&
              (current.contains(rule.courseId) ||
                  (planned.contains(rule.courseId) && canTake(rule.courseId)))),
    );
  }

  return planned.where(canTake).toSet();
}

/// [items] giữ nguyên thứ tự, nhưng môn học trước được học song song đứng trước
/// môn cần nó.
List<T> parallelPrerequisitesFirst<T>(
  List<T> items, {
  required int Function(T item) courseIdOf,
  required Iterable<PrerequisiteRule> Function(T item) rulesOf,
}) {
  final byCourse = {for (final item in items) courseIdOf(item): item};
  final result = <T>[];
  final seen = <int>{};
  void visit(T item) {
    if (!seen.add(courseIdOf(item))) return;
    for (final rule in rulesOf(item)) {
      final before = rule.parallel ? byCourse[rule.courseId] : null;
      if (before != null) visit(before);
    }
    result.add(item);
  }

  items.forEach(visit);
  return result;
}

/// [blockingPrerequisites] theo môn, kèm môn nào được học song song.
Future<Map<int, List<PrerequisiteRule>>> prerequisiteRules(
  Session session, {
  required Set<int> courseIds,
  required int? curriculumVersionId,
  Transaction? transaction,
}) async {
  final rows = await blockingPrerequisites(
    session,
    courseIds: courseIds,
    curriculumVersionId: curriculumVersionId,
    transaction: transaction,
  );
  final semesters = await _Semesters.load(session, rows, {
    ?curriculumVersionId,
  }, transaction);
  final result = <int, List<PrerequisiteRule>>{};
  for (final row in rows) {
    final rules = result.putIfAbsent(row.courseId, () => []);
    final versionId = row.curriculumVersionId ?? curriculumVersionId;
    final rule = (
      courseId: row.prerequisiteCourseId,
      parallel: semesters.same(versionId, row),
    );
    final index = rules.indexWhere((r) => r.courseId == rule.courseId);
    if (index < 0) {
      rules.add(rule);
    } else if (!rule.parallel) {
      rules[index] = rule; // khai báo hai lần: theo điều kiện chặt hơn
    }
  }
  return result;
}

/// Môn học trước của các môn thuộc nhiều CTĐT, tải một lần.
class CurriculumPrerequisites {
  CurriculumPrerequisites._(this._rows, this._semesters);

  final Map<int, List<Prerequisite>> _rows;
  final _Semesters _semesters;

  static Future<CurriculumPrerequisites> load(
    Session session, {
    required Set<int> versionIds,
    required Set<int> courseIds,
    Transaction? transaction,
  }) async {
    final rows = courseIds.isEmpty
        ? <Prerequisite>[]
        : await Prerequisite.db.find(
            session,
            where: (t) =>
                t.courseId.inSet(courseIds) &
                t.relationType.equals('PREREQUISITE') &
                (t.curriculumVersionId.inSet(versionIds) |
                    t.curriculumVersionId.equals(null)),
            orderBy: (t) => t.id,
            transaction: transaction,
          );
    final byCourse = <int, List<Prerequisite>>{};
    for (final row in rows) {
      byCourse.putIfAbsent(row.courseId, () => []).add(row);
    }
    return CurriculumPrerequisites._(
      byCourse,
      await _Semesters.load(session, rows, versionIds, transaction),
    );
  }

  List<PrerequisiteRule> of(int versionId, int courseId) => [
    for (final row in _rows[courseId] ?? const <Prerequisite>[])
      if (row.curriculumVersionId == null ||
          row.curriculumVersionId == versionId)
        (
          courseId: row.prerequisiteCourseId,
          parallel: _semesters.same(versionId, row),
        ),
  ];
}

/// Học kỳ trong CTĐT của các môn có quan hệ học trước.
class _Semesters {
  _Semesters(this._byVersionAndCourse);

  final Map<(int, int), int> _byVersionAndCourse;

  static Future<_Semesters> load(
    Session session,
    List<Prerequisite> rows,
    Set<int> versionIds,
    Transaction? transaction,
  ) async {
    final versions = {
      ...versionIds,
      for (final row in rows) ?row.curriculumVersionId,
    };
    final courses = {
      for (final row in rows) ...[row.courseId, row.prerequisiteCourseId],
    };
    return _Semesters({
      if (versions.isNotEmpty && courses.isNotEmpty)
        for (final item in await CurriculumItem.db.find(
          session,
          where: (t) =>
              t.curriculumVersionId.inSet(versions) & t.courseId.inSet(courses),
          transaction: transaction,
        ))
          (item.curriculumVersionId, item.courseId): item.semester,
    });
  }

  bool same(int? versionId, Prerequisite row) {
    if (versionId == null) return false;
    final semester = _byVersionAndCourse[(versionId, row.courseId)];
    return semester != null &&
        semester == _byVersionAndCourse[(versionId, row.prerequisiteCourseId)];
  }
}

/// Prerequisites of courses that are not in version [ownVersionId], taken from
/// the PUBLISHED versions containing them. Only the versions closest to the
/// student's intake count (same effective year first, course codes differ
/// between years); if several programs of that year declare different lists,
/// all of them apply.
Future<List<Prerequisite>> _outsidePrerequisites(
  Session session,
  Set<int> courseIds,
  int ownVersionId,
  Transaction? transaction,
) async {
  final items = await CurriculumItem.db.find(
    session,
    where: (t) => t.courseId.inSet(courseIds),
    transaction: transaction,
  );
  final versionIds = {
    ownVersionId,
    for (final item in items) item.curriculumVersionId,
  };
  final versions = {
    for (final v in await CurriculumVersion.db.find(
      session,
      where: (t) => t.id.inSet(versionIds),
      transaction: transaction,
    ))
      v.id!: v,
  };
  final ownYear = versions[ownVersionId]?.effectiveYear ?? 0;
  int distance(int versionId) =>
      (versions[versionId]!.effectiveYear - ownYear).abs();

  final sources = <int, Set<int>>{};
  for (final item in items) {
    final versionId = item.curriculumVersionId;
    if (versions[versionId]?.status != 'PUBLISHED') continue;
    final chosen = sources.putIfAbsent(item.courseId, () => {});
    if (chosen.isNotEmpty) {
      final gap = distance(versionId) - distance(chosen.first);
      if (gap > 0) continue;
      if (gap < 0) chosen.clear();
    }
    chosen.add(versionId);
  }
  if (sources.isEmpty) return const [];

  final rows = await Prerequisite.db.find(
    session,
    where: (t) =>
        t.courseId.inSet(sources.keys.toSet()) &
        t.curriculumVersionId.inSet(versionIds) &
        t.relationType.equals('PREREQUISITE'),
    orderBy: (t) => t.id,
    transaction: transaction,
  );
  final seen = <(int, int)>{};
  return [
    for (final row in rows)
      if (sources[row.courseId]?.contains(row.curriculumVersionId) ?? false)
        if (seen.add((row.courseId, row.prerequisiteCourseId))) row,
  ];
}
