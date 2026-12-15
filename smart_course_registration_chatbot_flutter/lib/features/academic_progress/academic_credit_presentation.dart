import 'data/academic_progress_repository.dart';

String formatCredits(double value) => value == value.truncateToDouble()
    ? value.toInt().toString()
    : value.toString();

extension ConfirmedCredits on AcademicProgressDetails {
  bool get creditsConfirmed => creditStatus == 'CONFIRMED';

  double? get confirmedTotalCredits =>
      creditsConfirmed && _valid(totalCredits) ? totalCredits : null;
  double? get confirmedEarnedCredits =>
      creditsConfirmed && _valid(earnedCredits) ? earnedCredits : null;
  double? get confirmedRemainingCredits =>
      creditsConfirmed && _valid(remainingCredits) ? remainingCredits : null;

  double? get completionRatio {
    final total = confirmedTotalCredits;
    final earned = confirmedEarnedCredits;
    if (total == null || earned == null || total <= 0) return null;
    return (earned / total).clamp(0.0, 1.0);
  }

  String get creditExplanation => switch (creditStatus) {
    'CONFIRMED' => 'Một số tín chỉ chưa có dữ liệu học vụ xác nhận.',
    'POLICY_PENDING' =>
      'Tín chỉ chưa xác định vì quy tắc môn tự chọn đang chờ xác nhận.',
    'NO_DATA' => 'Chưa có dữ liệu tín chỉ được xác nhận.',
    _ => 'Trạng thái tín chỉ chưa được xác nhận.',
  };
}

bool _valid(double? value) => value != null && value.isFinite && value >= 0;
