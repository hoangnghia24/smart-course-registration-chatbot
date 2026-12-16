part of 'registration_controller.dart';

extension RegistrationThreeTabWorkflow on RegistrationController {
  List<SelectedRegistrationItem> get selectedItems =>
      List.unmodifiable(_selectedByCourseId.values);

  int get selectedCredits => _selectedByCourseId.values.fold<int>(
    0,
    (sum, item) => sum + item.credits,
  );

  int get selectedCount => _selectedByCourseId.length;

  double get authoritativeRegisteredCredits {
    if (results != null) {
      return results!.activeCredits.toDouble();
    }
    return plan?.registeredCredits ?? 0;
  }

  double? get maxAllowedCredits => plan?.maxAllowedCredits;

  Set<int> get activeEnrolledCourseIds => {
    for (final enrollment in results?.active ?? const <StudentEnrollmentDto>[])
      enrollment.section.courseId,
  };

  bool isSectionSelected(int sectionId) =>
      _selectedByCourseId.values.any((item) => item.section.id == sectionId);

  int? selectedSectionIdForCourse(int courseId) =>
      _selectedByCourseId[courseId]?.section.id;

  bool isCourseBatchUncertain(int courseId) =>
      _uncertainBatchCourseIds.contains(courseId);

  bool get hasUncertainBatchLock => _uncertainBatchCourseIds.isNotEmpty;

  void setActiveTab(RegistrationWorkflowTab tab) {
    if (_disposed || activeTab == tab) return;
    activeTab = tab;
    _notifyWorkflowChanged();
  }

  void setOutsidePlanFilter(OutsidePlanFilter filter) {
    if (_disposed || outsidePlanFilter == filter) return;
    outsidePlanFilter = filter;
    _notifyWorkflowChanged();
  }

  void dismissBatchSummary() {
    if (_disposed || lastBatchSummary == null) return;
    lastBatchSummary = null;
    _notifyWorkflowChanged();
  }

  void updateAcademicProgress({
    required AcademicProgressDetails? progress,
    required bool loading,
    required String? error,
  }) {
    if (_disposed) return;
    final changed =
        !identical(_f23Progress, progress) ||
        f23Loading != loading ||
        f23Error != error;
    if (!changed) return;
    _f23Progress = progress;
    f23Loading = loading;
    f23Error = error;
    if (_rawPlanDto != null && window.status == RegistrationWindowStatus.open) {
      plan = buildRegistrationPlanSnapshot(
        dto: _rawPlanDto!,
        progress: _f23Progress,
        availableSectionsFallback: _availableSectionsFallback,
      );
    }
    _notifyWorkflowChanged();
  }

  /// Resets all cached student state on account switch / logout.
  void resetForAccountChange() {
    if (_disposed) return;
    _epoch++;
    _planEpoch++;
    _catalogSearchEpoch++;
    _batchEpoch++;
    _boundaryTimer?.cancel();
    results = null;
    resultsError = null;
    resultsLoading = false;
    _f23Progress = null;
    f23Loading = false;
    f23Error = null;
    _clearWorkflowForClosedWindow();
    activeTab = RegistrationWorkflowTab.planned;
    outsidePlanFilter = OutsidePlanFilter.overview;
    outsideSearchQuery = '';
    outsideSearchPage = 1;
    outsideSearchTotalItems = 0;
    outsideSearchHasMore = false;
    window = const RegistrationWindowContext(
      status: RegistrationWindowStatus.closed,
    );
    _notifyWorkflowChanged();
  }

  Future<void> reloadPlan() async {
    final termId = activeTerm?.id;
    if (_disposed ||
        planLoading ||
        termId == null ||
        window.status != RegistrationWindowStatus.open ||
        _isMonotonicWindowExpired()) {
      return;
    }
    await _loadPlan(expectedTermId: termId, reverifyOnWindowError: true);
  }

