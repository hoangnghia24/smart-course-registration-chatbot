import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../academic_progress/data/academic_progress_repository.dart';
import 'registration_lecturer_formatter.dart';

enum RegistrationWorkflowTab { planned, outsidePlan, outsideCurriculum }

enum OutsidePlanFilter { overview, retake, advanced }

enum CourseAcademicState {
  passed,
  inProgress,
  failed,
  notStarted,
  unknown;

  static CourseAcademicState fromRaw(String? raw) =>
      switch (raw?.trim().toUpperCase()) {
        'PASSED' => CourseAcademicState.passed,
        'IN_PROGRESS' => CourseAcademicState.inProgress,
        'FAILED' => CourseAcademicState.failed,
        'NOT_STARTED' => CourseAcademicState.notStarted,
        _ => CourseAcademicState.unknown,
      };

  String get label => switch (this) {
    CourseAcademicState.passed => 'Đã tích lũy',
    CourseAcademicState.inProgress => 'Đang học',
    CourseAcademicState.failed => 'Chưa đạt',
    CourseAcademicState.notStarted => 'Chưa học',
    CourseAcademicState.unknown => 'Chưa xác định',
  };
}

class RegistrationPlanCourseItem {
  const RegistrationPlanCourseItem({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.curriculumSemester,
    required this.isInCurrentPlan,
    required this.isRequired,
    required this.state,
    required this.rawStatus,
    this.registrationCategory,
    this.reasonCode,
    this.reason,
    this.sections = const [],
    this.groupCode,
    this.groupName,
    this.groupOrder,
    this.itemOrder,
    this.displayScore,
  });

  final int courseId;
  final String courseCode;
  final String courseName;
  final int credits;
  final int curriculumSemester;
  final bool? isInCurrentPlan;
  final bool isRequired;
  final CourseAcademicState state;
  final String rawStatus;
  final String? registrationCategory;
  final String? reasonCode;
  final String? reason;
  final List<CourseSectionDto> sections;
  final String? groupCode;
  final String? groupName;
  final int? groupOrder;
  final int? itemOrder;

  /// Only populated when F23 officially reports an available numeric score.
  /// Never coerces a missing/pending score to 0.
  final double? displayScore;

  String get normalizedCategory =>
      registrationCategory?.trim().toUpperCase() ?? '';

  bool get isPlannedCourse => isInCurrentPlan == true;

  bool get isRetakeEligible => normalizedCategory == 'RETAKE';

  bool get isAdvancedEligible => normalizedCategory == 'ADVANCED';

  bool get isMakeUpEligible => normalizedCategory == 'MAKE_UP';

  bool get isImprovementEligible => normalizedCategory == 'IMPROVEMENT';

  bool get isBackendCategoryEligible => const {
    'PLANNED',
    'RETAKE',
    'ADVANCED',
    'MAKE_UP',
    'IMPROVEMENT',
  }.contains(normalizedCategory);

  String get requiredEnrollmentType =>
      isImprovementEligible ? 'IMPROVEMENT' : 'REGULAR';

  List<CourseSectionDto> editableOpenSections(
    bool Function(int phase) canEditPhase,
  ) => List.unmodifiable(
    sections.where(
      (section) =>
          section.status.trim().toUpperCase() == 'OPEN' &&
          canEditPhase(section.teachingPhase),
    ),
  );

