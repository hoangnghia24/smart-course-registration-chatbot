import '../generated/protocol.dart';

/// Two regular semesters per academic year; summer/unknown terms need an
/// explicit mapping and must not be inferred from teachingPhase or dates.
int? resolvePlannedSemester(
  Student student,
  CurriculumVersion? version,
  AcademicTerm term,
) {
  if (version?.id != student.curriculumVersionId) return null;
  return resolveCohortPlannedSemester(student.admissionYear, version, term);
}

/// Auto assignment uses the same cohort/term mapping as the student plan.
int? resolveCohortPlannedSemester(
  int? year,
  CurriculumVersion? version,
  AcademicTerm term,
) {
  final match = RegExp(r'^(\d{4})-(\d{4})$').firstMatch(term.academicYear);
  final number = switch (term.termName.trim().toUpperCase()) {
    'HK1' => 1,
    'HK2' => 2,
    _ => null,
  };
  if (year == null ||
      year <= 0 ||
      version == null ||
      version.status != 'PUBLISHED' ||
      version.effectiveYear > year ||
      match == null ||
      number == null) {
    return null;
  }
  final startYear = int.parse(match[1]!);
  if (int.parse(match[2]!) != startYear + 1 || startYear < year) return null;
  return (startYear - year) * 2 + number;
}

String? registrationCategory(
  String status,
  int semester,
  int? plannedSemester, {
  bool improvementAllowed = true,
}) {
  if (status == 'IN_PROGRESS') return null;
  if (status == 'PASSED') return improvementAllowed ? 'IMPROVEMENT' : null;
  if (status == 'FAILED') return 'RETAKE';
  if (status != 'NOT_STARTED' || plannedSemester == null) return null;
  if (semester == plannedSemester) return 'PLANNED';
  return semester < plannedSemester ? 'MAKE_UP' : 'ADVANCED';
}
