class AdminTermCourse {
  const AdminTermCourse({
    required this.courseId,
    required this.code,
    required this.name,
    required this.credits,
    this.isActive = true,
    this.hasSections = false,
    this.canOpenOnline = false,
  });

  final int courseId;
  final String code;
  final String name;
  final int credits;
  final bool isActive;
  final bool hasSections;
  final bool canOpenOnline;
}
