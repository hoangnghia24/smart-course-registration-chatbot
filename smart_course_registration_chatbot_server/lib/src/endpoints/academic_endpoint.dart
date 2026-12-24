import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/academic_progress_service.dart';
import '../services/app_errors.dart';

class AcademicEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Luot hoc (alias e, lop s) co ket qua ca nhan duoc xem: FINALIZED da nop
  /// hoac da cong bo chinh thuc; bo luot/lop da huy.
  static const _visibleResult = '''
        AND e.status NOT IN ('CANCELLED', 'SECTION_CANCELLED')
        AND s.status <> 'CANCELLED'
        AND ((e."gradeStatus" = 'FINALIZED' AND e."submittedAt" IS NOT NULL)
          OR (e."gradeStatus" = 'PUBLISHED' AND e."publishedAt" IS NOT NULL
            AND e."resultStatus" IN ('PASSED', 'FAILED')))''';

  /// Ket qua tung luot hoc; trung binh chi tinh trong dung lop hoc phan.
  Future<StudentTermAnalyticsDto> getMyTermAnalytics(
    Session session, {
    int? termId,
  }) async {
    final studentId = await AccountGuard.requireStudentId(session);
    final student = (await Student.db.findById(session, studentId))!;
    final statusLabel = academicStatusLabel(student.academicStatus);
    // Only terms containing a visible personal result are offered as choices.
    final termRows = await session.db.unsafeQuery('''
      SELECT DISTINCT s."termId"
      FROM app_enrollment e
      JOIN app_course_section s ON s.id = e."sectionId"
      WHERE e."studentId" = @studentId
        $_visibleResult
    ''', parameters: QueryParameters.named({'studentId': studentId}));
    final ids = termRows.map((row) => row[0] as int).toSet();
    final terms = ids.isEmpty
        ? <AcademicTerm>[]
        : await AcademicTerm.db.find(
            session,
            where: (t) => t.id.inSet(ids),
          );
    terms.sort((a, b) => b.startAt.compareTo(a.startAt));

    if (termId != null) await requireTerm(session, termId);
    final selectedId = termId ?? (terms.isEmpty ? null : terms.first.id);
    if (selectedId == null) {
      return StudentTermAnalyticsDto(
        terms: terms,
        results: [],
        academicStatus: student.academicStatus,
        academicStatusLabel: statusLabel,
      );
    }

    // The mean is computed from published valid results in each section.
    // Five results are required before a comparison can be displayed.
    final rows = await session.db.unsafeQuery(
      '''
      SELECT e.id, s.id, c.id, c.code, c.name,
        e."processScore", e."finalExamScore", e.score,
        e."gradeStatus", e."resultStatus",
        class_scores.mean_score, COALESCE(class_scores.graded_count, 0),
        c.credits
      FROM app_enrollment e
      JOIN app_course_section s ON s.id = e."sectionId"
      JOIN app_course c ON c.id = s."courseId"
      LEFT JOIN (
        SELECT p."sectionId", AVG(p.score) AS mean_score,
          COUNT(*) AS graded_count
        FROM app_enrollment p
        JOIN app_course_section ps ON ps.id = p."sectionId"
        WHERE p.status IN ('ENROLLED', 'COMPLETED')
          AND ps."termId" = @termId AND ps.status <> 'CANCELLED'
          AND p."sectionId" IN (
            SELECT mine."sectionId" FROM app_enrollment mine
            WHERE mine."studentId" = @studentId
          )
          AND p."gradeStatus" = 'PUBLISHED'
          AND p."publishedAt" IS NOT NULL
          AND p."resultStatus" IN ('PASSED', 'FAILED')
          AND p.score BETWEEN 0 AND 10
        GROUP BY p."sectionId"
      ) class_scores ON class_scores."sectionId" = s.id
      WHERE e."studentId" = @studentId AND s."termId" = @termId
        $_visibleResult
      ORDER BY c.code, s.id, e.id
    ''',
      parameters: QueryParameters.named({
        'studentId': studentId,
        'termId': selectedId,
      }),
    );
    final results = <StudentTermResultDto>[];
    final credits = <int, int>{};
    for (final row in rows) {
      credits[row[0] as int] = row[12] as int;
      final count = row[11] as int;
      final published = row[8] == 'PUBLISHED';
      final available = published && row[7] != null && count >= 5;
      results.add(
        StudentTermResultDto(
          enrollmentId: row[0] as int,
          sectionId: row[1] as int,
          courseId: row[2] as int,
          courseCode: row[3] as String,
          courseName: row[4] as String,
          processScore: (row[5] as num?)?.toDouble(),
          finalExamScore: (row[6] as num?)?.toDouble(),
          totalScore: (row[7] as num?)?.toDouble(),
          gradeStatus: row[8] as String,
          resultStatus: published ? row[9] as String : 'PENDING',
          classAverageScore: available ? _round2(row[10] as num) : null,
          validGradedCount: count,
          comparisonStatus: _comparisonStatus(
            published: published,
            hasScore: row[7] != null,
            available: available,
            gradedCount: count,
          ),
        ),
      );
    }
    final termGpa = await _termGpa(session, student, results, credits);
    return StudentTermAnalyticsDto(
      terms: terms,
      selectedTermId: selectedId,
      results: results,
      termGpa: termGpa.gpa,
      termGpa4: termGpa.gpa4,
      termGpaStatus: termGpa.status,
      academicStatus: student.academicStatus,
      academicStatusLabel: statusLabel,
    );
  }

  /// GPA hoc ky theo cung chinh sach GPA tich luy: bo mon khong tinh tot
  /// nghiep (countsTowardDegree=false) va dung tin chi trong CTDT neu co.
  static Future<({double? gpa, double? gpa4, String status})> _termGpa(
    Session session,
    Student student,
    List<StudentTermResultDto> results,
    Map<int, int> courseCredits,
  ) async {
    final versionId = student.curriculumVersionId;
    final courseIds = {for (final r in results) r.courseId};
    final items = versionId == null || courseIds.isEmpty
        ? <CurriculumItem>[]
        : await CurriculumItem.db.find(
            session,
            where: (t) =>
                t.curriculumVersionId.equals(versionId) &
                t.courseId.inSet(courseIds),
          );
    final itemByCourse = {for (final i in items) i.courseId: i};
    return calculateTermGpa([
      for (final r in results)
        if (itemByCourse[r.courseId]?.countsTowardDegree ?? true)
          (
            score: r.totalScore,
            credits:
                itemByCourse[r.courseId]?.credits ??
                courseCredits[r.enrollmentId]!,
            published:
                r.gradeStatus == 'PUBLISHED' &&
                (r.resultStatus == 'PASSED' || r.resultStatus == 'FAILED'),
          ),
    ]);
  }

  /// Trung bình tính bằng số thực có thể ra 7.900000000000001.
  static double _round2(num value) => (value * 100).round() / 100;

  static String _comparisonStatus({
    required bool published,
    required bool hasScore,
    required bool available,
    required int gradedCount,
  }) {
    if (!published) return 'PERSONAL_NOT_PUBLISHED';
    if (!hasScore) return 'NO_SCORE';
    if (available) return 'AVAILABLE';
    return gradedCount == 0 ? 'NOT_PUBLISHED' : 'INSUFFICIENT_DATA';
  }

  Future<AcademicProgressDto?> getMyProgress(
    Session session,
  ) async {
    final student = await AccountGuard.findCurrentStudent(session);
    if (student == null) return null;

    return AcademicProgressService.getProgress(
      session,
      student,
    );
  }

  /// F21 - Admin xem bang diem / tien do cua mot sinh vien theo MSSV.
  /// Tra ve null neu sinh vien chua duoc gan CTDT.
  Future<AcademicProgressDto?> getStudentProgress(
    Session session,
    String studentCode,
  ) async {
    await AccountGuard.requireAdminId(session);
    final code = studentCode.trim();
    if (code.isEmpty) {
      failWith('INVALID_STUDENT_CODE', 'Vui lòng nhập MSSV.');
    }
    final student = await Student.db.findFirstRow(
      session,
      where: (t) => t.studentCode.equals(code),
    );
    if (student == null) {
      failWith('STUDENT_NOT_FOUND', 'Không tìm thấy sinh viên.');
    }
    return AcademicProgressService.getProgress(session, student);
  }
}
