import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import 'student_registration_repository.dart';

class ServerpodStudentRegistrationRepository
    implements StudentRegistrationRepository {
  const ServerpodStudentRegistrationRepository(this.client);

  final Client client;

  @override
  Future<RegistrationContextDto> getRegistrationContext() =>
      client.student.getRegistrationContext();

  @override
  Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  }) {
    if (sectionId <= 0) {
      throw ArgumentError.value(
        sectionId,
        'sectionId',
        'Phải là ID lớp học phần hợp lệ',
      );
    }
    return client.student.checkRegistrationEligibility(
      sectionId,
      enrollmentType: enrollmentType,
    );
  }

  @override
  Future<StudentEnrollmentDto> registerSection(
    int sectionId, {
    String? enrollmentType,
  }) {
    if (sectionId <= 0) {
      throw ArgumentError.value(
        sectionId,
        'sectionId',
        'Phải là ID lớp học phần hợp lệ',
      );
    }
    return client.student.registerSection(
      sectionId,
      enrollmentType: enrollmentType,
    );
  }

  @override
  Future<List<StudentEnrollmentDto>> getMyRegistrations(int termId) {
    if (termId <= 0) {
      throw ArgumentError.value(termId, 'termId', 'Phải là ID học kỳ hợp lệ');
    }
    return client.student.getMyRegistrations(termId: termId);
  }

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) {
    if (termId <= 0) {
      throw ArgumentError.value(termId, 'termId', 'Phải là ID học kỳ hợp lệ');
    }
    return client.courseSection.getAvailableSections(termId: termId);
  }

  @override
  Future<StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  ) {
    if (enrollmentId <= 0) {
      throw ArgumentError.value(
        enrollmentId,
        'enrollmentId',
        'Phải là ID đăng ký hợp lệ',
      );
    }
    if (targetSectionId <= 0) {
      throw ArgumentError.value(
        targetSectionId,
        'targetSectionId',
        'Phải là ID lớp học phần đích hợp lệ',
      );
    }
    return client.student.switchSection(enrollmentId, targetSectionId);
  }

  @override
  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId) {
    if (enrollmentId <= 0) {
      throw ArgumentError.value(
        enrollmentId,
        'enrollmentId',
        'Phải là ID đăng ký hợp lệ',
      );
    }
    return client.student.cancelRegistration(enrollmentId);
  }
}
