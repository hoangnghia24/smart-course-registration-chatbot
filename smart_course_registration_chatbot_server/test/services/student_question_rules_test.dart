import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/ai/ai_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/student_question_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/text_search.dart';
import 'package:test/test.dart';

void main() {
  Course course(int id, String code, String name) =>
      Course(id: id, code: code, name: name, credits: 3, isActive: true);
  final courses = [
    course(1, 'WEPR330479', 'Lập trình Web'),
    course(2, 'PROG000001', 'Lập trình'),
    course(3, 'BDAN333977', 'Phân tích dữ liệu lớn (Big Data Analysis)'),
    course(4, 'ARIN330585', 'Trí tuệ nhân tạo'),
  ];
  List<int> named(String q) => [
    for (final c in StudentQuestionService.namedCourses(q, courses)) c.id!,
  ];

  test('foldText ignores case, accents and composed/decomposed forms', () {
    expect(foldText('  Đăng  KÝ học phần '), 'dang ky hoc phan');
    expect(foldText('e\u0302\u0301'), 'e');
  });

  test('finds courses by code, name, short name and AI alias', () {
    expect(named('lap trinh web con cho khong'), [1]);
    expect(named('môn wepr330479'), [1]);
    expect(named('Phân tích dữ liệu lớn có lớp nào'), [3]);
    expect(named('Tại sao mình không đăng ký được AI?'), [4]);
    expect(named('ai dạy môn này'), isEmpty);
  });

  test('classifies only questions with an exact database answer', () {
    StudentQuestionKind? kind(String q, {bool named = true}) =>
        StudentQuestionService.classify(q, namesCourse: named);
    expect(
      kind('Môn học trước của Lập trình Web'),
      StudentQuestionKind.prerequisites,
    );
    expect(
      kind('Lập trình Web còn lớp nào'),
      StudentQuestionKind.openSections,
    );
    expect(
      kind('Tại sao không đăng ký được AI?'),
      StudentQuestionKind.eligibility,
    );
    for (final q in [
      'Tôi đang đăng ký những môn nào?',
      'các môn tôi đã đăng ký',
      'Kỳ này tôi đang học môn gì',
    ]) {
      expect(
        kind(q, named: false),
        StudentQuestionKind.myRegistrations,
        reason: q,
      );
    }
    for (final q in [
      'Những môn nào tôi đăng ký được?',
      'Tôi nên đăng ký môn nào?',
      'Điểm các môn đang học',
      'Những môn tôi đã học',
    ]) {
      expect(kind(q, named: false), isNull, reason: q);
    }
    expect(
      kind('Môn tiên quyết của Lập trình Web ngành ATTT'),
      isNull,
    );
  });

  test('removes internal terms from LLM answers', () {
    expect(
      AiService.hideInternalTerms(
        'Môn A (studentStatus: PASSED), môn B inCurriculum=false',
      ),
      'Môn A (đã đạt), môn B ngoài CTĐT',
    );
  });

  test('drops lines with course codes the LLM was never given', () {
    const source = 'WEPR330479 Lập trình Web';
    expect(
      AiService.removeUnknownCourseCodes('Học WEPR330479 trước.', source),
      'Học WEPR330479 trước.',
    );
    final cleaned = AiService.removeUnknownCourseCodes(
      '- WEPR330479 Lập trình Web\n- DBCS330478 Cơ sở dữ liệu',
      source,
    );
    expect(cleaned, contains('WEPR330479'));
    expect(cleaned, isNot(contains('DBCS330478')));
    expect(
      AiService.removeUnknownCourseCodes('Cần học DBCS330478.', source),
      contains('chưa tìm thấy'),
    );
  });
}
