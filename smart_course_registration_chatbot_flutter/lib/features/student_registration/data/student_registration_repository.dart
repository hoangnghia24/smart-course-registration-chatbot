import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

abstract interface class StudentRegistrationRepository {
  Future<RegistrationContextDto> getRegistrationContext();

  Future<List<StudentEnrollmentDto>> getMyRegistrations(int termId);

  Future<List<CourseSectionDto>> getAvailableSections(int termId);

  Future<StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  );

  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId);
}
