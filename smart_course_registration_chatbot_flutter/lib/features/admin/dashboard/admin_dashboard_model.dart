/// Aggregate values for the Admin overview. Null means the Backend has not
/// supplied an authoritative value; zero is a real measured value.
class AdminDashboardSummary {
  const AdminDashboardSummary({
    required this.termId,
    this.studentCount,
    this.lecturerCount,
    this.courseCount,
    this.curriculumCount,
    this.sectionCountsByStatus,
    this.officialEnrollmentCount,
    this.totalCapacity,
    this.occupancyBuckets,
    this.registrationStatus,
  });

  final int? termId;
  final int? studentCount;
  final int? lecturerCount;
  final int? courseCount;
  final int? curriculumCount;
  final Map<String, int>? sectionCountsByStatus;
  final int? officialEnrollmentCount;
  final int? totalCapacity;
  final Map<String, int>? occupancyBuckets;
  final String? registrationStatus;

  int? get sectionCount => sectionCountsByStatus?.values.fold<int>(
    0,
    (sum, count) => sum + count,
  );

  double? get fillRatio =>
      officialEnrollmentCount == null ||
          totalCapacity == null ||
          totalCapacity! <= 0
      ? null
      : officialEnrollmentCount! / totalCapacity!;
}

class AdminDashboardTerm {
  const AdminDashboardTerm({
    required this.id,
    required this.academicYear,
    required this.name,
    required this.status,
    this.round1SeniorStartAt,
    this.round1JuniorStartAt,
    this.round1EndAt,
    this.round2SeniorStartAt,
    this.round2JuniorStartAt,
    this.round2EndAt,
  });

  final int id;
  final String academicYear;
  final String name;
  final String status;
  final DateTime? round1SeniorStartAt, round1JuniorStartAt, round1EndAt;
  final DateTime? round2SeniorStartAt, round2JuniorStartAt, round2EndAt;

  String get label => '$academicYear · $name';
}
