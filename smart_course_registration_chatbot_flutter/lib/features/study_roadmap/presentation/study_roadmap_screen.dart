import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/shared_app_header.dart';
import '../../auth/f01_auth_scope.dart';
import '../data/serverpod_study_roadmap_repository.dart';
import '../data/study_roadmap_repository.dart';
import '../domain/study_roadmap_models.dart';
import 'widgets/study_roadmap_empty_state.dart';
import 'widgets/study_roadmap_program_header.dart';
import 'widgets/study_roadmap_semester_section.dart';

/// Màn hình Lộ trình học tập toàn khóa (READ-ONLY 100%).
///
/// Sinh viên chỉ xem chương trình đào tạo theo từng học kỳ, học phần bắt buộc,
/// nhóm tự chọn và 3 cột quan hệ học phần; không chỉnh sửa lộ trình và không
/// thực hiện đăng ký học phần trên màn hình này.
class StudyRoadmapScreen extends StatefulWidget {
  const StudyRoadmapScreen({
    super.key,
    required this.repository,
    this.studentDisplayName,
    this.studentIdentifier,
  });

  final StudyRoadmapRepository repository;
  final String? studentDisplayName;
  final String? studentIdentifier;

  @override
  State<StudyRoadmapScreen> createState() => _StudyRoadmapScreenState();
}

class _StudyRoadmapScreenState extends State<StudyRoadmapScreen> {
  final ScrollController _verticalController = ScrollController();
  final Map<int, GlobalKey> _semesterKeys = <int, GlobalKey>{};
  final Set<int> _expandedSemesters = <int>{};

