import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Prerequisites ("học trước"/"tiên quyết") that block registration.
///
/// Each curriculum version carries its own list (the PDFs differ between
/// K23 and K26); rows without a version apply to every version.
/// Corequisites ("song hành") are informational and never block.
Future<List<Prerequisite>> blockingPrerequisites(
  Session session, {
  required Set<int> courseIds,
  required int? curriculumVersionId,
  Transaction? transaction,
}) async {
  if (courseIds.isEmpty) return const [];
  return Prerequisite.db.find(
    session,
    where: (t) {
      final scope = curriculumVersionId == null
          ? t.curriculumVersionId.equals(null)
          : (t.curriculumVersionId.equals(curriculumVersionId) |
                t.curriculumVersionId.equals(null));
      return t.courseId.inSet(courseIds) &
          t.relationType.equals('PREREQUISITE') &
          scope;
    },
    transaction: transaction,
  );
}