  String? blockingExplanation({
    required bool alreadyEnrolledInTerm,
    required bool Function(int phase) canEditPhase,
  }) {
    if (alreadyEnrolledInTerm) {
      return 'Học phần đã được đăng ký trong học kỳ này.';
    }
    if (!isBackendCategoryEligible) {
      final msg = reason?.trim();
      if (msg != null && msg.isNotEmpty) return msg;
      return switch (state) {
        CourseAcademicState.inProgress =>
          'Môn đang học hoặc đang chờ công bố điểm.',
        CourseAcademicState.passed => 'Môn đã tích lũy.',
        CourseAcademicState.notStarted =>
          'Chưa đủ điều kiện đăng ký trong học kỳ này.',
        CourseAcademicState.failed => 'Chưa đủ điều kiện đăng ký học lại.',
        CourseAcademicState.unknown => 'Chưa xác định được điều kiện học phần.',
      };
    }
    final openEditable = editableOpenSections(canEditPhase);
    if (openEditable.isEmpty) {
      return sections.isEmpty
          ? 'Chưa có lớp học phần đang mở trong đợt này.'
          : 'Không có lớp học phần thuộc đợt giảng dạy được phép chỉnh sửa.';
    }
    return null;
  }

  bool matchesQuery(String rawQuery) {
    final q = normalizeRegistrationSearch(rawQuery);
    if (q.isEmpty) return true;
    if (normalizeRegistrationSearch(courseCode).contains(q) ||
        normalizeRegistrationSearch(courseName).contains(q)) {
      return true;
    }
    return sections.any(
      (section) =>
          normalizeRegistrationSearch(section.sectionCode).contains(q) ||
          normalizeRegistrationSearch(section.lecturerName ?? '').contains(q),
    );
  }
}

class RegistrationKnowledgeBlock {
  const RegistrationKnowledgeBlock({
    required this.key,
    required this.title,
    required this.order,
    required this.totalCredits,
    required this.courses,
  });

  final String key;
  final String title;
  final int order;
  final int totalCredits;
  final List<RegistrationPlanCourseItem> courses;
}

class RegistrationPlanSnapshot {
  const RegistrationPlanSnapshot({
    required this.termId,
    required this.plannedSemester,
    required this.planResolutionStatus,
    this.planResolutionMessage,
    required this.registrationOpen,
    required this.maxAllowedCredits,
    required this.registeredCredits,
    required this.courses,
    required this.curriculumCourseIds,
    required this.curriculumCourseCodes,
  });

  final int termId;
  final int? plannedSemester;
  final String planResolutionStatus;
  final String? planResolutionMessage;
  final bool registrationOpen;
  final double maxAllowedCredits;
  final double registeredCredits;
  final List<RegistrationPlanCourseItem> courses;
  final Set<int> curriculumCourseIds;
  final Set<String> curriculumCourseCodes;

  bool get isPlanResolved =>
      planResolutionStatus.trim().toUpperCase() == 'RESOLVED' &&
      plannedSemester != null;

  List<RegistrationPlanCourseItem> get plannedCourses =>
      List.unmodifiable(courses.where((course) => course.isPlannedCourse));

  List<RegistrationPlanCourseItem> get retakeCourses =>
      List.unmodifiable(courses.where((course) => course.isRetakeEligible));

  List<RegistrationPlanCourseItem> get advancedCourses =>
      List.unmodifiable(courses.where((course) => course.isAdvancedEligible));

  bool containsCurriculumCourse({int? courseId, required String courseCode}) {
    if (courseId != null &&
        courseId > 0 &&
        curriculumCourseIds.contains(courseId)) {
      return true;
    }
    final normalizedCode = normalizeCourseCodeKey(courseCode);
    return normalizedCode.isNotEmpty &&
        curriculumCourseCodes.contains(normalizedCode);
  }
}

class SelectedRegistrationItem {
  const SelectedRegistrationItem({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.section,
    required this.enrollmentType,
  });

  final int courseId;
  final String courseCode;
  final String courseName;
  final int credits;
  final CourseSectionDto section;
  final String enrollmentType;
}

enum BatchItemOutcomeKind { succeeded, rejected, uncertain, skipped }

class BatchRegistrationItemResult {
  const BatchRegistrationItemResult({
    required this.item,
    required this.kind,
    required this.message,
    this.enrollment,
  });

  final SelectedRegistrationItem item;
  final BatchItemOutcomeKind kind;
  final String message;
  final StudentEnrollmentDto? enrollment;
}

