import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/curriculum/curriculum_admin_service.dart';

/// API Admin CTDT: doc va luu ban nhap (saveDraftVersion). Khong cung cap
/// tao/cong bo/luu tru/xoa phien ban hay gan CTDT cho sinh vien.
class CurriculumAdminEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<void> _requireAdmin(Session session) async {
    await AccountGuard.requireAdminId(session);
  }

  Future<List<AdminCurriculumDto>> listCurriculums(
    Session session,
    String query,
  ) async {
    await _requireAdmin(session);
    return CurriculumAdminService.listCurriculums(session, query: query);
  }

  Future<AdminCurriculumVersionDetailDto> getVersion(
    Session session,
    int versionId,
  ) async {
    await _requireAdmin(session);
    return CurriculumAdminService.getVersionDetail(session, versionId);
  }

  /// Luu ban nhap CTDT: thay toan bo khoi kien thuc va hoc phan cua phien
  /// ban DRAFT. Chong ghi de bang `expectedRevision` (sai -> VERSION_CONFLICT);
  /// phien ban da cong bo/luu tru khong duoc sua.
  Future<AdminCurriculumVersionDetailDto> saveDraftVersion(
    Session session,
    CurriculumDraftInput input,
  ) async {
    final actorId = await AccountGuard.requireAdminId(session);
    return CurriculumAdminService.saveDraft(
      session,
      actorId: actorId,
      input: input,
    );
  }

  /// Chi xem phien ban phu hop theo khoa, khong thuc hien gan.
  Future<AdminCurriculumVersionSummaryDto?> previewVersionForAdmission(
    Session session,
    String curriculumCode,
    int admissionYear,
  ) async {
    await _requireAdmin(session);
    return CurriculumAdminService.previewVersionForAdmission(
      session,
      curriculumCode: curriculumCode,
      admissionYear: admissionYear,
    );
  }

  /// Chi xem phien ban dang gan cho sinh vien.
  Future<StudentCurriculumAssignmentDto> getStudentAssignment(
    Session session,
    String studentCode,
  ) async {
    await _requireAdmin(session);
    return CurriculumAdminService.getStudentAssignment(session, studentCode);
  }
}
