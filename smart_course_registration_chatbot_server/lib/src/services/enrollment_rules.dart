import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Quy dinh co dinh: moi sinh vien chi duoc dang ky toi da 28 tin chi trong
/// mot hoc ky. Gioi han nay khong cau hinh theo hoc ky hay theo sinh vien;
/// truong `AcademicTerm.maxCreditsPerTerm` chi con de tuong thich voi client
/// va luon mang gia tri nay.
const double kMaxCreditsPerTerm = 28.0;

/// Diem tong ket toi thieu de dat mon (thang 10).
const double kPassingScore = 5.0;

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

/// Mon da co ket qua chinh thuc nhung chua dat lan nao: sinh vien thuoc dien
/// hoc lai, tu dang ky chu khong duoc phan lop tu dong (R3, R8).
Set<int> retakeCourseIds(
  Iterable<Enrollment> enrollments,
  Map<int, CourseSection> sections,
) => {
  for (final enrollment in enrollments)
    if (countsInAcademicHistory(enrollment, sections[enrollment.sectionId]) &&
        isOfficialResult(enrollment))
      sections[enrollment.sectionId]!.courseId,
}.difference(passedCourseIds(enrollments, sections));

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

/// Luot hoc chiem cho va thuoc danh sach lop. Cong bo diem chuyen luot hoc
/// sang COMPLETED nhung sinh vien van la thanh vien cua lop.
const kSectionMemberStatuses = {'ENROLLED', 'COMPLETED'};

/// So sinh vien cua lop, gom ca luot hoc da co diem cong bo.
Future<int> countEnrolled(
  Session session,
  int sectionId, {
  Transaction? transaction,
}) => Enrollment.db.count(
  session,
  where: (t) =>
      t.sectionId.equals(sectionId) & t.status.inSet(kSectionMemberStatuses),
  transaction: transaction,
);

/// Nhu [countEnrolled] cho nhieu lop, trong mot truy van.
/// Lop khong co sinh vien nao khong co trong ket qua.
Future<Map<int, int>> countEnrolledBySection(
  Session session,
  Set<int> sectionIds, {
  Transaction? transaction,
}) async {
  if (sectionIds.isEmpty) return {};
  final rows = await session.db.unsafeQuery(
    '''
    SELECT "sectionId", COUNT(*) FROM app_enrollment
    WHERE status = ANY(@statuses) AND "sectionId" = ANY(@ids)
    GROUP BY "sectionId"
  ''',
    parameters: QueryParameters.named({
      'ids': sectionIds.toList(),
      'statuses': kSectionMemberStatuses.toList(),
    }),
    transaction: transaction,
  );
  return {for (final row in rows) row[0] as int: row[1] as int};
}

/// Sinh vien dang co dang ky hieu luc cho mon [courseId] trong hoc ky [termId].
bool hasActiveEnrollmentForCourse(
  Iterable<Enrollment> enrollments,
  Map<int, CourseSection> sections, {
  required int courseId,
  required int termId,
}) => enrollments.any((e) {
  final section = sections[e.sectionId];
  return e.status == 'ENROLLED' &&
      section?.courseId == courseId &&
      section?.termId == termId;
});

/// Mon sinh vien dang dang ky (ENROLLED, lop khong bi huy) trong hoc ky.
Set<int> currentCourseIds(
  Iterable<Enrollment> enrollments,
  Map<int, CourseSection> sections,
  int termId,
) => {
  for (final e in enrollments)
    if (e.status == 'ENROLLED')
      if (sections[e.sectionId] case final section?)
        if (section.termId == termId && section.status != 'CANCELLED')
          section.courseId,
};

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

/// Danh sach sinh vien cua lop (gom ca luot hoc da co diem cong bo), sap xep
/// theo thoi gian dang ky.
Future<List<SectionRosterEntry>> enrolledRoster(
  Session session,
  int sectionId, {
  Transaction? transaction,
}) async {
  final enrollments = await Enrollment.db.find(
    session,
    where: (t) =>
        t.sectionId.equals(sectionId) & t.status.inSet(kSectionMemberStatuses),
    orderBy: (t) => t.registeredAt,
    transaction: transaction,
  );
  if (enrollments.isEmpty) return [];
  final students = {
    for (final s in await Student.db.find(
      session,
      where: (t) => t.id.inSet(<int>{for (final e in enrollments) e.studentId}),
      transaction: transaction,
    ))
      s.id!: s,
  };
  final accounts = students.isEmpty
      ? <int, UserAccount>{}
      : {
          for (final a in await UserAccount.db.find(
            session,
            where: (t) => t.id.inSet(<int>{
              for (final s in students.values) s.userAccountId,
            }),
            transaction: transaction,
          ))
            a.id!: a,
        };
  return [
    for (final enrollment in enrollments)
      if (students[enrollment.studentId] case final student?)
        (
          enrollment: enrollment,
          student: student,
          account: accounts[student.userAccountId],
        ),
  ];
}

Future<double> registeredCreditsForTerm(
  Session session,
  Transaction? transaction,
  Iterable<Enrollment> enrollments,
  Map<int, CourseSection> sections,
  int termId,
) async {
  // Moi luot dang ky tinh rieng (cung mon hai lop van cong hai lan).
  final courseIds = [
    for (final enrollment in enrollments)
      if (enrollment.status == 'ENROLLED')
        if (sections[enrollment.sectionId] case final section?)
          if (section.termId == termId && section.status != 'CANCELLED')
            section.courseId,
  ];
  if (courseIds.isEmpty) return 0;
  final credits = {
    for (final course in await Course.db.find(
      session,
      where: (t) => t.id.inSet(courseIds.toSet()),
      transaction: transaction,
    ))
      course.id!: course.credits,
  };
  return courseIds.fold<double>(0, (sum, id) => sum + (credits[id] ?? 0));
}
