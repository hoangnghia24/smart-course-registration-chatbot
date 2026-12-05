import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

double maxAllowedCredits(AcademicTerm term) =>
    term.maxCreditsPerTerm < 28 ? term.maxCreditsPerTerm : 28.0;

bool isOfficialResult(Enrollment enrollment) =>
    enrollment.gradeStatus == 'PUBLISHED' &&
    enrollment.publishedAt != null &&
    (enrollment.resultStatus == 'PASSED' ||
        enrollment.resultStatus == 'FAILED');

bool isOfficiallyPassed(Enrollment enrollment) =>
    isOfficialResult(enrollment) && enrollment.resultStatus == 'PASSED';

Set<int> passedCourseIds(
  Iterable<Enrollment> enrollments,
  Map<int, CourseSection> sections,
) {
  final passed = <int>{};
  for (final enrollment in enrollments) {
    if (enrollment.status == 'CANCELLED' ||
        enrollment.status == 'SECTION_CANCELLED') {
      continue;
    }
    final section = sections[enrollment.sectionId];
    if (section != null &&
        section.status != 'CANCELLED' &&
        isOfficiallyPassed(enrollment)) {
      passed.add(section.courseId);
    }
  }
  return passed;
}

Future<double> registeredCreditsForTerm(
  Session session,
  Transaction? transaction,
  Iterable<Enrollment> enrollments,
  Map<int, CourseSection> sections,
  int termId,
) async {
  var credits = 0.0;
  for (final enrollment in enrollments) {
    if (enrollment.status != 'ENROLLED') continue;
    final section = sections[enrollment.sectionId];
    if (section?.termId != termId || section?.status == 'CANCELLED') {
      continue;
    }
    final course = await Course.db.findById(
      session,
      section!.courseId,
      transaction: transaction,
    );
    credits += course?.credits ?? 0;
  }
  return credits;
}
