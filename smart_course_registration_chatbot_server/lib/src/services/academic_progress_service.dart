import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'curriculum/curriculum_rules.dart';
import 'enrollment_rules.dart';

class AcademicProgressService {
  static Future<AcademicProgressDto?> getProgress(
    Session session,
    Student student,
  ) async {
    final versionId = student.curriculumVersionId;
    if (versionId == null) return null;
    final version = await CurriculumVersion.db.findById(session, versionId);
    if (version == null) return null;

    // 1. CTDT: chi giu hoc phan chung va hoc phan cua chuyen nganh da chon;
    // sinh vien chua chon chuyen nganh (nam 1-2) khong thay mon rieng.
    final allItems = await CurriculumItem.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(versionId),
    );
    final groups = await CurriculumGroup.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(versionId),
    );
    final groupsById = {
      for (final group in groups)
        if (group.id != null) group.id!: group,
    };
    final memberships = await loadItemMemberships(session, allItems);
    final items = allItems
        .where(
          (item) => belongsToSpecialization(
            item,
            memberships,
            groupsById,
            student.specializationId,
          ),
        )
        .toList();
    final courseIds = items.map((e) => e.courseId).toSet();
    final coursesById = {
      if (courseIds.isNotEmpty)
        for (final course in await Course.db.find(
          session,
          where: (t) => t.id.inSet(courseIds),
        ))
          if (course.id != null) course.id!: course,
    };

    // 2. Lich su hoc tap, bo luot hoc bi huy.
    final (:enrollments, sections: sectionsById) = student.id == null
        ? (enrollments: <Enrollment>[], sections: <int, CourseSection>{})
        : await loadStudentEnrollments(session, student.id!);
    final termIds = {for (final s in sectionsById.values) s.termId};
    final termsById = {
      if (termIds.isNotEmpty)
        for (final term in await AcademicTerm.db.find(
          session,
          where: (t) => t.id.inSet(termIds),
        ))
          term.id!: term,
    };
    final historyByCourse = <int, List<Enrollment>>{};
    for (final enrollment in enrollments) {
      final section = sectionsById[enrollment.sectionId];
      if (section == null || !countsInAcademicHistory(enrollment, section)) {
        continue;
      }
      historyByCourse.putIfAbsent(section.courseId, () => []).add(enrollment);
    }

    // 3. Tien do tung mon; GPA lay diem cao nhat da cong bo cua moi mon.
    final progressCourses = <AcademicCourseProgressDto>[];
    final gpaCourses = <int, GpaCourse>{};
    for (final item in items) {
      final course = coursesById[item.courseId];
      if (course == null) {
        throw StateError('Missing Course for courseId=${item.courseId}');
      }
      final group = item.groupId == null ? null : groupsById[item.groupId];
      if (item.groupId != null && group == null) {
        throw StateError(
          'Invalid CurriculumGroup for courseId=${item.courseId}',
        );
      }
      final history = historyByCourse[item.courseId] ?? <Enrollment>[];
      if (item.countsTowardDegree) {
        final best = _bestOfficialScore(history);
        if (best != null) {
          gpaCourses[item.courseId] = (
            score: best,
            credits: item.credits ?? course.credits,
          );
        }
      }
      progressCourses.add(
        _courseProgress(
          item,
          course,
          group,
          history,
          _latestFirst(history, sectionsById, termsById),
          sectionsById,
          termsById,
        ),
      );
    }

    // 4. Sap xep theo khoi kien thuc va thu tu mon.
    progressCourses.sort(
      (a, b) => compareCurriculumOrder(_orderKey(a), _orderKey(b)),
    );

    final gpa = calculateGpa(gpaCourses.values);
    final credits = _creditSummary(
      version,
      groups,
      groupsById,
      items,
      memberships,
      coursesById,
      {
        for (final p in progressCourses)
          if (p.status == 'PASSED') p.courseId,
      },
    );
    return AcademicProgressDto(
      curriculumVersionId: versionId,
      totalCredits: credits.total,
      earnedCredits: credits.earned,
      remainingCredits: credits.remaining,
      creditStatus: credits.status,
      gpa: gpa,
      gpaStatus: gpa == null ? 'NO_DATA' : 'AVAILABLE',
      courses: progressCourses,
    );
  }

  static CurriculumOrderKey _orderKey(AcademicCourseProgressDto p) => (
    groupOrder: p.groupOrder,
    groupCode: p.groupCode,
    itemOrder: p.itemOrder,
    courseCode: p.course.code,
  );

  /// Diem cao nhat trong cac ket qua chinh thuc; null neu chua co.
  static double? _bestOfficialScore(List<Enrollment> history) {
    double? best;
    for (final enrollment in history.where(isOfficialResult)) {
      final score = enrollment.score;
      if (score != null && (best == null || score > best)) best = score;
    }
    return best;
  }

  /// Trang thai mon: PASSED > IN_PROGRESS > FAILED > NOT_STARTED.
  static (String, String?) _courseStatus(List<Enrollment> history) {
    var hasPassed = false;
    var hasFailed = false;
    var isInProgress = false;
    var waitingForGrade = false;
    for (final enrollment in history) {
      final isOfficial = isOfficialResult(enrollment);
      if (isOfficial) {
        if (isOfficiallyPassed(enrollment)) hasPassed = true;
        if (enrollment.resultStatus == 'FAILED') hasFailed = true;
      }
      if (enrollment.status == 'ENROLLED' ||
          (enrollment.status == 'COMPLETED' && !isOfficial)) {
        isInProgress = true;
      }
      if (enrollment.status == 'COMPLETED' &&
          enrollment.gradeStatus != 'PUBLISHED') {
        waitingForGrade = true;
      }
    }
    if (hasPassed) return ('PASSED', null);
    if (isInProgress) {
      return (
        'IN_PROGRESS',
        waitingForGrade ? 'PENDING_GRADE' : 'CURRENTLY_ENROLLED',
      );
    }
    if (hasFailed) return ('FAILED', null);
    return ('NOT_STARTED', null);
  }

  /// Luot hoc co diem duoc xem (FINALIZED da nop hoac da cong bo), moi nhat
  /// truoc: theo hoc ky thuc te, roi thoi diem nop diem gan nhat.
  static List<Enrollment> _latestFirst(
    List<Enrollment> history,
    Map<int, CourseSection> sectionsById,
    Map<int, AcademicTerm> termsById,
  ) {
    final visible = history
        .where(
          (e) =>
              (e.gradeStatus == 'FINALIZED' && e.submittedAt != null) ||
              isOfficialResult(e),
        )
        .toList();
    DateTime termStart(Enrollment e) =>
        termsById[sectionsById[e.sectionId]?.termId]?.startAt ?? e.registeredAt;
    DateTime gradedAt(Enrollment e) =>
        e.submittedAt ?? e.publishedAt ?? e.registeredAt;
    visible.sort((a, b) {
      final term = termStart(b).compareTo(termStart(a));
      if (term != 0) return term;
      final time = gradedAt(b).compareTo(gradedAt(a));
      return time != 0 ? time : (b.id ?? 0).compareTo(a.id ?? 0);
    });
    return visible;
  }

  static AcademicCourseProgressDto _courseProgress(
    CurriculumItem item,
    Course course,
    CurriculumGroup? group,
    List<Enrollment> history,
    List<Enrollment> visibleGrades,
    Map<int, CourseSection> sectionsById,
    Map<int, AcademicTerm> termsById,
  ) {
    final (status, statusDetail) = _courseStatus(history);
    // Diem tong hop lay hoc ky thuc te moi nhat; GPA van theo chinh sach cu.
    final grade = visibleGrades.firstOrNull;
    final String scoreStatus;
    if (grade?.score != null) {
      scoreStatus = 'AVAILABLE';
    } else if (grade == null && history.isNotEmpty) {
      scoreStatus = 'NOT_PUBLISHED';
    } else {
      scoreStatus = 'NO_DATA';
    }
    return AcademicCourseProgressDto(
      courseId: item.courseId,
      course: courseItemDto(item, course),
      semester: item.semester,
      isRequired: item.isRequired,
      groupCode: group?.groupCode,
      groupName: group?.groupName,
      groupOrder: group?.groupOrder,
      itemOrder: item.itemOrder,
      status: status,
      statusDetail: statusDetail,
      score: grade?.score,
      scoreStatus: scoreStatus,
      processScore: grade?.processScore,
      finalExamScore: grade?.finalExamScore,
      totalScore: grade?.score,
      gradeStatus: grade?.gradeStatus,
      submittedAt: grade?.submittedAt,
      attempts: [
        for (final enrollment in visibleGrades)
          if (sectionsById[enrollment.sectionId] case final section?)
            if (termsById[section.termId] case final term?)
              AcademicCourseAttemptDto(
                enrollmentId: enrollment.id!,
                sectionId: section.id!,
                sectionCode: section.sectionCode,
                termId: term.id!,
                academicYear: term.academicYear,
                termName: term.termName,
                termStartAt: term.startAt,
                processScore: enrollment.processScore,
                finalExamScore: enrollment.finalExamScore,
                totalScore: enrollment.score,
                gradeStatus: enrollment.gradeStatus,
                resultStatus: isOfficialResult(enrollment)
                    ? enrollment.resultStatus
                    : 'PENDING',
                submittedAt: enrollment.submittedAt,
              ),
      ],
    );
  }

  /// Tin chi: CTDT co tong tin chi tot nghiep va dinh muc khoi tu chon thi
  /// tinh theo quy tac do; neu thieu, chi tinh khi moi mon deu bat buoc.
  static ({double? total, double? earned, double? remaining, String status})
  _creditSummary(
    CurriculumVersion version,
    List<CurriculumGroup> groups,
    Map<int, CurriculumGroup> groupsById,
    List<CurriculumItem> items,
    List<CurriculumItemMembership> memberships,
    Map<int, Course> coursesById,
    Set<int> passedCourseIds,
  ) {
    // F07: tin chi snapshot trong phien ban, khong doi theo Course.
    int creditsOf(CurriculumItem item) =>
        item.credits ?? coursesById[item.courseId]!.credits;
    double remaining(num total, num earned) =>
        total - earned < 0 ? 0 : (total - earned).toDouble();

    final official = version.totalCreditsRequired;
    if (official != null && groups.any((g) => g.requiredCredits != null)) {
      final earned = earnedDegreeCredits(
        items: items,
        memberships: memberships,
        groupsById: groupsById,
        passedCourseIds: passedCourseIds,
        creditsOf: creditsOf,
      );
      return (
        total: official.toDouble(),
        earned: earned.toDouble(),
        remaining: remaining(official, earned),
        status: 'CONFIRMED',
      );
    }
    if (items.isEmpty || !items.every((e) => e.isRequired)) {
      return (
        total: null,
        earned: null,
        remaining: null,
        status: 'POLICY_PENDING',
      );
    }
    // Moi courseId chi tinh mot lan.
    final unique = {
      for (final item in items) item.courseId: creditsOf(item).toDouble(),
    };
    final total = unique.values.fold<double>(0, (a, b) => a + b);
    final earned = passedCourseIds.fold<double>(
      0,
      (sum, id) => sum + (unique[id] ?? 0),
    );
    return (
      total: total,
      earned: earned,
      remaining: remaining(total, earned),
      status: 'CONFIRMED',
    );
  }
}

