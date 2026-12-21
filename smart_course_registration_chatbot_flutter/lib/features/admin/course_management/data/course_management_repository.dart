import '../domain/admin_course.dart';

/// Contract ứng dụng: UI chỉ giao tiếp qua interface này.
/// Adapter Serverpod thật được triển khai ở bước sau.
abstract interface class CourseManagementRepository {
  /// [isActive] = null lấy mọi trạng thái; lọc trên toàn bộ danh mục.
  Future<List<AdminCourse>> getPage({
    required int page,
    int pageSize = 20,
    bool? isActive,
  });

  Future<List<AdminCourse>> search({
    required String query,
    int page = 1,
    int pageSize = 20,
    bool? isActive,
  });

  Future<AdminCourse> getById(int courseId);

  Future<AdminCourse> create(AdminCourse course);

  Future<AdminCourse> update(AdminCourse course);

  /// Backend hiện dùng deleteCourse(courseId) để soft-delete.
  Future<bool> deactivate(int courseId);
}

/// Contract cấu hình bộ môn phụ trách của môn học (TASK 25.1).
/// Tách riêng khỏi CRUD môn học để độc lập thao tác lưu và bảo toàn các fake F06 cũ.
abstract interface class CourseDepartmentRepository {
  bool get supportsCourseDepartments;

  Future<List<AdminDepartment>> getDepartments();

  Future<List<AdminDepartment>> getCourseDepartments(int courseId);

  Future<List<AdminDepartment>> setCourseDepartments(
    int courseId,
    List<int> departmentIds,
  );
}
