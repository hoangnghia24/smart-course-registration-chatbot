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
    for (final q in [
      'Mon WEPR330479 can hoc truoc mon nao?',
      'Lập trình Web cần học trước những môn nào?',
      'Muốn học Lập trình Web thì môn nào phải học trước?',
      'Phải qua môn gì mới được học Lập trình Web?',
      'Học Lập trình Web cần đạt những môn nào?',
    ]) {
      expect(kind(q), StudentQuestionKind.prerequisites, reason: q);
    }
    // Hỏi học vượt, không hỏi môn học trước.
    expect(kind('Tôi muốn học trước Lập trình Web được không?'), isNull);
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
      'Học kỳ này em đã đăng ký bao nhiêu tín chỉ?',
      'Mình đang học mấy môn?',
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
      'Kỳ trước tôi đã đăng ký bao nhiêu tín chỉ?',
      'Tôi đã học bao nhiêu tín chỉ?',
      'Tôi đã đăng ký bao nhiêu tín chỉ, còn đăng ký được bao nhiêu?',
    ]) {
      expect(kind(q, named: false), isNull, reason: q);
    }
    expect(
      kind('Môn tiên quyết của Lập trình Web ngành ATTT'),
      isNull,
    );
  });

  test('N04: specialization course lists are answered from the database', () {
    StudentQuestionKind? kind(String q) =>
        StudentQuestionService.classify(q, namesCourse: false);
    for (final q in [
      'Gợi ý môn chuyên ngành cho mình',
      'goi y mon chuyen nganh',
      'Mình nên học môn chuyên ngành nào?',
      'Chuyên ngành trí tuệ nhân tạo học những gì?',
      'Gợi ý môn học chuyên ngành phù hợp với định hướng làm Mobile App.',
    ]) {
      expect(kind(q), StudentQuestionKind.specializationCourses, reason: q);
    }
    for (final q in [
      'Mình học chuyên ngành gì?',
      'Điểm các môn chuyên ngành của mình',
      'Môn chuyên ngành nào đang mở lớp?',
      'Ngành ATTT có những môn chuyên ngành nào?',
      'Môn chuyên ngành khóa 2026 có gì?',
    ]) {
      expect(kind(q), isNull, reason: q);
    }
  });

  test('N04: a specialization name is not taken as the course', () {
    final software = Course(
      id: 9,
      code: 'SOEN330679',
      name: 'Công nghệ phần mềm',
      credits: 3,
      isActive: true,
    );
    bool specialization(String q) =>
        StudentQuestionService.namesSpecialization(q, software);
    expect(
      specialization('Chuyên ngành công nghệ phần mềm có những môn nào?'),
      isTrue,
    );
    expect(specialization('Môn Công nghệ phần mềm còn lớp nào?'), isFalse);

    final security = course(10, 'NSEC430880', 'An ninh mạng');
    bool network(String q) =>
        StudentQuestionService.namesSpecialization(q, security);
    expect(
      network('Chuyên ngành mạng và an ninh mạng gồm những môn nào?'),
      isTrue,
    );
    expect(network('Môn An ninh mạng còn lớp nào?'), isFalse);
  });

  test('removes the curriculum version from LLM answers', () {
    for (final (answer, expected) in [
      (
        'Chương trình Công nghệ thông tin (phiên bản 2023) gồm:',
        'Chương trình Công nghệ thông tin gồm:',
      ),
      ('Bạn theo CTĐT phiên bản 2026.', 'Bạn theo CTĐT.'),
      (
        'CTĐT 2023, áp dụng từ năm 2023 có 150 tín chỉ.',
        'CTĐT có 150 tín chỉ.',
      ),
      (
        'Môn A thuộc chương trình CNTT K23 áp dụng cho khóa 2023.',
        'Môn A thuộc chương trình CNTT.',
      ),
      (
        'Bạn theo CTĐT Công nghệ thông tin dành cho sinh viên từ Khóa 2023.',
        'Bạn theo CTĐT Công nghệ thông tin.',
      ),
      // Khóa của sinh viên và năm học không phải phiên bản CTĐT.
      ('Bạn thuộc khóa 2024.', 'Bạn thuộc khóa 2024.'),
      ('HK1 năm học 2026-2027', 'HK1 năm học 2026-2027'),
      (
        'Quy định K15 không áp dụng cho khóa K23.',
        'Quy định K15 không áp dụng.',
      ),
      ('CTĐT của sinh viên K24 có 150 tín chỉ.', 'CTĐT có 150 tín chỉ.'),
      ('Bạn học CTĐT CNTT (K23).', 'Bạn học CTĐT CNTT.'),
      ('Khóa K23 cần đạt 150 tín chỉ.', 'Khóa này cần đạt 150 tín chỉ.'),
    ]) {
      expect(AiService.hideCurriculumVersion(answer), expected);
    }
    const compared = 'CTĐT 2023 có 150 tín chỉ, CTĐT 2026 có 150 tín chỉ.';
    expect(
      AiService.hideCurriculumVersion(
        compared,
        question: 'So sánh khóa 2023 và K26',
      ),
      compared,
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
