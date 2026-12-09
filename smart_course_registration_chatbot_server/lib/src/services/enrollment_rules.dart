import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Quy dinh co dinh: moi sinh vien chi duoc dang ky toi da 28 tin chi trong
/// mot hoc ky. Gioi han nay khong cau hinh theo hoc ky hay theo sinh vien;
/// truong `AcademicTerm.maxCreditsPerTerm` chi con de tuong thich voi client
/// va luon mang gia tri nay.
const double kMaxCreditsPerTerm = 28.0;

bool isOfficialResult(Enrollment enrollment) =>
    enrollment.gradeStatus == 'PUBLISHED' &&
    enrollment.publishedAt != null &&
    (enrollment.resultStatus == 'PASSED' ||
        enrollment.resultStatus == 'FAILED');

bool isOfficiallyPassed(Enrollment enrollment) =>
    isOfficialResult(enrollment) && enrollment.resultStatus == 'PASSED';

/// Luot hoc duoc tinh vao lich su hoc tap: bo luot da huy va luot thuoc lop
/// da huy (hoac lop khong con ton tai).
bool countsInAcademicHistory(Enrollment enrollment, CourseSection? section) =>
    enrollment.status != 'CANCELLED' &&
    enrollment.status != 'SECTION_CANCELLED' &&
    section != null &&
    section.status != 'CANCELLED';

Set<int> passedCourseIds(
  Iterable<Enrollment> enrollments,
  Map<int, CourseSection> sections,
) {
  final passed = <int>{};
  for (final enrollment in enrollments) {
    final section = sections[enrollment.sectionId];
    if (countsInAcademicHistory(enrollment, section) &&
        isOfficiallyPassed(enrollment)) {
      passed.add(section!.courseId);
    }
  }
  return passed;
}

/// Sinh vien phai dang hoc (STUDYING) moi duoc dang ky/xem lop mo.
Student requireStudyingStudent(Student? student) {
  if (student == null || student.academicStatus != 'STUDYING') {
    throw AppException(
      code: 'STUDENT_INACTIVE',
      message: 'Sinh viên không ở trạng thái được đăng ký.',
    );
  }
  return student;
}

/// Luot dang ky moi o trang thai ENROLLED, chua co diem.
Enrollment newEnrollment({
  required int studentId,
  required int sectionId,
  required String enrollmentType,
  required RegistrationOrigin registrationOrigin,
  required EnrollmentSource source,
}) => Enrollment(
  studentId: studentId,
  sectionId: sectionId,
  enrollmentType: enrollmentType,
  status: 'ENROLLED',
  registrationOrigin: registrationOrigin,
  source: source,
  registeredAt: DateTime.now().toUtc(),
  gradeStatus: 'NOT_ENTERED',
  resultStatus: 'PENDING',
);

/// So sinh vien dang dang ky (ENROLLED) trong lop.
Future<int> countEnrolled(
  Session session,
  int sectionId, {
  Transaction? transaction,
}) => Enrollment.db.count(
  session,
  where: (t) => t.sectionId.equals(sectionId) & t.status.equals('ENROLLED'),
  transaction: transaction,
);

typedef StudentEnrollmentHistory = ({
  List<Enrollment> enrollments,
  Map<int, CourseSection> sections,
});

/// Moi luot dang ky cua sinh vien kem lop hoc phan tuong ung (theo id lop).
Future<StudentEnrollmentHistory> loadStudentEnrollments(
  Session session,
  int studentId, {
  Transaction? transaction,
}) async {
  final enrollments = await Enrollment.db.find(
    session,
    where: (t) => t.studentId.equals(studentId),
    transaction: transaction,
  );
  final ids = enrollments.map((e) => e.sectionId).toSet();
  final rows = ids.isEmpty
      ? <CourseSection>[]
      : await CourseSection.db.find(
          session,
          where: (t) => t.id.inSet(ids),
          transaction: transaction,
        );
  return (
    enrollments: enrollments,
    sections: {
      for (final row in rows)
        if (row.id != null) row.id!: row,
    },
  );
}

typedef SectionRosterEntry = ({
  Enrollment enrollment,
  Student student,
  UserAccount? account,
});

/// Danh sach sinh vien dang hoc lop, sap xep theo thoi gian dang ky.
Future<List<SectionRosterEntry>> enrolledRoster(
  Session session,
  int sectionId,
) async {
  final enrollments = await Enrollment.db.find(
    session,
    where: (t) => t.sectionId.equals(sectionId) & t.status.equals('ENROLLED'),
    orderBy: (t) => t.registeredAt,
  );
  final roster = <SectionRosterEntry>[];
  for (final enrollment in enrollments) {
    final student = await Student.db.findById(session, enrollment.studentId);
    if (student == null) continue;
    final account = await UserAccount.db.findById(
      session,
      student.userAccountId,
    );
    roster.add((enrollment: enrollment, student: student, account: account));
  }
  return roster;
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
