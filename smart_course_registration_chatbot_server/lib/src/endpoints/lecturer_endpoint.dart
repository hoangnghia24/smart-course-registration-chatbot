import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/db_utils.dart';

class LecturerEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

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
