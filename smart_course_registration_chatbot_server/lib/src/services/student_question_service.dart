import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'academic_advisory_service.dart';
import 'academic_progress_service.dart';
import 'enrollment_rules.dart';
import 'graduation_thesis_rules.dart';
import 'local_time.dart';
import 'prerequisite_rules.dart';
import 'student_registration_service.dart';
import 'term_planning_rules.dart';
import 'text_search.dart';

/// Loại câu hỏi mà backend trả lời được chính xác từ database.
enum StudentQuestionKind {
  myRegistrations,
  prerequisites,
  eligibility,
  openSections,
  specializationCourses,
  creditLimit,
  schedule,
  remainingCourses,
  termPlan,
  prerequisiteHelp,
  retakes,
  termCourses,
  specializationList,
  graduation,
  openCourses,
  courseCredits,
}

/// Trả lời thẳng từ database những câu hỏi có đáp án xác định (môn học trước,
/// lớp còn chỗ, môn đang đăng ký, vì sao chưa đăng ký được). Không qua LLM nên
/// mã môn, số chỗ và lịch học không thể bị diễn đạt sai.
class StudentQuestionService {
  StudentQuestionService._();

  static final _myRegistrations = RegExp(
    r'\b(dang|da) dang ky (duoc )?(nhung |cac )?(mon|hoc phan|lop|gi)\b|'
    r'\b(mon|hoc phan|lop)\b.{0,25}\b(dang|da) dang ky\b|'
    r'\bdang hoc (nhung |cac )?(mon|hoc phan|lop|gi)\b|'
    r'\b(mon|hoc phan|lop)\b.{0,20}\bdang hoc\b|'
    // Tổng số do máy chủ cộng: để LLM tự cộng thì có lúc sai.
    r'\b((dang|da) dang ky|dang hoc) (duoc )?(bao nhieu|may) (tin chi|mon|hoc phan)\b',
  );
  static final _pastTerm = RegExp(
    r'\b(ky|nam|nam hoc) (truoc|roi|ngoai|vua roi|vua qua)\b',
  );
  static final _prerequisites = RegExp(
    r'tien quyet|\bmon (hoc )?truoc\b|\bhoc phan (hoc )?truoc\b|'
    r'\btruoc khi hoc\b|\bhoc (mon )?(gi|nao) truoc\b|'
    // "cần học trước môn nào", "môn nào phải học trước", "phải qua môn gì".
    r'\b(hoc|dat|qua|hoan thanh) truoc (nhung |cac )?((mon|hoc phan) )?(gi|nao)\b|'
    r'\b(mon|hoc phan) (gi|nao) ((can|phai|duoc) )*(hoc|dat|qua|hoan thanh) truoc\b|'
    r'\b(can|phai) (hoc|dat|qua|hoan thanh) ((xong|nhung|cac) )*(mon|hoc phan) (gi|nao)\b|'
    r'dieu kien.{0,40}khoa luan|khoa luan.{0,40}dieu kien',
  );
  static final _eligibility = RegExp(
    r'dang ky (mon )?duoc|khong (the )?dang ky|chua (the )?dang ky|'
    r'co the dang ky|duoc dang ky|du dieu kien',
  );
  static final _openSections = RegExp(
    r'\b(lop|nhom) nao\b|\bco lop\b|\bcon (lop|cho|slot)\b|\bdang mo\b|'
    r'\b(duoc )?mo lop\b|\blop mo\b|\b(may|bao nhieu) (lop|nhom|cho|slot)\b',
  );

  /// Câu hỏi tư vấn/so sánh hoặc về điểm: để luồng khác xử lý.
  static final _advice = RegExp(
    r'\bnen\b|so sanh|lo trinh|ke hoach|\bdiem\b|\bgpa\b|ket qua',
  );

  /// Câu hỏi về ngành/khóa khác không được trả lời bằng CTĐT của sinh viên.
  static final _otherProgram = RegExp(
    r'\bnganh\b|chuong trinh|\bctdt\b|\bkhoa \d|\bk2\d\b',
  );

  /// Số tín chỉ tối đa được đăng ký trong một học kỳ, không phải định mức của
  /// một khối kiến thức hay mức sinh viên tự đặt ("học tối đa 18 tín chỉ").
  /// Câu gõ không dấu thì "tối đa" và "tôi đã" giống nhau, nên phải xét từ
  /// đứng sau; câu có dấu đã được [_fold] phân biệt.
  static const _most =
      r'\b(?:toi da(?! (?:dang ky|hoc|tich luy|dat|co|hoan thanh|qua|het)\b)|'
      r'nhieu nhat|gioi han)\b';
  static final _creditLimit = RegExp(
    '$_most.{0,40}\\b(?:tin chi|tc)\\b|\\b(?:tin chi|tc)\\b.{0,40}$_most',
  );
  static final _notCreditLimit = RegExp(
    r'\bkhoi\b|\bnhom\b|tu chon|tot nghiep|toan khoa|chuong trinh|\bnganh\b|'
    r'\bmuon\b|(?<!tin )\bchi hoc\b|goi y|de xuat|\bmon nao\b|nhung mon|'
    r'\b(toi da|nhieu nhat|gioi han) (la )?\d',
  );

  /// Lịch học của chính sinh viên theo ngày, thứ hoặc tuần.
  static final _dayWord = RegExp(
    r'\b(hom nay|bua nay|ngay mai|sang mai|chieu mai|toi mai|ngay kia|'
    r'ngay mot|chu nhat)\b|\bmai (minh|em|co|hoc|phai)\b|'
    r'\btuan (nay|sau|toi)\b',
  );
  static final _weekday = RegExp(
    r'(?<!\b(?:nam|ky|lan|khoa|dot|tuan) )'
    r'\bthu (2|3|4|5|6|7|hai|ba|tu|nam|sau|bay)\b',
  );
  static final _timetable = RegExp(r'lich hoc|thoi khoa bieu|\btkb\b');
  static final _classWord = RegExp(
    r'\b(hoc|mon|lop|buoi|nghi)\b|(?<!\b(?:thoi|chi) )\btiet\b(?! kiem)|'
    r'\bphong\b(?! (dao tao|cong tac|tai vu|ke toan|giao vu|khoa hoc))',
  );
  static final _whenWhere = RegExp(
    r'\b(phong|thu|tiet|ca|buoi|cho|luc|ngay) (nao|may)\b|\bmay gio\b|'
    r'\bo dau\b|\bkhi nao\b',
  );
  static final _personal = RegExp(r'\b(toi|minh|em)\b');
  static final _notSchedule = RegExp(
    r'dang ky|\bmo\b|con (cho|lop|slot)|\bdiem\b|\bthi\b|\btrung\b|'
    r'giang vien|\bday\b',
  );

  /// Các môn còn phải học để hoàn thành CTĐT.
  static final _remaining = RegExp(
    r'\b(con|dang) (thieu|phai hoc|can hoc|lai|no) '
    r'((bao nhieu|may|nhung|cac) )?(mon|hoc phan)\b|'
    r'\b(chua hoc|chua hoan thanh) ((nhung|cac) )?(mon|hoc phan)\b|'
    r'\bcon ((nhung|cac) )?(mon|hoc phan) (nao|gi)\b|'
    r'\b(mon|hoc phan) (nao |gi )?((toi|minh|em) )?'
    r'(con thieu|chua hoc|chua hoan thanh|con phai hoc)\b',
  );
  static final _notRemaining = RegExp(
    r'\bky\b|\bhk ?\d|dang ky|\bkhoi\b|\bnhom\b|tu chon|chuyen nganh|'
    r'dai cuong|co so nganh|\blop\b|\btai sao\b|\bvi sao\b',
  );

  /// "Học kỳ tới nên đăng ký môn nào?" không kèm yêu cầu riêng; có yêu cầu
  /// riêng (số tín chỉ, học vượt, buổi học...) thì để LLM tư vấn.
  static final _planRequest = RegExp(
    r'\b(nen|goi y|de xuat)\b.{0,40}\b(dang ky|hoc|mon|hoc phan)\b',
  );
  static final _planTerm = RegExp(
    r'\b(ky|hk) (toi|sau|tiep|ke|nay)\b|\bdot (nay|toi)\b',
  );
  static final _planConstraint = RegExp(
    r'\d|tin chi|hoc vuot|hoc truoc|\btai sao\b|\bvi sao\b|tu chon|'
    r'chuyen nganh|\bhai (hoc )?ky\b|\bde\b|\bkho\b|\blich\b|\bbuoi\b|'
    r'\bsang\b|\bchieu\b|\bdiem\b|\bgpa\b|so sanh|hoc lai|cai thien|'
    r'\blop\b|uu tien|lo trinh|\bkhong nen\b',
  );