  /// Selects or toggles [section] for [course]. Selecting another section of
  /// the same course replaces the previous choice (1 section per course max).
  String? toggleSectionSelection({
    required RegistrationPlanCourseItem course,
    required CourseSectionDto section,
  }) {
    if (_disposed || batchSubmitting || registrationSubmitting) {
      return 'Đang xử lý giao dịch đăng ký, vui lòng chờ.';
    }
    if (window.status != RegistrationWindowStatus.open ||
        _isMonotonicWindowExpired()) {
      unawaited(_fetchContext(triggeredByBoundary: true));
      return 'Hiện không trong thời gian đăng ký học phần.';
    }
    if (_uncertainBatchCourseIds.contains(course.courseId)) {
      return 'Kết quả giao dịch trước của học phần này chưa xác định. Vui lòng làm mới đối chiếu trước khi chọn lại.';
    }
    final current = _selectedByCourseId[course.courseId];
    if (current != null && current.section.id == section.id) {
      _selectedByCourseId.remove(course.courseId);
      _notifyWorkflowChanged();
      return null;
    }
    if (activeEnrolledCourseIds.contains(course.courseId)) {
      return 'Học phần đã được đăng ký trong học kỳ này.';
    }
    if (!course.isBackendCategoryEligible) {
      return course.blockingExplanation(
        alreadyEnrolledInTerm: false,
        canEditPhase: canEditPhase,
      );
    }
    if (!canEditPhase(section.teachingPhase)) {
      return 'Đợt giảng dạy ${section.teachingPhase} không được mở chỉnh sửa trong đợt đăng ký hiện tại.';
    }
    if (section.status.trim().toUpperCase() != 'OPEN') {
      return 'Lớp học phần không còn ở trạng thái mở đăng ký.';
    }
    if (isSectionFull(section)) {
      return 'Lớp học phần đã hết chỗ.';
    }
    _selectedByCourseId[course.courseId] = SelectedRegistrationItem(
      courseId: course.courseId,
      courseCode: course.courseCode,
      courseName: course.courseName,
      credits: course.credits,
      section: section,
      enrollmentType: course.requiredEnrollmentType,
    );
    _notifyWorkflowChanged();
    return null;
  }

  void removeSelectedCourse(int courseId) {
    if (_disposed || batchSubmitting) return;
    if (_selectedByCourseId.remove(courseId) != null) {
      _notifyWorkflowChanged();
    }
  }

  void clearSelections() {
    if (_disposed || batchSubmitting || _selectedByCourseId.isEmpty) return;
    _selectedByCourseId.clear();
    _notifyWorkflowChanged();
  }

  String? toggleOutsideSectionSelection(OutsideCurriculumSearchItem item) {
    final section = item.section;
    if (_disposed || batchSubmitting || registrationSubmitting) {
      return 'Đang xử lý giao dịch đăng ký, vui lòng chờ.';
    }
    if (window.status != RegistrationWindowStatus.open ||
        _isMonotonicWindowExpired() ||
        section.termId != activeTerm?.id) {
      unawaited(_fetchContext(triggeredByBoundary: true));
      return 'Hiện không trong thời gian đăng ký học phần.';
    }
    if (item.isInStudentCurriculum) {
      return 'Học phần thuộc chương trình đào tạo; hãy chọn ở tab tương ứng.';
    }
    if (_uncertainBatchCourseIds.contains(section.courseId)) {
      return 'Kết quả đăng ký trước chưa xác định. Vui lòng làm mới để đối chiếu.';
    }
    final current = _selectedByCourseId[section.courseId];
    if (current?.section.id == section.id) {
      _selectedByCourseId.remove(section.courseId);
      _notifyWorkflowChanged();
      return null;
    }
    if (activeEnrolledCourseIds.contains(section.courseId)) {
      return 'Học phần đã được đăng ký trong học kỳ này.';
    }
    if (!canEditPhase(section.teachingPhase)) {
      return 'Đợt giảng dạy ${section.teachingPhase} không được sửa trong đợt hiện tại.';
    }
    if (section.status.toUpperCase() != 'OPEN') {
      return 'Lớp học phần không còn mở đăng ký.';
    }
    if (!item.canAttemptRegistration || isSectionFull(section)) {
      return item.reason ?? 'Lớp học phần chưa đủ điều kiện đăng ký.';
    }
    _selectedByCourseId[section.courseId] = SelectedRegistrationItem(
      courseId: section.courseId,
      courseCode: section.courseCode,
      courseName: section.courseName,
      credits: section.credits,
      section: section,
      enrollmentType: 'REGULAR',
    );
    _notifyWorkflowChanged();
    return null;
  }

