import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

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
    this.gpa4,
    required this.gpaStatus,
    this.academicStatus,
    this.academicStatusLabel,
    required this.courses,
    this.years = const [],
  });

  final int? curriculumVersionId;
  final double? totalCredits;
  final double? earnedCredits;
  final double? remainingCredits;
  final String creditStatus;
  final double? gpa;
  final double? gpa4;
  final String gpaStatus;
  final String? academicStatus;
  final String? academicStatusLabel;
  final List<AcademicCourseProgress> courses;

  /// Điểm trung bình và xếp loại theo năm học, năm mới trước.
  final List<AcademicYearSummaryDto> years;
}

class AcademicCourseProgress {
  const AcademicCourseProgress({
    this.courseId,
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
    this.attempts = const [],
  });

  final int? courseId;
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
  final List<AcademicCourseAttempt> attempts;

  bool get hasComponentGrades =>
      (gradeStatus == 'FINALIZED' || gradeStatus == 'PUBLISHED') &&
      (processScore != null || finalExamScore != null || totalScore != null);
}

/// Một lần học của chính sinh viên, gắn với lớp và học kỳ thực tế.
class AcademicCourseAttempt {
  const AcademicCourseAttempt({
    required this.enrollmentId,
    required this.sectionId,
    required this.sectionCode,
    required this.termId,
    required this.academicYear,
    required this.termName,
    required this.termStartAt,
    this.processScore,
    this.finalExamScore,
    this.totalScore,
    required this.gradeStatus,
    required this.resultStatus,
    this.submittedAt,
  });

  final int enrollmentId;
  final int sectionId;
  final String sectionCode;
  final int termId;
  final String academicYear;
  final String termName;
  final DateTime termStartAt;
  final double? processScore;
  final double? finalExamScore;
  final double? totalScore;
  final String gradeStatus;
  final String resultStatus;
  final DateTime? submittedAt;
}

abstract class AcademicProgressRepository {
  /// Null khi chưa đủ quan hệ sinh viên-CTĐT/dữ liệu hợp lệ theo backend.
  Future<AcademicProgressDetails?> getMyProgress();
}

/// Giao diện tùy chọn đọc kết quả theo học kỳ & trung bình lớp từ `academic.getMyTermAnalytics`.
abstract interface class StudentTermAnalyticsRepository {
  bool get supportsTermAnalytics;
  Future<StudentTermAnalyticsDto> getMyTermAnalytics({int? termId});
}