  /// "Chưa qua môn A thì có đăng ký được môn B không?"
  static final _ifNotPassed = RegExp(
    r'\b(chua|khong) (qua|dat|hoc|hoan thanh|pass|do|dau)\b|'
    r'\b(rot|truot|no) ',
  );
  static final _thesisCondition = RegExp(
    r'dieu kien.{0,40}khoa luan|khoa luan.{0,40}dieu kien',
  );

  /// Các môn cần học lại, và hệ thống có ưu tiên gợi ý chúng không.
  static final _retake = RegExp(
    r'\b(uu tien|goi y|de xuat)\b.*\bhoc lai\b|\bhoc lai\b.*\buu tien\b|'
    r'\b(can|phai) hoc lai ((nhung|cac) )?(mon|hoc phan)\b|'
    r'\bhoc lai ((nhung|cac) )?(mon|hoc phan) (nao|gi)\b|'
    r'\b(mon|hoc phan) (nao|gi) ((toi|minh|em) )?(can|phai) hoc lai\b',
  );

  /// Hỏi cách tra môn học trước nói chung, không nêu môn nào.
  static final _howTo = RegExp(
    r'\blam sao\b|\blam the nao\b|\bcach (nao|xem|tra|biet|kiem)\b|'
    r'\bo dau\b|\btra cuu\b',
  );
  static const prerequisiteHelpAnswer =
      'Bạn hỏi mình kèm tên hoặc mã môn, ví dụ "Môn học trước của Cấu trúc dữ '
      'liệu là gì?". Mình sẽ liệt kê các môn học trước theo chương trình đào '
      'tạo của bạn và cho biết bạn đã đạt môn nào.\n\n'
      'Khi đăng ký học phần, nếu còn thiếu môn học trước thì hệ thống từ chối '
      'và nêu tên môn còn thiếu.';

  /// Hỏi hoặc nhờ gợi ý môn chuyên ngành: danh sách môn nằm trong CTĐT, để LLM
  /// tự trả lời thì có lúc bịa ra môn không tồn tại.
  static final _specialization = RegExp(r'\bchuyen nganh\b');
  static final _asksCourses = RegExp(
    r'\bmon\b|hoc phan|\bgoi y\b|\bde xuat\b|\bhoc (nhung )?gi\b',
  );
  static final _notCourseList = RegExp(
    r'\bdiem\b|\bgpa\b|ket qua|so sanh|khac (nhau|gi)|\b(tai|vi) sao\b|'
    r'dang ky|dang mo|mo lop|\b(co|con) lop\b|dang hoc|da (hoc|dat|qua)|'
    r'\brot\b|truot|tin chi|(?<!chuyen )\bnganh\b|chuong trinh|\bctdt\b|'
    r'\bkhoa \d|\bk2\d\b',
  );

  /// "Học kỳ này mình phải học môn gì?": các môn CTĐT xếp vào học kỳ hiện tại.
  static final _thisTerm = RegExp(r'\b(ky|hk) nay\b');
  static final _coursesToTake = RegExp(
    r'(?<!\bdang )\bhoc ((nhung|cac) )?((mon|hoc phan) )?(gi|nao)\b|'
    r'\b(mon|hoc phan) (gi|nao) ((toi|minh|em) )?(phai|can) hoc\b',
  );

  /// Ngành của mình có những chuyên ngành nào.
  static final _ownProgram = RegExp(
    r'\b(?<!chuyen )(nganh|ctdt|chuong trinh( dao tao)?) (hoc )?(cua )?(toi|minh|em|ban)\b',
  );
  static final _specializationList = RegExp(
    r'\b(nhung|cac|may|bao nhieu|danh sach) chuyen nganh\b|'
    r'\bchuyen nganh (nao|gi)\b',
  );
  static final _notSpecializationList = RegExp(
    r'\bmon\b|hoc phan|\bnen\b|so sanh|khac (nhau|gi)|phu hop|dang ky|\bthi\b|'
    r'tin chi|\bdiem\b|\bgpa\b|\bthuoc\b|\bdang\b|\bda\b|'
    r'\b(toi|minh|em) (hoc|chon|theo|vao|o)\b|(?<!chuyen )\bnganh\b|'
    r'chuong trinh|\bctdt\b|\bkhoa \d|\bk2\d\b',
  );

  /// Bao giờ tốt nghiệp, có tốt nghiệp sớm được không.
  static final _graduation = RegExp(
    r'\b(tot nghiep|ra truong) (som|dung han|duoc chua)\b|'
    r'\b(khi nao|bao gio|bao lau)\b.{0,25}\b(tot nghiep|ra truong)\b|'
    r'\b(co the|du dieu kien) (de )?(duoc )?(tot nghiep|ra truong)\b',
  );
  static final _notGraduation = RegExp(
    r'khoa luan|xep loai|\bbang\b|\b(tai|vi) sao\b',
  );

  /// Danh sách môn còn chỗ, không kèm yêu cầu riêng về buổi, giảng viên, khối.
  static final _openCourses = RegExp(
    r'\bcon (lop|cho|slot)\b|\bdang mo\b|\b(duoc )?mo (lop|mon)\b|\blop mo\b|'
    r'\bmo ((nhung|cac) )?(mon|lop|hoc phan)\b|'
    r'\b(mon|lop|hoc phan) (gi|nao).{0,15}\bmo\b',
  );
  static final _openConstraint = RegExp(
    r'\d|tu chon|chuyen nganh|bat buoc|hoc lai|\bbuoi\b|\bsang\b|\bchieu\b|'
    r'\blich\b|\bthu\b|giang vien|\bday\b|truc tuyen|online|\bdot\b|'
    r'\b(mon|hoc phan) (do|nay|ay)\b|'
    r'khi nao|bao gio|\b(tai|vi) sao\b|\bkhoi\b|\bnhom\b|\btrung\b|'
    r'\b(ky|hk) (toi|sau|tiep|ke|truoc)\b',
  );

  /// Số tín chỉ hoặc học kỳ của môn được nêu tên.
  static final _courseCredits = RegExp(
    r'(?<!\bmo )(?<!\btrong )\b(o )?(hoc )?ky (may|nao)\b|'
    r'\b(may|bao nhieu|so) (tin chi|tc)\b|\btin chi la (may|bao nhieu)\b',
  );

  /// Hỏi thêm điều khác ngoài số tín chỉ của môn.
  static final _notCourseCredits = RegExp(
    r'noi dung|\bhoc (nhung |ve )?gi\b|\bve gi\b|gioi thieu|\blich\b|'
    r'giang vien|\bdang\b|\bda\b|dang ky|\bcon\b|\bthieu\b|\b(tai|vi) sao\b',
  );

  /// [foldText], nhưng "tôi đã" thành "minh da" để không lẫn với "tối đa".
  static String _fold(String question) => foldText(
    question.replaceAll(
      RegExp('tôi đã', caseSensitive: false, unicode: true),
      'mình đã',
    ),
  );

  /// [namesCourse]: câu hỏi có nêu tên hoặc mã một môn cụ thể.
  static StudentQuestionKind? classify(
    String question, {
    required bool namesCourse,
  }) {
    final q = _fold(question);
    if (!namesCourse &&
        _specialization.hasMatch(q) &&
        _asksCourses.hasMatch(q) &&
        !_notCourseList.hasMatch(q)) {
      return StudentQuestionKind.specializationCourses;
    }
    final aboutOwn = q.replaceAll(_ownProgram, '');
    if (!namesCourse &&
        _specializationList.hasMatch(aboutOwn) &&
        !_notSpecializationList.hasMatch(aboutOwn)) {
      return StudentQuestionKind.specializationList;
    }
    if (_asksSchedule(q, namesCourse: namesCourse)) {
      return StudentQuestionKind.schedule;
    }
    if (!namesCourse &&
        _thisTerm.hasMatch(q) &&
        _coursesToTake.hasMatch(q) &&
        !_advice.hasMatch(q) &&
        !_planRequest.hasMatch(q) &&
        !_planConstraint.hasMatch(q) &&
        !_openCourses.hasMatch(q) &&
        !_eligibility.hasMatch(q) &&
        !_otherProgram.hasMatch(q)) {
      return StudentQuestionKind.termCourses;
    }
    if (!namesCourse &&
        _planRequest.hasMatch(q) &&
        _planTerm.hasMatch(q) &&
        !_planConstraint.hasMatch(q) &&
        !_otherProgram.hasMatch(q)) {
      return StudentQuestionKind.termPlan;
    }
    if (!namesCourse && _retake.hasMatch(q) && !_otherProgram.hasMatch(q)) {
      return StudentQuestionKind.retakes;
    }
    if (_advice.hasMatch(q)) return null;
    if (!namesCourse &&
        _creditLimit.hasMatch(q) &&
        !_notCreditLimit.hasMatch(q)) {
      return StudentQuestionKind.creditLimit;
    }
    if (!namesCourse && asksRemainingCourses(q)) {
      return StudentQuestionKind.remainingCourses;
    }
    if (!namesCourse &&
        _prerequisites.hasMatch(q) &&
        _howTo.hasMatch(q) &&
        !_otherProgram.hasMatch(q)) {
      return StudentQuestionKind.prerequisiteHelp;
    }
    if (!namesCourse &&
        _personal.hasMatch(q) &&
        _graduation.hasMatch(q) &&
        !_notGraduation.hasMatch(q) &&
        !_otherProgram.hasMatch(q)) {
      return StudentQuestionKind.graduation;
    }
    if (!namesCourse &&
        _openCourses.hasMatch(q) &&
        !_openConstraint.hasMatch(q) &&
        !_eligibility.hasMatch(q) &&
        !_otherProgram.hasMatch(q)) {
      return StudentQuestionKind.openCourses;
    }
    if (!namesCourse) {
      final asksMine =
          _myRegistrations.hasMatch(q) &&
          !_eligibility.hasMatch(q) &&
          !_pastTerm.hasMatch(q) &&
          !_otherProgram.hasMatch(q);
      return asksMine ? StudentQuestionKind.myRegistrations : null;
    }
    if (_prerequisites.hasMatch(q)) {
      return _otherProgram.hasMatch(q)
          ? null
          : StudentQuestionKind.prerequisites;
    }
    if (_eligibility.hasMatch(q)) return StudentQuestionKind.eligibility;
    if (_openSections.hasMatch(q)) return StudentQuestionKind.openSections;
    if (_courseCredits.hasMatch(q) &&
        !_notCourseCredits.hasMatch(q) &&
        !_otherProgram.hasMatch(q)) {
      return StudentQuestionKind.courseCredits;
    }
    return null;
  }

