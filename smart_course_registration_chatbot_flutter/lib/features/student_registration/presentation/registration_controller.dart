import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../academic_progress/data/academic_progress_repository.dart';
import '../../auth/f01_auth_controller.dart';
import '../../student_timetable/student_timetable_changes.dart';
import '../data/student_registration_repository.dart';
import '../domain/registration_lecturer_formatter.dart';
import '../domain/registration_plan_models.dart';
import '../domain/registration_view_model.dart';
import '../domain/registration_window_policy.dart';

part 'registration_workflow_controller_part.dart';

enum SwitchSectionResultKind {
  succeeded,
  confirmedRejected,
  uncertainConfirmedSucceeded,
  uncertainNeedsRefresh,
  uncertainConfirmedUnchanged,
  windowInvalidated,
  cancelled,
}

class SwitchSectionOutcome {
  const SwitchSectionOutcome({
    required this.kind,
    this.updatedEnrollment,
    this.message,
  });

  final SwitchSectionResultKind kind;
  final StudentEnrollmentDto? updatedEnrollment;
  final String? message;
}

enum CancelRegistrationResultKind {
  succeeded,
  succeededUnsynced,
  rejected,
  uncertain,
  ignored,
}

class CancelRegistrationOutcome {
  const CancelRegistrationOutcome({required this.kind, this.message});

  final CancelRegistrationResultKind kind;
  final String? message;
}

enum RegistrationResultKind { succeeded, rejected, uncertain, ignored }

class RegistrationOutcome {
  const RegistrationOutcome({
    required this.kind,
    this.enrollment,
    this.message,
  });

  final RegistrationResultKind kind;
  final StudentEnrollmentDto? enrollment;
  final String? message;
}

class _PendingSwitchTransaction {
  _PendingSwitchTransaction({
    required this.enrollment,
    required this.targetSectionId,
    required this.targetSectionCode,
    required this.statusMessage,
  });

  final StudentEnrollmentDto enrollment;
  final int targetSectionId;
  final String targetSectionCode;
  bool timedOutOrDetached = false;
  bool cleared = false;
  StudentEnrollmentDto? lateSuccess;
  AppException? lateBusinessError;
  AppException? lateWindowError;
  String statusMessage;

  bool get isSettled =>
      lateSuccess != null ||
      lateBusinessError != null ||
      lateWindowError != null;
}

class _SwitchTransactionSessionStore {
  _PendingSwitchTransaction? pending;
  RegistrationController? attachedController;
  final Set<int> unresolvedCancelIds = <int>{};
  final Set<int> uncertainCancelIds = <int>{};
}

class RegistrationController extends ChangeNotifier {
  RegistrationController(
    this.repository, {
    this.requestTimeout = const Duration(seconds: 20),
    Duration Function()? elapsed,
  }) : _elapsed = elapsed ?? RegistrationWindowTiming.createMonotonicElapsed(),
       _sessionStore = _sessionStoreFor(repository) {
    _sessionStore.attachedController = this;
    _restoreSessionSwitchState();
    _sessionStore.uncertainCancelIds.addAll(_sessionStore.unresolvedCancelIds);
  }

  static final Expando<_SwitchTransactionSessionStore> _sessionStores =
      Expando<_SwitchTransactionSessionStore>('registration_switch_sessions');

  static _SwitchTransactionSessionStore _sessionStoreFor(
    StudentRegistrationRepository repository,
  ) {
    return _sessionStores[repository] ??= _SwitchTransactionSessionStore();
  }

  final StudentRegistrationRepository repository;
  final Duration requestTimeout;
  final Duration Function() _elapsed;
  final _SwitchTransactionSessionStore _sessionStore;

  RegistrationWindowContext window = const RegistrationWindowContext(
    status: RegistrationWindowStatus.closed,
  );
  AcademicTerm? get activeTerm => window.term;
  int? get roundNumber => window.roundNumber;

  bool canEditPhase(int phase) =>
      !contextLoading &&
      contextError == null &&
      !_isMonotonicWindowExpired() &&
      window.canEditPhase(phase);
  RegistrationViewModel? results;
  bool contextLoading = false;
  bool resultsLoading = false;
  String? contextError;
  String? resultsError;

  List<CourseSectionDto> switchCandidates = const [];
  bool switchCandidatesLoading = false;
  String? switchCandidatesError;
  bool switchSubmitting = false;
  bool switchReconciling = false;
  bool switchOutcomeUncertain = false;
  String? switchSubmitError;
  SwitchSectionOutcome? _pendingLateSheetOutcome;
  final Set<int> cancelSubmittingIds = <int>{};
  RegistrationEligibilityDto? eligibility;
  bool eligibilityLoading = false;
  Object? eligibilityError;
  bool registrationSubmitting = false;
  String? registrationError;

  bool isCancelUncertain(int enrollmentId) =>
      _sessionStore.uncertainCancelIds.contains(enrollmentId);

  RegistrationWorkflowTab activeTab = RegistrationWorkflowTab.planned;
  OutsidePlanFilter outsidePlanFilter = OutsidePlanFilter.overview;
  StudentRegistrationPlanDto? _rawPlanDto;
  List<CourseSectionDto> _availableSectionsFallback = const [];
  AcademicProgressDetails? _f23Progress;
  bool f23Loading = false;
  String? f23Error;
  RegistrationPlanSnapshot? plan;
  bool planLoading = false;
  String? planError;
  final Map<int, SelectedRegistrationItem> _selectedByCourseId =
      <int, SelectedRegistrationItem>{};
  final Set<int> _uncertainBatchCourseIds = <int>{};
  bool batchSubmitting = false;
  BatchRegistrationSummary? lastBatchSummary;
  String outsideSearchQuery = '';
  bool outsideSearchExecuted = false;
  bool outsideSearchLoading = false;
  String? outsideSearchError;
  List<OutsideCurriculumSearchItem> outsideSearchResults = const [];
  int outsideSearchPage = 1;
  int outsideSearchTotalItems = 0;
  bool outsideSearchHasMore = false;
  VoidCallback? onAcademicDataMutated;

  int _epoch = 0;
  int _planEpoch = 0;
  int _catalogSearchEpoch = 0;
  int _batchEpoch = 0;
  int _eligibilityEpoch = 0;
  int _registrationEpoch = 0;
  int _switchLoadEpoch = 0;
  int _switchSubmitEpoch = 0;
  bool _disposed = false;
  Timer? _boundaryTimer;
  Duration? _windowDeadlineElapsed;
  (int, DateTime)? _zeroRemainingGuardKey;

  void _restoreSessionSwitchState() {
    final pending = _sessionStore.pending;
    if (pending == null || pending.cleared) return;
    if (pending.lateSuccess != null || pending.lateBusinessError != null) {
      pending.cleared = true;
      _sessionStore.pending = null;
      return;
    }
    if (pending.lateWindowError != null) {
      pending.cleared = true;
      _sessionStore.pending = null;
      return;
    }
    pending.timedOutOrDetached = true;
    switchOutcomeUncertain = true;
    switchSubmitError = pending.statusMessage;
  }

  SwitchSectionOutcome? consumeLateSheetOutcome() {
    final outcome = _pendingLateSheetOutcome;
    _pendingLateSheetOutcome = null;
    return outcome;
  }