  /// Search official open sections; membership and attemptability are supplied
  /// by Backend, independent of partial Plan/F23 data.
  Future<void> searchOutsideCurriculum(String rawQuery, {int page = 1}) async {
    if (_disposed) return;
    final keyword = rawQuery.trim();
    outsideSearchQuery = keyword;
    if (contextLoading || contextError != null) {
      outsideSearchError = 'Đang xác minh đợt đăng ký. Vui lòng thử lại.';
      outsideSearchExecuted = true;
      outsideSearchLoading = false;
      _notifyWorkflowChanged();
      return;
    }
    if (window.status != RegistrationWindowStatus.open ||
        activeTerm?.id == null ||
        _isMonotonicWindowExpired()) {
      _clearWorkflowForClosedWindow();
      unawaited(_fetchContext(triggeredByBoundary: true));
      return;
    }
    final req = ++_catalogSearchEpoch;
    final expectedTermId = activeTerm?.id;
    outsideSearchExecuted = true;
    outsideSearchLoading = true;
    outsideSearchError = null;
    outsideSearchResults = const [];
    outsideSearchPage = page;
    outsideSearchTotalItems = 0;
    outsideSearchHasMore = false;
    _notifyWorkflowChanged();
    try {
      final response = await repository
          .searchAvailableSections(
            expectedTermId!,
            keyword,
            scope: 'OUTSIDE_CURRICULUM',
            page: page,
            pageSize: 20,
          )
          .timeout(requestTimeout);
      if (_disposed ||
          req != _catalogSearchEpoch ||
          window.status != RegistrationWindowStatus.open ||
          activeTerm?.id != expectedTermId) {
        return;
      }

      if (_isMonotonicWindowExpired()) {
        outsideSearchLoading = false;
        await _fetchContext(triggeredByBoundary: true);
        return;
      }

      outsideSearchResults = List.unmodifiable(
        response.items.map((item) => OutsideCurriculumSearchItem(source: item)),
      );
      outsideSearchPage = response.page;
      outsideSearchTotalItems = response.totalItems;
      outsideSearchHasMore = response.hasMore;
      outsideSearchLoading = false;
      _notifyWorkflowChanged();
    } catch (error) {
      if (_disposed || req != _catalogSearchEpoch) return;
      if (error is AppException &&
          const {
            'REGISTRATION_CLOSED',
            'REGISTRATION_NOT_YET_OPEN',
            'MULTIPLE_OPEN_TERMS',
          }.contains(error.code.toUpperCase())) {
        outsideSearchLoading = false;
        await _fetchContext(triggeredByBoundary: true);
        return;
      }
      outsideSearchLoading = false;
      outsideSearchResults = const [];
      outsideSearchHasMore = false;
      outsideSearchError = registrationErrorMessage(error);
      _notifyWorkflowChanged();
    }
  }

