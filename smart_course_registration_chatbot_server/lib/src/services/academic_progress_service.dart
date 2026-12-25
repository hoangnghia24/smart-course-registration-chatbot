import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_year_summary_service.dart';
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
    final items = _itemsForStudent(allItems, memberships, groupsById, student);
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

    // 3. Tien do tung mon; GPA lay diem dat cao nhat cua moi mon da dat.
    final progressCourses = <AcademicCourseProgressDto>[];
    final gpaCourses = <int, GpaCourse>{};
    for (final item in items) {
      final course = coursesById[item.courseId];
      if (course == null) {
        throw StateError('Missing Course for courseId=${item.courseId}');
      }
      if (item.groupId != null && !groupsById.containsKey(item.groupId)) {
        throw StateError(
          'Invalid CurriculumGroup for courseId=${item.courseId}',
        );
      }
      final group = displayGroup(
        item,
        memberships,
        groupsById,
        student.specializationId,
      );
      final history = historyByCourse[item.courseId] ?? <Enrollment>[];
      if (item.countsTowardDegree) {
        final best = _bestPassedScore(history);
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

    // F22: GPA tich luy thang 10 va thang 4 (quy doi HCMUTE).
    final gpa = calculateGpa(gpaCourses.values);
    final gpa4 = calculateGpa4(gpaCourses.values);
    final curriculum = await Curriculum.db.findById(
      session,
      version.curriculumId,
    );
    final credits = _creditSummary(
      version,
      defaultTotalCreditsFor(curriculum),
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
      gpa4: gpa4,
      gpaStatus: gpa == null ? 'NO_DATA' : 'AVAILABLE',
      academicStatus: student.academicStatus,
      academicStatusLabel: academicStatusLabel(student.academicStatus),
      courses: progressCourses,
      years: student.id == null
          ? const []
          : await loadYearSummaries(session, student),
    );
  }

  static CurriculumOrderKey _orderKey(AcademicCourseProgressDto p) => (
    groupOrder: p.groupOrder,
    groupCode: p.groupCode,
    itemOrder: p.itemOrder,
    courseCode: p.course.code,
  );

  /// Diem cao nhat trong cac luot dat chinh thuc; null neu mon chua dat.
  static double? _bestPassedScore(List<Enrollment> history) {
    double? best;
    for (final enrollment in history.where(isOfficiallyPassed)) {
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

  /// F22 - Tin chi: tong = tin chi toi thieu cua phien ban CTDT (PDF chinh
  /// thuc); thieu thi lay muc chuan cua HCMUTE ([defaultTotalCreditsFor]).
  /// Tin chi da dat chi tinh mon dat chinh thuc, tinh vao tot nghiep, moi mon
  /// mot lan va khong vuot dinh muc khoi tu chon.
  static ({double? total, double? earned, double? remaining, String status})
  _creditSummary(
    CurriculumVersion version,
    int defaultTotal,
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
    final total = version.totalCreditsRequired ?? defaultTotal;
    final earned = earnedDegreeCredits(
      items: items,
      memberships: memberships,
      groupsById: groupsById,
      passedCourseIds: passedCourseIds,
      creditsOf: creditsOf,
    );
    return (
      total: total.toDouble(),
      earned: earned.toDouble(),
      remaining: total - earned < 0 ? 0 : (total - earned).toDouble(),
      status: 'CONFIRMED',
    );
  }
}

/// Membership bo sung cua cac hoc phan (mot hoc phan co the thuoc nhieu nhom).
Future<List<CurriculumItemMembership>> loadItemMemberships(
  Session session,
  List<CurriculumItem> items, {
  Transaction? transaction,
}) async => items.isEmpty
    ? <CurriculumItemMembership>[]
    : await CurriculumItemMembership.db.find(
        session,
        where: (t) => t.curriculumItemId.inSet({for (final i in items) i.id!}),
        transaction: transaction,
      );

// 11. GPA tích lũy (F22), thang 10 và thang 4 (quy đổi HCMUTE):
// - Chỉ tính môn đã đạt, theo điểm tổng kết đã công bố chính thức (khoản 1
//   Điều 12, Quy chế đào tạo ban hành theo QĐ 3116/QĐ-ĐHSPKT ngày 22/8/2025).
//   Môn chưa đạt vẫn tính vào điểm trung bình học kỳ và năm học.
// - Môn học nhiều lần (học lại, cải thiện) lấy điểm cao nhất.
// - Bỏ môn không tính vào tốt nghiệp (GDTC, GDQP...): countsTowardDegree=false.
// - Trung bình có trọng số tín chỉ: Σ(điểm × tín chỉ) / Σ tín chỉ.

/// Tin chi toi thieu chuan cua HCMUTE khi phien ban CTDT chua ghi tong:
/// he ky su 150, chuong trinh Viet - Nhat 160.
const int kEngineerTotalCredits = 150;
const int kVietJapanTotalCredits = 160;

int defaultTotalCreditsFor(Curriculum? curriculum) {
  final code = curriculum?.code.toUpperCase() ?? '';
  final type = (curriculum?.trainingType ?? '').toLowerCase();
  final isVietJapan =
      code.endsWith('-JP') || code.contains('_JP') || type.contains('nhật');
  return isVietJapan ? kVietJapanTotalCredits : kEngineerTotalCredits;
}

typedef GpaCourse = ({double score, int credits});

/// Nhan tieng Viet cua trang thai hoc tap sinh vien; ma la -> giu nguyen ma.
String? academicStatusLabel(String? status) => switch (status?.toUpperCase()) {
  null => null,
  'STUDYING' => 'Đang học',
  'SUSPENDED' => 'Đình chỉ học tập',
  'RESERVED' => 'Bảo lưu',
  'GRADUATED' => 'Đã tốt nghiệp',
  'DROPPED' => 'Thôi học',
  _ => status,
};

/// Mot ket qua trong hoc ky de tinh GPA hoc ky.
typedef TermGpaEntry = ({double? score, int credits, bool published});

/// GPA hoc ky (F22 mo rong): trung binh trong so tin chi cua moi luot hoc
/// trong hoc ky co diem tong ket da cong bo. Khong lay diem cao nhat giua cac
/// hoc ky nhu GPA tich luy. Trang thai: AVAILABLE / PARTIAL / PENDING / NO_DATA.
({double? gpa, double? gpa4, String status}) calculateTermGpa(
  Iterable<TermGpaEntry> entries,
) {
  final counted = [
    for (final e in entries)
      if (e.credits > 0) e,
  ];
  if (counted.isEmpty) return (gpa: null, gpa4: null, status: 'NO_DATA');
  final published = <GpaCourse>[
    for (final e in counted)
      if (e.published && e.score != null) (score: e.score!, credits: e.credits),
  ];
  final gpa = calculateGpa(published);
  final gpa4 = calculateGpa4(published);
  final status = published.isEmpty
      ? 'PENDING'
      : published.length == counted.length
      ? 'AVAILABLE'
      : 'PARTIAL';
  return (gpa: gpa, gpa4: gpa4, status: status);
}

/// Quy đổi điểm học phần thang 10 sang thang 4 theo bảng mô tả điểm của
/// HCMUTE: A+ 9.0-10 → 4.0, A 8.5-8.9 → 3.7, B+ 8.0-8.4 → 3.5,
/// B 7.0-7.9 → 3.0, C+ 6.5-6.9 → 2.5, C 5.5-6.4 → 2.0, D+ 5.0-5.4 → 1.5,
/// D 4.0-4.9 → 1.0, F < 4.0 → 0. Điểm làm tròn 1 chữ số trước khi quy đổi.
double gradePoint4(double score10) => _gradeBand(score10).point;

/// Điểm chữ theo cùng bảng quy đổi với [gradePoint4].
String letterGrade(double score10) => _gradeBand(score10).letter;

const _gradeBands = [
  (min: 9.0, letter: 'A+', point: 4.0),
  (min: 8.5, letter: 'A', point: 3.7),
  (min: 8.0, letter: 'B+', point: 3.5),
  (min: 7.0, letter: 'B', point: 3.0),
  (min: 6.5, letter: 'C+', point: 2.5),
  (min: 5.5, letter: 'C', point: 2.0),
  (min: 5.0, letter: 'D+', point: 1.5),
  (min: 4.0, letter: 'D', point: 1.0),
];

({String letter, double point}) _gradeBand(double score10) {
  final s = (score10 * 10).round() / 10;
  for (final b in _gradeBands) {
    if (s >= b.min) return (letter: b.letter, point: b.point);
  }
  return (letter: 'F', point: 0.0);
}

/// GPA tích lũy thang 4 = Σ(điểm hệ 4 × tín chỉ) / Σ tín chỉ, cùng tập môn
/// với [calculateGpa]; làm tròn 2 chữ số, null khi chưa có điểm.
double? calculateGpa4(Iterable<GpaCourse> courses) => calculateGpa([
  for (final c in courses) (score: gradePoint4(c.score), credits: c.credits),
]);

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

/// Group under which [item] is shown to a student of [specializationId]. A
/// course shared by several specializations keeps only one primary group, so a
/// student of another one must see it under their own specialization.
CurriculumGroup? displayGroup(
  CurriculumItem item,
  List<CurriculumItemMembership> memberships,
  Map<int, CurriculumGroup> groupsById,
  int? specializationId,
) {
  final primary = item.groupId;
  if (primary != null && specializationId != null) {
    final spec = groupSpecialization(primary, groupsById);
    if (spec != null && spec != specializationId) {
      for (final id in itemGroupIds(item, memberships)) {
        if (groupSpecialization(id, groupsById) == specializationId) {
          return groupsById[id];
        }
      }
    }
  }
  return groupsById[primary];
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
    final cap = electiveRoot(item, memberships, groupsById);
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
typedef ElectiveShortage = ({CurriculumGroup block, int earned});

/// Elective blocks of [student] with fewer passed credits than required.
Future<List<ElectiveShortage>> electiveShortages(
  Session session,
  Student student,
  Set<int> passedCourseIds,
) async {
  final items = await studentPlanItems(session, student);
  if (items.isEmpty) return const [];
  final memberships = await loadItemMemberships(session, items);
  final groupsById = {
    for (final group in await CurriculumGroup.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(student.curriculumVersionId),
    ))
      group.id!: group,
  };
  final coursesById = {
    for (final course in await Course.db.find(
      session,
      where: (t) => t.id.inSet(<int>{for (final i in items) i.courseId}),
    ))
      course.id!: course,
  };
  final earned = <int, int>{};
  for (final item in items) {
    if (!item.countsTowardDegree) continue;
    final block = electiveRoot(item, memberships, groupsById);
    if (block == null) continue;
    earned[block.id!] =
        (earned[block.id!] ?? 0) +
        (passedCourseIds.contains(item.courseId)
            ? item.credits ?? coursesById[item.courseId]!.credits
            : 0);
  }
  return [
    for (final MapEntry(key: id, value: credits) in earned.entries)
      if (credits < (groupsById[id]!.requiredCredits ?? 0))
        (block: groupsById[id]!, earned: credits),
  ]..sort((a, b) => a.block.groupOrder.compareTo(b.block.groupOrder));
}

/// Khối tự chọn ngoài cùng có quy định số môn, chứa [item]; null nếu không có.
CurriculumGroup? electiveRoot(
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

/// Hoc phan trong ke hoach cua [student]: hoc phan chung va hoc phan cua chuyen
/// nganh da chon. Rong neu chua duoc gan CTDT.
Future<List<CurriculumItem>> studentPlanItems(
  Session session,
  Student student,
) async {
  final versionId = student.curriculumVersionId;
  if (versionId == null) return const [];
  final items = await CurriculumItem.db.find(
    session,
    where: (t) => t.curriculumVersionId.equals(versionId),
  );
  final groups = await CurriculumGroup.db.find(
    session,
    where: (t) => t.curriculumVersionId.equals(versionId),
  );
  return _itemsForStudent(
    items,
    await loadItemMemberships(session, items),
    {for (final group in groups) group.id!: group},
    student,
  );
}

List<CurriculumItem> _itemsForStudent(
  List<CurriculumItem> items,
  List<CurriculumItemMembership> memberships,
  Map<int, CurriculumGroup> groupsById,
  Student student,
) => [
  for (final item in items)
    if (belongsToSpecialization(
      item,
      memberships,
      groupsById,
      student.specializationId,
    ))
      item,
];
