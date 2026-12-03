import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'academic_credit_presentation.dart';
import 'academic_progress_quick_access.dart';
import 'academic_progress_repository_scope.dart';
import 'data/academic_progress_repository.dart';
import 'data/academic_progress_session_repository.dart';

class AcademicProgressDashboardCard extends StatefulWidget {
  const AcademicProgressDashboardCard({super.key});

  @override
  State<AcademicProgressDashboardCard> createState() =>
      _AcademicProgressDashboardCardState();
}

class _AcademicProgressDashboardCardState
    extends State<AcademicProgressDashboardCard> {
  AcademicProgressRepository? _source;
  AcademicProgressSessionRepository? _session;
  bool _ownsSession = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final source = AcademicProgressRepositoryScope.maybeOf(context);
    if (identical(source, _source)) return;
    _session?.removeListener(_onSessionChanged);
    if (_ownsSession) _session?.dispose();
    _source = source;
    _ownsSession =
        source != null && source is! AcademicProgressSessionRepository;
    _session = source == null
        ? null
        : source is AcademicProgressSessionRepository
        ? source
        : AcademicProgressSessionRepository(source);
    _session?.addListener(_onSessionChanged);
    final session = _session;
    if (session != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && identical(_session, session)) {
          unawaited(
            session.getMyProgress().then((_) {}, onError: (Object _) {}),
          );
        }
      });
    }
  }

  void _onSessionChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _session?.removeListener(_onSessionChanged);
    if (_ownsSession) _session?.dispose();
    super.dispose();
  }

  void _retry() {
    final session = _session;
    if (session != null) {
      unawaited(session.refresh().then((_) {}, onError: (Object _) {}));
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    final data = session?.snapshot;
    final error = session?.error;
    final loading = session?.loading ?? false;
    final total = data?.confirmedTotalCredits;
    final earned = data?.confirmedEarnedCredits;
    final remaining = data?.confirmedRemainingCredits;
    final ratio = data?.completionRatio;

    return Card(
      key: const ValueKey('dashboard-academic-progress'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => openAcademicProgress(context, _source),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tiến độ học tập',
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.primary),
                ],
              ),
              const SizedBox(height: 10),
              if (loading)
                const Row(
                  key: ValueKey('dashboard-progress-loading'),
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 9),
                    Text('Đang tải tín chỉ...'),
                  ],
                )
              else if (error != null) ...[
                Text(
                  error.toString().toUpperCase().contains('AUTH_REQUIRED')
                      ? 'Phiên đăng nhập đã hết hạn.'
                      : error.toString().toUpperCase().contains('FORBIDDEN') ||
                            error.toString().toUpperCase().contains(
                              'ACCOUNT_INACTIVE',
                            )
                      ? 'Tài khoản không có quyền xem tiến độ.'
                      : 'Không tải được tiến độ học tập.',
                  key: const ValueKey('dashboard-progress-error'),
                ),
                TextButton(onPressed: _retry, child: const Text('Thử lại')),
              ] else if (data == null)
                const Text(
                  'Chưa có dữ liệu tiến độ học tập.',
                  key: ValueKey('dashboard-progress-empty'),
                )
              else ...[
                Row(
                  children: [
                    Expanded(child: _metric('Tích lũy', earned, 'earned')),
                    Expanded(child: _metric('Tổng CTĐT', total, 'total')),
                    Expanded(
                      child: _metric('Còn thiếu', remaining, 'remaining'),
                    ),
                  ],
                ),
                if (ratio != null) ...[
                  const SizedBox(height: 11),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      key: const ValueKey('dashboard-progress-bar'),
                      value: ratio,
                      minHeight: 9,
                      backgroundColor: AppColors.blueSoft,
                    ),
                  ),
                ],
                if (!data.creditsConfirmed ||
                    total == null ||
                    earned == null ||
                    remaining == null) ...[
                  const SizedBox(height: 8),
                  Text(
                    data.creditExplanation,
                    key: const ValueKey('dashboard-credit-status'),
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 8),
              const Text(
                'Xem kết quả học tập',
                style: TextStyle(color: AppColors.primary, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metric(String label, double? value, String keyName) => Column(
    key: ValueKey('dashboard-credits-$keyName'),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value == null ? '—' : formatCredits(value),
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      Text(
        label,
        style: const TextStyle(color: AppColors.mutedText, fontSize: 10),
      ),
    ],
  );
}
