import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/dashboard_rules.dart';
import '../services/app_errors.dart';

/// Small aggregate queries keep account and enrollment rows off the wire.
class AdminDashboardEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<AdminDashboardSummaryDto> getSummary(
    Session session, {
    int? termId,
  }) async {
    await AccountGuard.requireAdminId(session);
    final now = DateTime.now().toUtc();

    // All queries read the same PostgreSQL snapshot.
    return session.db.transaction(
      settings: const TransactionSettings(
        isolationLevel: IsolationLevel.repeatableRead,
      ),
      (tx) async {
        final global = (await session.db.unsafeQuery('''
        SELECT
          COUNT(*) FILTER (WHERE role = 'student' AND status = 'active'),
          COUNT(*) FILTER (WHERE role = 'lecturer' AND status = 'active'),
          COUNT(*) FILTER (WHERE role = 'admin' AND status = 'active'),
          (SELECT COUNT(*) FROM app_course WHERE "isActive" = true),
          (SELECT COUNT(*) FROM app_curriculum WHERE status = 'ACTIVE')
        FROM app_user_account
      ''', transaction: tx)).single;

        AdminDashboardTermSummaryDto? termSummary;
        if (termId != null) {
          final term = await requireTerm(session, termId, transaction: tx);

          final statusRows = await session.db.unsafeQuery(
            '''
          SELECT status, COUNT(*)
          FROM app_course_section
          WHERE "termId" = @termId
          GROUP BY status
        ''',
            transaction: tx,
            parameters: QueryParameters.named({'termId': termId}),
          );
          final byStatus = {
            for (final row in statusRows) row[0] as String: row[1] as int,
          };

          // One row per section in the CTE; the outer query returns one row.
          // Canceled and draft sections only count in the section total and
          // per-status counts; capacity, fill rate and occupancy ignore them.
          final totals = (await session.db.unsafeQuery(
            '''
          WITH section_counts AS (
            SELECT s.id, s.status, s.capacity,
              COUNT(e.id) FILTER (WHERE s.status <> 'CANCELLED'
                AND e.status IN ('ENROLLED', 'COMPLETED')) AS official_count,
              COUNT(e.id) FILTER (WHERE s.status <> 'CANCELLED'
                AND e.status IN ('ENROLLED', 'COMPLETED')
                AND e."gradeStatus" IN ('FINALIZED', 'PUBLISHED')
                AND e."submittedAt" IS NOT NULL AND e.score IS NOT NULL
                AND e."processScore" IS NOT NULL
                AND e."finalExamScore" IS NOT NULL) AS submitted_count
            FROM app_course_section s
            LEFT JOIN app_enrollment e ON e."sectionId" = s.id
            WHERE s."termId" = @termId
            GROUP BY s.id
          )
          SELECT COUNT(*), COALESCE(SUM(capacity)
              FILTER (WHERE status NOT IN ('CANCELLED', 'DRAFT')), 0)::bigint,
            COALESCE(SUM(official_count)
              FILTER (WHERE status NOT IN ('CANCELLED', 'DRAFT')), 0)::bigint,
            COUNT(*) FILTER (WHERE status NOT IN ('CANCELLED', 'DRAFT') AND capacity > 0 AND official_count * 2 < capacity),
            COUNT(*) FILTER (WHERE status NOT IN ('CANCELLED', 'DRAFT') AND capacity > 0 AND official_count * 2 >= capacity
              AND official_count * 5 < capacity * 4),
            COUNT(*) FILTER (WHERE status NOT IN ('CANCELLED', 'DRAFT') AND capacity > 0 AND official_count * 5 >= capacity * 4
              AND official_count < capacity),
            COUNT(*) FILTER (WHERE status NOT IN ('CANCELLED', 'DRAFT') AND capacity > 0 AND official_count = capacity),
            COUNT(*) FILTER (WHERE status NOT IN ('CANCELLED', 'DRAFT') AND capacity > 0 AND official_count > capacity),
            COUNT(*) FILTER (WHERE status NOT IN ('CANCELLED', 'DRAFT') AND capacity = 0),
            COUNT(*) FILTER (WHERE status <> 'CANCELLED'
              AND (official_count = 0 OR submitted_count = 0)),
            COUNT(*) FILTER (WHERE status <> 'CANCELLED'
              AND official_count > 0 AND submitted_count > 0
              AND submitted_count < official_count),
            COUNT(*) FILTER (WHERE status <> 'CANCELLED'
              AND official_count > 0 AND submitted_count = official_count)
          FROM section_counts
        ''',
            transaction: tx,
            parameters: QueryParameters.named({'termId': termId}),
          )).single;

          final totalCapacity = totals[1] as int;
          final officialCount = totals[2] as int;
          const names = {
            'DRAFT': 'Nháp',
            'OPEN': 'Mở đăng ký',
            'CLOSED': 'Đã đóng',
            'IN_PROGRESS': 'Đang học',
            'COMPLETED': 'Hoàn thành',
            'CANCELLED': 'Đã hủy',
          };
          termSummary = AdminDashboardTermSummaryDto(
            termId: termId,
            termName: term.termName,
            totalSectionCount: totals[0] as int,
            sectionCountsByStatus: [
              for (final entry in names.entries)
                SectionStatusCountDto(
                  statusCode: entry.key,
                  statusName: entry.value,
                  count: byStatus[entry.key] ?? 0,
                ),
            ],
            officialEnrollmentCount: officialCount,
            totalCapacity: totalCapacity,
            fillRatePercent: totalCapacity == 0
                ? null
                : officialCount / totalCapacity * 100,
            occupancyDistribution: OccupancyDistributionDto(
              under50: totals[3] as int,
              from50To79: totals[4] as int,
              from80To99: totals[5] as int,
              atCapacity: totals[6] as int,
              overCapacity: totals[7] as int,
              zeroCapacity: totals[8] as int,
            ),
            gradeNotStartedCount: totals[9] as int,
            gradeInProgressCount: totals[10] as int,
            gradeCompletedCount: totals[11] as int,
            registrationWindow: registrationWindow(term, now),
          );
        }

        return AdminDashboardSummaryDto(
          generatedAt: now,
          accounts: AdminDashboardAccountSummaryDto(
            studentCount: global[0] as int,
            lecturerCount: global[1] as int,
            adminCount: global[2] as int,
          ),
          academic: AdminDashboardAcademicSummaryDto(
            courseCount: global[3] as int,
            curriculumCount: global[4] as int,
          ),
          termSummary: termSummary,
        );
      },
    );
  }
}
