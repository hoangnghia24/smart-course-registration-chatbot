import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

/// Chỉ cửa sổ đăng ký được dùng để xác định F05; đợt điều chỉnh là nghiệp vụ khác.
List<AcademicTerm> currentRegistrationTerms(
  List<AcademicTerm> terms,
  DateTime now,
) => terms
    .where((term) {
      final start = term.registrationStartAt;
      final end = term.registrationEndAt;
      return term.id != null &&
          (term.status == 'PLANNED' || term.status == 'ACTIVE') &&
          start != null &&
          end != null &&
          !now.isBefore(start) &&
          !now.isAfter(end);
    })
    .toList(growable: false);

({DateTime start, DateTime end})? sectionTeachingPeriod(
  AcademicTerm term,
  int teachingPhase,
) {
  final (start, end) = switch (teachingPhase) {
    1 => (term.phase1StartAt, term.phase1EndAt),
    2 => (term.phase2StartAt, term.phase2EndAt),
    _ => (null, null),
  };
  return start == null || end == null ? null : (start: start, end: end);
}

String sectionVietnamDate(DateTime instant) {
  final date = instant.toUtc().add(const Duration(hours: 7));
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(date.day)}/${two(date.month)}/${date.year}';
}

String sectionTeachingDates(AcademicTerm term, int teachingPhase) {
  final period = sectionTeachingPeriod(term, teachingPhase);
  if (period == null) return 'Chưa có thời gian giảng dạy cho đợt này';
  return '${sectionVietnamDate(period.start)} – ${sectionVietnamDate(period.end)}';
}
