import '../generated/protocol.dart';

/// All decisions use a timestamp supplied by the server, never a client clock.
class GradeWindowPolicy {
  /// Sau khi đã dùng lượt gia hạn, Admin phải dùng quyết định mở lại có lý do.
  static bool canChangeInitialWindow(CourseSection section) =>
      section.gradeExtensionActivatedAt == null;

  static GradeWindowStatusDto evaluate(CourseSection section, DateTime now) {
    final start = section.gradeEntryStartAt;
    final end = section.gradeEntryEndAt;
    final extensionStart = section.gradeExtensionActivatedAt;
    final extensionEnd = section.gradeExtensionEndAt;
    final reopenStart = section.gradeReopenStartAt;
    final reopenEnd = section.gradeReopenEndAt;
    late final String state;
    if (section.status == 'CANCELLED') {
      state = 'cancelled';
    } else if (start == null || end == null) {
      state = 'unconfigured';
    } else if (now.isBefore(start)) {
      state = 'upcoming';
    } else if (now.isBefore(end)) {
      state = 'open';
    } else if (extensionStart == null) {
      state = 'expired';
    } else if (extensionEnd != null && now.isBefore(extensionEnd)) {
      state = 'extension';
    } else if (reopenStart != null && reopenEnd != null) {
      state = now.isBefore(reopenStart)
          ? 'reopenScheduled'
          : now.isBefore(reopenEnd)
          ? 'reopened'
          : 'awaitingAdmin';
    } else {
      state = 'awaitingAdmin';
    }
    return GradeWindowStatusDto(
      sectionId: section.id!,
      state: state,
      serverNow: now,
      canUpload: state == 'open' || state == 'extension' || state == 'reopened',
      canExtend: state == 'expired',
      startAt: start,
      endAt: end,
      extensionEndAt: extensionEnd,
      reopenStartAt: reopenStart,
      reopenEndAt: reopenEnd,
    );
  }
}
