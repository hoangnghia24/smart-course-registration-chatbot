import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import 'student_registration_repository.dart';

class ServerpodStudentRegistrationRepository
    implements
        StudentRegistrationRepository,
        StudentCancelledSectionsRepository {
  const ServerpodStudentRegistrationRepository(this.client);

  final Client client;

  @override
  Future<RegistrationSectionSearchPageDto> searchAvailableSections(
    int termId,
    String query, {
    String scope = 'OUTSIDE_CURRICULUM',
    int page = 1,
    int pageSize = 20,
  }) {
    if (termId <= 0) {
      throw ArgumentError.value(termId, 'termId', 'Phải là ID học kỳ hợp lệ');
    }
    if (!const {'OUTSIDE_CURRICULUM', 'IN_CURRICULUM', 'ALL'}.contains(scope)) {
      throw ArgumentError.value(
        scope,
        'scope',
        'Phạm vi tìm kiếm không hợp lệ',
      );
    }
    if (page < 1 || pageSize < 1 || pageSize > 100) {
      throw ArgumentError.value(
        page,
        'page',
        'Thông tin phân trang không hợp lệ',
      );
    }
    return client.courseSection.searchAvailableSections(
      termId: termId,
      query: query.trim(),
      scope: scope,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<RegistrationContextDto> getRegistrationContext() =>
      client.student.getRegistrationContext();

  @override
  Future<StudentRegistrationPlanDto> getRegistrationPlan(int termId) {
    if (termId <= 0) {
      throw ArgumentError.value(termId, 'termId', 'Phải là ID học kỳ hợp lệ');
    }
    return client.student.getRegistrationPlan(termId);
  }

  @override
  Future<List<CourseDto>> searchCatalogCourses(
    String query, {
    int page = 1,
    int pageSize = 50,
  }) {
    if (page < 1) {
      throw ArgumentError.value(page, 'page', 'Trang phải từ 1 trở lên');
    }
    if (pageSize < 1 || pageSize > 50) {
      throw ArgumentError.value(
        pageSize,
        'pageSize',
        'Kích thước trang phải trong khoảng 1..50',
      );
    }
    final keyword = query.trim();
    if (keyword.isEmpty) {
      return Future<List<CourseDto>>.value(const []);
    }
    return client.course.searchCourses(keyword, page, pageSize);
  }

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

  @override
  bool get supportsCancelledSections => true;

  @override
  Future<List<StudentEnrollmentDto>> getMyCancelledSections({int? termId}) {
    if (termId != null && termId <= 0) {
      throw ArgumentError.value(termId, 'termId', 'Phải là ID học kỳ hợp lệ');
    }
    return client.student.getMyCancelledSections(termId: termId);
  }
}
