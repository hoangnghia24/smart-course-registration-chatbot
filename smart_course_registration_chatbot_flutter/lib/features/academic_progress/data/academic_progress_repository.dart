/// Dữ liệu hiển thị F23 được ánh xạ từ API AcademicProgressDto.
/// Các số liệu không có từ backend giữ null, KHÔNG gán giá trị mẫu.
class AcademicProgressDetails {
  const AcademicProgressDetails({
    this.curriculumVersionId,
    this.totalCredits,
    this.earnedCredits,
    this.remainingCredits,
    required this.creditStatus,
    this.gpa,
    required this.gpaStatus,
    required this.courses,
  });

  final int? curriculumVersionId;
  final double? totalCredits;
  final double? earnedCredits;
  final double? remainingCredits;
  final String creditStatus;
  final double? gpa;
  final String gpaStatus;
  final List<AcademicCourseProgress> courses;
}

class AcademicCourseProgress {
  const AcademicCourseProgress({
    required this.code,
    required this.name,
    required this.credits,
    this.semester,
    required this.isRequired,
    this.groupCode,
    this.groupName,
    this.groupOrder,
    this.itemOrder,
    required this.status,
    this.statusDetail,
    this.score,
    required this.scoreStatus,
    this.processScore,
    this.finalExamScore,
    this.totalScore,
    this.gradeStatus,
    this.submittedAt,
  });

  final String code;
  final String name;
  final int credits;
  final int? semester;
  final bool isRequired;
  final String? groupCode;
  final String? groupName;
  final int? groupOrder;
  final int? itemOrder;

  /// PASSED / FAILED / IN_PROGRESS / NOT_STARTED.
  final String status;
  final String? statusDetail;
  final double? score;

  /// AVAILABLE / NOT_PUBLISHED / NO_DATA / POLICY_PENDING.
  final String scoreStatus;

  /// Ba thành phần điểm khi giảng viên đã nhập (FINALIZED) hoặc đã công bố (PUBLISHED).
  final double? processScore;
  final double? finalExamScore;
  final double? totalScore;

  /// FINALIZED / PUBLISHED (null nếu chưa nhập hoặc nháp).
  final String? gradeStatus;
  final DateTime? submittedAt;

  bool get hasComponentGrades =>
      (gradeStatus == 'FINALIZED' || gradeStatus == 'PUBLISHED') &&
      (processScore != null || finalExamScore != null || totalScore != null);
}

abstract class AcademicProgressRepository {
  /// Null khi chưa đủ quan hệ sinh viên-CTĐT/dữ liệu hợp lệ theo backend.
  Future<AcademicProgressDetails?> getMyProgress();
}
