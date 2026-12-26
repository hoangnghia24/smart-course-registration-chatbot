import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_progress_service.dart';
import 'enrollment_rules.dart';

/// Một lượt học được tính điểm trung bình.
typedef TermCourseResult = ({
  AcademicTerm term,
  int courseId,
  double? score,
  int credits,
  bool published,
  bool passed,
});

/// Xếp loại học lực theo điểm trung bình thang 4 (Bảng 3, Điều 12, Quy chế đào
/// tạo ban hành theo QĐ 3116/QĐ-ĐHSPKT ngày 22/8/2025).
String? academicClassification(double? gpa4) => switch (gpa4) {
  null => null,
  >= 3.6 => 'Xuất sắc',
  >= 3.2 => 'Giỏi',
  >= 2.5 => 'Khá',
  >= 2.0 => 'Trung bình',
  >= 1.0 => 'Yếu',
  _ => 'Kém',
};

/// Học kỳ hè (học kỳ phụ): kết quả gộp vào học kỳ chính ngay trước nó.
bool isSummerTerm(AcademicTerm term) => RegExp(
  r'(^|\s)(HÈ|PHỤ)(\s|$)|^(HK|HỌC KỲ)\s*(3|III)$',
).hasMatch(term.termName.trim().toUpperCase());

/// Điểm trung bình và xếp loại từng năm học, năm mới trước; học kỳ sớm trước.
///
/// Môn chưa đạt vẫn được tính. Môn học nhiều lần trong một học kỳ (kể cả học
/// lại ở học kỳ hè gộp vào) lấy điểm cao nhất. [isOver] cho biết năm học đã kết
/// thúc chưa: chưa thì điểm trung bình năm chỉ là tạm tính.
List<AcademicYearSummaryDto> buildYearSummaries(
  Iterable<TermCourseResult> results, {
  required bool Function(String academicYear) isOver,
}) {
  final byTerm = <int, List<TermCourseResult>>{};
  for (final result in results) {
    (byTerm[result.term.id!] ??= []).add(result);
  }
  final terms = [for (final group in byTerm.values) group.first.term]
    ..sort((a, b) => a.startAt.compareTo(b.startAt));

  final blocks = <String, List<List<AcademicTerm>>>{};
  for (final term in terms) {
    final year = blocks[term.academicYear] ??= [];
    if (isSummerTerm(term) && year.isNotEmpty) {
      year.last.add(term);
    } else {
      year.add([term]);
    }
  }

  final summaries = <AcademicYearSummaryDto>[];
  for (final MapEntry(key: academicYear, value: yearBlocks) in blocks.entries) {
    final yearEntries = <TermCourseResult>[];
    final termDtos = <AcademicTermSummaryDto>[];
    for (final block in yearBlocks) {
      final entries = _bestPerCourse([
        for (final term in block) ...byTerm[term.id!]!,
      ]);
      yearEntries.addAll(entries);
      final gpa = _gpaOf(entries);
      final summer = [for (final term in block.skip(1)) term.termName.trim()];
      termDtos.add(
        AcademicTermSummaryDto(
          termIds: [for (final term in block) term.id!],
          termName: summer.isEmpty
              ? block.first.termName
              : '${block.first.termName} (gồm ${summer.join(', ')})',
          gpa: gpa.gpa,
          gpa4: gpa.gpa4,
          classification: academicClassification(gpa.gpa4),
          status: gpa.status,
          registeredCredits: _credits(entries),
          passedCredits: _credits(entries.where((e) => e.passed)),
        ),
      );
    }
    final gpa = _gpaOf(yearEntries);
    summaries.add(
      AcademicYearSummaryDto(
        academicYear: academicYear,
        gpa: gpa.gpa,
        gpa4: gpa.gpa4,
        classification: academicClassification(gpa.gpa4),
        status: gpa.status == 'AVAILABLE' && !isOver(academicYear)
            ? 'PARTIAL'
            : gpa.status,
        registeredCredits: _credits(yearEntries),
        passedCredits: _credits(yearEntries.where((e) => e.passed)),
        terms: termDtos,
      ),
    );
  }
  return summaries.reversed.toList();
}

List<TermCourseResult> _bestPerCourse(List<TermCourseResult> results) {
  final best = <int, TermCourseResult>{};
  for (final result in results) {
    final current = best[result.courseId];
    if (current == null || _rank(result) > _rank(current)) {
      best[result.courseId] = result;
    }
  }
  return best.values.toList();
}

double _rank(TermCourseResult r) => r.published ? r.score ?? -1 : -2;

({double? gpa, double? gpa4, String status}) _gpaOf(
  Iterable<TermCourseResult> entries,
) => calculateTermGpa([
  for (final e in entries)
    (score: e.score, credits: e.credits, published: e.published),
]);

int _credits(Iterable<TermCourseResult> entries) =>
    entries.fold(0, (sum, e) => sum + e.credits);

/// Tổng kết từng năm học của [student]. Chỉ tính môn trong CTĐT của sinh viên
/// và tính vào tốt nghiệp, giống GPA tích lũy; chưa gán CTĐT thì tính mọi môn.
Future<List<AcademicYearSummaryDto>> loadYearSummaries(
  Session session,
  Student student, {
  DateTime? now,
}) async {
  final (:enrollments, sections: sectionsById) = await loadStudentEnrollments(
    session,
    student.id!,
  );
  final counted = [
    for (final enrollment in enrollments)
      if (countsInAcademicHistory(
        enrollment,
        sectionsById[enrollment.sectionId],
      ))
        (enrollment, sectionsById[enrollment.sectionId]!),
  ];
  if (counted.isEmpty) return const [];
  final terms = {
    for (final term in await AcademicTerm.db.find(session)) term.id!: term,
  };
  final courses = {
    for (final course in await Course.db.find(
      session,
      where: (t) => t.id.inSet(<int>{for (final (_, s) in counted) s.courseId}),
    ))
      course.id!: course,
  };
  final items = student.curriculumVersionId == null
      ? null
      : {
          for (final item in await studentPlanItems(session, student))
            item.courseId: item,
        };
  final at = now ?? DateTime.now().toUtc();
  final unfinished = {
    for (final term in terms.values)
      if (term.endAt.isAfter(at)) term.academicYear,
  };
  return buildYearSummaries([
    for (final (enrollment, section) in counted)
      if (items == null ||
          (items[section.courseId]?.countsTowardDegree ?? false))
        (
          term: terms[section.termId]!,
          courseId: section.courseId,
          score: enrollment.score,
          credits:
              items?[section.courseId]?.credits ??
              courses[section.courseId]!.credits,
          published: isOfficialResult(enrollment),
          passed: isOfficiallyPassed(enrollment),
        ),
  ], isOver: (year) => !unfinished.contains(year));
}