class BatchRegistrationSummary {
  const BatchRegistrationSummary({
    required this.results,
    this.stoppedByUncertainty = false,
  });

  final List<BatchRegistrationItemResult> results;
  final bool stoppedByUncertainty;

  List<BatchRegistrationItemResult> get succeeded => List.unmodifiable(
    results.where((r) => r.kind == BatchItemOutcomeKind.succeeded),
  );

  List<BatchRegistrationItemResult> get failedOrStopped => List.unmodifiable(
    results.where((r) => r.kind != BatchItemOutcomeKind.succeeded),
  );
}

class OutsideCurriculumSearchItem {
  const OutsideCurriculumSearchItem({
    required this.source,
  });

  final RegistrationSectionSearchItemDto source;

  CourseSectionDto get section => source.section;
  bool get isInStudentCurriculum => source.isInCurriculum;
  bool get canAttemptRegistration => source.canAttemptRegistration;
  String? get reasonCode => source.reasonCode;
  String? get reason => source.reason;
}

String normalizeCourseCodeKey(String raw) => raw.trim().toUpperCase();

/// Merges authoritative [StudentRegistrationPlanDto] with optional F23
/// [AcademicProgressDetails] (knowledge block metadata and official scores).
/// Matching prioritizes `courseId` and falls back to non-ambiguous normalized
/// `courseCode` only when `courseId` does not match.
RegistrationPlanSnapshot buildRegistrationPlanSnapshot({
  required StudentRegistrationPlanDto dto,
  AcademicProgressDetails? progress,
  List<CourseSectionDto> availableSectionsFallback = const [],
}) {
  final f23ById = <int, AcademicCourseProgress>{};
  final f23ByCode = <String, AcademicCourseProgress>{};
  final duplicateCodes = <String>{};

  for (final p in progress?.courses ?? const <AcademicCourseProgress>[]) {
    final id = p.courseId;
    if (id != null && id > 0 && !f23ById.containsKey(id)) {
      f23ById[id] = p;
    }
    final codeKey = normalizeCourseCodeKey(p.code);
    if (codeKey.isEmpty) continue;
    if (f23ByCode.containsKey(codeKey)) {
      duplicateCodes.add(codeKey);
    } else {
      f23ByCode[codeKey] = p;
    }
  }
  for (final dup in duplicateCodes) {
    f23ByCode.remove(dup);
  }

  final fallbackByCourseId = <int, List<CourseSectionDto>>{};
  for (final sec in availableSectionsFallback) {
    (fallbackByCourseId[sec.courseId] ??= <CourseSectionDto>[]).add(sec);
  }

  final curriculumIds = <int>{...f23ById.keys};
  final curriculumCodes = <String>{
    for (final p in progress?.courses ?? const <AcademicCourseProgress>[])
      if (normalizeCourseCodeKey(p.code).isNotEmpty)
        normalizeCourseCodeKey(p.code),
  };

  final mergedCourses = <RegistrationPlanCourseItem>[];
  for (final planCourse in dto.courses) {
    if (planCourse.courseId > 0) {
      curriculumIds.add(planCourse.courseId);
    }
    final codeKey = normalizeCourseCodeKey(planCourse.courseCode);
    if (codeKey.isNotEmpty) {
      curriculumCodes.add(codeKey);
    }

    final matchedF23 =
        (planCourse.courseId > 0 ? f23ById[planCourse.courseId] : null) ??
        (codeKey.isNotEmpty ? f23ByCode[codeKey] : null);

    final double? score =
        matchedF23 != null &&
            matchedF23.scoreStatus.trim().toUpperCase() == 'AVAILABLE' &&
            matchedF23.score != null &&
            matchedF23.score!.isFinite
        ? matchedF23.score
        : null;

    final sections = planCourse.sections.isNotEmpty
        ? planCourse.sections
        : (fallbackByCourseId[planCourse.courseId] ??
              const <CourseSectionDto>[]);

    mergedCourses.add(
      RegistrationPlanCourseItem(
        courseId: planCourse.courseId,
        courseCode: planCourse.courseCode,
        courseName: planCourse.courseName,
        credits: planCourse.credits,
        curriculumSemester: planCourse.curriculumSemester,
        isInCurrentPlan: planCourse.isInCurrentPlan,
        isRequired: planCourse.isRequired,
        state: CourseAcademicState.fromRaw(planCourse.status),
        rawStatus: planCourse.status,
        registrationCategory: planCourse.registrationCategory,
        reasonCode: planCourse.reasonCode,
        reason: planCourse.reason,
        sections: List.unmodifiable(sections),
        groupCode: matchedF23?.groupCode,
        groupName: matchedF23?.groupName,
        groupOrder: matchedF23?.groupOrder,
        itemOrder: matchedF23?.itemOrder,
        displayScore: score,
      ),
    );
  }

  return RegistrationPlanSnapshot(
    termId: dto.term.id ?? 0,
    plannedSemester: dto.plannedSemester,
    planResolutionStatus: dto.planResolutionStatus,
    planResolutionMessage: dto.planResolutionMessage,
    registrationOpen: dto.registrationOpen,
    maxAllowedCredits: dto.maxAllowedCredits,
    registeredCredits: dto.registeredCredits,
    courses: List.unmodifiable(mergedCourses),
    curriculumCourseIds: Set.unmodifiable(curriculumIds),
    curriculumCourseCodes: Set.unmodifiable(curriculumCodes),
  );
}

