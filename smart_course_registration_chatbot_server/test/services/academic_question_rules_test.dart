import 'package:smart_course_registration_chatbot_server/src/services/academic_question_service.dart';
import 'package:test/test.dart';

void main() {
  void expectKind(AcademicQuestionKind? kind, List<String> questions) {
    for (final q in questions) {
      expect(
        AcademicQuestionService.classify(q, admissionYear: 2024),
        kind,
        reason: q,
      );
    }
  }

  test('hỏi môn cần học để vào chuyên ngành', () {
    expectKind(AcademicQuestionKind.specializationEntry, [
      'Tôi cần học những môn gì để vào chuyên ngành công nghệ phần mềm?',
      'Tôi cần học bao nhiêu môn và những môn gì để có thể vào chuyên ngành',
      'Cần học môn nào để vào CNPM?',
      'toi can hoc nhung mon gi de vao chuyen nganh tri tue nhan tao',
      'Điều kiện vào chuyên ngành Hệ thống thông tin là gì?',
      'Muốn học chuyên ngành AI thì phải học trước môn nào?',
      'Khi nào được đăng ký chuyên ngành?',
      'K24 cần học những môn gì để vào chuyên ngành CNPM?',
    ]);
  });

  test('hỏi điểm trung bình để vào chuyên ngành', () {
    expectKind(AcademicQuestionKind.specializationGpa, [
      'Tôi cần bao nhiêu điểm trung bình để vào chuyên ngành công nghệ phần mềm?',
      'GPA bao nhiêu thì vào được chuyên ngành AI?',
      'Điểm của tôi có vào chuyên ngành HTTT được không, cần mấy điểm?',
      'can bao nhieu diem de vao chuyen nganh cong nghe phan mem',
    ]);
  });

  test('hỏi điểm trung bình và xếp loại theo kỳ, theo năm', () {
    expectKind(AcademicQuestionKind.yearSummary, [
      'Xếp loại học lực của tôi',
      'Điểm trung bình học kỳ 1 của tôi là bao nhiêu?',
      'Điểm trung bình năm học 2025-2026 của mình',
      'GPA kỳ trước của em bao nhiêu?',
      'HK1 vừa rồi điểm trung bình của tôi là mấy?',
    ]);
  });

  test('câu hỏi gần giống nhưng thuộc luồng khác', () {
    expectKind(null, [
      'Chuyên ngành công nghệ phần mềm có những môn nào?',
      'Gợi ý môn chuyên ngành cho mình',
      'Mình nên chọn chuyên ngành nào?',
      'Mình học chuyên ngành gì?',
      'Khối tự chọn chuyên ngành cần bao nhiêu tín chỉ?',
      'Điều kiện làm tiểu luận chuyên ngành là gì?',
      'Khóa 2026 cần học gì để vào chuyên ngành CNPM?',
      'Ngành ATTT cần học gì để vào chuyên ngành?',
      'GPA của tôi là bao nhiêu?',
      'Cần bao nhiêu điểm để đạt loại giỏi học kỳ này?',
      'Xếp loại tốt nghiệp tính thế nào?',
      'Điểm các môn học kỳ 1 của tôi',
    ]);
  });
}
