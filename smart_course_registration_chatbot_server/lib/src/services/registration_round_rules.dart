import '../generated/protocol.dart';

/// Một đợt đăng ký của học kỳ, đã áp giờ mở theo nhóm năm của sinh viên.
class RegistrationRoundWindow {
  const RegistrationRoundWindow(this.round, this.startAt, this.endAt);

  /// 1 hoặc 2.
  final int round;

  /// Giờ mở riêng của nhóm năm (năm 3+ mở trước năm 1, 2).
  final DateTime startAt;

  /// Giờ kết thúc chung cho mọi năm.
  final DateTime endAt;

  /// Đợt 1 được sửa môn của cả hai đợt giảng dạy; đợt 2 chỉ môn đợt 2.
  List<int> get editablePhases => round == 1 ? const [1, 2] : const [2];

  RegistrationOrigin get origin =>
      round == 1 ? RegistrationOrigin.round_1 : RegistrationOrigin.round_2;
}

/// Năm học của sinh viên trong [term] (năm nhập học là năm 1).
/// Trả về null khi thiếu năm nhập học hoặc năm học của kỳ sai định dạng.
int? studyYear(int? admissionYear, AcademicTerm term) {
  final match = RegExp(r'^(\d{4})-\d{4}$').firstMatch(term.academicYear.trim());
  if (admissionYear == null || admissionYear <= 0 || match == null) return null;
  final year = int.parse(match[1]!) - admissionYear + 1;
  return year >= 1 ? year : null;
}

/// Năm 3 trở lên (gồm năm 5+) mở sớm. Năm 1, 2 và sinh viên thiếu dữ liệu
/// mở sau, để không ai được mở sớm chỉ vì thiếu năm nhập học.
bool isSeniorGroup(int? year) => year != null && year >= 3;

/// Đợt [round] của [term] cho nhóm năm [senior]; null nếu chưa cấu hình.
RegistrationRoundWindow? roundWindow(
  AcademicTerm term,
  int round, {
  required bool senior,
}) {
  final (seniorStart, juniorStart, end) = round == 1
      ? (term.round1SeniorStartAt, term.round1JuniorStartAt, term.round1EndAt)
      : (term.round2SeniorStartAt, term.round2JuniorStartAt, term.round2EndAt);
  final start = senior ? seniorStart : juniorStart;
  if (start == null || end == null) return null;
  return RegistrationRoundWindow(round, start, end);
}

/// Đợt đang mở cho nhóm năm [senior] lúc [now] (tính cả hai đầu).
/// Học kỳ đã đóng không bao giờ mở lại dù còn mốc giờ trong dữ liệu.
RegistrationRoundWindow? openRound(
  AcademicTerm term,
  DateTime now, {
  required bool senior,
}) {
  if (term.status == 'CLOSED' || term.status == 'COMPLETED') return null;
  for (final round in const [1, 2]) {
    final window = roundWindow(term, round, senior: senior);
    if (window != null &&
        !now.isBefore(window.startAt) &&
        !now.isAfter(window.endAt)) {
      return window;
    }
  }
  return null;
}
