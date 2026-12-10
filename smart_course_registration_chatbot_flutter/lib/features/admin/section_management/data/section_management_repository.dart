import '../domain/admin_course_section.dart';

abstract class SectionManagementRepository {
  /// Backend hiện chưa cung cấp API danh mục giảng viên chính thức cho Admin.
  /// Trả về `false` ở Serverpod implementation để vô hiệu hóa thao tác tạo mới
  /// cần chọn giảng viên mới mà không dùng dữ liệu giả hay nhập tay Lecturer ID.
  bool get supportsLecturerCatalog => false;

  /// Backend hiện chỉ cho phép Giảng viên phụ trách gọi `getRegisteredStudents`.
  /// Admin không được phép gọi API này.
  bool get supportsAdminStudentList => false;

  Future<AdminSectionPage> getSections({
    int? termId,
    int? teachingPhase,
    int? courseId,
    int? lecturerId,
    String? status,
    int page = 1,
    int pageSize = 20,
  });

  Future<AdminCourseSection> getSectionDetails(int sectionId);

  Future<AdminCourseSection> createSection(AdminCourseSection section);

  Future<AdminCourseSection> updateSection(AdminCourseSection section);

  Future<AdminCourseSection> openSection(int sectionId);

  Future<AdminCourseSection> closeSection(int sectionId);

  Future<AdminCourseSection> cancelSection(int sectionId);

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

  /// Danh mục giảng viên (chỉ trả về khi Backend có API chính thức hoặc trong test).
  Future<List<AdminSectionLecturerOption>> getLecturers() async => const [];
}