  /// Sequential multi-course registration:
  /// 1. Re-verifies fresh personal context.
  /// 2. Processes selected items one-by-one: `checkRegistrationEligibility` ->
  ///    `registerSection` (never parallel, never fake atomic rollback).
  /// 3. Stops immediately on write uncertainty (timeout) and reconciles
  ///    authoritative Backend state before allowing retry.
  Future<BatchRegistrationSummary?> submitSelectedRegistrations() async {
    if (_disposed ||
        batchSubmitting ||
        registrationSubmitting ||
        _selectedByCourseId.isEmpty) {
      return null;
    }
    if (window.status != RegistrationWindowStatus.open ||
        _isMonotonicWindowExpired()) {
      await _fetchContext(triggeredByBoundary: true);
      return null;
    }

    final batchReq = ++_batchEpoch;
    final queue = List<SelectedRegistrationItem>.from(
      _selectedByCourseId.values,
    );
    batchSubmitting = true;
    lastBatchSummary = null;
    _notifyWorkflowChanged();

    final itemResults = <BatchRegistrationItemResult>[];
    var stoppedByUncertainty = false;
    var windowInvalidated = false;

    try {
      RegistrationWindowContext freshWindow;
      try {
        freshWindow = resolveRegistrationWindowFromContext(
          await repository.getRegistrationContext().timeout(requestTimeout),
        );
      } catch (error) {
        if (_disposed || batchReq != _batchEpoch) return null;
        final msg = registrationErrorMessage(error);
        for (final item in queue) {
          itemResults.add(
            BatchRegistrationItemResult(
              item: item,
              kind: BatchItemOutcomeKind.rejected,
              message: msg,
            ),
          );
        }
        batchSubmitting = false;
        lastBatchSummary = BatchRegistrationSummary(results: itemResults);
        _notifyWorkflowChanged();
        return lastBatchSummary;
      }

      if (_disposed || batchReq != _batchEpoch) return null;
      if (freshWindow.status != RegistrationWindowStatus.open ||
          freshWindow.term?.id != activeTerm?.id) {
        batchSubmitting = false;
        await _fetchContext(
          triggeredByBoundary: true,
          forceOverrideLoading: true,
        );
        return null;
      }

      for (var i = 0; i < queue.length; i++) {
        final item = queue[i];
        if (_disposed || batchReq != _batchEpoch) return null;

        if (window.status != RegistrationWindowStatus.open ||
            _isMonotonicWindowExpired() ||
            !freshWindow.canEditPhase(item.section.teachingPhase)) {
          itemResults.add(
            BatchRegistrationItemResult(
              item: item,
              kind: BatchItemOutcomeKind.rejected,
              message:
                  'Đợt đăng ký hiện tại không còn cho phép thao tác lớp ${item.section.sectionCode}.',
            ),
          );
          _selectedByCourseId.remove(item.courseId);
          if (window.status != RegistrationWindowStatus.open ||
              _isMonotonicWindowExpired()) {
            windowInvalidated = true;
            for (var j = i + 1; j < queue.length; j++) {
              itemResults.add(
                BatchRegistrationItemResult(
                  item: queue[j],
                  kind: BatchItemOutcomeKind.skipped,
                  message: 'Đã dừng do cửa sổ đăng ký hết hiệu lực.',
                ),
              );
            }
            break;
          }
          continue;
        }

        // Step A: Authoritative eligibility check after prior item committed.
        try {
          final eligibilityResult = await repository
              .checkRegistrationEligibility(
                item.section.id,
                enrollmentType: item.enrollmentType,
              )
              .timeout(requestTimeout);
          if (_disposed || batchReq != _batchEpoch) return null;
          if (!eligibilityResult.eligible) {
            final blockingMessages = [
              for (final c in eligibilityResult.checks)
                if (c.isBlocking &&
                    c.status.toUpperCase() == 'FAILED' &&
                    c.message.trim().isNotEmpty)
                  c.message.trim(),
            ];
            itemResults.add(
              BatchRegistrationItemResult(
                item: item,
                kind: BatchItemOutcomeKind.rejected,
                message: blockingMessages.isNotEmpty
                    ? blockingMessages.join(' ')
                    : 'Chưa đủ điều kiện đăng ký lớp ${item.section.sectionCode}.',
              ),
            );
            continue;
          }
        } on AppException catch (error) {
          if (_disposed || batchReq != _batchEpoch) return null;
          final code = error.code.toUpperCase();
          itemResults.add(
            BatchRegistrationItemResult(
              item: item,
              kind: BatchItemOutcomeKind.rejected,
              message: registrationErrorMessage(error),
            ),
          );
          if (code == 'REGISTRATION_CLOSED' ||
              code == 'REGISTRATION_NOT_YET_OPEN' ||
              code == 'MULTIPLE_OPEN_TERMS') {
            windowInvalidated = true;
            for (var j = i + 1; j < queue.length; j++) {
              itemResults.add(
                BatchRegistrationItemResult(
                  item: queue[j],
                  kind: BatchItemOutcomeKind.skipped,
                  message: 'Đã dừng do đợt đăng ký đã đóng.',
                ),
              );
            }
            break;
          }
          continue;
        } catch (error) {
          if (_disposed || batchReq != _batchEpoch) return null;
          itemResults.add(
            BatchRegistrationItemResult(
              item: item,
              kind: BatchItemOutcomeKind.rejected,
              message: registrationErrorMessage(error),
            ),
          );
          continue;
        }

        // Step B: Authoritative sequential registerSection write.
        try {
          final enrollment = await repository
              .registerSection(
                item.section.id,
                enrollmentType: item.enrollmentType,
              )
              .timeout(requestTimeout);
          if (_disposed || batchReq != _batchEpoch) return null;
          _selectedByCourseId.remove(item.courseId);
          _uncertainBatchCourseIds.remove(item.courseId);
          itemResults.add(
            BatchRegistrationItemResult(
              item: item,
              kind: BatchItemOutcomeKind.succeeded,
              enrollment: enrollment,
              message: 'Đăng ký thành công lớp ${item.section.sectionCode}.',
            ),
          );
          notifyStudentTimetableChanged();
          onAcademicDataMutated?.call();
        } on AppException catch (error) {
          if (_disposed || batchReq != _batchEpoch) return null;
          final code = error.code.toUpperCase();
          if (code == 'ALREADY_ENROLLED' || code == 'COURSE_ALREADY_ENROLLED') {
            _selectedByCourseId.remove(item.courseId);
          }
          itemResults.add(
            BatchRegistrationItemResult(
              item: item,
              kind: BatchItemOutcomeKind.rejected,
              message: registrationErrorMessage(error),
            ),
          );
          if (code == 'REGISTRATION_CLOSED' ||
              code == 'REGISTRATION_NOT_YET_OPEN' ||
              code == 'MULTIPLE_OPEN_TERMS') {
            windowInvalidated = true;
            for (var j = i + 1; j < queue.length; j++) {
              itemResults.add(
                BatchRegistrationItemResult(
                  item: queue[j],
                  kind: BatchItemOutcomeKind.skipped,
                  message: 'Đã dừng do đợt đăng ký đã đóng.',
                ),
              );
            }
            break;
          }
        } catch (_) {
          if (_disposed || batchReq != _batchEpoch) return null;
          stoppedByUncertainty = true;
          _uncertainBatchCourseIds.add(item.courseId);
          itemResults.add(
            BatchRegistrationItemResult(
              item: item,
              kind: BatchItemOutcomeKind.uncertain,
              message:
                  'Chưa xác nhận được kết quả đăng ký lớp ${item.section.sectionCode} do quá hạn kết nối. Đã dừng các lớp tiếp theo để đối chiếu dữ liệu chính thức.',
            ),
          );
          for (var j = i + 1; j < queue.length; j++) {
            itemResults.add(
              BatchRegistrationItemResult(
                item: queue[j],
                kind: BatchItemOutcomeKind.skipped,
                message:
                    'Chưa gửi do giao dịch trước chưa xác nhận được kết quả.',
              ),
            );
          }
          break;
        }
      }

      batchSubmitting = false;
      final summary = BatchRegistrationSummary(
        results: List.unmodifiable(itemResults),
        stoppedByUncertainty: stoppedByUncertainty,
      );
      lastBatchSummary = summary;
      _notifyWorkflowChanged();

      await _fetchContext(
        triggeredByBoundary: windowInvalidated,
        forceOverrideLoading: true,
      );
      return summary;
    } finally {
      if (!_disposed && batchReq == _batchEpoch && batchSubmitting) {
        batchSubmitting = false;
        _notifyWorkflowChanged();
      }
    }
  }

