import '../domain/admin_academic_term.dart';

abstract final class TermFormValidator {
  static String? validate(AdminAcademicTerm term) {
    if (term.academicYear.trim().isEmpty || term.termName.trim().isEmpty) {
      return 'Vui lòng nhập năm học và tên học kỳ.';
    }
    if (!const {
      'PLANNED',
      'ACTIVE',
      'CLOSED',
      'COMPLETED',
    }.contains(term.status)) {
      return 'Trạng thái học kỳ không hợp lệ.';
    }
    if (!term.maxCreditsPerTerm.isFinite || term.maxCreditsPerTerm <= 0) {
      return 'Giới hạn tín chỉ phải là số hữu hạn lớn hơn 0.';
    }
    if (!term.startAt.isBefore(term.endAt)) {
      return 'Ngày bắt đầu học kỳ phải trước ngày kết thúc.';
    }
    final dates = [
      term.phase1StartAt,
      term.phase1EndAt,
      term.phase2StartAt,
      term.phase2EndAt,
      term.round1SeniorStartAt,
      term.round1JuniorStartAt,
      term.round1EndAt,
      term.round2SeniorStartAt,
      term.round2JuniorStartAt,
      term.round2EndAt,
    ];
    if (dates.any((date) => date == null)) {
      return 'Vui lòng cấu hình đầy đủ hai đợt giảng dạy và sáu mốc đăng ký.';
    }
    if (!term.phase1StartAt!.isBefore(term.phase1EndAt!) ||
        !term.phase2StartAt!.isBefore(term.phase2EndAt!) ||
        !term.round1JuniorStartAt!.isBefore(term.round1EndAt!) ||
        !term.round2JuniorStartAt!.isBefore(term.round2EndAt!)) {
      return 'Thời gian bắt đầu phải trước thời gian kết thúc của mỗi khoảng.';
    }
    if (term.round1JuniorStartAt!.isBefore(term.round1SeniorStartAt!) ||
        term.round2JuniorStartAt!.isBefore(term.round2SeniorStartAt!)) {
      return 'Giờ mở cho năm 1–2 không được trước giờ mở cho năm 3 trở lên.';
    }
    if (!term.round1EndAt!.isBefore(term.round2SeniorStartAt!)) {
      return 'Đợt đăng ký 1 phải kết thúc trước khi đợt đăng ký 2 mở.';
    }
    if (!term.phase1EndAt!.isBefore(term.phase2StartAt!)) {
      return 'Đợt 1 phải kết thúc trước khi đợt 2 bắt đầu.';
    }
    for (final date in [
      term.phase1StartAt!,
      term.phase1EndAt!,
      term.phase2StartAt!,
      term.phase2EndAt!,
    ]) {
      if (date.isBefore(term.startAt) || date.isAfter(term.endAt)) {
        return 'Hai đợt giảng dạy phải nằm trong phạm vi học kỳ.';
      }
    }
    return null;
  }

  static bool windowsOverlap(AdminAcademicTerm term) {
    return windowsOverlapDates(
      term.round1SeniorStartAt,
      term.round1EndAt,
      term.round2SeniorStartAt,
      term.round2EndAt,
    );
  }

  static bool windowsOverlapDates(
    DateTime? a,
    DateTime? b,
    DateTime? c,
    DateTime? d,
  ) {
    return a != null &&
        b != null &&
        c != null &&
        d != null &&
        a.isBefore(d) &&
        c.isBefore(b);
  }
}
