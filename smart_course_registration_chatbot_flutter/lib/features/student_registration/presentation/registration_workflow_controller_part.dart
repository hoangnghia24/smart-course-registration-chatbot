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

  bool get canVerifyCurriculumMembership =>
      plan != null ||
      (_f23Progress != null && _f23Progress!.courses.isNotEmpty);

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
      _refreshOutsideSearchMembership();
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

  /// Paginates through `course.searchCourses` so results on later pages are not
  /// missed, and classifies courses accurately against the student's CTĐT.
  Future<void> searchOutsideCurriculum(String rawQuery) async {
    if (_disposed) return;
    final keyword = rawQuery.trim();
    outsideSearchQuery = keyword;
    if (window.status != RegistrationWindowStatus.open ||
        _isMonotonicWindowExpired()) {
      _clearWorkflowForClosedWindow();
      unawaited(_fetchContext(triggeredByBoundary: true));
      return;
    }
    if (keyword.isEmpty) {
      _catalogSearchEpoch++;
      outsideSearchExecuted = true;
      outsideSearchLoading = false;
      outsideSearchError = 'Vui lòng nhập tên hoặc mã học phần cần tìm.';
      outsideSearchResults = const [];
      _notifyWorkflowChanged();
      return;
    }
    if (!canVerifyCurriculumMembership) {
      if (!planLoading) {
        await reloadPlan();
      }
      if (!canVerifyCurriculumMembership) {
        outsideSearchExecuted = true;
        outsideSearchLoading = false;
        outsideSearchError =
            'Chưa tải được dữ liệu chương trình đào tạo để đối chiếu học phần ngoài chương trình. Vui lòng tải lại kế hoạch trước.';
        outsideSearchResults = const [];
        _notifyWorkflowChanged();
        return;
      }
    }

    final req = ++_catalogSearchEpoch;
    final expectedTermId = activeTerm?.id;
    outsideSearchExecuted = true;
    outsideSearchLoading = true;
    outsideSearchError = null;
    _notifyWorkflowChanged();

    const pageSize = 50;
    const maxPages = 20;
    final collected = <CourseDto>[];
    final seenKeys = <String>{};

    try {
      for (var page = 1; page <= maxPages; page++) {
        final batch = await repository
            .searchCatalogCourses(keyword, page: page, pageSize: pageSize)
            .timeout(requestTimeout);
        if (_disposed ||
            req != _catalogSearchEpoch ||
            window.status != RegistrationWindowStatus.open ||
            activeTerm?.id != expectedTermId) {
          return;
        }
        for (final course in batch) {
          final key = course.id != null && course.id! > 0
              ? 'id:${course.id}'
              : 'code:${normalizeCourseCodeKey(course.code)}';
          if (seenKeys.add(key)) {
            collected.add(course);
          }
        }
        if (batch.length < pageSize) break;
      }

      if (_isMonotonicWindowExpired()) {
        outsideSearchLoading = false;
        await _fetchContext(triggeredByBoundary: true);
        return;
      }

      outsideSearchResults = _classifyCatalogCourses(collected);
      outsideSearchLoading = false;
      _notifyWorkflowChanged();
    } catch (error) {
      if (_disposed || req != _catalogSearchEpoch) return;
      outsideSearchLoading = false;
      outsideSearchResults = const [];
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
      _refreshOutsideSearchMembership();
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
      if (latest == null) return true;
      return latest.status.trim().toUpperCase() != 'OPEN' ||
          isSectionFull(latest) ||
          !canEditPhase(latest.teachingPhase);
    });
  }

  void _refreshOutsideSearchMembership() {
    if (!outsideSearchExecuted || outsideSearchResults.isEmpty) return;
    outsideSearchResults = _classifyCatalogCourses([
      for (final entry in outsideSearchResults) entry.course,
    ]);
  }

  List<OutsideCurriculumSearchItem> _classifyCatalogCourses(
    List<CourseDto> courses,
  ) {
    final byId = <int, RegistrationPlanCourseItem>{
      for (final c in plan?.courses ?? const <RegistrationPlanCourseItem>[])
        if (c.courseId > 0) c.courseId: c,
    };
    final byCode = <String, RegistrationPlanCourseItem>{
      for (final c in plan?.courses ?? const <RegistrationPlanCourseItem>[])
        if (normalizeCourseCodeKey(c.courseCode).isNotEmpty)
          normalizeCourseCodeKey(c.courseCode): c,
    };
    final f23Ids = <int>{
      for (final p in _f23Progress?.courses ?? const <AcademicCourseProgress>[])
        if (p.courseId != null && p.courseId! > 0) p.courseId!,
    };
    final f23Codes = <String>{
      for (final p in _f23Progress?.courses ?? const <AcademicCourseProgress>[])
        if (normalizeCourseCodeKey(p.code).isNotEmpty)
          normalizeCourseCodeKey(p.code),
    };

    return List.unmodifiable([
      for (final course in courses)
        () {
          final id = course.id;
          final codeKey = normalizeCourseCodeKey(course.code);
          final matchedPlan =
              (id != null && id > 0 ? byId[id] : null) ??
              (codeKey.isNotEmpty ? byCode[codeKey] : null);
          final inCurriculum =
              matchedPlan != null ||
              (plan?.containsCurriculumCourse(
                    courseId: id,
                    courseCode: course.code,
                  ) ??
                  false) ||
              (id != null && id > 0 && f23Ids.contains(id)) ||
              (codeKey.isNotEmpty && f23Codes.contains(codeKey));
          return OutsideCurriculumSearchItem(
            course: course,
            isInStudentCurriculum: inCurriculum,
            matchingCurriculumCourse: matchedPlan,
          );
        }(),
    ]);
  }
}
