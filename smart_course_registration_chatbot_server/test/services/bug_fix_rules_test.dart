import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/academic_advisory_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/audit_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/grade_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/local_time.dart';
import 'package:smart_course_registration_chatbot_server/src/services/teaching_schedule_rules.dart';
import 'package:test/test.dart';

void main() {
  test('L04: a day has 12 periods', () {
    expect(isValidWeeklySlot((day: 2, start: 10, end: 12)), isTrue);
    expect(isValidWeeklySlot((day: 2, start: 11, end: 13)), isFalse);
    expect(isValidWeeklySlot((day: 2, start: 13, end: 15)), isFalse);
    expect(isValidWeeklySlot((day: 8, start: 1, end: 3)), isFalse);
    expect(isValidWeeklySlot((day: 2, start: 3, end: 1)), isFalse);
  });

  test('L15: times are written in Vietnam time', () {
    expect(formatVietnamDate(DateTime.utc(2026, 8, 31, 17)), '01/09/2026');
    expect(
      formatVietnamDateTime(DateTime.utc(2026, 12, 31, 17, 5)),
      '01/01/2027 00:05',
    );
    expect(formatVietnamDate(null), '?');
  });

  test('L15: stored legacy audit codes read as the current ones', () {
    expect(AuditService.currentAction('GRADES_UPLOADED'), 'GRADE_IMPORTED');
    expect(AuditService.storedActions('GRADE_IMPORTED'), {
      'GRADE_IMPORTED',
      'GRADES_UPLOADED',
    });
    expect(AuditService.storedActions('TERM_CREATED'), {'TERM_CREATED'});
  });

  test('L16: the total lies between its two components', () {
    expect(GradeService.isConsistentTotal(8, 9, 8.5), isTrue);
    expect(GradeService.isConsistentTotal(7, 7, 7), isTrue);
    expect(GradeService.isConsistentTotal(7.25, 7.25, 7.3), isTrue);
    expect(GradeService.isConsistentTotal(9, 9, 2), isFalse);
    expect(GradeService.isConsistentTotal(2, 3, 9), isFalse);
  });

  group('L18: credit balance', () {
    test('recognises questions about the whole curriculum only', () {
      for (final question in [
        'Tôi còn thiếu bao nhiêu tín chỉ?',
        'Mình đã tích lũy được bao nhiêu tín chỉ rồi?',
        'Em cần thêm bao nhiêu tín chỉ nữa để tốt nghiệp?',
      ]) {
        expect(
          AcademicAdvisoryService.isCreditBalanceQuestion(question),
          isTrue,
          reason: question,
        );
      }
      for (final question in [
        'Học kỳ này tôi đăng ký tối đa bao nhiêu tín chỉ?',
        'Tôi còn thiếu bao nhiêu tín chỉ tự chọn?',
        'CNTT khóa 2023 có bao nhiêu tín chỉ?',
        'Môn Cơ sở dữ liệu mấy tín chỉ?',
      ]) {
        expect(
          AcademicAdvisoryService.isCreditBalanceQuestion(question),
          isFalse,
          reason: question,
        );
      }
    });

    AcademicProgressDto progress(String status, double? earned) =>
        AcademicProgressDto(
          curriculumVersionId: 1,
          gpaStatus: 'NO_DATA',
          creditStatus: status,
          earnedCredits: earned,
          totalCredits: 150,
          remainingCredits: earned == null ? null : 150 - earned,
          courses: [],
        );

    test('answers with the numbers the backend computed', () {
      expect(
        AcademicAdvisoryService.creditBalanceAnswer(progress('CONFIRMED', 90)),
        allOf(contains('90/150'), contains('còn thiếu 60 tín chỉ')),
      );
      expect(
        AcademicAdvisoryService.creditBalanceAnswer(progress('CONFIRMED', 150)),
        contains('đủ số tín chỉ'),
      );
      expect(
        AcademicAdvisoryService.creditBalanceAnswer(progress('PENDING', null)),
        isNull,
      );
    });
  });
}