/// Membership bo sung cua cac hoc phan (mot hoc phan co the thuoc nhieu nhom).
Future<List<CurriculumItemMembership>> loadItemMemberships(
  Session session,
  List<CurriculumItem> items,
) async => items.isEmpty
    ? <CurriculumItemMembership>[]
    : await CurriculumItemMembership.db.find(
        session,
        where: (t) => t.curriculumItemId.inSet({for (final i in items) i.id!}),
      );

// 11. GPA tích lũy, thang 10 (cùng thang với điểm từng môn):
// - Chỉ dùng điểm tổng kết đã công bố chính thức.
// - Môn học nhiều lần (học lại, cải thiện) lấy điểm cao nhất.
// - Bỏ môn không tính vào tốt nghiệp (GDTC, GDQP...): countsTowardDegree=false.
// - Trung bình có trọng số tín chỉ; môn rớt vẫn tính cho tới khi học lại đạt.

typedef GpaCourse = ({double score, int credits});

/// GPA thang 10 làm tròn 2 chữ số; null khi chưa có môn nào có điểm.
double? calculateGpa(Iterable<GpaCourse> courses) {
  var credits = 0;
  var points = 0.0;
  for (final course in courses) {
    if (course.credits <= 0) continue;
    credits += course.credits;
    points += course.score * course.credits;
  }
  if (credits == 0) return null;
  return (points / credits * 100).round() / 100;
}

