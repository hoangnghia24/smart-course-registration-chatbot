import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/academic_progress_service.dart';

class AcademicEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Ket qua tung luot hoc; trung binh chi tinh trong dung lop hoc phan.
  Future<StudentTermAnalyticsDto> getMyTermAnalytics(
    Session session, {
    int? termId,
  }) async {
    final studentId = await AccountGuard.requireStudentId(session);
    // Only terms containing a visible personal result are offered as choices.
    final termRows = await session.db.unsafeQuery('''
      SELECT DISTINCT s."termId"
      FROM app_enrollment e
      JOIN app_course_section s ON s.id = e."sectionId"
      WHERE e."studentId" = @studentId
        AND e.status NOT IN ('CANCELLED', 'SECTION_CANCELLED')
        AND s.status <> 'CANCELLED'
        AND ((e."gradeStatus" = 'FINALIZED' AND e."submittedAt" IS NOT NULL)
          OR (e."gradeStatus" = 'PUBLISHED' AND e."publishedAt" IS NOT NULL
            AND e."resultStatus" IN ('PASSED', 'FAILED')))
    ''', parameters: QueryParameters.named({'studentId': studentId}));
    final ids = termRows.map((row) => row[0] as int).toSet();
    final terms = ids.isEmpty
        ? <AcademicTerm>[]
        : await AcademicTerm.db.find(
            session,
            where: (t) => t.id.inSet(ids),
          );
    terms.sort((a, b) => b.startAt.compareTo(a.startAt));

    if (termId != null &&
        await AcademicTerm.db.findById(session, termId) == null) {
      throw AppException(
        code: 'TERM_NOT_FOUND',
        message: 'Không tìm thấy học kỳ.',
      );
    }
    final selectedId = termId ?? (terms.isEmpty ? null : terms.first.id);
    if (selectedId == null) {
      return StudentTermAnalyticsDto(terms: terms, results: []);
    }

    // The mean is computed from published valid results in each section.
    // Five results are required before a comparison can be displayed.
    final rows = await session.db.unsafeQuery(
      '''
      SELECT e.id, s.id, c.id, c.code, c.name,
        e."processScore", e."finalExamScore", e.score,
        e."gradeStatus", e."resultStatus",
        class_scores.mean_score, COALESCE(class_scores.graded_count, 0)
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
        AND e.status NOT IN ('CANCELLED', 'SECTION_CANCELLED')
        AND s.status <> 'CANCELLED'
        AND ((e."gradeStatus" = 'FINALIZED' AND e."submittedAt" IS NOT NULL)
          OR (e."gradeStatus" = 'PUBLISHED' AND e."publishedAt" IS NOT NULL
            AND e."resultStatus" IN ('PASSED', 'FAILED')))
      ORDER BY c.code, s.id, e.id
    ''',
      parameters: QueryParameters.named({
        'studentId': studentId,
        'termId': selectedId,
      }),
    );
    final results = <StudentTermResultDto>[];
    for (final row in rows) {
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
          classAverageScore: available ? (row[10] as num).toDouble() : null,
          validGradedCount: count,
          comparisonStatus: !published
              ? 'PERSONAL_NOT_PUBLISHED'
              : row[7] == null
              ? 'NO_SCORE'
              : available
              ? 'AVAILABLE'
              : count == 0
              ? 'NOT_PUBLISHED'
              : 'INSUFFICIENT_DATA',
        ),
      );
    }
    return StudentTermAnalyticsDto(
      terms: terms,
      selectedTermId: selectedId,
      results: results,
    );
  }

  Future<AcademicProgressDto?> getMyProgress(
    Session session,
  ) async {
    // 1. Xac thuc va kiem tra quyen Student
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.student},
    );

    // 2. Tim Student cua tai khoan hien tai
    final student = await AccountGuard.findStudentByAccount(
      session,
      account.id!,
    );

    if (student == null) return null;

    // 3. Goi service tong hop tien do hoc tap
    return AcademicProgressService.getProgress(
      session,
      student,
    );
  }
}
