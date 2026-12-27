import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/academic_progress_service.dart' show loadItemMemberships;
import '../services/audit_service.dart';
import '../services/curriculum/curriculum_read_service.dart';
import '../services/curriculum/study_roadmap_service.dart';
import '../services/student_registration_service.dart';

/// Chi sinh vien duoc doc CTDT dang duoc gan cho tai khoan cua minh.
class StudentEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<StudyRoadmapResponse?> getMyStudyRoadmap(Session session) async {
    final student = await AccountGuard.findCurrentStudent(session);
    if (student == null) {
      throw AppException(
        code: 'STUDENT_NOT_FOUND',
        message: 'Không tìm thấy hồ sơ sinh viên.',
      );
    }
    return StudyRoadmapService.getByVersion(
      session,
      student.curriculumVersionId,
      specializationId: student.specializationId,
    );
  }

  Future<RegistrationContextDto> getRegistrationContext(Session session) async {
    final studentId = await AccountGuard.requireStudentId(session);
    return StudentRegistrationService.getRegistrationContext(
      session,
      studentId,
    );
  }

  // Serverpod 3.4 generates non-nullable named parameters as required even
  // when Dart declares a default. Nullable keeps older RPC clients working.
  Future<StudentEnrollmentDto> registerSection(
    Session session,
    int sectionId, {
    String? enrollmentType = 'REGULAR',
  }) async {
    final studentId = await AccountGuard.requireStudentId(session);
    final result = await StudentRegistrationService.register(
      session,
      studentId,
      sectionId,
      enrollmentType: enrollmentType ?? 'REGULAR',
    );
    await AuditService.log(
      session,
      action: AuditService.registrationCreated,
      details:
          'Đăng ký lớp ${result.section.sectionCode}'
          '${result.enrollmentType == 'IMPROVEMENT' ? ' (học cải thiện)' : ''}',
    );
    return result;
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
    final result = await StudentRegistrationService.cancel(
      session,
      studentId,
      enrollmentId,
    );
    await AuditService.log(
      session,
      action: AuditService.registrationCancelled,
      details: 'Hủy đăng ký lớp ${result.section.sectionCode}',
    );
    return result;
  }

  Future<StudentEnrollmentDto> switchSection(
    Session session,
    int enrollmentId,
    int targetSectionId,
  ) async {
    final studentId = await AccountGuard.requireStudentId(session);
    final result = await StudentRegistrationService.switchSection(
      session,
      studentId,
      enrollmentId,
      targetSectionId,
    );
    await AuditService.log(
      session,
      action: AuditService.registrationSwitched,
      details:
          'Đổi sang lớp ${result.section.sectionCode} '
          '(đăng ký cũ #$enrollmentId)',
    );
    return result;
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

  /// Lop hoc phan bi huy (SECTION_CANCELLED) cua sinh vien kem ly do neu co.
  /// Chi doc, dung duoc ca khi dot dang ky da dong (canh bao tren Dashboard).
  /// [termId] null = moi hoc ky, moi nhat truoc.
  Future<List<StudentEnrollmentDto>> getMyCancelledSections(
    Session session, {
    int? termId,
  }) async {
    final studentId = await AccountGuard.requireStudentId(session);
    return StudentRegistrationService.listCancelledSections(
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

  /// F27: gom ca mon bi chan; F24 van chi tra mon co lop du dieu kien.
  Future<RegistrationAdvisoryDto> getRegistrationAdvisory(
    Session session,
    int termId,
  ) async {
    final studentId = await AccountGuard.requireStudentId(session);
    return StudentRegistrationService.getRegistrationAdvisory(
      session,
      studentId,
      termId,
    );
  }

  // Giu nguyen ten API va DTO de Flutter khong phai thay doi.
  Future<CurriculumDetailsDto?> getMyCurriculum(Session session) async {
    final student = await AccountGuard.findCurrentStudent(session);
    if (student == null) return null;

    // Student khong duoc tu chon versionId.
    final snapshot = await CurriculumReadService.getByVersion(
      session,
      student.curriculumVersionId,
    );
    if (snapshot == null) return null;
    return snapshot.toStudentDto(
      specializationId: student.specializationId,
      memberships: await loadItemMemberships(session, snapshot.items),
    );
  }
}