/// Groups an item belongs to: its primary group plus every membership.
Set<int> itemGroupIds(
  CurriculumItem item,
  List<CurriculumItemMembership> memberships,
) => {
  if (item.groupId != null) item.groupId!,
  for (final m in memberships)
    if (m.curriculumItemId == item.id) m.groupId,
};

/// Specialization of a group or of its nearest ancestor that has one.
int? groupSpecialization(int groupId, Map<int, CurriculumGroup> groupsById) {
  int? id = groupId;
  final seen = <int>{};
  while (id != null && seen.add(id)) {
    final group = groupsById[id];
    if (group == null) return null;
    if (group.specializationId != null) return group.specializationId;
    id = group.parentGroupId;
  }
  return null;
}

/// True when the item is common to every student, or belongs to
/// [specializationId] (a course can sit in several specializations).
bool belongsToSpecialization(
  CurriculumItem item,
  List<CurriculumItemMembership> memberships,
  Map<int, CurriculumGroup> groupsById,
  int? specializationId,
) {
  final groupIds = itemGroupIds(item, memberships);
  if (groupIds.isEmpty) return true;
  for (final groupId in groupIds) {
    final spec = groupSpecialization(groupId, groupsById);
    if (spec == null || spec == specializationId) return true;
  }
  return false;
}