  static bool _asksSchedule(String q, {required bool namesCourse}) {
    if (_notSchedule.hasMatch(q) || _otherProgram.hasMatch(q)) return false;
    final day = _dayWord.hasMatch(q) || _weekday.hasMatch(q);
    if (namesCourse) {
      return _personal.hasMatch(q) && (day || _whenWhere.hasMatch(q));
    }
    return _timetable.hasMatch(q)
        ? day || _personal.hasMatch(q)
        : day && _classWord.hasMatch(q);
  }

  /// Hỏi những môn còn phải học của toàn CTĐT.
  static bool asksRemainingCourses(String question) {
    final q = foldText(question);
    return _remaining.hasMatch(q) &&
        !_notRemaining.hasMatch(q) &&
        !_otherProgram.hasMatch(q);
  }

  /// Bỏ phần nêu đúng khóa của sinh viên ("của K23", "khóa 2023"): đó vẫn là
  /// CTĐT của chính họ, không phải khóa khác.
  static String withoutOwnCohort(String question, int? admissionYear) =>
      _fold(question)
          .replaceAllMapped(
            RegExp(r'(?:\b(?:cua|cho) )?\b(?:khoa |k)(?:20)?(\d\d)\b'),
            (m) => 2000 + int.parse(m[1]!) == admissionYear ? '' : m[0]!,
          )
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

  /// Các môn được nêu bằng mã hoặc tên trong [question], không phân biệt dấu.
  /// Tên nằm gọn trong một tên dài hơn cũng được nêu thì bị bỏ ("Lập trình"
  /// khi câu hỏi viết "Lập trình Web"); tên gọi ngắn trùng tên đầy đủ của môn
  /// khác thì chỉ tính môn có tên đầy đủ đó.
  static List<Course> namedCourses(String question, List<Course> courses) {
    final q = _foldQuestion(question);
    final matches = <(Course, String)>[];
    for (final course in courses) {
      for (final label in courseLabels(course.code, course.name)) {
        if (containsPhrase(q, label)) {
          matches.add((course, label));
          break;
        }
      }
    }
    return [
      for (final (course, label) in matches)
        if (!matches.any(
          (other) =>
              other.$2 != label && containsPhrase(other.$2, label) ||
              foldText(other.$1.name) == label &&
                  shortCourseName(course.name) == label,
        ))
          course,
    ];
  }

  static String _foldQuestion(String question) => foldText(
    question.replaceAll(RegExp(r'\bAI\b'), 'Trí tuệ nhân tạo'),
  ).replaceAll(RegExp(r'khoa luan( tot [a-z]+)?'), 'khoa luan tot nghiep');

  /// [course] chỉ xuất hiện trong [question] như tên chuyên ngành. "Công nghệ
  /// phần mềm" và "Trí tuệ nhân tạo" vừa là chuyên ngành vừa là môn học; môn
  /// "An ninh mạng" nằm trong tên chuyên ngành "Mạng và an ninh mạng".
  static bool namesSpecialization(String question, Course course) {
    final q = _foldQuestion(question);
    return courseLabels(course.code, course.name).any(
      (label) =>
          containsPhrase(q, 'chuyen nganh $label') ||
          containsPhrase(q, 'chuyen nganh cua $label') ||
          containsPhrase(q, 'chuyen nganh mang va $label'),
    );
  }

  static final _courseReference = RegExp(
    r'(?<![\p{L}\d])(?:môn|học phần|mon|hoc phan) (?:đó|này|ấy|do|nay|ay)(?![\p{L}\d])',
    caseSensitive: false,
    unicode: true,
  );

  /// Thay "môn đó" bằng tên môn mà sinh viên vừa hỏi. Null nếu [question]
  /// không trỏ tới môn nào, hoặc không chắc đó là môn nào.
  static String? resolveCourseReference(
    String question,
    List<String> earlierQuestions,
    List<Course> courses,
  ) {
    if (!_courseReference.hasMatch(question)) return null;
    for (final earlier in earlierQuestions.reversed) {
      final named = _byName(namedCourses(earlier, courses)).toList();
      if (named.length == 1) {
        return question.replaceAll(
          _courseReference,
          'môn ${named.single.first.name}',
        );
      }
      // Câu trước cũng chỉ nói "môn đó" thì xem câu trước nữa.
      if (named.isNotEmpty || !_courseReference.hasMatch(earlier)) return null;
    }
    return null;
  }

  /// Như [answer] cho câu hỏi tiếp theo "môn đó ..." trong hội thoại.
  static Future<String?> answerFollowUp(
    Session session,
    Student student,
    String question,
    List<ChatbotMessage> history,
  ) async {
    if (!_courseReference.hasMatch(question)) return null;
    final resolved = resolveCourseReference(
      question,
      [
        for (final m in history)
          if (m.role == ChatbotMessageRole.user) m.content,
      ],
      await Course.db.find(session, where: (t) => t.isActive.equals(true)),
    );
    return resolved == null ? null : answer(session, student, resolved);
  }

  static List<Course> _askedCourses(String question, List<Course> courses) => [
    for (final course in namedCourses(question, courses))
      if (!namesSpecialization(question, course)) course,
  ];

  /// Mã, số tín chỉ, loại và học kỳ của các môn nêu trong [question] theo CTĐT
  /// của sinh viên, để đưa cho LLM; null nếu câu hỏi không nêu môn nào.
  static Future<String?> courseFacts(
    Session session,
    Student student,
    String question,
  ) async {
    final named = _askedCourses(
      question,
      await Course.db.find(session, where: (t) => t.isActive.equals(true)),
    );
    return named.isEmpty ? null : _courseCreditsAnswer(session, student, named);
  }

  /// Câu trả lời; null nếu câu hỏi cần LLM hoặc chưa đủ dữ liệu.
  static Future<String?> answer(
    Session session,
    Student student,
    String question,
  ) async {
    final courses = await Course.db.find(
      session,
      where: (t) => t.isActive.equals(true),
      orderBy: (t) => t.code,
    );
    final named = _askedCourses(question, courses);
    // "trong CTĐT của mình" vẫn là CTĐT của sinh viên, không phải ngành khác.
    final own = withoutOwnCohort(
      question,
      student.admissionYear,
    ).replaceAll(_ownProgram, '');
    if (_thesisCondition.hasMatch(own) && _otherProgram.hasMatch(own)) {
      return _generalThesisAnswer;
    }
    if (_ifNotPassed.hasMatch(own) &&
        _eligibility.hasMatch(own) &&
        !_otherProgram.hasMatch(own) &&
        _byName(named).length > 1) {
      return _ifNotPassedAnswer(session, student, own, named);
    }
    return switch (classify(own, namesCourse: named.isNotEmpty)) {
      StudentQuestionKind.creditLimit => _creditLimitAnswer(session, student),
      StudentQuestionKind.schedule => _scheduleAnswer(
        session,
        student,
        own,
        named,
      ),
      StudentQuestionKind.remainingCourses => _remainingAnswer(
        session,
        student,
      ),
      StudentQuestionKind.termPlan => _termPlanAnswer(session, student, own),
      StudentQuestionKind.myRegistrations => _registrationsAnswer(
        session,
        student,
      ),
      StudentQuestionKind.prerequisites => switch (await _prerequisitesAnswer(
        session,
        student,
        named,
      )) {
        final answer? when _courseCredits.hasMatch(own) =>
          '${await _courseCreditsAnswer(session, student, named)}\n\n$answer',
        final answer => answer,
      },
      StudentQuestionKind.eligibility => _eligibilityAnswer(
        session,
        student,
        named,
      ),
      StudentQuestionKind.openSections => _openSectionsAnswer(
        session,
        student,
        named,
      ),
      StudentQuestionKind.specializationCourses => _specializationAnswer(
        session,
        student,
        question,
      ),
      StudentQuestionKind.prerequisiteHelp => prerequisiteHelpAnswer,
      StudentQuestionKind.retakes => _retakesAnswer(session, student),
      StudentQuestionKind.termCourses => _termCoursesAnswer(session, student),
      StudentQuestionKind.specializationList => _specializationListAnswer(
        session,
        student,
      ),
      StudentQuestionKind.graduation => _graduationAnswer(session, student),
      StudentQuestionKind.openCourses => _openCoursesAnswer(session, student),
      StudentQuestionKind.courseCredits => _courseCreditsAnswer(
        session,
        student,
        named,
      ),
      null => null,
    };
  }

