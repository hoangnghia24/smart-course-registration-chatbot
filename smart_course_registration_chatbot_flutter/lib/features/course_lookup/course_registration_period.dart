import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import '../../core/time/academic_time.dart';

export '../student_registration/domain/registration_window_policy.dart'
    show
        RegistrationContextInconsistentException,
        RegistrationWindowContext,
        RegistrationWindowStatus,
        RegistrationWindowTiming,
        RegistrationWindowType,
        resolveRegistrationWindowFromContext;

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
  return AcademicTime.date(instant);
}

String sectionTeachingDates(AcademicTerm term, int teachingPhase) {
  final period = sectionTeachingPeriod(term, teachingPhase);
  if (period == null) return 'Chưa có thời gian giảng dạy cho đợt này';
  return '${sectionVietnamDate(period.start)} – ${sectionVietnamDate(period.end)}';
}
