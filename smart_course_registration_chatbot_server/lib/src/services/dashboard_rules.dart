import '../generated/protocol.dart';

/// One class is complete only when it has a roster and every member submitted.
String gradeState(int enrolledCount, int validSubmittedCount) {
  if (validSubmittedCount == 0 || enrolledCount == 0) return 'NOT_STARTED';
  if (validSubmittedCount == enrolledCount) return 'COMPLETED';
  return 'IN_PROGRESS';
}

/// Admin view of the two registration rounds: each round runs from the
/// senior (năm 3+) start to the shared end, inclusive, like registration_round_rules.
RegistrationWindowSummaryDto registrationWindow(
  AcademicTerm term,
  DateTime now,
) {
  final windows = [
    (term.round1SeniorStartAt, term.round1EndAt),
    (term.round2SeniorStartAt, term.round2EndAt),
  ].where((window) => window.$1 != null && window.$2 != null).toList();

  if (windows.isEmpty) {
    return RegistrationWindowSummaryDto(
      status: 'NOT_CONFIGURED',
      serverNow: now,
    );
  }

  // A closed term cannot be reopened by a date range left in the database.
  if (term.status == 'CLOSED' || term.status == 'COMPLETED') {
    return RegistrationWindowSummaryDto(
      status: 'ENDED',
      startAt: windows.last.$1,
      endAt: windows.last.$2,
      serverNow: now,
    );
  }

  for (final (start, end) in windows) {
    if (!now.isBefore(start!) && !now.isAfter(end!)) {
      return RegistrationWindowSummaryDto(
        status: 'OPEN',
        startAt: start,
        endAt: end,
        serverNow: now,
      );
    }
  }

  final upcoming = windows.where((window) => now.isBefore(window.$1!)).toList()
    ..sort((a, b) => a.$1!.compareTo(b.$1!));
  if (upcoming.isNotEmpty) {
    return RegistrationWindowSummaryDto(
      status: 'NOT_YET_OPEN',
      startAt: upcoming.first.$1,
      endAt: upcoming.first.$2,
      serverNow: now,
    );
  }
  return RegistrationWindowSummaryDto(
    status: 'ENDED',
    startAt: windows.last.$1,
    endAt: windows.last.$2,
    serverNow: now,
  );
}
