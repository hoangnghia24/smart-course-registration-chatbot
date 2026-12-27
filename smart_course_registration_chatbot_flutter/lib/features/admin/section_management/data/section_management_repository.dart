import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../course_management/domain/admin_course.dart';
import '../domain/admin_course_section.dart';

abstract class SectionManagementRepository {
  /// Cho biết repository đã kết nối nguồn giảng viên đủ điều kiện theo bộ môn.
  bool get supportsLecturerCatalog => false;

  /// Cho biết repository hỗ trợ tạo hàng loạt lớp học phần qua batch API.
  bool get supportsBatchCreation => false;

  /// Cho biết repository hỗ trợ mở nhiều lớp nháp (DRAFT) cùng lúc.
  bool get supportsBulkOpen => false;

  /// Cho biết repository đã kết nối danh mục phòng học từ Backend (`getRooms`).
  bool get supportsRoomCatalog => false;

  /// Cho biết repository đã kết nối API xem danh sách sinh viên lớp cho Admin (`getRegisteredStudents`).
  bool get supportsAdminStudentList => false;

  Future<AdminSectionPage> getSections({
    int? termId,
    int? teachingPhase,
    int? courseId,
    int? lecturerId,
    String? status,
    String? query,
    int page = 1,
    int pageSize = 20,
  });

  Future<AdminCourseSection> getSectionDetails(int sectionId);

  Future<AdminCourseSection> createSection(AdminCourseSection section);

  Future<List<AdminCourseSection>> createSectionsBatch(
    AdminSectionBatchInput input,
  ) => throw UnsupportedError('Batch section creation is not configured.');

  Future<AdminCourseSection> updateSection(AdminCourseSection section);

  Future<AdminCourseSection> openSection(int sectionId);

  Future<BulkStatusResult> openSections(int termId, List<int> sectionIds) =>
      throw UnsupportedError('Bulk openSections is not configured.');

  Future<AdminCourseSection> closeSection(int sectionId);

  Future<AdminCourseSection> cancelSection(int sectionId, {String? reason});

  Future<List<AdminSectionTermOption>> getTerms();

  Future<List<AdminSectionCourseOption>> getTermCourses(int termId);

  Future<List<AdminSectionCourseOption>> getCoursesPage({
    int page = 1,
    int pageSize = 50,
  });

  Future<List<AdminSectionCourseOption>> searchCourses({
    required String query,
    int page = 1,
    int pageSize = 50,
  });

  /// Danh sách giảng viên đủ điều kiện dạy môn [courseId] trong học kỳ [termId]
  /// theo đúng thứ tự ưu tiên từ Backend.
  Future<List<AdminSectionLecturerOption>> getEligibleLecturers({
    required int courseId,
    required int termId,
  }) async => const [];

  /// Giữ lại cho tương thích ngược với stub cũ (không còn được F11 sử dụng).
  Future<List<AdminSectionLecturerOption>> getLecturers() async => const [];

  /// Danh sách phòng học đang hoạt động từ Backend (`courseSection.getRooms`).
  Future<List<AdminRoomOption>> getRooms() async => const [];

  /// Danh sách sinh viên đã đăng ký lớp học phần (gồm cả `ENROLLED` và `COMPLETED`).
  Future<List<AdminRegisteredStudent>> getRegisteredStudents(int sectionId) =>
      throw UnsupportedError('getRegisteredStudents RPC chưa được cấu hình.');
}

/// Contract cấu hình bộ môn cho giảng viên dành riêng cho Admin (TASK 25.2).
/// Tái sử dụng model [AdminDepartment] từ TASK 25.1.
abstract interface class LecturerDepartmentRepository {
  bool get supportsLecturerDepartmentManagement;

  Future<AdminLecturerPage> getLecturersPage({
    String? query,
    int page = 1,
    int pageSize = 20,
  });

  Future<List<AdminDepartment>> getDepartments();

  Future<AdminManagedLecturer> setLecturerDepartment({
    required int lecturerId,
    required int? departmentId,
  });
}

/// Contract mở rộng Giai đoạn 3 (mục 3.4): lập kế hoạch, sửa bản nháp và tạo lớp cả kỳ.
abstract interface class TermSectionPlanningRepository {
  bool get supportsTermSectionPlanning;

  Future<TermSectionPlanResult> previewTermSections(
    TermSectionPlanInput input,
  );

  Future<TermSectionPlanResult> validateTermSections(
    TermSectionDraftInput draft,
  );

  Future<DraftLecturerOptionsDto> getDraftLecturerOptions(
    TermSectionDraftInput draft,
    String planKey,
  );

  Future<TermSectionPlanResult> createTermSections(
    TermSectionDraftInput draft,
  );
}
