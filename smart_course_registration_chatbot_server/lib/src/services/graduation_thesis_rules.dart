import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart';
import 'text_search.dart';

/// Điều kiện đăng ký khóa luận tốt nghiệp: đã hoàn thành tiểu luận chuyên
/// ngành và đã đạt ít nhất [minCredits] tín chỉ tính vào tốt nghiệp (cùng cách
/// tính với tiến độ học tập, không gồm GDTC, GDQP).
///
/// Áp dụng cho mọi CTĐT, kể cả khi CTĐT không khai báo môn học trước.
class GraduationThesisRules {
  GraduationThesisRules._(
    this._thesisIds,
    this._projectIds,
    this._items,
    this._memberships,
    this._groups,
    this._courseCredits,
  );

  static const minCredits = 125;

  static bool isThesis(String courseName) =>
      foldText(courseName).startsWith('khoa luan tot nghiep');

  static bool isSpecialtyProject(String courseName) =>
      foldText(courseName).startsWith('tieu luan chuyen nganh');

  final Set<int> _thesisIds;
  final Set<int> _projectIds;
  final Map<int, List<CurriculumItem>> _items;
  final List<CurriculumItemMembership> _memberships;
  final Map<int, CurriculumGroup> _groups;
  final Map<int, int> _courseCredits;

  /// Chỉ tải CTĐT khi trong [courseIds] có khóa luận.
  static Future<GraduationThesisRules> load(
    Session session, {
    required Set<int> versionIds,
    required Set<int> courseIds,
    Transaction? transaction,
  }) async {
    final thesisIds = {
      if (courseIds.isNotEmpty)
        for (final c in await Course.db.find(
          session,
          where: (t) => t.id.inSet(courseIds),
          transaction: transaction,
        ))
          if (isThesis(c.name)) c.id!,
    };
    if (thesisIds.isEmpty) {
      return GraduationThesisRules._(
        const {},
        const {},
        const {},
        const [],
        const {},
        const {},
      );
    }
    final courses = await Course.db.find(session, transaction: transaction);
    final items = versionIds.isEmpty
        ? <CurriculumItem>[]
        : await CurriculumItem.db.find(
            session,
            where: (t) => t.curriculumVersionId.inSet(versionIds),
            orderBy: (t) => t.id,
            transaction: transaction,
          );
    final byVersion = <int, List<CurriculumItem>>{};
    for (final item in items) {
      byVersion.putIfAbsent(item.curriculumVersionId, () => []).add(item);
    }
    return GraduationThesisRules._(
      thesisIds,
      {
        for (final c in courses)
          if (isSpecialtyProject(c.name)) c.id!,
      },
      byVersion,
      await loadItemMemberships(session, items, transaction: transaction),
      {
        if (versionIds.isNotEmpty)
          for (final g in await CurriculumGroup.db.find(
            session,
            where: (t) => t.curriculumVersionId.inSet(versionIds),
            transaction: transaction,
          ))
            g.id!: g,
      },
      {for (final c in courses) c.id!: c.credits},
    );
  }

  bool appliesTo(int courseId) => _thesisIds.contains(courseId);

  /// Môn [courseId] là tiểu luận chuyên ngành.
  bool isProject(int courseId) => _projectIds.contains(courseId);

  bool projectDone(Set<int> passed) => passed.any(_projectIds.contains);

  int earnedCredits(int? versionId, Set<int> passed) => earnedDegreeCredits(
    items: _items[versionId] ?? const [],
    memberships: _memberships,
    groupsById: _groups,
    passedCourseIds: passed,
    creditsOf: (item) => item.credits ?? _courseCredits[item.courseId] ?? 0,
  );

  /// Vì sao sinh viên đã đạt [passed] chưa được đăng ký [courseId]; null nếu đủ
  /// điều kiện hoặc môn không phải khóa luận.
  String? problem(int courseId, int? versionId, Set<int> passed) =>
      appliesTo(courseId)
      ? describe(
          projectDone: projectDone(passed),
          earned: earnedCredits(versionId, passed),
        )
      : null;

  static String? describe({required bool projectDone, required num earned}) {
    final missing = [
      if (!projectDone) 'chưa hoàn thành tiểu luận chuyên ngành',
      if (earned < minCredits)
        'mới đạt ${earned.toInt()}/$minCredits tín chỉ yêu cầu',
    ];
    return missing.isEmpty
        ? null
        : 'Chưa đủ điều kiện đăng ký khóa luận tốt nghiệp: '
              '${missing.join(', ')}.';
  }
}
