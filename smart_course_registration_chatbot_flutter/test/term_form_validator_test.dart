import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_academic_term.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_form_validator.dart';

void main() {
  final start = DateTime.utc(2026, 8, 1);
  final end = DateTime.utc(2026, 12, 31);
  final p1End = DateTime.utc(2026, 9, 2);
  final p2Start = DateTime.utc(2026, 10, 1);
  final regStart = DateTime.utc(2026, 7, 1);
  final regEnd = DateTime.utc(2026, 7, 2);
  final adjStart = DateTime.utc(2026, 7, 3);
  final adjEnd = DateTime.utc(2026, 7, 4);

  AdminAcademicTerm term({
    String year = '2026–2027',
    String name = 'Học kỳ 1',
    String status = 'PLANNED',
    double credits = 28,
    DateTime? termStart,
    DateTime? termEnd,
    DateTime? p1s,
    DateTime? p1e,
    DateTime? p2s,
    DateTime? p2e,
    DateTime? rs,
    DateTime? rj,
    DateTime? re,
    DateTime? as,
    DateTime? aj,
    DateTime? ae,
    bool nullP1s = false,
    bool nullP1e = false,
    bool nullP2s = false,
    bool nullP2e = false,
    bool nullRs = false,
    bool nullRj = false,
    bool nullRe = false,
    bool nullAs = false,
    bool nullAj = false,
    bool nullAe = false,
  }) => AdminAcademicTerm(
    academicYear: year,
    termName: name,
    status: status,
    maxCreditsPerTerm: credits,
    startAt: termStart ?? start,
    endAt: termEnd ?? end,
    phase1StartAt: nullP1s ? null : (p1s ?? start),
    phase1EndAt: nullP1e ? null : (p1e ?? p1End),
    phase2StartAt: nullP2s ? null : (p2s ?? p2Start),
    phase2EndAt: nullP2e ? null : (p2e ?? end),
    round1SeniorStartAt: nullRs ? null : (rs ?? regStart),
    round1JuniorStartAt: nullRj ? null : (rj ?? rs ?? regStart),
    round1EndAt: nullRe ? null : (re ?? regEnd),
    round2SeniorStartAt: nullAs ? null : (as ?? adjStart),
    round2JuniorStartAt: nullAj ? null : (aj ?? as ?? adjStart),
    round2EndAt: nullAe ? null : (ae ?? adjEnd),
  );

  test(
    'khoảng nghỉ, đợt khác 11 tuần, đợt 1 bắt đầu đúng startAt, đợt 2 kết thúc đúng endAt và đăng ký trước kỳ đều hợp lệ',
    () {
      final candidate = term(
        p1s: start,
        p1e: DateTime.utc(2026, 8, 25),
        p2s: DateTime.utc(2026, 10, 10),
        p2e: end,
        rs: DateTime.utc(2026, 6, 15),
        re: DateTime.utc(2026, 6, 20),
      );
      expect(TermFormValidator.validate(candidate), isNull);
    },
  );

  test(
    'trim tên, năm học và không áp đặt regex định dạng năm học ngoài Backend',
    () {
      expect(TermFormValidator.validate(term(year: '   ')), isNotNull);
      expect(TermFormValidator.validate(term(name: '   ')), isNotNull);
      expect(
        TermFormValidator.validate(term(year: 'NH 2026/27 - Bổ sung')),
        isNull,
      );
      expect(TermFormValidator.validate(term(year: '2026')), isNull);
    },
  );

  test(
    'giới hạn tín chỉ 45 và 24.25 được chấp nhận, 0/âm/NaN/Infinity bị từ chối',
    () {
      expect(TermFormValidator.validate(term(credits: 45)), isNull);
      expect(TermFormValidator.validate(term(credits: 24.25)), isNull);
      for (final value in [
        0.0,
        -1.0,
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        expect(TermFormValidator.validate(term(credits: value)), isNotNull);
      }
    },
  );

  test('cả 4 trạng thái Backend đều hợp lệ, INVALID và UNKNOWN bị từ chối', () {
    for (final validStatus in ['PLANNED', 'ACTIVE', 'CLOSED', 'COMPLETED']) {
      expect(TermFormValidator.validate(term(status: validStatus)), isNull);
    }
    for (final invalidStatus in ['INVALID', 'UNKNOWN', '', 'planned']) {
      expect(
        TermFormValidator.validate(term(status: invalidStatus)),
        isNotNull,
      );
    }
  });

  test(
    'thiếu riêng từng mốc trong 8 trường thời gian nullable đều bị từ chối',
    () {
      expect(TermFormValidator.validate(term(nullP1s: true)), isNotNull);
      expect(TermFormValidator.validate(term(nullP1e: true)), isNotNull);
      expect(TermFormValidator.validate(term(nullP2s: true)), isNotNull);
      expect(TermFormValidator.validate(term(nullP2e: true)), isNotNull);
      expect(TermFormValidator.validate(term(nullRs: true)), isNotNull);
      expect(TermFormValidator.validate(term(nullRj: true)), isNotNull);
      expect(TermFormValidator.validate(term(nullRe: true)), isNotNull);
      expect(TermFormValidator.validate(term(nullAs: true)), isNotNull);
      expect(TermFormValidator.validate(term(nullAj: true)), isNotNull);
      expect(TermFormValidator.validate(term(nullAe: true)), isNotNull);
    },
  );

  test('thứ tự mọi khoảng thời gian bắt buộc start < end', () {
    expect(TermFormValidator.validate(term(termEnd: start)), isNotNull);
    expect(
      TermFormValidator.validate(
        term(
          termStart: DateTime.utc(2026, 9, 1),
          termEnd: DateTime.utc(2026, 8, 1),
        ),
      ),
      isNotNull,
    );
    expect(TermFormValidator.validate(term(p1e: start)), isNotNull);
    expect(TermFormValidator.validate(term(p2e: p2Start)), isNotNull);
    expect(TermFormValidator.validate(term(re: regStart)), isNotNull);
    expect(TermFormValidator.validate(term(ae: adjStart)), isNotNull);
  });

  test(
    'hai đợt giảng dạy chạm nhau tại cùng một timestamp, chồng lấn hoặc vượt học kỳ đều bị từ chối',
    () {
      final touch = DateTime.utc(2026, 9, 15, 12);
      expect(
        TermFormValidator.validate(term(p1e: touch, p2s: touch)),
        isNotNull,
      );
      expect(
        TermFormValidator.validate(term(p2s: DateTime.utc(2026, 9, 1))),
        isNotNull,
      );
      expect(
        TermFormValidator.validate(term(p1s: DateTime.utc(2026, 7, 31))),
        isNotNull,
      );
      expect(
        TermFormValidator.validate(term(p2e: DateTime.utc(2027, 1, 1))),
        isNotNull,
      );
    },
  );

  test('hai đợt đăng ký chồng lấn bị chặn lưu', () {
    final overlap = term(
      as: DateTime.utc(2026, 7, 1, 12),
      ae: DateTime.utc(2026, 7, 5),
    );
    expect(TermFormValidator.validate(overlap), isNotNull);
    expect(TermFormValidator.windowsOverlap(overlap), isTrue);
    expect(TermFormValidator.windowsOverlap(term()), isFalse);
  });

  test('giờ mở Junior phải sau hoặc bằng Senior và trước giờ kết thúc', () {
    expect(
      TermFormValidator.validate(
        term(
          rj: regStart.subtract(const Duration(minutes: 1)),
        ),
      ),
      isNotNull,
    );
    expect(
      TermFormValidator.validate(
        term(
          aj: adjStart.subtract(const Duration(minutes: 1)),
        ),
      ),
      isNotNull,
    );
    expect(TermFormValidator.validate(term(rj: regEnd)), isNotNull);
    expect(TermFormValidator.validate(term(aj: adjEnd)), isNotNull);
    expect(
      TermFormValidator.validate(
        term(
          rj: regStart.add(const Duration(hours: 1)),
          aj: adjStart.add(const Duration(hours: 1)),
        ),
      ),
      isNull,
    );
  });
}