List<RegistrationKnowledgeBlock> groupCoursesByKnowledgeBlock(
  List<RegistrationPlanCourseItem> courses,
) {
  const ungroupedOrder = 0x7fffffff;
  final buckets = <String, List<RegistrationPlanCourseItem>>{};
  final titles = <String, String>{};
  final orders = <String, int>{};

  for (final course in courses) {
    final code = course.groupCode?.trim() ?? '';
    final name = course.groupName?.trim() ?? '';
    final hasGroup = code.isNotEmpty || name.isNotEmpty;
    final key = hasGroup
        ? (code.isNotEmpty ? 'code:$code' : 'name:$name')
        : '__ungrouped__';
    final title = name.isNotEmpty
        ? name
        : code.isNotEmpty
        ? 'Khối kiến thức $code'
        : 'Học phần chương trình đào tạo';
    (buckets[key] ??= <RegistrationPlanCourseItem>[]).add(course);
    titles.putIfAbsent(key, () => title);
    final candidateOrder = course.groupOrder ?? ungroupedOrder;
    final currentOrder = orders[key];
    if (currentOrder == null || candidateOrder < currentOrder) {
      orders[key] = candidateOrder;
    }
  }

  final keys = buckets.keys.toList()
    ..sort((a, b) {
      final byOrder = (orders[a] ?? ungroupedOrder).compareTo(
        orders[b] ?? ungroupedOrder,
      );
      if (byOrder != 0) return byOrder;
      return (titles[a] ?? '').compareTo(titles[b] ?? '');
    });

  const romans = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'];
  final blocks = <RegistrationKnowledgeBlock>[];
  for (var i = 0; i < keys.length; i++) {
    final key = keys[i];
    final list = List<RegistrationPlanCourseItem>.from(buckets[key]!)
      ..sort((a, b) {
        final byOrder = (a.itemOrder ?? ungroupedOrder).compareTo(
          b.itemOrder ?? ungroupedOrder,
        );
        if (byOrder != 0) return byOrder;
        final bySem = a.curriculumSemester.compareTo(b.curriculumSemester);
        if (bySem != 0) return bySem;
        return a.courseCode.compareTo(b.courseCode);
      });
    final totalCredits = list.fold<int>(0, (sum, item) => sum + item.credits);
    final baseTitle = (titles[key] ?? 'Học phần chương trình đào tạo')
        .toUpperCase();
    final prefix = keys.length > 1 && i < romans.length ? '${romans[i]}. ' : '';
    final alreadyHasPrefix = RegExp(r'^[IVX]+\.\s').hasMatch(baseTitle);
    blocks.add(
      RegistrationKnowledgeBlock(
        key: key,
        title: '${alreadyHasPrefix ? '' : prefix}$baseTitle',
        order: orders[key] ?? ungroupedOrder,
        totalCredits: totalCredits,
        courses: List.unmodifiable(list),
      ),
    );
  }
  return List.unmodifiable(blocks);
}

