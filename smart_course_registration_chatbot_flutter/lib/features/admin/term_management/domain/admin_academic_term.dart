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
    this.registrationStartAt,
    this.registrationEndAt,
    this.adjustmentStartAt,
    this.adjustmentEndAt,
    this.courseIds,
  });

  final int? id;
  final String academicYear, termName, status;
  final double maxCreditsPerTerm;
  final DateTime startAt, endAt;
  final DateTime? phase1StartAt, phase1EndAt, phase2StartAt, phase2EndAt;
  final DateTime? registrationStartAt, registrationEndAt;
  final DateTime? adjustmentStartAt, adjustmentEndAt;
  final List<int>? courseIds;
}
