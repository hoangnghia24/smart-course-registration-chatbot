/// Domain models cho chức năng Lộ trình học tập toàn khóa (API Contract V1.1).
///
/// Tách biệt hoàn toàn khỏi Serverpod DTO và giao diện gợi ý đăng ký F24.
/// Toàn bộ trường dữ liệu chỉ phản ánh 1:1 dữ liệu Backend trả về, không tự
/// tính tổng tín chỉ toàn khóa và không tự suy diễn quan hệ học phần.
class StudyRoadmap {
  const StudyRoadmap({
    required this.program,
    required this.semesters,
  });

  final StudyRoadmapProgramInfo program;
  final List<StudyRoadmapSemesterInfo> semesters;
}

class StudyRoadmapProgramInfo {
  const StudyRoadmapProgramInfo({
    this.curriculumId,
    required this.curriculumCode,
    required this.curriculumName,
    this.majorCode,
    this.majorName,
    this.curriculumVersionId,
    this.curriculumVersionCode,
    this.effectiveYear,
    this.facultyName,
    this.totalCredits,
    this.specializationName,
  });

  final int? curriculumId;
  final String curriculumCode;
  final String curriculumName;
  final String? majorCode;
  final String? majorName;
  final int? curriculumVersionId;
  final String? curriculumVersionCode;
  final int? effectiveYear;
  final String? facultyName;
  final int? totalCredits;
  final String? specializationName;
}

class StudyRoadmapSemesterInfo {
  const StudyRoadmapSemesterInfo({
    required this.semesterNumber,
    this.semesterCode,
    required this.semesterTitle,
    this.requiredCourses = const [],
    this.electiveGroups = const [],
  });

  final int semesterNumber;
  final String? semesterCode;
  final String semesterTitle;
  final List<StudyRoadmapCourseInfo> requiredCourses;
  final List<StudyRoadmapElectiveGroupInfo> electiveGroups;

  bool get isEmpty => requiredCourses.isEmpty && electiveGroups.isEmpty;

  bool get hasAnyCourse =>
      requiredCourses.isNotEmpty ||
      electiveGroups.any((group) => group.courses.isNotEmpty);

  int get totalCourseCount =>
      requiredCourses.length +
      electiveGroups.fold<int>(0, (sum, group) => sum + group.courses.length);

  int get requiredCreditsSum =>
      requiredCourses.fold<int>(0, (sum, course) => sum + course.credits);
}

class StudyRoadmapElectiveGroupInfo {
  const StudyRoadmapElectiveGroupInfo({
    this.groupId,
    this.groupCode,
    required this.groupName,
    this.requiredCredits,
    this.minCourses,
    this.selectionNote,
    this.displayOrder,
    this.courses = const [],
  });

  final int? groupId;
  final String? groupCode;
  final String groupName;
  final int? requiredCredits;
  final int? minCourses;
  final String? selectionNote;
  final int? displayOrder;
  final List<StudyRoadmapCourseInfo> courses;

  /// Tổng tín chỉ của danh mục môn được liệt kê để lựa chọn (chỉ phục vụ hiển
  /// thị dạng "Chọn X/Y tín chỉ", tuyệt đối KHÔNG phải định mức phải tích lũy).
  int get listedCatalogCredits =>
      courses.fold<int>(0, (sum, course) => sum + course.credits);
}

class StudyRoadmapCourseInfo {
  const StudyRoadmapCourseInfo({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    this.theoryPeriods,
    this.practicePeriods,
    this.displayOrder,
    this.countsTowardDegree = true,
    this.prerequisiteCourses = const [],
    this.priorCourses = const [],
    this.equivalentCourses = const [],
  });

  final int courseId;
  final String courseCode;
  final String courseName;
  final int credits;

  /// Số tiết lý thuyết (LT), không phải số tín chỉ.
  final int? theoryPeriods;

  /// Số tiết thực hành (TH), không phải số tín chỉ.
  final int? practicePeriods;

  final int? displayOrder;

  /// false: môn không tính vào tín chỉ tốt nghiệp (GDTC, GDQP, chuyên đề).
  final bool countsTowardDegree;
  final List<StudyRoadmapCourseRef> prerequisiteCourses;
  final List<StudyRoadmapCourseRef> priorCourses;
  final List<StudyRoadmapCourseRef> equivalentCourses;
}

class StudyRoadmapCourseRef {
  const StudyRoadmapCourseRef({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
  });

  final int courseId;
  final String courseCode;
  final String courseName;

  String get displayLabel {
    final code = courseCode.trim();
    final name = courseName.trim();
    if (code.isNotEmpty && name.isNotEmpty) {
      return '$code - $name';
    }
    return code.isNotEmpty ? code : name;
  }
}