  void _resetWorkflowBeforeContextFetch() {
    _planEpoch++;
    _catalogSearchEpoch++;
    _rawPlanDto = null;
    _availableSectionsFallback = const [];
    plan = null;
    planError = null;
    planLoading = false;
    outsideSearchLoading = false;
  }

  void _clearWorkflowForClosedWindow() {
    _planEpoch++;
    _catalogSearchEpoch++;
    _rawPlanDto = null;
    _availableSectionsFallback = const [];
    plan = null;
    planError = null;
    planLoading = false;
    _selectedByCourseId.clear();
    _uncertainBatchCourseIds.clear();
    lastBatchSummary = null;
    outsideSearchLoading = false;
    outsideSearchError = null;
    outsideSearchExecuted = false;
    outsideSearchResults = const [];
    outsideSearchPage = 1;
    outsideSearchTotalItems = 0;
    outsideSearchHasMore = false;
  }

  void _pruneSelectionsForWindow(RegistrationWindowContext resolved) {
    final openTermId = resolved.term?.id;
    if (openTermId == null) {
      _selectedByCourseId.clear();
      return;
    }
    _selectedByCourseId.removeWhere(
      (_, item) =>
          item.section.termId != openTermId ||
          !resolved.canEditPhase(item.section.teachingPhase),
    );
  }

