import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/academic_year_summary_service.dart';
import 'package:test/test.dart';

AcademicTerm _term(int id, String year, String name, DateTime start) =>
    AcademicTerm(
      id: id,
      academicYear: year,
      termName: name,
      status: 'COMPLETED',
      maxCreditsPerTerm: 28,
      startAt: start,
      endAt: start.add(const Duration(days: 120)),
    );

final _hk1 = _term(1, '2025-2026', 'HK1', DateTime.utc(2025, 8));
final _hk2 = _term(2, '2025-2026', 'HK2', DateTime.utc(2026, 1));
final _summer = _term(3, '2025-2026', 'HK Hè', DateTime.utc(2026, 6));
final _next = _term(4, '2026-2027', 'HK1', DateTime.utc(2026, 8));

TermCourseResult _result(
  AcademicTerm term,
  int courseId,
  double? score, {
  int credits = 3,
}) => (
  term: term,
  courseId: courseId,
  score: score,
  credits: credits,
  published: score != null,
  passed: score != null && score >= 5,
);

void main() {
  test('xếp loại đúng tại các mốc của thang 4', () {
    expect(academicClassification(null), isNull);
    expect(
      {
        for (final gpa in [4.0, 3.6, 3.59, 3.2, 3.19, 2.5, 2.49, 2.0, 1.99])
          gpa: academicClassification(gpa),
      },
      {
        4.0: 'Xuất sắc',
        3.6: 'Xuất sắc',
        3.59: 'Giỏi',
        3.2: 'Giỏi',
        3.19: 'Khá',
        2.5: 'Khá',
        2.49: 'Trung bình',
        2.0: 'Trung bình',
        1.99: 'Yếu',
      },
    );
    expect(academicClassification(1), 'Yếu');
    expect(academicClassification(0.99), 'Kém');
  });

  test('điểm trung bình năm gộp các học kỳ, môn rớt vẫn tính', () {
    final years = buildYearSummaries([
      _result(_hk1, 1, 9, credits: 3),
      _result(_hk1, 2, 3, credits: 1),
      _result(_hk2, 3, 7, credits: 4),
      _result(_next, 4, null),
    ], isOver: (year) => year == '2025-2026');

    // Năm mới nhất đứng trước, chưa có điểm công bố.
    expect(years.map((y) => y.academicYear), ['2026-2027', '2025-2026']);
    expect(years.first.status, 'PENDING');
    expect(years.first.classification, isNull);
    expect(years.first.registeredCredits, 3);

    final year = years.last;
    expect(year.terms.map((t) => t.termName), ['HK1', 'HK2']);
    // HK1: (9*3 + 3*1)/4 = 7.5; thang 4: (4*3 + 0)/4 = 3.0
    expect(year.terms.first.gpa, 7.5);
    expect(year.terms.first.gpa4, 3);
    expect(year.terms.first.classification, 'Khá');
    expect(year.terms.first.registeredCredits, 4);
    expect(year.terms.first.passedCredits, 3);
    // Cả năm: (9*3 + 3*1 + 7*4)/8 = 7.25; thang 4: (12 + 0 + 12)/8 = 3.0
    expect(year.gpa, 7.25);
    expect(year.gpa4, 3);
    expect(year.status, 'AVAILABLE');
    expect(year.passedCredits, 7);
  });

  test('học kỳ hè gộp vào HK2 và lấy điểm cao nhất của môn học lại', () {
    final [year] = buildYearSummaries([
      _result(_hk2, 1, 3),
      _result(_hk2, 2, 8),
      _result(_summer, 1, 7),
    ], isOver: (_) => true);
    final [term] = year.terms;
    expect(term.termName, 'HK2 (gồm HK Hè)');
    expect(term.termIds, [2, 3]);
    expect(term.gpa, 7.5);
    expect(term.registeredCredits, 6);
    expect(term.passedCredits, 6);
  });

  test('còn môn chưa công bố hoặc năm học chưa hết thì là tạm tính', () {
    final [partial] = buildYearSummaries([
      _result(_hk1, 1, 8),
      _result(_hk1, 2, null),
    ], isOver: (_) => true);
    expect(partial.terms.single.status, 'PARTIAL');
    expect(partial.status, 'PARTIAL');
    expect(partial.gpa, 8);

    final [running] = buildYearSummaries([
      _result(_hk1, 1, 8),
    ], isOver: (_) => false);
    expect(running.terms.single.status, 'AVAILABLE');
    expect(running.status, 'PARTIAL');
  });

  test('nhận biết học kỳ hè theo tên', () {
    for (final name in ['HK Hè', 'Học kỳ hè', 'HK3', 'Học kỳ phụ']) {
      expect(isSummerTerm(_term(9, 'y', name, _hk1.startAt)), isTrue);
    }
    for (final name in ['HK1', 'HK2', 'DEV-HK2', 'Học kỳ 1']) {
      expect(isSummerTerm(_term(9, 'y', name, _hk1.startAt)), isFalse);
    }
  });
}