  StudyRoadmap? _roadmap;
  String? _errorMessage;
  bool _loading = true;
  int _requestId = 0;
  int? _activeSemesterNumber;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void didUpdateWidget(covariant StudyRoadmapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.repository, oldWidget.repository) ||
        widget.studentDisplayName != oldWidget.studentDisplayName ||
        widget.studentIdentifier != oldWidget.studentIdentifier) {
      _load();
    }
  }

  @override
  void dispose() {
    _verticalController.dispose();
    super.dispose();
  }

  GlobalKey _keyForSemester(int semesterNumber) =>
      _semesterKeys.putIfAbsent(semesterNumber, GlobalKey.new);

  Future<void> _load({bool preserveExpansion = false}) async {
    final currentRequest = ++_requestId;
    setState(() {
      _loading = true;
      _errorMessage = null;
      if (!preserveExpansion) {
        _roadmap = null;
      }
    });

    try {
      final result = await widget.repository.getMyStudyRoadmap();
      if (!mounted || currentRequest != _requestId) return;

      final validSemesterNumbers =
          result?.semesters.map((s) => s.semesterNumber).toSet() ?? <int>{};
      _semesterKeys.removeWhere(
        (semesterNumber, _) => !validSemesterNumbers.contains(semesterNumber),
      );

      setState(() {
        _loading = false;
        _roadmap = result;
        _errorMessage = null;
        if (!preserveExpansion || _expandedSemesters.isEmpty) {
          _expandedSemesters
            ..clear()
            ..addAll(validSemesterNumbers);
        } else {
          _expandedSemesters.retainAll(validSemesterNumbers);
          if (_expandedSemesters.isEmpty) {
            _expandedSemesters.addAll(validSemesterNumbers);
          }
        }
        if (_activeSemesterNumber != null &&
            !validSemesterNumbers.contains(_activeSemesterNumber)) {
          _activeSemesterNumber = null;
        }
      });
    } catch (error) {
      final authScope = mounted ? F01AuthScope.maybeOf(context) : null;
      if (authScope != null) {
        final handled = await authScope.handleSessionError(error);
        if (handled) return;
      }
      if (!mounted || currentRequest != _requestId) return;
      setState(() {
        _loading = false;
        _roadmap = null;
        _errorMessage = _mapErrorMessage(error);
      });
    }
  }

  String _mapErrorMessage(Object error) {
    if (error is StudyRoadmapRpcUnavailableException) {
      return error.message;
    }
    if (error is TimeoutException) {
      return 'Kết nối máy chủ quá thời gian chờ. Vui lòng kiểm tra mạng và thử lại.';
    }
    final upper = error.toString().toUpperCase();
    if (upper.contains('AUTH_REQUIRED') || upper.contains('UNAUTHENTICATED')) {
      return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
    }
    if (upper.contains('FORBIDDEN') ||
        upper.contains('ACCOUNT_INACTIVE') ||
        upper.contains('ACCOUNT_NOT_PROVISIONED')) {
      return 'Tài khoản không có quyền xem lộ trình học tập.';
    }
    return 'Không tải được lộ trình học tập từ máy chủ. Vui lòng kiểm tra kết nối và thử lại.';
  }

  void _jumpToSemester(int semesterNumber) {
    setState(() {
      _activeSemesterNumber = semesterNumber;
      _expandedSemesters.add(semesterNumber);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final targetContext = _semesterKeys[semesterNumber]?.currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: 0.03,
        );
      }
    });
  }

  void _expandAll(List<StudyRoadmapSemesterInfo> semesters) {
    setState(() {
      _expandedSemesters
        ..clear()
        ..addAll(semesters.map((s) => s.semesterNumber));
    });
  }

  void _collapseAll() {
    setState(() {
      _expandedSemesters.clear();
    });
  }

  void _toggleSemester(int semesterNumber) {
    setState(() {
      if (!_expandedSemesters.remove(semesterNumber)) {
        _expandedSemesters.add(semesterNumber);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          SharedAppHeader.academic(
            sectionTitle: 'LỘ TRÌNH HỌC TẬP',
            identityLine: widget.studentDisplayName?.trim().isNotEmpty == true
                ? widget.studentDisplayName!.trim()
                : 'Sinh viên đang đăng nhập',
            detail: widget.studentIdentifier?.trim().isNotEmpty == true
                ? widget.studentIdentifier!.trim()
                : null,
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _roadmap == null) {
      return const StudyRoadmapLoadingView();
    }

    if (_errorMessage != null) {
      return StudyRoadmapEmptyState(
        stateKey: const ValueKey('study-roadmap-error'),
        icon: Icons.cloud_off_rounded,
        title: 'Không thể tải lộ trình học tập',
        message: _errorMessage!,
        actionLabel: 'Thử lại',
        onRetry: _load,
      );
    }

    final roadmap = _roadmap;
    if (roadmap == null) {
      return StudyRoadmapEmptyState(
        stateKey: const ValueKey('study-roadmap-unassigned'),
        icon: Icons.assignment_late_outlined,
        title: 'Chưa được phân công chương trình đào tạo',
        message:
            'Tài khoản sinh viên hiện chưa được gán phiên bản chương trình đào tạo.',
        actionLabel: 'Tải lại',
        onRetry: _load,
      );
    }

    final semesters = roadmap.semesters;
    final allExpanded =
        semesters.isNotEmpty &&
        semesters.every((s) => _expandedSemesters.contains(s.semesterNumber));

    return RefreshIndicator(
      key: const ValueKey('study-roadmap-refresh'),
      color: AppColors.primary,
      onRefresh: () => _load(preserveExpansion: true),
      child: SingleChildScrollView(
        key: const ValueKey('study-roadmap-scroll'),
        controller: _verticalController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StudyRoadmapProgramHeader(
                  program: roadmap.program,
                  semesters: semesters,
                  activeSemesterNumber: _activeSemesterNumber,
                  allExpanded: allExpanded,
                  onSelectSemester: _jumpToSemester,
                  onExpandAll: () => _expandAll(semesters),
                  onCollapseAll: _collapseAll,
                ),
                const SizedBox(height: 16),
                if (semesters.isEmpty)
                  Card(
                    key: const ValueKey('study-roadmap-empty-semesters'),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                      child: Column(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: const BoxDecoration(
                              color: AppColors.blueSoft,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.calendar_view_week_outlined,
                              color: AppColors.primary,
                              size: 26,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Chưa có dữ liệu học kỳ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.text,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Chương trình đào tạo hiện chưa có danh sách học kỳ được phân bổ.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            key: const ValueKey('study-roadmap-retry'),
                            onPressed: _load,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Tải lại'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (var i = 0; i < semesters.length; i++) ...[
                    if (i > 0) const SizedBox(height: 14),
                    StudyRoadmapSemesterSection(
                      key: _keyForSemester(semesters[i].semesterNumber),
                      semester: semesters[i],
                      expanded: _expandedSemesters.contains(
                        semesters[i].semesterNumber,
                      ),
                      onToggle: () =>
                          _toggleSemester(semesters[i].semesterNumber),
                    ),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
