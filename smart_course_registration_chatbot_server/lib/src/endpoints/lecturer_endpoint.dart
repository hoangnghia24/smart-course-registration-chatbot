import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/db_utils.dart';
import '../services/dashboard_rules.dart';
import '../services/grade_service.dart';

class LecturerEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Tong hop diem cho cac lop duoc phan cong trong mot hoc ky.
  Future<LecturerGradeSummaryDto> getMyGradeSummary(
    Session session, {
    required int termId,
  }) async {
    final lecturerId = await AccountGuard.requireLecturerId(session);
    if (await AcademicTerm.db.findById(session, termId) == null) {
      throw AppException(
        code: 'TERM_NOT_FOUND',
        message: 'Không tìm thấy học kỳ.',
      );
    }
    final sections = await CourseSection.db.find(
      session,
      where: (t) =>
          t.termId.equals(termId) &
          t.lecturerId.equals(lecturerId) &
          t.status.notEquals('CANCELLED'),
    );
    if (sections.isEmpty) {
      return LecturerGradeSummaryDto(
        notStartedCount: 0,
        inProgressCount: 0,
        completedCount: 0,
        sections: [],
      );
    }

    // Database groups all rosters in one query, irrespective of class count.
    final rows = await session.db.unsafeQuery(
      '''
      SELECT s.id,
        COUNT(e.id) FILTER (WHERE e.status IN ('ENROLLED', 'COMPLETED')),
        COUNT(e.id) FILTER (WHERE e.status IN ('ENROLLED', 'COMPLETED')
          AND e."gradeStatus" IN ('FINALIZED', 'PUBLISHED')
          AND e."submittedAt" IS NOT NULL AND e.score IS NOT NULL
          AND e."processScore" IS NOT NULL
          AND e."finalExamScore" IS NOT NULL)
      FROM app_course_section s
      LEFT JOIN app_enrollment e ON e."sectionId" = s.id
      WHERE s."termId" = @termId AND s."lecturerId" = @lecturerId
        AND s.status <> 'CANCELLED'
      GROUP BY s.id
    ''',
      parameters: QueryParameters.named({
        'termId': termId,
        'lecturerId': lecturerId,
      }),
    );
    final counts = {
      for (final row in rows) row[0] as int: (row[1] as int, row[2] as int),
    };
    final now = DateTime.now().toUtc();
    final items = <LecturerSectionGradeSummaryDto>[];
    for (final section in sections) {
      final (enrolled, submitted) = counts[section.id] ?? (0, 0);
      final window = GradeService.windowStatus(
        section,
        now,
        hasGrades: submitted > 0,
      );
      items.add(
        LecturerSectionGradeSummaryDto(
          sectionId: section.id!,
          sectionCode: section.sectionCode,
          enrolledCount: enrolled,
          validSubmittedCount: submitted,
          gradeState: gradeState(enrolled, submitted),
          gradeWindowState: window.state,
          // Use the deadline of the window represented by gradeWindowState.
          deadline: switch (window.state) {
            'reopened' || 'reopenScheduled' => window.reopenEndAt,
            'extension' => window.extensionEndAt,
            _ => window.endAt,
          },
        ),
      );
    }
    items.sort((a, b) => a.sectionCode.compareTo(b.sectionCode));
    return LecturerGradeSummaryDto(
      notStartedCount: items.where((s) => s.gradeState == 'NOT_STARTED').length,
      inProgressCount: items.where((s) => s.gradeState == 'IN_PROGRESS').length,
      completedCount: items.where((s) => s.gradeState == 'COMPLETED').length,
      sections: items,
    );
  }

  /// Danh muc phan cong cua Admin. Trang bat dau tu 1, toi da 100 dong.
  Future<LecturerPageDto> getLecturersPage(
    Session session,
    String? query,
    int page,
    int pageSize,
  ) async {
    await AccountGuard.requireAdminId(session);
    if (page < 1 || pageSize < 1 || pageSize > 100) {
      throw AppException(
        code: 'INVALID_PAGINATION',
        message: 'Phân trang không hợp lệ.',
      );
    }

    // JOIN de tim theo ma, ten, email va phan trang ngay tai database.
    const from = '''
      FROM app_lecturer l
      JOIN app_user_account u ON u.id = l."userAccountId"
      WHERE u.role = 'lecturer'
        AND (l."lecturerCode" ILIKE @pattern
          OR u.name ILIKE @pattern OR u."schoolEmail" ILIKE @pattern)
    ''';
    final parameters = {
      'pattern': '%${escapeLikePattern(query?.trim() ?? '')}%',
    };
    final count = await session.db.unsafeQuery(
      'SELECT COUNT(*) $from',
      parameters: QueryParameters.named(parameters),
    );
    final total = count.single[0] as int;
    final rows = await session.db.unsafeQuery(
      '''SELECT l.id, l."lecturerCode", COALESCE(u.name, u."schoolEmail"),
                u."schoolEmail", (l."teachingStatus" = 'active' AND u.status = 'active')
         $from ORDER BY l."lecturerCode", l.id LIMIT @limit OFFSET @offset''',
      parameters: QueryParameters.named({
        ...parameters,
        'limit': pageSize,
        'offset': (page - 1) * pageSize,
      }),
    );
    return LecturerPageDto(
      items: [
        for (final row in rows)
          LecturerDto(
            lecturerId: row[0] as int,
            lecturerCode: row[1] as String,
            fullName: row[2] as String,
            email: row[3] as String,
            isActive: row[4] as bool,
          ),
      ],
      page: page,
      pageSize: pageSize,
      totalItems: total,
      hasMore: page * pageSize < total,
    );
  }
}