/// Credits counted toward graduation: required courses in full, elective
/// blocks capped at the block's requiredCredits (e.g. "chọn 3" = 9 credits),
/// courses outside the degree (GDTC, GDQP, chuyên đề bổ trợ) not at all.
int earnedDegreeCredits({
  required List<CurriculumItem> items,
  required List<CurriculumItemMembership> memberships,
  required Map<int, CurriculumGroup> groupsById,
  required Set<int> passedCourseIds,
  required int Function(CurriculumItem item) creditsOf,
}) {
  var earned = 0;
  final electiveEarned = <int, int>{};
  final counted = <int>{};
  for (final item in items) {
    if (!item.countsTowardDegree) continue;
    if (!passedCourseIds.contains(item.courseId)) continue;
    if (!counted.add(item.courseId)) continue;
    final credits = creditsOf(item);
    final cap = _electiveRoot(item, memberships, groupsById);
    if (cap == null) {
      earned += credits;
      continue;
    }
    electiveEarned[cap.id!] = (electiveEarned[cap.id!] ?? 0) + credits;
  }
  electiveEarned.forEach((groupId, credits) {
    final limit = groupsById[groupId]!.requiredCredits;
    earned += limit == null || credits < limit ? credits : limit;
  });
  return earned;
}

/// Outermost elective block with a choice rule containing the item.
CurriculumGroup? _electiveRoot(
  CurriculumItem item,
  List<CurriculumItemMembership> memberships,
  Map<int, CurriculumGroup> groupsById,
) {
  CurriculumGroup? found;
  final groupId = item.groupId ?? itemGroupIds(item, memberships).firstOrNull;
  int? id = groupId;
  final seen = <int>{};
  while (id != null && seen.add(id)) {
    final group = groupsById[id];
    if (group == null) break;
    // Only blocks with a choice rule cap credits ("chọn 3"); pure
    // containers such as "Phần tự chọn" do not.
    if (group.groupType == 'ELECTIVE' && group.minCourses != null) {
      found = group;
    }
    id = group.parentGroupId;
  }
  return found;
}
