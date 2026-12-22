class AdminAcademicTerm {
  const AdminAcademicTerm({
    this.id,
    required this.academicYear,
    required this.termName,
    required this.status,
    required this.maxCreditsPerTerm,
    required this.startAt,
    required this.endAt,
    this.phase1StartAt,
    this.phase1EndAt,
    this.phase2StartAt,
    this.phase2EndAt,
    this.round1SeniorStartAt,
    this.round1JuniorStartAt,
    this.round1EndAt,
    this.round2SeniorStartAt,
    this.round2JuniorStartAt,
    this.round2EndAt,
    this.autoAssignmentConfirmedAt,
    this.courseIds,
  });

  final int? id;
  final String academicYear, termName, status;
  final double maxCreditsPerTerm;
  final DateTime startAt, endAt;
  final DateTime? phase1StartAt, phase1EndAt, phase2StartAt, phase2EndAt;
  final DateTime? round1SeniorStartAt, round1JuniorStartAt, round1EndAt;
  final DateTime? round2SeniorStartAt, round2JuniorStartAt, round2EndAt;
  final DateTime? autoAssignmentConfirmedAt;
  final List<int>? courseIds;
}
