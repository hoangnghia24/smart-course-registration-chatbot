/// Domain model Flutter cho danh mục môn học (F06).
/// Không phụ thuộc lớp CourseDto được sinh bởi Serverpod.
class AdminCourse {
  final int? id;
  final String code;
  final String name;
  final int credits;
  final String? description;
  final bool isActive;
  final bool? onlineAllowed;

  const AdminCourse({
    this.id,
    required this.code,
    required this.name,
    required this.credits,
    this.description,
    this.isActive = true,
    this.onlineAllowed,
  });
}

/// Domain model Flutter cho bộ môn phụ trách môn học (TASK 25.1).
class AdminDepartment {
  final int id;
  final String code;
  final String name;
  final int lecturerCount;
  final int courseCount;

  const AdminDepartment({
    required this.id,
    required this.code,
    required this.name,
    this.lecturerCount = 0,
    this.courseCount = 0,
  });

  String get label => '$code · $name';
}
