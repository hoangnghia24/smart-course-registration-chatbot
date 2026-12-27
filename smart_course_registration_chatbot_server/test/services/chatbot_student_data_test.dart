import 'package:smart_course_registration_chatbot_server/src/endpoints/chatbot_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/ai/ai_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/student_question_service.dart';
import 'package:test/test.dart';

/// Lỗi chatbot tìm thấy khi kiểm thử trên máy chủ production ngày 27/12/2026.
void main() {
  void expectKind(
    StudentQuestionKind kind,
    List<String> yes, {
    List<String> no = const [],
    bool named = false,
  }) {
    StudentQuestionKind? of(String q) =>
        StudentQuestionService.classify(q, namesCourse: named);
    for (final q in yes) {
      expect(of(q), kind, reason: q);
    }
    for (final q in no) {
      expect(of(q), isNot(kind), reason: q);
    }
  }

  test('courses of the current semester', () {
    expectKind(
      StudentQuestionKind.termCourses,
      [
        'Học kỳ này mình phải học môn gì?',
        'Kỳ này tôi cần học những môn nào?',
        'hoc ky nay minh hoc mon gi',
        'Môn nào em phải học kỳ này?',
      ],
      no: [
        'Kỳ này tôi đang học môn gì?',
        'Kỳ này nên học môn gì?',
        'Kỳ tới mình phải học môn gì?',
        'Học kỳ này mở những môn nào?',
        'Ngành ATTT kỳ này phải học môn gì?',
        'Kỳ này mình phải học lại môn nào?',
      ],
    );
  });

  test('specializations of the own program', () {
    expectKind(
      StudentQuestionKind.specializationList,
      [
        'Ngành của mình có những chuyên ngành nào?',
        'CTĐT của tôi có mấy chuyên ngành?',
        'Có những chuyên ngành nào?',
      ],
      no: [
        'Mình đang học chuyên ngành nào?',
        'Mình nên chọn chuyên ngành nào?',
        'Ngành ATTT có những chuyên ngành nào?',
        'Các chuyên ngành khác nhau thế nào?',
        'Chuyên ngành nào có môn Học máy?',
      ],
    );
  });

  test('graduation time', () {
    expectKind(
      StudentQuestionKind.graduation,
      [
        'Mình có thể tốt nghiệp sớm không?',
        'Khi nào tôi tốt nghiệp?',
        'Em đủ điều kiện tốt nghiệp chưa?',
      ],
      no: [
        'Điều kiện làm khóa luận tốt nghiệp của mình là gì?',
        'Điều kiện tốt nghiệp là gì?',
        'Mình có thể tốt nghiệp loại giỏi không, xếp loại thế nào?',
      ],
    );
  });

  test('open courses without a course name', () {
    expectKind(
      StudentQuestionKind.openCourses,
      [
        'Lớp nào của học kỳ này còn chỗ?',
        'Kỳ này đang mở những môn nào?',
        'Môn nào đang mở lớp?',
      ],
      no: [
        'Mình học lớp nào?',
        'Lớp nào buổi sáng còn chỗ?',
        'Môn tự chọn nào còn chỗ?',
        'Kỳ tới mở những môn nào?',
        'Khi nào mở đăng ký?',
        'Môn này còn lớp nào không?',
      ],
    );
  });

  test('credits of a named course', () {
    expectKind(
      StudentQuestionKind.courseCredits,
      [
        'mon co so du lieu may tin chi',
        'Cơ sở dữ liệu có bao nhiêu tín chỉ?',
        'Môn Lập trình Web học kỳ mấy?',
      ],
      no: [
        'Cơ sở dữ liệu có mấy tín chỉ và học những gì?',
        'Cơ sở dữ liệu ngành ATTT mấy tín chỉ?',
        'Cơ sở dữ liệu mở kỳ nào?',
      ],
      named: true,
    );
    expectKind(StudentQuestionKind.prerequisites, [
      'Trí tuệ nhân tạo mấy tín chỉ và có môn học trước nào?',
    ], named: true);
  });

  test('questions about own courses reach the student data', () {
    for (final q in [
      'Mình phải học gì trong năm nay?',
      'Tôi cần học những môn nào?',
    ]) {
      expect(
        ChatbotEndpoint.isPersonalAdvisory(q, const []),
        isTrue,
        reason: q,
      );
    }
    expect(
      ChatbotEndpoint.isPersonalAdvisory(
        'Ngành Công nghệ thông tin học những gì?',
        const [],
      ),
      isFalse,
    );
  });

  test('longest chain of courses that must be taken in order', () {
    int chain(Set<int> ids, Map<int, Set<int>> before) =>
        StudentQuestionService.longestChain(ids, before);
    expect(chain({}, {}), 0);
    expect(chain({1, 2}, {}), 1);
    expect(
      chain(
        {1, 2, 3},
        {
          2: {1},
          3: {2},
        },
      ),
      3,
    );
    // Môn 9 đã đạt nên không nằm trong các môn còn phải học.
    expect(
      chain(
        {1},
        {
          1: {9},
        },
      ),
      1,
    );
    // Khai báo vòng không làm treo.
    expect(
      chain(
        {1, 2},
        {
          1: {2},
          2: {1},
        },
      ),
      2,
    );
  });

  test('a cut off answer ends at the last complete line', () {
    final list = AiService.dropCutOffLine('Danh sách:\n- Môn A: 3 chỗ\n- Mô');
    expect(list, startsWith('Danh sách:\n- Môn A: 3 chỗ\n\n'));
    expect(list, isNot(contains('- Mô\n')));
    expect(
      AiService.dropCutOffLine('Câu một. Câu hai dở'),
      startsWith('Câu một.\n\n'),
    );
    expect(AiService.dropCutOffLine('Câu dở'), startsWith('Câu dở…'));
  });

  test('"that course" is the one the student just asked about', () {
    final courses = [
      Course(
        id: 1,
        code: 'MOPR331279',
        name: 'Lập trình di động',
        credits: 3,
        isActive: true,
      ),
      Course(
        id: 2,
        code: 'WEPR330479',
        name: 'Lập trình Web',
        credits: 3,
        isActive: true,
      ),
    ];
    String? resolve(String q, List<String> earlier) =>
        StudentQuestionService.resolveCourseReference(q, earlier, courses);
    const mobile = 'Môn Lập trình di động mấy tín chỉ?';
    expect(
      resolve('Môn đó có môn học trước không?', [mobile]),
      'môn Lập trình di động có môn học trước không?',
    );
    expect(
      resolve('Môn đó còn lớp không?', [mobile, 'Môn này khó không?']),
      'môn Lập trình di động còn lớp không?',
    );
    expect(resolve('Môn đó khó không?', ['Kỳ tới học gì?']), isNull);
    expect(
      resolve('Môn đó khó không?', ['Lập trình Web hay Lập trình di động?']),
      isNull,
    );
    expect(resolve('Học kỳ này mình học môn gì?', [mobile]), isNull);
  });
}