bool canSelectSectionForRegistration(
  CourseSectionDto section, {
  required bool Function(int phase) canEditPhase,
}) {
  return section.status.trim().toUpperCase() == 'OPEN' &&
      !isSectionFull(section) &&
      canEditPhase(section.teachingPhase);
}

String formatCompactSectionSchedule(CourseSectionDto section) {
  if (section.timetable.isEmpty) {
    return 'Chưa xếp lịch · Đợt ${section.teachingPhase}';
  }
  final parts = <String>[];
  for (final slot in section.timetable) {
    final day = slot.dayOfWeek == 7
        ? 'CN'
        : (slot.dayOfWeek >= 1 && slot.dayOfWeek <= 6
              ? 'Thứ ${slot.dayOfWeek + 1}'
              : 'Thứ ${slot.dayOfWeek}');
    final isOnline = section.deliveryMode.toUpperCase() == 'ONLINE';
    final room = slot.room.trim();
    final roomPart = isOnline
        ? ', Trực tuyến'
        : (room.isNotEmpty ? ', $room' : '');
    parts.add('$day, tiết ${slot.startPeriod}-${slot.endPeriod}$roomPart');
  }
  return '${parts.join(' · ')} · Đợt ${section.teachingPhase}';
}

String normalizeRegistrationSearch(String input) {
  final lower = input.trim().toLowerCase();
  if (lower.isEmpty) return '';
  const map = <String, String>{
    'à': 'a',
    'á': 'a',
    'ạ': 'a',
    'ả': 'a',
    'ã': 'a',
    'â': 'a',
    'ầ': 'a',
    'ấ': 'a',
    'ậ': 'a',
    'ẩ': 'a',
    'ẫ': 'a',
    'ă': 'a',
    'ằ': 'a',
    'ắ': 'a',
    'ặ': 'a',
    'ẳ': 'a',
    'ẵ': 'a',
    'è': 'e',
    'é': 'e',
    'ẹ': 'e',
    'ẻ': 'e',
    'ẽ': 'e',
    'ê': 'e',
    'ề': 'e',
    'ế': 'e',
    'ệ': 'e',
    'ể': 'e',
    'ễ': 'e',
    'ì': 'i',
    'í': 'i',
    'ị': 'i',
    'ỉ': 'i',
    'ĩ': 'i',
    'ò': 'o',
    'ó': 'o',
    'ọ': 'o',
    'ỏ': 'o',
    'õ': 'o',
    'ô': 'o',
    'ồ': 'o',
    'ố': 'o',
    'ộ': 'o',
    'ổ': 'o',
    'ỗ': 'o',
    'ơ': 'o',
    'ờ': 'o',
    'ớ': 'o',
    'ợ': 'o',
    'ở': 'o',
    'ỡ': 'o',
    'ù': 'u',
    'ú': 'u',
    'ụ': 'u',
    'ủ': 'u',
    'ũ': 'u',
    'ư': 'u',
    'ừ': 'u',
    'ứ': 'u',
    'ự': 'u',
    'ử': 'u',
    'ữ': 'u',
    'ỳ': 'y',
    'ý': 'y',
    'ỵ': 'y',
    'ỷ': 'y',
    'ỹ': 'y',
    'đ': 'd',
  };
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    buffer.write(map[ch] ?? ch);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
}
