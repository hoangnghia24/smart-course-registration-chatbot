import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/curriculum/curriculum_read_service.dart';
import '../services/student_registration_service.dart';

/// Chi sinh vien duoc doc CTDT dang duoc gan cho tai khoan cua minh.
class StudentEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<RegistrationContextDto> getRegistrationContext(Session session) async {
    await AccountGuard.requireStudentId(session);
    return StudentRegistrationService.getRegistrationContext(session);
  }

  // Serverpod 3.4 generates non-nullable named parameters as required even
  // when Dart declares a default. Nullable keeps older RPC clients working.
  Future<StudentEnrollmentDto> registerSection(
    Session session,
    int sectionId, {
    String? enrollmentType = 'REGULAR',
  }) async {
    final studentId = await AccountGuard.requireStudentId(session);
    return StudentRegistrationService.register(
      session,
      studentId,
      sectionId,
      enrollmentType: enrollmentType ?? 'REGULAR',
    );
  }

  Future<StudentRegistrationPlanDto> getRegistrationPlan(
    Session session,
    int termId,
  ) async {
    final studentId = await AccountGuard.requireStudentId(session);
    return StudentRegistrationService.getRegistrationPlan(
      session,
      studentId,
      termId,
    );
  }

  Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    Session session,
    int sectionId, {
    String? enrollmentType = 'REGULAR',
  }) async {
    final studentId = await AccountGuard.requireStudentId(session);
    return StudentRegistrationService.checkRegistrationEligibility(
      session,
      studentId,
      sectionId,
      enrollmentType: enrollmentType ?? 'REGULAR',
    );
  }

  Future<StudentEnrollmentDto> cancelRegistration(
    Session session,
    int enrollmentId,
  ) async {
    final studentId = await AccountGuard.requireStudentId(session);
    return StudentRegistrationService.cancel(session, studentId, enrollmentId);
  }

  Future<StudentEnrollmentDto> switchSection(
    Session session,
    int enrollmentId,
    int targetSectionId,
  ) async {
    final studentId = await AccountGuard.requireStudentId(session);
    return StudentRegistrationService.switchSection(
      session,
      studentId,
      enrollmentId,
      targetSectionId,
    );
  }

  Future<List<StudentEnrollmentDto>> getMyRegistrations(
    Session session, {
    int? termId,
  }) async {
    final studentId = await AccountGuard.requireStudentId(session);
    return StudentRegistrationService.listRegistrations(
      session,
      studentId,
      termId: termId,
    );
  }

  Future<List<StudentEnrollmentDto>> getMyTimetable(
    Session session,
    int termId,
  ) async {
    final studentId = await AccountGuard.requireStudentId(session);
    return StudentRegistrationService.timetable(session, studentId, termId);
  }

  Future<List<RegistrationRecommendationDto>> getRegistrationRecommendations(
    Session session,
    int termId,
  ) async {
    final studentId = await AccountGuard.requireStudentId(session);
    return StudentRegistrationService.recommendCourses(
      session,
      studentId,
      termId,
    );
  }

  // Giu nguyen ten API va DTO de Flutter khong phai thay doi.
  Future<CurriculumDetailsDto?> getMyCurriculum(Session session) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.student},
    );

    final student = await Student.db.findFirstRow(
      session,
      where: (t) => t.userAccountId.equals(account.id!),
    );
    if (student == null) return null;

    // Student khong duoc tu chon versionId.
    final snapshot = await CurriculumReadService.getByVersion(
      session,
      student.curriculumVersionId,
    );
    return snapshot?.toStudentDto();
  }
}