  /// Môn thuộc khối "Kiến thức chuyên ngành" trong CTĐT của sinh viên, theo
  /// chuyên ngành đã chọn hoặc chuyên ngành được nêu tên trong câu hỏi.
  static Future<String?> _specializationAnswer(
    Session session,
    Student student,
    String question,
  ) async {
    final versionId = student.curriculumVersionId;
    if (versionId == null) return null;
    final groups = {
      for (final g in await CurriculumGroup.db.find(
        session,
        where: (t) => t.curriculumVersionId.equals(versionId),
      ))
        g.id!: g,
    };
    final specializationIds = {
      for (final g in groups.values) ?g.specializationId,
    };
    final specializations = specializationIds.isEmpty
        ? <Specialization>[]
        : await Specialization.db.find(
            session,
            where: (t) => t.id.inSet(specializationIds),
            orderBy: (t) => t.name,
          );
    final q = _foldQuestion(question);
    final chosen =
        specializations
            .where((s) => containsPhrase(q, foldText(s.name)))
            .firstOrNull ??
        specializations
            .where((s) => s.id == student.specializationId)
            .firstOrNull;
    if (specializations.isNotEmpty && chosen == null) {
      return 'Bạn chưa chọn chuyên ngành nên mình chưa xác định được môn '
          'chuyên ngành của bạn. CTĐT của bạn có các chuyên ngành: '
          '${specializations.map((s) => s.name).join(', ')}. '
          'Bạn có thể hỏi, ví dụ: "Chuyên ngành ${specializations.first.name} '
          'có những môn nào?".';
    }

    final items = await CurriculumItem.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(versionId),
      orderBy: (t) => t.semester,
    );
    final memberships = await loadItemMemberships(session, items);
    bool inScope(CurriculumItem item) =>
        itemGroupIds(item, memberships).any((id) {
          final specialization = groupSpecialization(id, groups);
          return _isSpecializedGroup(id, groups) &&
              (specialization == null || specialization == chosen?.id);
        });
    final scoped = [
      for (final item in items)
        if (inScope(item)) item,
    ];
    if (scoped.isEmpty) return null;
    final courses = await _coursesById(session, {
      for (final item in scoped) item.courseId,
    });
    final progress = await AcademicProgressService.getProgress(
      session,
      student,
    );
    final status = {
      for (final c in progress?.courses ?? <AcademicCourseProgressDto>[])
        c.courseId: c.status,
    };
    String line(CurriculumItem item) {
      final course = courses[item.courseId]!;
      final label = _statusLabel(status[item.courseId] ?? '');
      return '- ${course.name} (${course.code}): ${course.credits} tín chỉ, '
          'học kỳ ${item.semester}$label';
    }

    List<String> block(String title, bool isRequired) {
      final own = scoped.where((i) => i.isRequired == isRequired).toList();
      return own.isEmpty ? const [] : ['$title:', ...own.map(line)];
    }

