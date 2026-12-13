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

    // 1. tìm phiên bản CTDT của sinh viên
    final version = await CurriculumVersion.db.findById(
      session,
      versionId,
    );

    if (version == null) return null;

    // 2. lấy các học phần trong CTDT
    final allItems = await CurriculumItem.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(versionId),
    );

    // 3. lấy thông tin nhóm môn học trong CTDT
    final groups = await CurriculumGroup.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(versionId),
    );

    final groupsById = <int, CurriculumGroup>{
      for (final group in groups)
        if (group.id != null) group.id!: group,
    };

    // 3b. chỉ giữ học phần chung và học phần của chuyên ngành sinh viên đã
    // chọn; sinh viên chưa chọn chuyên ngành (năm 1-2) không thấy môn
    // riêng của từng chuyên ngành.
    final memberships = allItems.isEmpty
        ? <CurriculumItemMembership>[]
        : await CurriculumItemMembership.db.find(
            session,
            where: (t) => t.curriculumItemId.inSet(
              allItems.map((e) => e.id!).toSet(),
            ),
          );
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

    // 4. lọc các course trùng nhau
    final courseIds = items.map((e) => e.courseId).toSet();

    final courses = courseIds.isEmpty
        ? <Course>[]
        : await Course.db.find(
            session,
            where: (t) => t.id.inSet(courseIds),
          );

    final coursesById = <int, Course>{
      for (final course in courses)
        if (course.id != null) course.id!: course,
    };

    // 5-6. lấy lịch sử học tập của sinh viên và các lớp học phần liên quan
    final (:enrollments, sections: sectionsById) = student.id == null
        ? (enrollments: <Enrollment>[], sections: <int, CourseSection>{})
        : await loadStudentEnrollments(session, student.id!);
    final termIds = sectionsById.values
        .map((section) => section.termId)
        .toSet();
    final terms = termIds.isEmpty
        ? <AcademicTerm>[]
        : await AcademicTerm.db.find(
            session,
            where: (t) => t.id.inSet(termIds),
          );
    final termsById = <int, AcademicTerm>{
      for (final term in terms) term.id!: term,
    };

    // 7. lịch sử các lần học của từng học phần, bỏ qua các lần học bị hủy
    final historyByCourse = <int, List<Enrollment>>{};

    for (final enrollment in enrollments) {
      final section = sectionsById[enrollment.sectionId];
      // Bỏ qua các lần học bị hủy
      if (section == null || !countsInAcademicHistory(enrollment, section)) {
        continue;
      }

      if (!historyByCourse.containsKey(section.courseId)) {
        historyByCourse[section.courseId] = [];
      }
      historyByCourse[section.courseId]!.add(enrollment);
    }

    // 8. tiến độ học tập của từng học phần trong CTDT
    final progressCourses = <AcademicCourseProgressDto>[];
    // Điểm cao nhất đã công bố của từng môn, dùng để tính GPA.
    final gpaCourses = <int, GpaCourse>{};

    for (final item in items) {
      final course = coursesById[item.courseId];

      if (course == null) {
        throw StateError(
          'Missing Course for courseId=${item.courseId}',
        );
      }

      final group = item.groupId == null ? null : groupsById[item.groupId];

      if (item.groupId != null && group == null) {
        throw StateError(
          'Invalid CurriculumGroup for courseId=${item.courseId}',
        );
      }

      final history = historyByCourse[item.courseId] ?? <Enrollment>[];

      // Duyệt từng lần học để xác định kết quả và trạng thái hiện tại.
      final official = <Enrollment>[];
      var hasPassed = false;
      var hasFailed = false;
      var isInProgress = false;
      var waitingForGrade = false;
      for (final enrollment in history) {
        final isOfficial = isOfficialResult(enrollment);
        if (isOfficial) {
          official.add(enrollment);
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

      if (item.countsTowardDegree) {
        double? best;
        for (final enrollment in official) {
          final s = enrollment.score;
          if (s != null && (best == null || s > best)) best = s;
        }
        if (best != null) {
          gpaCourses[item.courseId] = (
            score: best,
            credits: item.credits ?? course.credits,
          );
        }
      }

      String status;
      String? statusDetail;

      if (hasPassed) {
        status = 'PASSED';
      } else if (isInProgress) {
        status = 'IN_PROGRESS';

        statusDetail = waitingForGrade ? 'PENDING_GRADE' : 'CURRENTLY_ENROLLED';
      } else if (hasFailed) {
        status = 'FAILED';
      } else {
        status = 'NOT_STARTED';
      }

      // Cho xem FINALIZED sau khi giang vien nop. Moi lan hoc giu mot bo diem;
      // diem tong hop lay hoc ky thuc te moi nhat, GPA van theo chinh sach cu.
      final visibleGrades = history
          .where(
            (enrollment) =>
                (enrollment.gradeStatus == 'FINALIZED' &&
                    enrollment.submittedAt != null) ||
                isOfficialResult(enrollment),
          )
          .toList();
      visibleGrades.sort((a, b) {
        final aTerm = termsById[sectionsById[a.sectionId]?.termId];
        final bTerm = termsById[sectionsById[b.sectionId]?.termId];
        final termOrder = (bTerm?.startAt ?? b.registeredAt).compareTo(
          aTerm?.startAt ?? a.registeredAt,
        );
        if (termOrder != 0) return termOrder;
        // Trong cung hoc ky, chon lan nop diem gan nhat.
        final aTime = a.submittedAt ?? a.publishedAt ?? a.registeredAt;
        final bTime = b.submittedAt ?? b.publishedAt ?? b.registeredAt;
        final time = bTime.compareTo(aTime);
        return time != 0 ? time : (b.id ?? 0).compareTo(a.id ?? 0);
      });
      final grade = visibleGrades.firstOrNull;
      final scoreStatus = grade?.score != null
          ? 'AVAILABLE'
          : grade != null
          ? 'NO_DATA'
          : history.isNotEmpty
          ? 'NOT_PUBLISHED'
          : 'NO_DATA';
      final attempts = <AcademicCourseAttemptDto>[];
      for (final enrollment in visibleGrades) {
        final section = sectionsById[enrollment.sectionId];
        final term = termsById[section?.termId];
        if (section == null || term == null) continue;
        attempts.add(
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
        );
      }

      progressCourses.add(
        AcademicCourseProgressDto(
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
          attempts: attempts,
        ),
      );
    }

    // 9. Sap xep theo khoi kien thuc va thu tu mon
    progressCourses.sort((a, b) {
      final g = (a.groupOrder ?? 999999).compareTo(b.groupOrder ?? 999999);
      if (g != 0) return g;

      final code = (a.groupCode ?? '\uffff').compareTo(b.groupCode ?? '\uffff');
      if (code != 0) return code;

      final i = (a.itemOrder ?? 999999).compareTo(b.itemOrder ?? 999999);
      if (i != 0) return i;

      return a.course.code.compareTo(b.course.code);
    });

    final gpa = calculateGpa(gpaCourses.values);
    final gpaStatus = gpa == null ? 'NO_DATA' : 'AVAILABLE';

    // 10. Tinh tin chi.
    // CTDT theo PDF co tong tin chi tot nghiep va so tin chi tung khoi tu
    // chon: tinh theo quy tac do. Neu thieu, chi tinh khi moi mon bat buoc.
    final total = version.totalCreditsRequired;
    if (total != null && groups.any((g) => g.requiredCredits != null)) {
      final earned = earnedDegreeCredits(
        items: items,
        memberships: memberships,
        groupsById: groupsById,
        passedCourseIds: {
          for (final p in progressCourses)
            if (p.status == 'PASSED') p.courseId,
        },
        creditsOf: (item) =>
            item.credits ?? coursesById[item.courseId]!.credits,
      );
      final remaining = total - earned;
      return AcademicProgressDto(
        curriculumVersionId: versionId,
        totalCredits: total.toDouble(),
        earnedCredits: earned.toDouble(),
        remainingCredits: remaining < 0 ? 0 : remaining.toDouble(),
        creditStatus: 'CONFIRMED',
        gpa: gpa,
        gpaStatus: gpaStatus,
        courses: progressCourses,
      );
    }
    final canCalculateCredits =
        items.isNotEmpty && items.every((e) => e.isRequired);

    double? totalCredits;
    double? earnedCredits;
    double? remainingCredits;

    if (canCalculateCredits) {
      // Chi tinh mot lan cho moi courseId
      final uniqueCredits = <int, double>{};

      for (final item in items) {
        final course = coursesById[item.courseId]!;
        // F07: tin chi snapshot trong phien ban, khong doi theo Course
        uniqueCredits[item.courseId] = (item.credits ?? course.credits)
            .toDouble();
      }

      var total = 0.0;
      for (final credits in uniqueCredits.values) {
        total += credits;
      }

      var earned = 0.0;
      final countedCourseIds = <int>{};
      for (final progress in progressCourses) {
        if (progress.status != 'PASSED') continue;
        if (countedCourseIds.contains(progress.courseId)) continue;
        countedCourseIds.add(progress.courseId);
        earned += uniqueCredits[progress.courseId] ?? 0.0;
      }

      totalCredits = total;
      earnedCredits = earned;
      final difference = total - earned;
      remainingCredits = difference < 0.0 ? 0.0 : difference;
    }

    return AcademicProgressDto(
      curriculumVersionId: versionId,
      totalCredits: totalCredits,
      earnedCredits: earnedCredits,
      remainingCredits: remainingCredits,
      creditStatus: canCalculateCredits ? 'CONFIRMED' : 'POLICY_PENDING',
      gpa: gpa,
      gpaStatus: gpaStatus,
      courses: progressCourses,
    );
  }
}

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
