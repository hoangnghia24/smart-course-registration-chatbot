import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

enum RegistrationWindowStatus { open, closed, multipleOpenTerms }

enum RegistrationWindowType { initial, adjustment }

/// Raised when the backend returns a [RegistrationContextDto] with missing,
/// contradictory, or unrecognized status/window metadata. The module stays closed.
class RegistrationContextInconsistentException implements Exception {
  const RegistrationContextInconsistentException([this.reason]);

  final String? reason;
}

class RegistrationWindowContext {
  const RegistrationWindowContext({
    required this.status,
    this.term,
    this.serverTime,
    this.windowType,
    this.windowStartAt,
    this.windowEndAt,
  });

  final RegistrationWindowStatus status;
  final AcademicTerm? term;
  final DateTime? serverTime;
  final RegistrationWindowType? windowType;
  final DateTime? windowStartAt;
  final DateTime? windowEndAt;

  DateTime? get activeUntil => windowEndAt;
}

/// Monotonic deadline and latency-adjusted remaining time derived from an `OPEN`
/// [RegistrationWindowContext] and local monotonic elapsed measurements.
class RegistrationWindowTiming {
  const RegistrationWindowTiming({
    required this.boundaryKey,
    required this.deadlineElapsed,
    required this.adjustedRemaining,
  });

  static const Duration boundaryCushion = Duration(milliseconds: 5);
  static const Duration maxTimerStep = Duration(days: 7);

  final (int, DateTime) boundaryKey;
  final Duration deadlineElapsed;
  final Duration adjustedRemaining;

  static Duration Function() createMonotonicElapsed() {
    final stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsed;
  }

  static RegistrationWindowTiming fromOpenContext({
    required RegistrationWindowContext context,
    required Duration requestStartedElapsed,
    required Duration responseReceivedElapsed,
  }) {
    final rawRemaining = context.windowEndAt!.difference(context.serverTime!);
    final rawLatency = responseReceivedElapsed - requestStartedElapsed;
    final latency = rawLatency.isNegative ? Duration.zero : rawLatency;
    return RegistrationWindowTiming(
      boundaryKey: (context.term!.id!, context.windowEndAt!),
      deadlineElapsed: requestStartedElapsed + rawRemaining,
      adjustedRemaining: rawRemaining - latency,
    );
  }

  Duration? nextTimerDelay({
    required bool triggeredByBoundary,
    required (int, DateTime)? zeroRemainingGuardKey,
  }) {
    if (adjustedRemaining.isNegative) return null;
    if (adjustedRemaining == Duration.zero) {
      if (triggeredByBoundary && zeroRemainingGuardKey == boundaryKey) {
        return null;
      }
      return boundaryCushion;
    }
    final desired = adjustedRemaining + boundaryCushion;
    return desired > maxTimerStep ? maxTimerStep : desired;
  }
}

/// Validates and maps the authoritative backend [RegistrationContextDto].
/// Window status is decided solely from backend state and [RegistrationContextDto.serverTime],
/// never from the device wall clock.
RegistrationWindowContext resolveRegistrationWindowFromContext(
  RegistrationContextDto dto,
) {
  final normalizedStatus = dto.status.trim().toUpperCase();
  final serverNow = dto.serverTime.toUtc();

  switch (normalizedStatus) {
    case 'CLOSED':
      if (dto.term != null ||
          dto.windowType != null ||
          dto.windowStartAt != null ||
          dto.windowEndAt != null) {
        throw const RegistrationContextInconsistentException(
          'CLOSED context cannot include active term or window bounds.',
        );
      }
      return RegistrationWindowContext(
        status: RegistrationWindowStatus.closed,
        serverTime: serverNow,
      );
    case 'MULTIPLE_OPEN_TERMS':
      if (dto.term != null ||
          dto.windowType != null ||
          dto.windowStartAt != null ||
          dto.windowEndAt != null) {
        throw const RegistrationContextInconsistentException(
          'MULTIPLE_OPEN_TERMS context cannot include term or window bounds.',
        );
      }
      return RegistrationWindowContext(
        status: RegistrationWindowStatus.multipleOpenTerms,
        serverTime: serverNow,
      );
    case 'OPEN':
      final term = dto.term;
      final termId = term?.id;
      if (term == null || termId == null || termId <= 0) {
        throw const RegistrationContextInconsistentException(
          'OPEN context must include a persisted AcademicTerm.',
        );
      }
      if (term.status != 'PLANNED' && term.status != 'ACTIVE') {
        throw const RegistrationContextInconsistentException(
          'OPEN context references a non-open AcademicTerm status.',
        );
      }
      final rawType = dto.windowType?.trim().toUpperCase();
      final windowType = switch (rawType) {
        'INITIAL' => RegistrationWindowType.initial,
        'ADJUSTMENT' => RegistrationWindowType.adjustment,
        _ => throw const RegistrationContextInconsistentException(
          'OPEN context has missing or unrecognized windowType.',
        ),
      };
      final start = dto.windowStartAt?.toUtc();
      final end = dto.windowEndAt?.toUtc();
      if (start == null ||
          end == null ||
          end.isBefore(start) ||
          serverNow.isBefore(start) ||
          serverNow.isAfter(end)) {
        throw const RegistrationContextInconsistentException(
          'OPEN context has invalid or out-of-range window timestamps.',
        );
      }
      return RegistrationWindowContext(
        status: RegistrationWindowStatus.open,
        term: term,
        serverTime: serverNow,
        windowType: windowType,
        windowStartAt: start,
        windowEndAt: end,
      );
    default:
      throw RegistrationContextInconsistentException(
        'Unrecognized registration context status: ${dto.status}',
      );
  }
}
