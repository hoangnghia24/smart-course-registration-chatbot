import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

abstract interface class StudentRegistrationRepository {
  Future<RegistrationContextDto> getRegistrationContext();

  Future<StudentRegistrationPlanDto> getRegistrationPlan(int termId);

  Future<List<CourseDto>> searchCatalogCourses(
    String query, {
    int page = 1,
    int pageSize = 50,
  });

  Future<RegistrationSectionSearchPageDto> searchAvailableSections(
    int termId,
    String query, {
    String scope = 'OUTSIDE_CURRICULUM',
    int page = 1,
    int pageSize = 20,
  });

  Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  });

  Future<StudentEnrollmentDto> registerSection(
    int sectionId, {
    String? enrollmentType,
  });

  Future<List<StudentEnrollmentDto>> getMyRegistrations(int termId);

  Future<List<CourseSectionDto>> getAvailableSections(int termId);

  Future<StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  );

  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId);
}

/// Giao diện tùy chọn đọc danh sách lớp học phần bị hủy của sinh viên
/// (`student.getMyCancelledSections`), hoạt động độc lập với cửa sổ đăng ký.
abstract interface class StudentCancelledSectionsRepository {
  bool get supportsCancelledSections;

  Future<List<StudentEnrollmentDto>> getMyCancelledSections({int? termId});
}