    return [
      chosen == null
          ? 'Các môn chuyên ngành trong CTĐT của bạn:'
          : 'Các môn chuyên ngành ${chosen.name} trong CTĐT của bạn:',
      ...block('Bắt buộc', true),
      ...block('Tự chọn', false),
      'Đây là danh sách theo CTĐT. Môn có đăng ký được hay không còn tùy lớp '
          'mở và điều kiện môn học trước.',
    ].join('\n');
  }

  /// Nhóm [groupId] hoặc nhóm cha là khối "Kiến thức chuyên ngành".
  static bool _isSpecializedGroup(
    int groupId,
    Map<int, CurriculumGroup> groups,
  ) {
    final seen = <int>{};
    for (
      int? id = groupId;
      id != null && seen.add(id);
      id = groups[id]?.parentGroupId
    ) {
      final name = groups[id]?.groupName;
      if (name != null && foldText(name).startsWith('kien thuc chuyen nganh')) {
        return true;
      }
    }
    return false;
  }

  static Future<String> _registrationsAnswer(
    Session session,
    Student student,
  ) async {
    final now = DateTime.now().toUtc();
    final termIds = {
      for (final term in await AcademicTerm.db.find(
        session,
        where: (t) => t.endAt > now,
      ))
        term.id!,
    };
    final records = [
      for (final e in await StudentRegistrationService.list(
        session,
        student.id!,
      ))
        if (termIds.contains(e.section.termId)) e,
    ];
    final active = records.where((e) => e.isOfficial).toList();
    bool stillNeeded(StudentEnrollmentDto e) =>
        e.status == 'SECTION_CANCELLED' &&
        !active.any(
          (a) =>
              a.section.courseId == e.section.courseId &&
              a.section.termId == e.section.termId,
        );
    final cancelled = records.where(stillNeeded).toList();

    final byTerm = <String, List<CourseSectionDto>>{};
    for (final e in active) {
      byTerm.putIfAbsent(_termLabel(e.section), () => []).add(e.section);
    }
    return [
      if (byTerm.isEmpty) 'Bạn hiện chưa đăng ký học phần nào.',
      for (final entry in byTerm.entries)
        [
          'Học phần bạn đang đăng ký ở ${entry.key} '
              '(${entry.value.length} môn, '
              '${entry.value.fold(0, (sum, s) => sum + s.credits)} tín chỉ):',
          for (final s in entry.value)
            '- ${s.courseName} - lớp ${s.sectionCode}: ${_schedule(s)}',
        ].join('\n'),
      if (cancelled.isNotEmpty)
        [
          'Lớp đã bị nhà trường hủy, bạn cần chọn lớp khác nếu còn muốn học:',
          for (final e in cancelled)
            '- ${e.section.courseName} - lớp ${e.section.sectionCode} '
                '(${_termLabel(e.section)})',
        ].join('\n'),
    ].join('\n\n');
  }

  /// Các học kỳ chưa kết thúc, gần nhất trước.
  static Future<List<AcademicTerm>> _openEndedTerms(Session session) =>
      AcademicTerm.db.find(
        session,
        where: (t) => t.endAt > DateTime.now().toUtc(),
        orderBy: (t) => t.startAt,
      );

  /// Các lớp sinh viên đang có trong danh sách, kể cả lớp đã công bố điểm.
  static Future<List<CourseSectionDto>> _mySections(
    Session session,
    Student student,
    int termId,
  ) async => [
    for (final e in await StudentRegistrationService.timetable(
      session,
      student.id!,
      termId,
    ))
      e.section,
  ];

  static Future<String> _creditLimitAnswer(
    Session session,
    Student student,
  ) async {
    final context = await StudentRegistrationService.getRegistrationContext(
      session,
      student.id!,
    );
    final term = context.term ?? (await _openEndedTerms(session)).firstOrNull;
    if (term == null) {
      return 'Mỗi học kỳ bạn được đăng ký tối đa '
          '${kMaxCreditsPerTerm.toInt()} tín chỉ.';
    }
    final limit = term.maxCreditsPerTerm.toInt();
    final used = (await _mySections(
      session,
      student,
      term.id!,
    )).fold(0, (sum, s) => sum + s.credits);
    return 'Mỗi học kỳ bạn được đăng ký tối đa $limit tín chỉ. '
        'Ở ${term.termName} ${term.academicYear} bạn đang có $used tín chỉ, '
        '${used < limit ? 'còn đăng ký thêm được tối đa ${limit - used} tín chỉ.' : 'đã đủ mức tối đa.'}';
  }

  /// Các ngày (00:00 theo lịch Việt Nam) được hỏi trong [q]; mặc định là cả
  /// tuần chứa [today].
  static List<DateTime> askedDays(String q, DateTime today) {
    DateTime plus(int days) => today.add(Duration(days: days));
    final nextWeek = RegExp(r'\btuan (sau|toi)\b').hasMatch(q);
    final monday = plus(1 - today.weekday + (nextWeek ? 7 : 0));
    final weekday = q.contains(RegExp(r'\bchu nhat\b'))
        ? 7
        : switch (_weekday.firstMatch(q)?[1]) {
            '2' || 'hai' => 1,
            '3' || 'ba' => 2,
            '4' || 'tu' => 3,
            '5' || 'nam' => 4,
            '6' || 'sau' => 5,
            '7' || 'bay' => 6,
            _ => null,
          };
    if (weekday != null) {
      return [
        nextWeek
            ? monday.add(Duration(days: weekday - 1))
            : plus((weekday - today.weekday) % 7),
      ];
    }
    if (RegExp(r'\b(hom nay|bua nay)\b').hasMatch(q)) return [today];
    if (RegExp(r'\bngay (kia|mot)\b').hasMatch(q)) return [plus(2)];
    if (_dayWord.hasMatch(q) && !RegExp(r'\btuan\b').hasMatch(q)) {
      return [plus(1)];
    }
    return [for (var i = 0; i < 7; i++) monday.add(Duration(days: i))];
  }

  static Future<String> _scheduleAnswer(
    Session session,
    Student student,
    String q,
    List<Course> named,
  ) async {
    final names = {for (final c in named) foldText(c.name)};
    final classes = <(CourseSectionDto, DateTime, DateTime)>[];
    for (final term in await _openEndedTerms(session)) {
      for (final s in await _mySections(session, student, term.id!)) {
        if (names.isNotEmpty && !names.contains(foldText(s.courseName))) {
          continue;
        }
        final first = s.teachingPhase == 1;
        final start = first ? term.phase1StartAt : term.phase2StartAt;
        final end = first ? term.phase1EndAt : term.phase2EndAt;
        if (start != null && end != null) {
          classes.add((s, vietnamDay(start), vietnamDay(end)));
        }
      }
    }
    if (names.isNotEmpty) {
      final title = _byName(named).map((g) => g.first.name).join(', ');
      if (classes.isEmpty) {
        return 'Bạn không có lớp $title nào ở học kỳ này hoặc học kỳ tới.';
      }
      return [
        'Lịch học $title của bạn:',
        for (final (s, start, end) in classes)
          '- Lớp ${s.sectionCode} (${_termLabel(s)}): ${_schedule(s)}, '
              'từ ${_date(start)} đến ${_date(end)}',
      ].join('\n');
    }

    final today = vietnamDay(DateTime.now());
    final days = askedDays(q, today);
    List<String> lessons(DateTime day) {
      final own = [
        for (final (s, start, end) in classes)
          if (!day.isBefore(start) && !day.isAfter(end))
            for (final t in s.timetable)
              if (t.dayOfWeek == day.weekday) (s, t),
      ]..sort((a, b) => a.$2.startPeriod.compareTo(b.$2.startPeriod));
      return [
        for (final (s, t) in own)
          '- Tiết ${t.startPeriod}–${t.endPeriod}: ${s.courseName} '
              '(lớp ${s.sectionCode}), ${slotPlaceLabel(s.deliveryMode, t.room)}',
      ];
    }

    String label(DateTime day) => '${weekdayLabel(day.weekday)}, ${_date(day)}';
    if (days.length == 1) {
      final day = days.single;
      final own = lessons(day);
      final when = day == today ? 'Hôm nay (${label(day)})' : label(day);
      return own.isEmpty
          ? '$when bạn không có buổi học nào.'
          : ['$when bạn có ${own.length} buổi học:', ...own].join('\n');
    }
    final range = 'từ ${_date(days.first)} đến ${_date(days.last)}';
    final blocks = [
      for (final day in days)
        if (lessons(day) case final own when own.isNotEmpty)
          ['${label(day)}:', ...own].join('\n'),
    ];
    return blocks.isEmpty
        ? 'Bạn không có buổi học nào $range.'
        : ['Lịch học của bạn $range:', ...blocks].join('\n\n');
  }

  /// [day] là ngày đã quy về 00:00 (xem [vietnamDay]).
  static String _date(DateTime day) =>
      '${'${day.day}'.padLeft(2, '0')}/${'${day.month}'.padLeft(2, '0')}/'
      '${day.year}';

  static Future<String?> _remainingAnswer(
    Session session,
    Student student,
  ) async {
    final progress = await AcademicProgressService.getProgress(
      session,
      student,
    );
    if (progress == null) return null;
    const shown = 25;
    final missing = [
      for (final c in progress.courses)
        if (c.isRequired && c.status != 'PASSED') c,
    ]..sort((a, b) => a.semester.compareTo(b.semester));
    return [
      ?AcademicAdvisoryService.creditBalanceAnswer(progress),
      if (missing.isEmpty)
        'Bạn đã đạt hết các môn bắt buộc.'
      else
        [
          'Môn bắt buộc bạn chưa đạt (${missing.length} môn):',
          for (final c in missing.take(shown))
            '- ${c.course.name} (${c.course.code}): ${c.course.credits} tín '
                'chỉ, học kỳ ${c.semester}${_statusLabel(c.status)}',
          if (missing.length > shown)
            'Còn ${missing.length - shown} môn nữa, bạn xem đủ ở mục "Lộ trình '
                'học tập".',
        ].join('\n'),
      ?await electiveShortageText(session, student, progress),
      if (student.specializationId == null &&
          await Specialization.db.count(
                session,
                where: (t) => t.curriculumVersionId.equals(
                  progress.curriculumVersionId,
                ),
              ) >
              0)
        'Danh sách chưa gồm môn chuyên ngành vì bạn chưa có chuyên ngành.',
    ].join('\n\n');
  }

  /// Các môn CTĐT xếp vào học kỳ hiện tại, và môn bắt buộc còn nợ từ trước.
  static Future<String?> _termCoursesAnswer(
    Session session,
    Student student,
  ) async {
    final context = await AcademicAdvisoryService.getStudentAcademicContext(
      session,
      student,
    );
    final semester = context?.currentPlannedSemester;
    if (context == null || semester == null) return null;
    final required = [
      for (final c in context.progress.courses)
        if (c.isRequired) c,
    ];
    final own = required.where((c) => c.semester == semester).toList();
    final overdue = [
      for (final c in required)
        if (c.semester < semester &&
            c.status != 'PASSED' &&
            c.status != 'IN_PROGRESS')
          c,
    ]..sort((a, b) => a.semester.compareTo(b.semester));
    String line(AcademicCourseProgressDto c) =>
        '- ${c.course.name} (${c.course.code}): ${c.course.credits} tín chỉ'
        '${c.semester == semester ? '' : ', học kỳ ${c.semester}'}'
        '${c.status == 'NOT_STARTED' ? ', chưa học' : _statusLabel(c.status)}';
    final term = '${context.currentTerm} (học kỳ $semester trong CTĐT của bạn)';
    return [
      own.isEmpty
          ? 'Ở $term không có môn bắt buộc nào.'
          : [
              'Ở $term có ${own.length} môn bắt buộc, '
                  '${own.fold(0, (sum, c) => sum + c.course.credits)} tín chỉ:',
              ...own.map(line),
            ].join('\n'),
      if (overdue.isNotEmpty)
        [
          'Môn bắt buộc từ các học kỳ trước bạn chưa đạt:',
          ...overdue.map(line),
        ].join('\n'),
      ?await electiveShortageText(session, student, context.progress),
    ].join('\n\n');
  }

  static Future<String?> _specializationListAnswer(
    Session session,
    Student student,
  ) async {
    final versionId = student.curriculumVersionId;
    if (versionId == null) return null;
    final all = await Specialization.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(versionId),
      orderBy: (t) => t.name,
    );
    if (all.isEmpty) return 'CTĐT của bạn không chia chuyên ngành.';
    final own = all.where((s) => s.id == student.specializationId).firstOrNull;
    return [
      'CTĐT của bạn có ${all.length} chuyên ngành:',
      for (final s in all) '- ${s.name}',
      own == null
          ? 'Bạn chưa chọn chuyên ngành.'
          : 'Bạn đang thuộc chuyên ngành ${own.name}.',
    ].join('\n');
  }

  /// Số học kỳ ít nhất để học xong [ids], theo quan hệ học trước [before]:
  /// độ dài chuỗi môn phải học lần lượt dài nhất.
  static int longestChain(Set<int> ids, Map<int, Set<int>> before) {
    final depth = <int, int>{};
    int visit(int id, Set<int> path) {
      if (depth[id] case final known?) return known;
      var longest = 0;
      for (final other in before[id] ?? const <int>{}) {
        if (!ids.contains(other) || path.contains(other)) continue;
        final length = visit(other, {...path, other});
        if (length > longest) longest = length;
      }
      return depth[id] = longest + 1;
    }

    return ids.fold(0, (longest, id) {
      final length = visit(id, {id});
      return length > longest ? length : longest;
    });
  }

  /// Sớm nhất khi nào tốt nghiệp được, tính từ tín chỉ còn thiếu, mức tối đa
  /// mỗi học kỳ và chuỗi môn học trước. Đây là cận dưới, không phải lịch học.
  static Future<String?> _graduationAnswer(
    Session session,
    Student student,
  ) async {
    final context = await AcademicAdvisoryService.getStudentAcademicContext(
      session,
      student,
    );
    if (context == null) return null;
    final progress = context.progress;
    final remaining = progress.remainingCredits;
    final semester = context.currentPlannedSemester;
    if (progress.creditStatus != 'CONFIRMED' || remaining == null) return null;
    final studying = progress.courses.where((c) => c.status == 'IN_PROGRESS');
    final missing = [
      for (final c in progress.courses)
        if (c.isRequired && c.status != 'PASSED' && c.status != 'IN_PROGRESS')
          c,
    ];
    final thesis = missing.where(
      (c) => GraduationThesisRules.isThesis(c.course.name),
    );
    String? timeline;
    if (semester != null && remaining > 0 && progress.courses.isNotEmpty) {
      final studyingCredits = studying.fold(
        0,
        (sum, c) => sum + c.course.credits,
      );
      final projects = {
        for (final c in missing)
          if (GraduationThesisRules.isSpecialtyProject(c.course.name))
            c.courseId,
      };
      final chain = longestChain(
        {for (final c in missing) c.courseId},
        {
          for (final c in missing)
            c.courseId: {
              for (final id
                  in context.prerequisites[c.courseId] ?? const <int>[])
                if (!(context.parallelPrerequisites[c.courseId]?.contains(id) ??
                    false))
                  id,
              if (GraduationThesisRules.isThesis(c.course.name)) ...projects,
            },
        },
      );
      final limit = context.creditLimit;
      final byCredits = ((remaining - studyingCredits) / limit).ceil();
      final terms = byCredits > chain ? byCredits : chain;
      final earliest = semester + (terms < 0 ? 0 : terms);
      final planned = progress.courses
          .map((c) => c.semester)
          .reduce((a, b) => a > b ? a : b);
      timeline = [
        'Bạn đang ở học kỳ $semester, CTĐT của bạn xếp trong $planned học kỳ.',
        '${studyingCredits == 0 ? '' : 'Nếu đạt hết các môn đang học ($studyingCredits tín chỉ) thì '}'
            '${studyingCredits == 0 ? 'Sớm' : 'sớm'} nhất bạn học xong ở học '
            'kỳ $earliest, tính theo tối đa ${limit.toInt()} tín chỉ mỗi học '
            'kỳ và thứ tự môn học trước.',
        earliest < planned
            ? 'Như vậy bạn có thể tốt nghiệp sớm hơn kế hoạch, nếu các môn cần '
                  'học có lớp mở.'
            : earliest == planned
            ? 'Như vậy bạn không tốt nghiệp sớm hơn kế hoạch được, nhưng vẫn '
                  'kịp đúng kế hoạch nếu các môn cần học có lớp mở.'
            : 'Như vậy bạn chưa thể tốt nghiệp sớm, và sẽ muộn hơn kế hoạch '
                  'ít nhất ${earliest - planned} học kỳ.',
      ].join(' ');
    }
    return [
      ?timeline,
      ?await _remainingAnswer(session, student),
      if (thesis.isNotEmpty)
        'Khóa luận tốt nghiệp chỉ đăng ký được khi đã hoàn thành tiểu luận '
            'chuyên ngành và đạt ít nhất ${GraduationThesisRules.minCredits} '
            'tín chỉ.',
    ].join('\n\n');
  }

  /// Các môn đang có lớp còn chỗ. LLM liệt kê thì dài quá và bị cắt giữa chừng.
  static Future<String?> _openCoursesAnswer(
    Session session,
    Student student,
  ) async {
    final context = await AcademicAdvisoryService.getStudentAcademicContext(
      session,
      student,
    );
    if (context == null) return null;
    final term = context.sectionTerm;
    if (term == null || context.openCourses.isEmpty) {
      return 'Hiện chưa có lớp học phần nào đang mở.';
    }
    const shown = 30;
    final available = [
      for (final offer in context.openCourses)
        if (offer.availableSeats > 0) offer,
    ];
    final own = [
      for (final offer in available)
        if (offer.progress != null &&
            offer.progress!.status != 'PASSED' &&
            offer.progress!.status != 'IN_PROGRESS' &&
            !context.registeredCourseIds.contains(offer.courseId))
          offer,
    ]..sort((a, b) => a.progress!.semester.compareTo(b.progress!.semester));
    final others = available.length - own.length;
    return [
      if (context.registration?.status != 'OPEN')
        'Hiện bạn chưa trong thời gian đăng ký học phần, danh sách dưới đây chỉ '
            'để tham khảo.',
      own.isEmpty
          ? 'Ở $term không còn lớp nào có chỗ cho môn bạn chưa học trong CTĐT.'
          : [
              'Ở $term có ${own.length} môn trong CTĐT mà bạn chưa học hoặc '
                  'chưa đạt đang còn chỗ:',
              for (final offer in own.take(shown))
                '- ${offer.name} (${offer.code}): ${offer.credits} tín chỉ, '
                    'còn ${offer.availableSeats} chỗ',
              if (own.length > shown)
                'Còn ${own.length - shown} môn nữa, bạn xem đủ ở mục "Đăng ký '
                    'học phần".',
            ].join('\n'),
      if (others > 0)
        'Ngoài ra có $others môn khác còn chỗ, là môn bạn đã đạt, đang học hoặc '
            'không thuộc CTĐT của bạn.',
      'Đăng ký được hay không còn tùy điều kiện môn học trước và lịch học. Bạn '
          'hỏi kèm tên môn để xem từng lớp.',
    ].join('\n\n');
  }

  static Future<String> _courseCreditsAnswer(
    Session session,
    Student student,
    List<Course> named,
  ) async {
    final versionId = student.curriculumVersionId;
    final courses = await _preferCurriculum(session, versionId, named);
    final items = versionId == null
        ? <int, CurriculumItem>{}
        : {
            for (final item in await CurriculumItem.db.find(
              session,
              where: (t) =>
                  t.curriculumVersionId.equals(versionId) &
                  t.courseId.inSet({for (final c in courses) c.id!}),
            ))
              item.courseId: item,
          };
    return [
      for (final course in courses)
        () {
          final item = items[course.id];
          final title = '${course.name} (${course.code})';
          return item == null
              ? '$title có ${course.credits} tín chỉ, không thuộc CTĐT của bạn.'
              : '$title có ${item.credits ?? course.credits} tín chỉ, là môn '
                    '${item.isRequired ? 'bắt buộc' : 'tự chọn'} ở học kỳ '
                    '${item.semester} trong CTĐT của bạn.';
        }(),
    ].join('\n');
  }

  static Future<String?> _retakesAnswer(
    Session session,
    Student student,
  ) async {
    final context = await AcademicAdvisoryService.getStudentAcademicContext(
      session,
      student,
    );
    if (context == null) return null;
    final failed = [
      for (final course in context.progress.courses)
        if (course.status == 'FAILED') course,
    ];
    String line(AcademicCourseProgressDto item) {
      final sections = [
        for (final s
            in context.availableSections[item.courseId] ??
                const <Map<String, Object?>>[])
          s['sectionCode'],
      ];
      return '- ${item.course.name} (${item.course.code}): '
          '${item.course.credits} tín chỉ, '
          '${item.isRequired ? 'bắt buộc' : 'tự chọn'}; '
          '${sections.isEmpty ? 'chưa có lớp mở' : 'lớp đang mở: ${sections.join(', ')}'}';
    }

    return [
      'Có. Khi gợi ý môn cho học kỳ, hệ thống xếp môn chưa đạt lên trước môn '
          'mới.',
      failed.isEmpty
          ? 'Hiện bạn không có môn nào cần học lại.'
          : [
              'Bạn đang có ${failed.length} môn chưa đạt:',
              ...failed.map(line),
            ].join('\n'),
      if (failed.isNotEmpty)
        'Khi đợt đăng ký đang mở, bạn chọn lớp học lại ở mục "Đăng ký học '
            'phần", phần "Học lại".',
    ].join('\n\n');
  }

  /// Các môn bắt buộc nên đăng ký ở học kỳ được hỏi, theo kế hoạch backend đã
  /// lập ([AcademicAdvisoryService.buildStudyPlan]).
  static Future<String?> _termPlanAnswer(
    Session session,
    Student student,
    String q,
  ) async {
    final context = await AcademicAdvisoryService.getStudentAcademicContext(
      session,
      student,
    );
    final admissionYear = student.admissionYear;
    if (context == null || admissionYear == null) return null;
    final semester = AcademicAdvisoryService.defaultTargetSemester(context, q);
    final plan = AcademicAdvisoryService.buildStudyPlan(
      context,
      targetSemester: semester,
    ).first;
    final year = admissionYear + (semester - 1) ~/ 2;
    final term = 'HK${semester.isOdd ? 1 : 2} $year-${year + 1}';
    // Danh sách lớp chỉ đúng cho học kỳ đang tra cứu lớp mở.
    final knowsSections = semester == context.sectionPlannedSemester;
    String line(AdvisoryCourse item) {
      final course = item.course;
      final note = switch (item.reasonCode) {
        'RETAKE_REQUIRED' => ', cần học lại',
        'OVERDUE_REQUIRED' => ', còn thiếu từ học kỳ ${course.semester}',
        _ => '',
      };
      final sections = [
        for (final s
            in context.availableSections[course.courseId] ??
                const <Map<String, Object?>>[])
          s['sectionCode'],
      ];
      final open = !knowsSections
          ? ''
          : sections.isEmpty
          ? '; chưa có lớp mở'
          : '; lớp đang mở: ${sections.join(', ')}';
      return '- ${course.course.name} (${course.course.code}): '
          '${course.course.credits} tín chỉ$note$open';
    }

    return [
      plan.courses.isEmpty
          ? 'Ở $term (học kỳ $semester trong CTĐT của bạn), bạn không còn môn '
                'bắt buộc nào đăng ký thêm được.'
          : [
              'Ở $term (học kỳ $semester trong CTĐT của bạn), bạn nên đăng ký '
                  '${plan.courses.length} môn bắt buộc, ${plan.credits} tín chỉ:',
              ...plan.courses.map(line),
            ].join('\n'),
      if (plan.blocked.isNotEmpty)
        [
          'Chưa đăng ký được:',
          for (final item in plan.blocked)
            '- ${item.course.course.name} (${item.course.course.code}): '
                '${item.reasonMessage}',
        ].join('\n'),
      ?await electiveShortageText(session, student, context.progress),
      'Môn đang học hoặc đã đăng ký không có trong danh sách. Kết quả của các '
          'môn đang học chưa công bố điểm nên chưa được tính.',
    ].join('\n\n');
  }

  static String _statusLabel(String status) => switch (status) {
    'PASSED' => ', đã đạt',
    'FAILED' => ', chưa đạt, cần học lại',
    'IN_PROGRESS' => ', đang học',
    _ => '',
  };

  /// Các khối tự chọn chưa đủ tín chỉ; null nếu đã đủ.
  static Future<String?> electiveShortageText(
    Session session,
    Student student,
    AcademicProgressDto progress,
  ) async {
    final blocks = await electiveShortages(session, student, {
      for (final c in progress.courses)
        if (c.status == 'PASSED') c.courseId,
    });
    return blocks.isEmpty
        ? null
        : [
            'Khối tự chọn chưa đủ tín chỉ:',
            for (final (:block, :earned) in blocks)
              '- ${block.groupName}: đã đạt $earned/${block.requiredCredits} '
                  'tín chỉ',
          ].join('\n');
  }

  static const _generalThesisAnswer =
      'Điều kiện đăng ký khóa luận tốt nghiệp, áp dụng cho mọi khóa và ngành:\n'
      '- Đã hoàn thành tiểu luận chuyên ngành.\n'
      '- Đã đạt ít nhất ${GraduationThesisRules.minCredits} tín chỉ tính vào '
      'tốt nghiệp (không gồm GDTC, GDQP).';

  /// Trả lời "chưa qua A thì có đăng ký được B không" theo quan hệ học trước
  /// trong CTĐT của sinh viên, không theo việc họ đã đạt A hay chưa.
  static Future<String?> _ifNotPassedAnswer(
    Session session,
    Student student,
    String q,
    List<Course> named,
  ) async {
    final versionId = student.curriculumVersionId;
    if (versionId == null) return null;
    final groups = _byName(
      await _preferCurriculum(session, versionId, named),
    ).toList();
    // Môn điều kiện là môn được nêu ngay sau "chưa qua", "rớt"...
    final after = _ifNotPassed.firstMatch(q)!.end;
    int position(List<Course> group) {
      final found = [
        for (final c in group)
          for (final label in courseLabels(c.code, c.name))
            if (q.indexOf(label, after) case final at when at >= 0) at,
      ];
      return found.isEmpty ? q.length : found.reduce((a, b) => a < b ? a : b);
    }

    groups.sort((a, b) => position(a).compareTo(position(b)));
    final condition = groups.removeAt(0).first.name;
    final targets = [for (final group in groups) ...group];
    // Cả CTĐT, vì môn điều kiện có thể đứng sau một môn học trước khác.
    final rules = await prerequisiteRules(
      session,
      courseIds: {
        for (final c in targets) c.id!,
        for (final item in await CurriculumItem.db.find(
          session,
          where: (t) => t.curriculumVersionId.equals(versionId),
        ))
          item.courseId,
      },
      curriculumVersionId: versionId,
    );
    final required = await _coursesById(session, {
      for (final list in rules.values)
        for (final rule in list) rule.courseId,
    });
    String relation(List<Course> target) {
      final name = target.first.name;
      final chain = _prerequisiteChain(
        {for (final c in target) c.id!},
        rules,
        (id) => foldText(required[id]?.name ?? '') == foldText(condition),
      );
      if (chain == null) {
        return 'Được, nếu đủ các điều kiện khác: trong CTĐT của bạn, '
            '$condition không phải môn học trước của $name.';
      }
      if (chain.length > 1) {
        final path = [
          for (final rule in chain) required[rule.courseId]!.name,
        ].reversed.join(' → ');
        return 'Không. Bạn phải lần lượt đạt: $path, rồi mới đăng ký được '
            '$name.';
      }
      return chain.single.parallel
          ? 'Được, nếu học song song: $condition là môn học trước của $name, '
                'chưa đạt thì phải đăng ký cả hai môn trong cùng học kỳ.'
          : 'Không. $condition là môn học trước của $name, chưa đạt thì chưa '
                'đăng ký được.';
    }

    return [
      for (final target in groups) relation(target),
      ?await _prerequisitesAnswer(session, student, targets),
    ].join('\n\n');
  }

  /// Chuỗi môn học trước ngắn nhất từ [targets] tới môn thỏa [isCondition],
  /// môn gần [targets] nhất đứng đầu; null nếu không liên quan.
  static List<PrerequisiteRule>? _prerequisiteChain(
    Set<int> targets,
    Map<int, List<PrerequisiteRule>> rules,
    bool Function(int courseId) isCondition,
  ) {
    var paths = [
      for (final id in targets)
        for (final rule in rules[id] ?? const <PrerequisiteRule>[]) [rule],
    ];
    final seen = {...targets};
    while (paths.isNotEmpty) {
      for (final path in paths) {
        if (isCondition(path.last.courseId)) return path;
      }
      paths = [
        for (final path in paths)
          if (seen.add(path.last.courseId))
            for (final rule
                in rules[path.last.courseId] ?? const <PrerequisiteRule>[])
              [...path, rule],
      ];
    }
    return null;
  }

  /// Môn trùng tên có nhiều mã: giữ mã trong CTĐT của sinh viên nếu có.
  static Future<List<Course>> _preferCurriculum(
    Session session,
    int? versionId,
    List<Course> named,
  ) async {
    if (versionId == null || named.isEmpty) return named;
    final own = {
      for (final item in await CurriculumItem.db.find(
        session,
        where: (t) =>
            t.curriculumVersionId.equals(versionId) &
            t.courseId.inSet({for (final c in named) c.id!}),
      ))
        item.courseId,
    };
    return [
      for (final group in _byName(named))
        ...group.any((c) => own.contains(c.id))
            ? group.where((c) => own.contains(c.id))
            : group,
    ];
  }

  static Future<String?> _prerequisitesAnswer(
    Session session,
    Student student,
    List<Course> named,
  ) async {
    final versionId = student.curriculumVersionId;
    if (versionId == null) return null;
    final items = await CurriculumItem.db.find(
      session,
      where: (t) =>
          t.curriculumVersionId.equals(versionId) &
          t.courseId.inSet({for (final c in named) c.id!}),
    );
    final inCurriculum = {for (final item in items) item.courseId};
    // Môn trùng tên có nhiều mã: ưu tiên mã trong CTĐT của sinh viên.
    final targets = inCurriculum.isEmpty
        ? named
        : named.where((c) => inCurriculum.contains(c.id)).toList();
    final rules = await prerequisiteRules(
      session,
      courseIds: {for (final c in targets) c.id!},
      curriculumVersionId: versionId,
    );
    final required = await _coursesById(session, {
      for (final list in rules.values)
        for (final rule in list) rule.courseId,
    });
    final passed = await _passedCourseIds(session, student);
    final thesis = await GraduationThesisRules.load(
      session,
      versionIds: {versionId},
      courseIds: {for (final c in targets) c.id!},
    );
    return [
      for (final course in targets)
        () {
          if (thesis.appliesTo(course.id!)) {
            return _thesisAnswer(course, thesis, versionId, passed);
          }
          final own = rules[course.id] ?? const <PrerequisiteRule>[];
          final title = '${course.name} (${course.code})';
          if (own.isEmpty) {
            return inCurriculum.contains(course.id)
                ? 'Trong CTĐT của bạn, $title không yêu cầu môn học trước.'
                : '$title không thuộc CTĐT của bạn và không có môn học trước '
                      'nào được khai báo.';
          }
          return [
            'Môn học trước của $title:',
            for (final rule in own)
              if (required[rule.courseId] case final c?)
                '- ${c.name} (${c.code}): '
                    '${passed.contains(rule.courseId)
                        ? 'bạn đã đạt'
                        : rule.parallel
                        ? 'bạn chưa đạt, được đăng ký song song trong cùng học kỳ'
                        : 'bạn chưa đạt'}',
          ].join('\n');
        }(),
    ].join('\n\n');
  }

  static String _thesisAnswer(
    Course course,
    GraduationThesisRules thesis,
    int versionId,
    Set<int> passed,
  ) {
    const minimum = GraduationThesisRules.minCredits;
    return [
      'Điều kiện đăng ký ${course.name} (${course.code}):',
      '- Hoàn thành tiểu luận chuyên ngành: '
          '${thesis.projectDone(passed) ? 'bạn đã đạt' : 'bạn chưa đạt'}',
      '- Đạt ít nhất $minimum tín chỉ: '
          'bạn đã đạt ${thesis.earnedCredits(versionId, passed)} tín chỉ',
      thesis.problem(course.id!, versionId, passed) == null
          ? 'Bạn đã đủ điều kiện đăng ký khóa luận tốt nghiệp.'
          : 'Bạn chưa đủ điều kiện đăng ký khóa luận tốt nghiệp.',
    ].join('\n');
  }

  static Future<String?> _openSectionsAnswer(
    Session session,
    Student student,
    List<Course> named,
  ) async {
    final context = await StudentRegistrationService.getRegistrationContext(
      session,
      student.id!,
    );
    if (context.term == null) return null;
    final sections = await _sectionsOf(session, student, context, named);
    final period =
        'đợt ${context.roundNumber} ${context.term!.termName} '
        '${context.term!.academicYear}';
    return [
      for (final group in _byName(named))
        () {
          final own = sections
              .where((s) => group.any((c) => c.id == s.courseId))
              .toList();
          if (own.isEmpty) {
            return '${_title(group)} chưa có lớp nào mở trong $period.';
          }
          return [
            '${group.first.name} có ${own.length} lớp đang mở trong $period:',
            for (final s in own) _sectionLine(s),
          ].join('\n');
        }(),
    ].join('\n\n');
  }

  static Future<String?> _eligibilityAnswer(
    Session session,
    Student student,
    List<Course> named,
  ) async {
    final context = await StudentRegistrationService.getRegistrationContext(
      session,
      student.id!,
    );
    if (context.status == 'CLOSED') {
      return 'Hiện không có đợt đăng ký học phần nào đang mở nên bạn chưa '
          'đăng ký được môn này.';
    }
    if (context.status != 'OPEN') return null;
    named = await _preferCurriculum(
      session,
      student.curriculumVersionId,
      named,
    );
    final sections = await _sectionsOf(session, student, context, named);
    final passed = await _passedCourseIds(session, student);
    final thesis = await GraduationThesisRules.load(
      session,
      versionIds: {?student.curriculumVersionId},
      courseIds: {for (final c in named) c.id!},
    );
    final answers = <String>[];
    for (final group in _byName(named)) {
      final title = _title(group);
      final own = sections.where((s) => group.any((c) => c.id == s.courseId));
      if (own.isEmpty) {
        final thesisProblem = group
            .map(
              (c) => thesis.problem(c.id!, student.curriculumVersionId, passed),
            )
            .nonNulls
            .firstOrNull;
        answers.add(
          group.any((c) => passed.contains(c.id))
              ? 'Bạn đã học đạt $title. Môn này cũng chưa có lớp nào mở trong '
                    'đợt đăng ký hiện tại.'
              : '$title chưa có lớp nào mở trong đợt đăng ký hiện tại nên bạn '
                    'chưa đăng ký được.${thesisProblem == null ? '' : ' $thesisProblem'}',
        );
        continue;
      }
      final eligible = <CourseSectionDto>[];
      // Lý do -> các lớp gặp lý do đó.
      final reasons = <String, List<String>>{};
      for (final section in own) {
        final result =
            await StudentRegistrationService.checkRegistrationEligibility(
              session,
              student.id!,
              section.id,
            );
        if (result.eligible) {
          eligible.add(section);
          continue;
        }
        for (final check in result.checks) {
          if (check.status != 'FAILED') continue;
          reasons
              .putIfAbsent(
                _reason(check),
                () => [],
              )
              .add(section.sectionCode);
        }
      }
      answers.add(
        [
          eligible.isEmpty
              ? 'Bạn chưa đăng ký được $title vì:'
              : 'Bạn đủ điều kiện đăng ký $title ở lớp:',
          if (eligible.isEmpty)
            for (final entry in reasons.entries)
              entry.value.length == own.length
                  ? '- ${entry.key}'
                  : '- ${entry.key} (lớp ${entry.value.join(', ')})'
          else
            for (final s in eligible) _sectionLine(s),
        ].join('\n'),
      );
    }
    return answers.join('\n\n');
  }

  static String _reason(RegistrationConditionDto check) {
    switch (check.errorCode) {
      case 'PREREQUISITE_NOT_MET':
        return check.message.replaceFirst('Chưa đạt', 'Bạn chưa đạt');
      case 'COURSE_ALREADY_PASSED':
        return 'Bạn đã học đạt môn này. Nếu muốn nâng điểm, hãy chọn đăng ký '
            'học cải thiện.';
      default:
        return check.message.replaceFirst('Sinh viên', 'Bạn');
    }
  }

  static Future<List<CourseSectionDto>> _sectionsOf(
    Session session,
    Student student,
    RegistrationContextDto context,
    List<Course> courses,
  ) async => StudentRegistrationService.sectionsForStudent(
    session,
    student,
    context.term!,
    await CourseSection.db.find(
      session,
      where: (t) =>
          t.termId.equals(context.term!.id!) &
          t.status.equals('OPEN') &
          t.teachingPhase.inSet(context.editablePhases!.toSet()) &
          t.courseId.inSet({for (final c in courses) c.id!}),
      orderBy: (t) => t.sectionCode,
    ),
  );

  static Future<Set<int>> _passedCourseIds(
    Session session,
    Student student,
  ) async {
    final (:enrollments, :sections) = await loadStudentEnrollments(
      session,
      student.id!,
    );
    return passedCourseIds(enrollments, sections);
  }

  static Future<Map<int, Course>> _coursesById(
    Session session,
    Set<int> ids,
  ) async => {
    if (ids.isNotEmpty)
      for (final c in await Course.db.find(
        session,
        where: (t) => t.id.inSet(ids),
        orderBy: (t) => t.code,
      ))
        c.id!: c,
  };

  /// Gộp các mã môn trùng tên vào một nhóm.
  static Iterable<List<Course>> _byName(List<Course> courses) {
    final groups = <String, List<Course>>{};
    for (final c in courses) {
      groups.putIfAbsent(foldText(c.name), () => []).add(c);
    }
    return groups.values;
  }

  static String _title(List<Course> group) =>
      '${group.first.name} (${group.map((c) => c.code).join(', ')})';

  static String _termLabel(CourseSectionDto s) =>
      '${s.termName} ${s.academicYear}';

  static String _sectionLine(CourseSectionDto s) =>
      '- ${s.sectionCode}: ${_schedule(s)}, '
      'GV ${s.lecturerName ?? s.lecturerCode}, '
      '${s.availableSeats == 0 ? 'hết chỗ' : 'còn ${s.availableSeats} chỗ'}';

  static String _schedule(CourseSectionDto s) => s.timetable.isEmpty
      ? 'chưa có lịch học'
      : s.timetable
            .map(
              (t) =>
                  '${weekdayLabel(t.dayOfWeek)} tiết '
                  '${t.startPeriod}–${t.endPeriod}, '
                  '${slotPlaceLabel(s.deliveryMode, t.room)}',
            )
            .join('; ');
}