  Future<void> loadContext() => _fetchContext(triggeredByBoundary: false);

  Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  }) async {
    if (_disposed) {
      throw StateError('Registration controller đã được giải phóng.');
    }
    final request = ++_eligibilityEpoch;
    eligibilityLoading = true;
    eligibilityError = null;
    eligibility = null;
    notifyListeners();
    try {
      final result = await repository
          .checkRegistrationEligibility(
            sectionId,
            enrollmentType: enrollmentType,
          )
          .timeout(requestTimeout);
      if (_disposed || request != _eligibilityEpoch) return result;
      eligibility = result;
      eligibilityLoading = false;
      notifyListeners();
      return result;
    } catch (error) {
      if (!_disposed && request == _eligibilityEpoch) {
        eligibilityLoading = false;
        eligibilityError = error;
        notifyListeners();
      }
      rethrow;
    }
  }

  Future<RegistrationOutcome> registerSection(
    int sectionId, {
    String? enrollmentType,
  }) async {
    if (_disposed ||
        registrationSubmitting ||
        window.status != RegistrationWindowStatus.open ||
        _isMonotonicWindowExpired()) {
      return const RegistrationOutcome(kind: RegistrationResultKind.ignored);
    }
    final request = ++_registrationEpoch;
    registrationSubmitting = true;
    registrationError = null;
    notifyListeners();
    try {
      final enrollment = await repository
          .registerSection(sectionId, enrollmentType: enrollmentType)
          .timeout(requestTimeout);
      if (_disposed || request != _registrationEpoch) {
        return const RegistrationOutcome(kind: RegistrationResultKind.ignored);
      }
      registrationSubmitting = false;
      notifyListeners();
      notifyStudentTimetableChanged();
      await _fetchContext(
        triggeredByBoundary: false,
        forceOverrideLoading: true,
      );
      return RegistrationOutcome(
        kind: RegistrationResultKind.succeeded,
        enrollment: enrollment,
        message: 'Đăng ký học phần thành công.',
      );
    } on AppException catch (error) {
      if (_disposed || request != _registrationEpoch) {
        return const RegistrationOutcome(kind: RegistrationResultKind.ignored);
      }
      registrationSubmitting = false;
      registrationError = registrationErrorMessage(error);
      final message = registrationError;
      notifyListeners();
      if (const {
        'REGISTRATION_CLOSED',
        'REGISTRATION_NOT_YET_OPEN',
        'PHASE_LOCKED',
      }.contains(error.code.toUpperCase())) {
        await _fetchContext(
          triggeredByBoundary: false,
          forceOverrideLoading: true,
        );
      }
      return RegistrationOutcome(
        kind: RegistrationResultKind.rejected,
        message: message,
      );
    } catch (_) {
      if (_disposed || request != _registrationEpoch) {
        return const RegistrationOutcome(kind: RegistrationResultKind.ignored);
      }
      registrationSubmitting = false;
      registrationError =
          'Chưa thể xác nhận kết quả đăng ký. Vui lòng làm mới danh sách để kiểm tra; không gửi lại yêu cầu lúc này.';
      notifyListeners();
      return RegistrationOutcome(
        kind: RegistrationResultKind.uncertain,
        message: registrationError,
      );
    }
  }

  /// Re-fetches the authoritative backend context before loading registrations.
  Future<void> refresh() async {
    if (_disposed || contextLoading || resultsLoading) return;
    await _fetchContext(triggeredByBoundary: false);
  }

  Future<CancelRegistrationOutcome> cancelRegistration(
    StudentEnrollmentDto enrollment,
  ) async {
    final id = enrollment.enrollmentId;
    if (_disposed ||
        id <= 0 ||
        !canEditPhase(enrollment.section.teachingPhase) ||
        !enrollment.isOfficial ||
        enrollment.status.toUpperCase() != 'ENROLLED' ||
        _sessionStore.unresolvedCancelIds.contains(id)) {
      return const CancelRegistrationOutcome(
        kind: CancelRegistrationResultKind.ignored,
      );
    }

    _sessionStore.unresolvedCancelIds.add(id);
    cancelSubmittingIds.add(id);
    notifyListeners();

    try {
      final fresh = resolveRegistrationWindowFromContext(
        await repository.getRegistrationContext().timeout(requestTimeout),
      );
      if (_disposed) {
        _sessionStore.unresolvedCancelIds.remove(id);
        cancelSubmittingIds.remove(id);
        return const CancelRegistrationOutcome(
          kind: CancelRegistrationResultKind.ignored,
        );
      }
      if (fresh.status != RegistrationWindowStatus.open ||
          fresh.term?.id != enrollment.section.termId ||
          !fresh.canEditPhase(enrollment.section.teachingPhase)) {
        _sessionStore.unresolvedCancelIds.remove(id);
        cancelSubmittingIds.remove(id);
        window = fresh;
        notifyListeners();
        return const CancelRegistrationOutcome(
          kind: CancelRegistrationResultKind.rejected,
          message: 'Lớp học phần không được phép hủy trong đợt hiện tại.',
        );
      }
    } catch (error) {
      _sessionStore.unresolvedCancelIds.remove(id);
      cancelSubmittingIds.remove(id);
      if (!_disposed) notifyListeners();
      return CancelRegistrationOutcome(
        kind: CancelRegistrationResultKind.rejected,
        message: registrationErrorMessage(error),
      );
    }

    try {
      await repository.cancelRegistration(id).timeout(requestTimeout);
    } on AppException catch (error) {
      _sessionStore.unresolvedCancelIds.remove(id);
      _sessionStore.uncertainCancelIds.remove(id);
      cancelSubmittingIds.remove(id);
      if (_disposed) {
        return const CancelRegistrationOutcome(
          kind: CancelRegistrationResultKind.ignored,
        );
      }
      notifyListeners();
      return CancelRegistrationOutcome(
        kind: CancelRegistrationResultKind.rejected,
        message: registrationErrorMessage(error),
      );
    } catch (_) {
      cancelSubmittingIds.remove(id);
      _sessionStore.uncertainCancelIds.add(id);
      if (_disposed) {
        return const CancelRegistrationOutcome(
          kind: CancelRegistrationResultKind.ignored,
        );
      }
      notifyListeners();
      await _fetchContext(
        triggeredByBoundary: false,
        forceOverrideLoading: true,
      );
      if (_disposed) {
        return const CancelRegistrationOutcome(
          kind: CancelRegistrationResultKind.ignored,
        );
      }
      if (_cancelConfirmedAbsent(id)) {
        notifyStudentTimetableChanged();
        return const CancelRegistrationOutcome(
          kind: CancelRegistrationResultKind.succeeded,
          message: 'Đã xác nhận đăng ký học phần được hủy.',
        );
      }
      return const CancelRegistrationOutcome(
        kind: CancelRegistrationResultKind.uncertain,
        message:
            'Chưa thể xác nhận kết quả hủy đăng ký. Vui lòng làm mới danh sách để kiểm tra; không gửi lại yêu cầu lúc này.',
      );
    }

    cancelSubmittingIds.remove(id);
    if (_disposed) {
      return const CancelRegistrationOutcome(
        kind: CancelRegistrationResultKind.ignored,
      );
    }
    _sessionStore.uncertainCancelIds.add(id);
    notifyListeners();
    notifyStudentTimetableChanged();
    await _fetchContext(
      triggeredByBoundary: false,
      forceOverrideLoading: true,
    );
    if (_disposed) {
      return const CancelRegistrationOutcome(
        kind: CancelRegistrationResultKind.ignored,
      );
    }
    if (_cancelConfirmedAbsent(id)) {
      return const CancelRegistrationOutcome(
        kind: CancelRegistrationResultKind.succeeded,
        message: 'Đã hủy đăng ký học phần thành công.',
      );
    }
    return const CancelRegistrationOutcome(
      kind: CancelRegistrationResultKind.succeededUnsynced,
      message:
          'Backend đã hủy đăng ký, nhưng danh sách chưa đồng bộ. Vui lòng tải lại để kiểm tra.',
    );
  }

  bool _cancelConfirmedAbsent(int id) =>
      results != null &&
      !results!.active.any((item) => item.enrollmentId == id);

  /// Called when the app returns from the background.
  void onResume() {
    if (_disposed) return;
    if (_isMonotonicWindowExpired()) {
      _lockWindowImmediately(RegistrationWindowStatus.closed);
    }
    if (!contextLoading && !switchSubmitting && !switchReconciling) {
      unawaited(loadContext());
    }
  }

  /// Resets only sheet UI selection/candidates; preserves in-flight or uncertain
  /// switch transaction locks across sheet close/reopen within the session.
  void resetSwitchSheetState() {
    if (_disposed) return;
    _switchLoadEpoch++;
    switchCandidates = const [];
    switchCandidatesLoading = false;
    switchCandidatesError = null;
    _pendingLateSheetOutcome = null;
    final pending = _sessionStore.pending;
    if (pending != null && !pending.cleared && !pending.isSettled) {
      switchOutcomeUncertain = true;
      switchSubmitError = pending.statusMessage;
    } else if (!switchSubmitting &&
        !switchReconciling &&
        !switchOutcomeUncertain) {
      switchSubmitError = null;
    }
    notifyListeners();
  }

  Future<void> loadSwitchCandidates(
    StudentEnrollmentDto current, {
    bool keepSubmitError = false,
  }) async {
    final expectedTermId = current.section.termId;
    if (_disposed) return;
    if (!canEditPhase(current.section.teachingPhase) ||
        window.status != RegistrationWindowStatus.open ||
        activeTerm?.id != expectedTermId ||
        _isMonotonicWindowExpired()) {
      await _fetchContext(triggeredByBoundary: true);
      return;
    }

    final contextEpoch = _epoch;
    final loadEpoch = ++_switchLoadEpoch;
    switchCandidatesLoading = true;
    switchCandidatesError = null;
    switchCandidates = const [];
    final pending = _sessionStore.pending;
    final hasUnresolvedSessionSwitch =
        pending != null && !pending.cleared && !pending.isSettled;
    if (hasUnresolvedSessionSwitch) {
      switchOutcomeUncertain = true;
      switchSubmitError = pending.statusMessage;
    } else if (!keepSubmitError && !switchOutcomeUncertain) {
      switchSubmitError = null;
    }
    notifyListeners();

    try {
      final curriculumSections = await repository
          .getAvailableSections(expectedTermId)
          .timeout(requestTimeout);
      final allSections = <int, CourseSectionDto>{
        for (final section in curriculumSections) section.id: section,
      };
      // getAvailableSections is curriculum-only. The official search also
      // exposes outside-curriculum groups for the same course and term.
      for (var page = 1; ; page++) {
        final found = await repository
            .searchAvailableSections(
              expectedTermId,
              current.section.courseCode,
              scope: 'ALL',
              page: page,
              pageSize: 100,
            )
            .timeout(requestTimeout);
        for (final item in found.items) {
          final section = item.section;
          if (section.courseId == current.section.courseId) {
            allSections[section.id] = section;
          }
        }
        if (!found.hasMore) break;
      }
      if (_disposed ||
          loadEpoch != _switchLoadEpoch ||
          contextEpoch != _epoch ||
          activeTerm?.id != expectedTermId) {
        return;
      }
      if (_isMonotonicWindowExpired()) {
        switchCandidatesLoading = false;
        await _fetchContext(triggeredByBoundary: true);
        return;
      }
      switchCandidates = filterSwitchCandidates(
        allSections.values.toList(),
        current: current,
        activeTermId: expectedTermId,
      ).where((section) => canEditPhase(section.teachingPhase)).toList();
      switchCandidatesLoading = false;
      notifyListeners();
    } catch (error) {
      if (_disposed ||
          loadEpoch != _switchLoadEpoch ||
          contextEpoch != _epoch) {
        return;
      }
      if (error is AppException) {
        final code = error.code.toUpperCase();
        if (code == 'REGISTRATION_CLOSED' || code == 'MULTIPLE_OPEN_TERMS') {
          switchCandidatesLoading = false;
          await _fetchContext(
            triggeredByBoundary: true,
            reverifyOnWindowError: false,
          );
          return;
        }
      }
      if (_isMonotonicWindowExpired()) {
        switchCandidatesLoading = false;
        await _fetchContext(triggeredByBoundary: true);
        return;
      }
      switchCandidatesLoading = false;
      switchCandidatesError = registrationErrorMessage(error);
      notifyListeners();
    }
  }

  bool get _hasBlockingSessionSwitch {
    final pending = _sessionStore.pending;
    return pending != null && !pending.cleared && !pending.isSettled;
  }

  void _clearPendingSwitch(_PendingSwitchTransaction pending) {
    pending.cleared = true;
    if (identical(_sessionStore.pending, pending)) {
      _sessionStore.pending = null;
    }
  }

  String _findTargetSectionCode(int targetSectionId) {
    for (final candidate in switchCandidates) {
      if (candidate.id == targetSectionId) {
        return candidate.sectionCode;
      }
    }
    return '#$targetSectionId';
  }

  void _trackOriginalSwitchFuture({
    required _PendingSwitchTransaction pending,
    required Future<StudentEnrollmentDto> rawFuture,
  }) {
    rawFuture.then(
      (updated) {
        if (pending.cleared) return;
        pending.lateSuccess = updated;
        if (!pending.timedOutOrDetached) return;
        final attached = _sessionStore.attachedController;
        if (attached != null && !attached._disposed) {
          unawaited(attached._onPendingSwitchSettled(pending));
        }
      },
      onError: (Object error, StackTrace _) {
        if (pending.cleared || !pending.timedOutOrDetached) return;
        if (error is AppException) {
          if (F01AuthController.isSessionInvalidError(error)) {
            return;
          }
          final code = error.code.toUpperCase();
          if (code == 'REGISTRATION_CLOSED' || code == 'MULTIPLE_OPEN_TERMS') {
            pending.lateWindowError = error;
          } else {
            pending.lateBusinessError = error;
          }
          final attached = _sessionStore.attachedController;
          if (attached != null && !attached._disposed) {
            unawaited(attached._onPendingSwitchSettled(pending));
          }
        }
      },
    );
  }

  Future<void> _onPendingSwitchSettled(
    _PendingSwitchTransaction pending,
  ) async {
    if (_disposed || pending.cleared || switchReconciling) return;
    await _applySettledPendingSwitch(
      pending: pending,
      submitEpoch: ++_switchSubmitEpoch,
      fromLateCallback: true,
    );
  }

  Future<SwitchSectionOutcome> _applySettledPendingSwitch({
    required _PendingSwitchTransaction pending,
    required int submitEpoch,
    required bool fromLateCallback,
  }) async {
    if (_disposed || submitEpoch != _switchSubmitEpoch) {
      return const SwitchSectionOutcome(
        kind: SwitchSectionResultKind.cancelled,
      );
    }

    if (pending.lateSuccess case final updated?) {
      _clearPendingSwitch(pending);
      switchSubmitting = false;
      switchReconciling = true;
      switchOutcomeUncertain = false;
      switchSubmitError = null;
      notifyListeners();

      await _fetchContext(
        triggeredByBoundary: false,
        forceOverrideLoading: true,
      );
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }

      switchReconciling = false;
      final outcome = SwitchSectionOutcome(
        kind: SwitchSectionResultKind.uncertainConfirmedSucceeded,
        updatedEnrollment: updated,
        message:
            'Đã đối soát với hệ thống: chuyển sang nhóm ${updated.section.sectionCode} thành công.',
      );
      if (fromLateCallback) {
        _pendingLateSheetOutcome = outcome;
      }
      notifyListeners();
      return outcome;
    }

    if (pending.lateWindowError case final windowErr?) {
      _clearPendingSwitch(pending);
      switchSubmitting = false;
      switchReconciling = false;
      switchOutcomeUncertain = false;
      switchSubmitError = null;
      final code = windowErr.code.toUpperCase();
      _lockWindowImmediately(
        code == 'MULTIPLE_OPEN_TERMS'
            ? RegistrationWindowStatus.multipleOpenTerms
            : RegistrationWindowStatus.closed,
      );
      const outcome = SwitchSectionOutcome(
        kind: SwitchSectionResultKind.windowInvalidated,
        message: 'Cửa sổ đăng ký đã đóng; kết quả cũ đã được ẩn.',
      );
      if (fromLateCallback) {
        _pendingLateSheetOutcome = outcome;
        notifyListeners();
      }
      return outcome;
    }

    final bizErr = pending.lateBusinessError!;
    _clearPendingSwitch(pending);
    switchSubmitting = false;
    switchReconciling = false;
    switchOutcomeUncertain = false;
    switchSubmitError = registrationErrorMessage(bizErr);
    notifyListeners();
    final expectedTermId = pending.enrollment.section.termId;
    if (window.status == RegistrationWindowStatus.open &&
        activeTerm?.id == expectedTermId &&
        !_isMonotonicWindowExpired()) {
      await loadSwitchCandidates(pending.enrollment, keepSubmitError: true);
    }
    return SwitchSectionOutcome(
      kind: SwitchSectionResultKind.confirmedRejected,
      message: switchSubmitError,
    );
  }

  Future<SwitchSectionOutcome> submitSectionSwitch({
    required StudentEnrollmentDto current,
    required int targetSectionId,
  }) async {
    if (_disposed ||
        switchSubmitting ||
        switchReconciling ||
        switchOutcomeUncertain ||
        _hasBlockingSessionSwitch) {
      return const SwitchSectionOutcome(
        kind: SwitchSectionResultKind.cancelled,
      );
    }
    if (!canEditPhase(current.section.teachingPhase) ||
        !current.isOfficial ||
        current.status.toUpperCase() != 'ENROLLED' ||
        current.enrollmentId <= 0 ||
        targetSectionId <= 0 ||
        targetSectionId == current.section.id) {
      return const SwitchSectionOutcome(
        kind: SwitchSectionResultKind.cancelled,
      );
    }
    final expectedTermId = current.section.termId;
    if (window.status != RegistrationWindowStatus.open ||
        activeTerm?.id != expectedTermId ||
        _isMonotonicWindowExpired()) {
      await _fetchContext(triggeredByBoundary: true);
      return const SwitchSectionOutcome(
        kind: SwitchSectionResultKind.windowInvalidated,
      );
    }

    final submitEpoch = ++_switchSubmitEpoch;
    switchSubmitting = true;
    switchSubmitError = null;
    switchOutcomeUncertain = false;
    _pendingLateSheetOutcome = null;
    notifyListeners();

    // 1. Re-verify Registration Context immediately before calling switchSection.
    final preflightResult = await _reverifyOpenContextBeforeWrite(
      expectedTermId: expectedTermId,
      submitEpoch: submitEpoch,
    );
    if (preflightResult != null) {
      return preflightResult;
    }
    if (_disposed ||
        submitEpoch != _switchSubmitEpoch ||
        _hasBlockingSessionSwitch) {
      switchSubmitting = false;
      notifyListeners();
      return const SwitchSectionOutcome(
        kind: SwitchSectionResultKind.cancelled,
      );
    }
    final target = switchCandidates
        .where((section) => section.id == targetSectionId)
        .firstOrNull;
    if (!canEditPhase(current.section.teachingPhase) ||
        target == null ||
        !canEditPhase(target.teachingPhase)) {
      switchSubmitting = false;
      switchSubmitError =
          'Lớp nguồn hoặc lớp đích không được phép đổi trong đợt này.';
      notifyListeners();
      return SwitchSectionOutcome(
        kind: SwitchSectionResultKind.confirmedRejected,
        message: switchSubmitError,
      );
    }

    // 2. Execute authoritative Backend switchSection transaction and track the
    // original RPC Future across timeouts within this authenticated session.
    final targetCode = _findTargetSectionCode(targetSectionId);
    final pending = _PendingSwitchTransaction(
      enrollment: current,
      targetSectionId: targetSectionId,
      targetSectionCode: targetCode,
      statusMessage:
          'Kết nối gián đoạn nên chưa thể xác nhận kết quả chuyển sang nhóm $targetCode. Không tự gửi lại; vui lòng bấm "Kiểm tra lại kết quả".',
    );
    _sessionStore.pending = pending;

    final Future<StudentEnrollmentDto> rawFuture;
    try {
      rawFuture = repository.switchSection(
        current.enrollmentId,
        targetSectionId,
      );
    } on AppException catch (error) {
      _clearPendingSwitch(pending);
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      return _handleImmediateAppException(
        error: error,
        current: current,
        expectedTermId: expectedTermId,
      );
    } catch (_) {
      pending.timedOutOrDetached = true;
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      return _reconcileUncertainSwitch(
        pending: pending,
        submitEpoch: submitEpoch,
      );
    }

    _trackOriginalSwitchFuture(pending: pending, rawFuture: rawFuture);

    try {
      final updated = await rawFuture.timeout(requestTimeout);
      _clearPendingSwitch(pending);
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }

      await _fetchContext(
        triggeredByBoundary: false,
        forceOverrideLoading: true,
      );
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }

      switchSubmitting = false;
      switchOutcomeUncertain = false;
      switchSubmitError = null;
      notifyListeners();
      return SwitchSectionOutcome(
        kind: SwitchSectionResultKind.succeeded,
        updatedEnrollment: updated,
        message:
            'Đã chuyển sang nhóm ${updated.section.sectionCode} thành công.',
      );
    } on AppException catch (error) {
      _clearPendingSwitch(pending);
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      return _handleImmediateAppException(
        error: error,
        current: current,
        expectedTermId: expectedTermId,
      );
    } catch (_) {
      // Timeout or transport drop: detach wait and track original Future +
      // reconcile read-only. Never assume rollback or auto-retry write!
      pending.timedOutOrDetached = true;
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      if (pending.isSettled) {
        return await _applySettledPendingSwitch(
          pending: pending,
          submitEpoch: submitEpoch,
          fromLateCallback: false,
        );
      }
      return _reconcileUncertainSwitch(
        pending: pending,
        submitEpoch: submitEpoch,
      );
    }
  }

  Future<SwitchSectionOutcome> _handleImmediateAppException({
    required AppException error,
    required StudentEnrollmentDto current,
    required int expectedTermId,
  }) async {
    final code = error.code.toUpperCase();
    if (code == 'REGISTRATION_CLOSED' || code == 'MULTIPLE_OPEN_TERMS') {
      switchSubmitting = false;
      await _fetchContext(
        triggeredByBoundary: true,
        reverifyOnWindowError: false,
        forceOverrideLoading: true,
      );
      return const SwitchSectionOutcome(
        kind: SwitchSectionResultKind.windowInvalidated,
      );
    }

    // Confirmed business rejection from Backend: keep old enrollment intact.
    switchSubmitting = false;
    switchSubmitError = registrationErrorMessage(error);
    notifyListeners();
    if (window.status == RegistrationWindowStatus.open &&
        activeTerm?.id == expectedTermId &&
        !_isMonotonicWindowExpired()) {
      await loadSwitchCandidates(current, keepSubmitError: true);
    }
    return SwitchSectionOutcome(
      kind: SwitchSectionResultKind.confirmedRejected,
      message: switchSubmitError,
    );
  }

  /// Non-mutating reconciliation invoked manually if initial timeout recovery
  /// could not confirm completion. Never retries `switchSection`.
  Future<SwitchSectionOutcome> reconcileUncertainSwitch(
    StudentEnrollmentDto current,
  ) async {
    final pending = _sessionStore.pending;
    if (_disposed ||
        switchReconciling ||
        switchSubmitting ||
        pending == null ||
        pending.cleared) {
      return const SwitchSectionOutcome(
        kind: SwitchSectionResultKind.cancelled,
      );
    }
    if (pending.isSettled) {
      return _applySettledPendingSwitch(
        pending: pending,
        submitEpoch: ++_switchSubmitEpoch,
        fromLateCallback: false,
      );
    }
    return _reconcileUncertainSwitch(
      pending: pending,
      submitEpoch: ++_switchSubmitEpoch,
    );
  }

  Future<SwitchSectionOutcome?> _reverifyOpenContextBeforeWrite({
    required int expectedTermId,
    required int submitEpoch,
  }) async {
    final requestStartedElapsed = _elapsed();
    try {
      final dto = await repository.getRegistrationContext().timeout(
        requestTimeout,
      );
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      final responseReceivedElapsed = _elapsed();
      final resolved = resolveRegistrationWindowFromContext(dto);
      if (resolved.status == RegistrationWindowStatus.notYetOpen) {
        switchSubmitting = false;
        _applyNonOpenOrChangedContext(resolved);
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.windowInvalidated,
        );
      }
      if (resolved.status != RegistrationWindowStatus.open ||
          resolved.term?.id != expectedTermId) {
        switchSubmitting = false;
        _applyNonOpenOrChangedContext(resolved);
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.windowInvalidated,
        );
      }

      final timing = RegistrationWindowTiming.fromOpenContext(
        context: resolved,
        requestStartedElapsed: requestStartedElapsed,
        responseReceivedElapsed: responseReceivedElapsed,
      );
      if (timing.adjustedRemaining.isNegative) {
        switchSubmitting = false;
        _lockWindowImmediately(RegistrationWindowStatus.closed);
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.windowInvalidated,
        );
      }

      _windowDeadlineElapsed = timing.deadlineElapsed;
      window = resolved;
      _scheduleBoundaryTimer(timing, triggeredByBoundary: false);
      return null;
    } on AppException catch (error) {
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      final code = error.code.toUpperCase();
      switchSubmitting = false;
      if (code == 'REGISTRATION_CLOSED' || code == 'MULTIPLE_OPEN_TERMS') {
        _lockWindowImmediately(
          code == 'MULTIPLE_OPEN_TERMS'
              ? RegistrationWindowStatus.multipleOpenTerms
              : RegistrationWindowStatus.closed,
        );
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.windowInvalidated,
        );
      }
      switchSubmitError = registrationErrorMessage(error);
      notifyListeners();
      return SwitchSectionOutcome(
        kind: SwitchSectionResultKind.confirmedRejected,
        message: switchSubmitError,
      );
    } on RegistrationContextInconsistentException catch (error) {
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      switchSubmitting = false;
      _lockWindowImmediately(RegistrationWindowStatus.closed);
      contextError = registrationErrorMessage(error);
      notifyListeners();
      return const SwitchSectionOutcome(
        kind: SwitchSectionResultKind.windowInvalidated,
      );
    } catch (error) {
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      // Pre-flight failed before switchSection was invoked: no write happened.
      switchSubmitting = false;
      switchSubmitError = registrationErrorMessage(error);
      notifyListeners();
      return SwitchSectionOutcome(
        kind: SwitchSectionResultKind.confirmedRejected,
        message: switchSubmitError,
      );
    }
  }

  StudentEnrollmentDto? _findConfirmedTargetEnrollment(
    RegistrationViewModel model,
    _PendingSwitchTransaction pending,
  ) {
    final oldStillActive = model.active.any(
      (item) => item.enrollmentId == pending.enrollment.enrollmentId,
    );
    if (oldStillActive) {
      return null;
    }
    for (final item in model.active) {
      if (item.section.courseId == pending.enrollment.section.courseId &&
          item.section.id == pending.targetSectionId &&
          item.enrollmentId != pending.enrollment.enrollmentId) {
        return item;
      }
    }
    return null;
  }

  Future<SwitchSectionOutcome> _reconcileUncertainSwitch({
    required _PendingSwitchTransaction pending,
    required int submitEpoch,
  }) async {
    if (pending.isSettled) {
      return _applySettledPendingSwitch(
        pending: pending,
        submitEpoch: submitEpoch,
        fromLateCallback: false,
      );
    }

    final current = pending.enrollment;
    final expectedTermId = current.section.termId;
    switchSubmitting = false;
    switchOutcomeUncertain = true;
    switchReconciling = true;
    switchSubmitError =
        'Kết nối gián đoạn nên chưa thể xác nhận kết quả chuyển nhóm. Đang kiểm tra lại hệ thống...';
    pending.statusMessage = switchSubmitError!;
    notifyListeners();

    final requestStartedElapsed = _elapsed();
    RegistrationWindowContext resolved;
    RegistrationWindowTiming? timing;
    try {
      final dto = await repository.getRegistrationContext().timeout(
        requestTimeout,
      );
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      if (pending.isSettled) {
        return await _applySettledPendingSwitch(
          pending: pending,
          submitEpoch: submitEpoch,
          fromLateCallback: false,
        );
      }
      final responseReceivedElapsed = _elapsed();
      resolved = resolveRegistrationWindowFromContext(dto);
      if (resolved.status == RegistrationWindowStatus.open) {
        timing = RegistrationWindowTiming.fromOpenContext(
          context: resolved,
          requestStartedElapsed: requestStartedElapsed,
          responseReceivedElapsed: responseReceivedElapsed,
        );
      }
    } catch (_) {
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      if (pending.isSettled) {
        return await _applySettledPendingSwitch(
          pending: pending,
          submitEpoch: submitEpoch,
          fromLateCallback: false,
        );
      }
      switchReconciling = false;
      switchOutcomeUncertain = true;
      switchSubmitError =
          'Chưa thể xác nhận kết quả chuyển nhóm do mất kết nối. Không tự gửi lại; vui lòng bấm "Kiểm tra lại kết quả".';
      pending.statusMessage = switchSubmitError!;
      notifyListeners();
      return SwitchSectionOutcome(
        kind: SwitchSectionResultKind.uncertainNeedsRefresh,
        message: switchSubmitError,
      );
    }

    if (resolved.status != RegistrationWindowStatus.open) {
      switchReconciling = false;
      _applyNonOpenOrChangedContext(resolved);
      return const SwitchSectionOutcome(
        kind: SwitchSectionResultKind.windowInvalidated,
        message: 'Cửa sổ đăng ký đã đóng; kết quả cũ đã được ẩn.',
      );
    }

    if (resolved.term!.id != expectedTermId) {
      switchReconciling = false;
      await _fetchContext(
        triggeredByBoundary: false,
        forceOverrideLoading: true,
      );
      return const SwitchSectionOutcome(
        kind: SwitchSectionResultKind.windowInvalidated,
      );
    }

    if (timing!.adjustedRemaining.isNegative) {
      switchReconciling = false;
      _lockWindowImmediately(RegistrationWindowStatus.closed);
      return const SwitchSectionOutcome(
        kind: SwitchSectionResultKind.windowInvalidated,
      );
    }

    _windowDeadlineElapsed = timing.deadlineElapsed;
    window = resolved;
    _scheduleBoundaryTimer(timing, triggeredByBoundary: false);

    try {
      final records = await repository
          .getMyRegistrations(expectedTermId)
          .timeout(requestTimeout);
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      if (pending.isSettled) {
        return await _applySettledPendingSwitch(
          pending: pending,
          submitEpoch: submitEpoch,
          fromLateCallback: false,
        );
      }
      if (_isMonotonicWindowExpired()) {
        switchReconciling = false;
        await _fetchContext(
          triggeredByBoundary: true,
          forceOverrideLoading: true,
        );
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.windowInvalidated,
        );
      }

      final model = RegistrationViewModel(records, expectedTermId);
      results = model;
      resultsError = null;
      resultsLoading = false;

      final confirmedTarget = _findConfirmedTargetEnrollment(model, pending);
      if (confirmedTarget != null) {
        _clearPendingSwitch(pending);
        switchReconciling = false;
        switchOutcomeUncertain = false;
        switchSubmitError = null;
        notifyListeners();
        return SwitchSectionOutcome(
          kind: SwitchSectionResultKind.uncertainConfirmedSucceeded,
          updatedEnrollment: confirmedTarget,
          message:
              'Đã đối soát với hệ thống: chuyển sang nhóm ${confirmedTarget.section.sectionCode} thành công.',
        );
      }

      // Still seeing old enrollment (or ambiguous read) is NOT proof the
      // timed-out Backend transaction rolled back; keep switch locked.
      final oldStillActive = model.active.any(
        (item) => item.enrollmentId == current.enrollmentId,
      );
      switchReconciling = false;
      switchOutcomeUncertain = true;
      switchSubmitError = oldStillActive
          ? 'Hệ thống hiện vẫn ghi nhận nhóm ${current.section.sectionCode}, nhưng giao dịch chuyển sang nhóm ${pending.targetSectionCode} chưa có xác nhận kết thúc từ máy chủ nên thao tác chuyển nhóm vẫn tạm khóa. Vui lòng bấm "Kiểm tra lại kết quả".'
          : 'Chưa đủ dữ liệu xác nhận kết quả chuyển sang nhóm ${pending.targetSectionCode}. Không tự gửi lại; vui lòng bấm "Kiểm tra lại kết quả".';
      pending.statusMessage = switchSubmitError!;
      notifyListeners();
      return SwitchSectionOutcome(
        kind: SwitchSectionResultKind.uncertainNeedsRefresh,
        message: switchSubmitError,
      );
    } on AppException catch (error) {
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      if (pending.isSettled) {
        return await _applySettledPendingSwitch(
          pending: pending,
          submitEpoch: submitEpoch,
          fromLateCallback: false,
        );
      }
      final code = error.code.toUpperCase();
      if (code == 'REGISTRATION_CLOSED' || code == 'MULTIPLE_OPEN_TERMS') {
        switchReconciling = false;
        _lockWindowImmediately(
          code == 'MULTIPLE_OPEN_TERMS'
              ? RegistrationWindowStatus.multipleOpenTerms
              : RegistrationWindowStatus.closed,
        );
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.windowInvalidated,
        );
      }
      switchReconciling = false;
      switchOutcomeUncertain = true;
      switchSubmitError =
          'Chưa thể xác nhận kết quả chuyển nhóm từ danh sách đăng ký. Vui lòng bấm "Kiểm tra lại kết quả".';
      pending.statusMessage = switchSubmitError!;
      notifyListeners();
      return SwitchSectionOutcome(
        kind: SwitchSectionResultKind.uncertainNeedsRefresh,
        message: switchSubmitError,
      );
    } catch (_) {
      if (_disposed || submitEpoch != _switchSubmitEpoch) {
        return const SwitchSectionOutcome(
          kind: SwitchSectionResultKind.cancelled,
        );
      }
      if (pending.isSettled) {
        return await _applySettledPendingSwitch(
          pending: pending,
          submitEpoch: submitEpoch,
          fromLateCallback: false,
        );
      }
      switchReconciling = false;
      switchOutcomeUncertain = true;
      switchSubmitError =
          'Chưa thể xác nhận kết quả chuyển nhóm sau khi mất kết nối. Vui lòng bấm "Kiểm tra lại kết quả".';
      pending.statusMessage = switchSubmitError!;
      notifyListeners();
      return SwitchSectionOutcome(
        kind: SwitchSectionResultKind.uncertainNeedsRefresh,
        message: switchSubmitError,
      );
    }
  }

  void _lockWindowImmediately(RegistrationWindowStatus status) {
    _epoch++;
    _switchLoadEpoch++;
    _boundaryTimer?.cancel();
    _windowDeadlineElapsed = null;
    results = null;
    resultsError = null;
    resultsLoading = false;
    switchCandidates = const [];
    switchCandidatesLoading = false;
    window = RegistrationWindowContext(status: status);
    notifyListeners();
  }

  void _applyNonOpenOrChangedContext(RegistrationWindowContext resolved) {
    _epoch++;
    _switchLoadEpoch++;
    _boundaryTimer?.cancel();
    _windowDeadlineElapsed = null;
    _zeroRemainingGuardKey = null;
    results = null;
    resultsError = null;
    resultsLoading = false;
    switchCandidates = const [];
    switchCandidatesLoading = false;
    window = resolved.status == RegistrationWindowStatus.open
        ? const RegistrationWindowContext(
            status: RegistrationWindowStatus.closed,
          )
        : resolved;
    notifyListeners();
  }

  Future<void> _fetchContext({
    required bool triggeredByBoundary,
    bool reverifyOnWindowError = true,
    bool forceOverrideLoading = false,
  }) async {
    if (_disposed || (contextLoading && !forceOverrideLoading)) return;
    final epoch = ++_epoch;
    _boundaryTimer?.cancel();
    contextLoading = true;
    resultsLoading = false;
    contextError = null;
    resultsError = null;
    results = null;
    _resetWorkflowBeforeContextFetch();
    _windowDeadlineElapsed = null;
    window = const RegistrationWindowContext(
      status: RegistrationWindowStatus.closed,
    );
    notifyListeners();

    final requestStartedElapsed = _elapsed();
    try {
      final dto = await repository.getRegistrationContext().timeout(
        requestTimeout,
      );
      if (!_isCurrent(epoch)) return;

      final responseReceivedElapsed = _elapsed();
      final resolved = resolveRegistrationWindowFromContext(dto);
      if (resolved.status == RegistrationWindowStatus.notYetOpen) {
        _zeroRemainingGuardKey = null;
        contextLoading = false;
        window = resolved;
        _clearWorkflowForClosedWindow();
        notifyListeners();
        final wait = resolved.windowStartAt!.difference(resolved.serverTime!);
        _boundaryTimer = Timer(wait.isNegative ? Duration.zero : wait, () {
          if (!_disposed) _fetchContext(triggeredByBoundary: true);
        });
        return;
      }
      if (resolved.status != RegistrationWindowStatus.open) {
        _zeroRemainingGuardKey = null;
        contextLoading = false;
        window = resolved;
        _clearWorkflowForClosedWindow();
        notifyListeners();
        return;
      }

      final timing = RegistrationWindowTiming.fromOpenContext(
        context: resolved,
        requestStartedElapsed: requestStartedElapsed,
        responseReceivedElapsed: responseReceivedElapsed,
      );

      if (timing.adjustedRemaining.isNegative) {
        contextLoading = false;
        if (!triggeredByBoundary &&
            _zeroRemainingGuardKey != timing.boundaryKey) {
          _zeroRemainingGuardKey = timing.boundaryKey;
          await _fetchContext(
            triggeredByBoundary: true,
            reverifyOnWindowError: reverifyOnWindowError,
          );
          return;
        }
        _zeroRemainingGuardKey = timing.boundaryKey;
        window = const RegistrationWindowContext(
          status: RegistrationWindowStatus.closed,
        );
        _clearWorkflowForClosedWindow();
        contextError =
            'Không thể xác nhận thời hạn mở đăng ký do độ trễ mạng. Vui lòng thử lại.';
        notifyListeners();
        return;
      }

      _windowDeadlineElapsed = timing.deadlineElapsed;
      contextLoading = false;
      window = resolved;
      _pruneSelectionsForWindow(resolved);
      _scheduleBoundaryTimer(
        timing,
        triggeredByBoundary: triggeredByBoundary,
      );
      notifyListeners();
      unawaited(
        _loadPlan(
          expectedTermId: resolved.term!.id!,
          reverifyOnWindowError: reverifyOnWindowError,
        ),
      );
      await _loadResults(
        expectedTermId: resolved.term!.id!,
        reverifyOnWindowError: reverifyOnWindowError,
      );
    } catch (error) {
      if (!_isCurrent(epoch)) return;
      contextLoading = false;
      _windowDeadlineElapsed = null;
      window = const RegistrationWindowContext(
        status: RegistrationWindowStatus.closed,
      );
      _clearWorkflowForClosedWindow();
      contextError = registrationErrorMessage(error);
      notifyListeners();
    }
  }

  Future<void> _loadResults({
    required int expectedTermId,
    required bool reverifyOnWindowError,
  }) async {
    if (_disposed ||
        window.status != RegistrationWindowStatus.open ||
        activeTerm?.id != expectedTermId ||
        resultsLoading) {
      return;
    }
    final epoch = ++_epoch;
    resultsLoading = true;
    resultsError = null;
    results = null;
    notifyListeners();
    try {
      final records = await repository
          .getMyRegistrations(expectedTermId)
          .timeout(requestTimeout);
      if (!_isCurrent(epoch) || activeTerm?.id != expectedTermId) return;

      if (_isMonotonicWindowExpired()) {
        resultsLoading = false;
        await _fetchContext(triggeredByBoundary: true);
        return;
      }

      results = RegistrationViewModel(records, expectedTermId);
      _reconcileSessionSwitchFromLoadedResults(results!, expectedTermId);
      _reconcileWorkflowFromLoadedResults(results!);
      for (final id in _sessionStore.uncertainCancelIds.toList()) {
        if (!results!.active.any((item) => item.enrollmentId == id)) {
          _sessionStore.uncertainCancelIds.remove(id);
          _sessionStore.unresolvedCancelIds.remove(id);
        }
      }
      resultsLoading = false;
      notifyListeners();
      if (outsideSearchExecuted) {
        unawaited(
          searchOutsideCurriculum(
            outsideSearchQuery,
            page: outsideSearchPage,
          ),
        );
      }
    } catch (error) {
      if (!_isCurrent(epoch) || activeTerm?.id != expectedTermId) return;

      if (error is AppException) {
        final code = error.code.toUpperCase();
        if (code == 'REGISTRATION_CLOSED' || code == 'MULTIPLE_OPEN_TERMS') {
          resultsLoading = false;
          results = null;
          resultsError = null;
          if (reverifyOnWindowError) {
            await _fetchContext(
              triggeredByBoundary: true,
              reverifyOnWindowError: false,
            );
          } else {
            _boundaryTimer?.cancel();
            _windowDeadlineElapsed = null;
            window = RegistrationWindowContext(
              status: code == 'MULTIPLE_OPEN_TERMS'
                  ? RegistrationWindowStatus.multipleOpenTerms
                  : RegistrationWindowStatus.closed,
            );
            notifyListeners();
          }
          return;
        }
      }

      if (_isMonotonicWindowExpired()) {
        resultsLoading = false;
        await _fetchContext(triggeredByBoundary: true);
        return;
      }

      resultsLoading = false;
      resultsError = registrationErrorMessage(error);
      notifyListeners();
    }
  }

  void _scheduleBoundaryTimer(
    RegistrationWindowTiming timing, {
    required bool triggeredByBoundary,
  }) {
    _boundaryTimer?.cancel();
    if (_disposed) return;

    final delay = timing.nextTimerDelay(
      triggeredByBoundary: triggeredByBoundary,
      zeroRemainingGuardKey: _zeroRemainingGuardKey,
    );
    if (delay == null) return;

    if (timing.adjustedRemaining == Duration.zero) {
      _zeroRemainingGuardKey = timing.boundaryKey;
    } else {
      _zeroRemainingGuardKey = null;
    }
    _boundaryTimer = Timer(delay, _onBoundaryTimerFired);
  }

  void _onBoundaryTimerFired() {
    if (_disposed) return;
    unawaited(_fetchContext(triggeredByBoundary: true));
  }

  bool _isMonotonicWindowExpired() {
    final deadline = _windowDeadlineElapsed;
    if (deadline == null || window.status != RegistrationWindowStatus.open) {
      return false;
    }
    return _elapsed() > deadline;
  }

  bool _isCurrent(int epoch) => !_disposed && epoch == _epoch;

  void _notifyWorkflowChanged() {
    if (!_disposed) notifyListeners();
  }

  void _reconcileSessionSwitchFromLoadedResults(
    RegistrationViewModel model,
    int expectedTermId,
  ) {
    final pending = _sessionStore.pending;
    if (pending == null || pending.cleared) return;
    if (pending.lateSuccess != null || pending.lateBusinessError != null) {
      _clearPendingSwitch(pending);
      switchOutcomeUncertain = false;
      switchSubmitError = null;
      return;
    }
    if (pending.enrollment.section.termId == expectedTermId) {
      final confirmedTarget = _findConfirmedTargetEnrollment(model, pending);
      if (confirmedTarget != null) {
        _clearPendingSwitch(pending);
        switchOutcomeUncertain = false;
        switchSubmitError = null;
        return;
      }
    }
    // Keep session uncertain lock active across refresh/resume/reopen when old
    // group is still returned or proof is incomplete.
    switchOutcomeUncertain = true;
    switchSubmitError = pending.statusMessage;
  }

  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    _planEpoch++;
    _catalogSearchEpoch++;
    _batchEpoch++;
    _eligibilityEpoch++;
    _registrationEpoch++;
    _switchLoadEpoch++;
    _switchSubmitEpoch++;
    _boundaryTimer?.cancel();
    final pending = _sessionStore.pending;
    if (pending != null && !pending.cleared) {
      pending.timedOutOrDetached = true;
    }
    if (identical(_sessionStore.attachedController, this)) {
      _sessionStore.attachedController = null;
    }
    super.dispose();
  }
}