  void _reconcileWorkflowFromLoadedResults(RegistrationViewModel loaded) {
    final enrolledCourseIds = {
      for (final item in loaded.active) item.section.courseId,
    };
    _selectedByCourseId.removeWhere(
      (courseId, _) => enrolledCourseIds.contains(courseId),
    );
    // Authoritative F17 list has reconciled whether uncertain writes committed.
    _uncertainBatchCourseIds.clear();
  }

  Future<void> _loadPlan({
    required int expectedTermId,
    required bool reverifyOnWindowError,
  }) async {
    if (_disposed ||
        window.status != RegistrationWindowStatus.open ||
        activeTerm?.id != expectedTermId) {
      return;
    }
    final req = ++_planEpoch;
    planLoading = true;
    planError = null;
    _notifyWorkflowChanged();

    try {
      final dto = await repository
          .getRegistrationPlan(expectedTermId)
          .timeout(requestTimeout);
      if (_disposed ||
          req != _planEpoch ||
          window.status != RegistrationWindowStatus.open ||
          activeTerm?.id != expectedTermId) {
        return;
      }
      if (_isMonotonicWindowExpired()) {
        planLoading = false;
        await _fetchContext(triggeredByBoundary: true);
        return;
      }

      _rawPlanDto = dto;
      _availableSectionsFallback = const [];
      plan = buildRegistrationPlanSnapshot(
        dto: dto,
        progress: _f23Progress,
      );
      _pruneSelectionsAgainstPlan(plan!);
      planLoading = false;
      _notifyWorkflowChanged();
    } catch (error) {
      if (_disposed || req != _planEpoch || activeTerm?.id != expectedTermId) {
        return;
      }
      if (error is AppException) {
        final code = error.code.toUpperCase();
        if (code == 'REGISTRATION_CLOSED' ||
            code == 'REGISTRATION_NOT_YET_OPEN' ||
            code == 'MULTIPLE_OPEN_TERMS') {
          planLoading = false;
          _clearWorkflowForClosedWindow();
          if (reverifyOnWindowError) {
            await _fetchContext(
              triggeredByBoundary: true,
              reverifyOnWindowError: false,
            );
          }
          return;
        }
      }
      if (_isMonotonicWindowExpired()) {
        planLoading = false;
        await _fetchContext(triggeredByBoundary: true);
        return;
      }
      planLoading = false;
      planError = registrationErrorMessage(error);
      _notifyWorkflowChanged();
    }
  }

  void _pruneSelectionsAgainstPlan(RegistrationPlanSnapshot snapshot) {
    final openById = <int, CourseSectionDto>{
      for (final course in snapshot.courses)
        for (final sec in course.sections) sec.id: sec,
      for (final sec in _availableSectionsFallback) sec.id: sec,
    };
    if (openById.isEmpty) return;
    _selectedByCourseId.removeWhere((_, item) {
      final latest = openById[item.section.id];
      if (latest == null) {
        // The Plan intentionally omits courses outside the curriculum.
        return snapshot.courses.any(
          (course) => course.courseId == item.courseId,
        );
      }
      return latest.status.trim().toUpperCase() != 'OPEN' ||
          isSectionFull(latest) ||
          !canEditPhase(latest.teachingPhase);
    });
  }
}