String registrationErrorMessage(Object error) {
  if (error is RegistrationContextInconsistentException) {
    return 'Dữ liệu đợt đăng ký chưa nhất quán. Vui lòng thử tải lại.';
  }
  if (error is RegistrationDataInconsistentException) {
    return 'Dữ liệu đăng ký chưa nhất quán. Vui lòng thử tải lại.';
  }
  if (error is TimeoutException) {
    return 'Kết nối quá thời gian chờ. Vui lòng thử lại.';
  }
  if (F01AuthController.isSessionInvalidError(error)) {
    return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
  }
  if (error is AppException) {
    switch (error.code.toUpperCase()) {
      case 'FORBIDDEN':
      case 'ACCOUNT_NOT_PROVISIONED':
      case 'ACCOUNT_INACTIVE':
        return 'Tài khoản không có quyền thực hiện thao tác đăng ký học phần.';
      case 'STUDENT_INACTIVE':
        return 'Sinh viên không ở trạng thái được đăng ký học phần.';
      case 'STUDENT_NOT_FOUND':
        return 'Không tìm thấy hồ sơ sinh viên. Vui lòng liên hệ nhà trường.';
      case 'TERM_NOT_FOUND':
        return 'Học kỳ không còn tồn tại. Hãy tải lại thông tin đợt đăng ký.';
      case 'REGISTRATION_CLOSED':
        return 'Hiện không trong thời gian đăng ký học phần.';
      case 'REGISTRATION_NOT_YET_OPEN':
      case 'PHASE_LOCKED':
      case 'PLANNED_SEATS_FULL':
      case 'PARALLEL_COURSE_REGISTERED':
        return error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Bạn không thể thao tác lớp học phần này trong đợt hiện tại.';
      case 'MULTIPLE_OPEN_TERMS':
        return 'Không thể xác định học kỳ đăng ký. Vui lòng thử lại hoặc liên hệ nhà trường.';
      case 'SECTION_FULL':
        return 'Lớp học phần đích đã hết chỗ.';
      case 'TIMETABLE_CONFLICT':
        return 'Nhóm này trùng thời khóa biểu với học phần khác bạn đã đăng ký.';
      case 'SECTION_NOT_OPEN':
        return 'Lớp học phần đích hiện không còn mở để chuyển nhóm.';
      case 'SECTION_NOT_FOUND':
        return 'Không tìm thấy lớp học phần đích. Vui lòng tải lại danh sách nhóm.';
      case 'INVALID_SECTION_SWITCH':
        return 'Chỉ được chuyển sang nhóm lớp khác thuộc cùng học phần và học kỳ.';
      case 'ENROLLMENT_NOT_FOUND':
        return 'Đăng ký hiện tại không còn hiệu lực. Vui lòng tải lại danh sách.';
      case 'ALREADY_ENROLLED':
        return 'Bạn đã đăng ký lớp học phần này.';
      case 'COURSE_ALREADY_ENROLLED':
        return 'Sinh viên đã đăng ký học phần này trong học kỳ.';
      case 'COURSE_IN_PROGRESS':
        return 'Học phần đang trong trạng thái xử lý, không thể chuyển nhóm.';
      case 'COURSE_NOT_OPEN':
        return 'Học phần hiện chưa được mở đăng ký.';
      case 'COURSE_NOT_IN_CURRICULUM':
        return 'Học phần không thuộc chương trình đào tạo chính thức.';
      case 'IMPROVEMENT_NOT_ALLOWED':
        return 'Hiện chưa cho phép đăng ký học cải thiện.';
      case 'IMPROVEMENT_REQUIRES_PASSED_COURSE':
        return 'Học cải thiện yêu cầu học phần đã đạt được công nhận.';
      case 'COURSE_ALREADY_PASSED':
        return 'Sinh viên đã đạt học phần này trước đó.';
      case 'CREDIT_LIMIT_EXCEEDED':
        return 'Vượt quá giới hạn tín chỉ cho phép của học kỳ.';
      case 'PREREQUISITE_NOT_MET':
        return error.message.trim().isNotEmpty
            ? error.message.trim()
            : 'Chưa đạt điều kiện môn tiên quyết.';
      case 'SECTION_INCOMPLETE':
        return 'Lớp học phần đích chưa có lịch học hoàn chỉnh.';
      case 'TERM_PHASE_NOT_CONFIGURED':
        return 'Học kỳ chưa cấu hình đầy đủ thời gian đợt học.';
      case 'INVALID_ENROLLMENT_TYPE':
        return 'Loại đăng ký của học phần không hợp lệ.';
      default:
        return 'Không thể thực hiện yêu cầu đăng ký học phần. Vui lòng thử lại.';
    }
  }
  return 'Không thể kết nối Backend. Vui lòng kiểm tra kết nối và thử lại.';
}
