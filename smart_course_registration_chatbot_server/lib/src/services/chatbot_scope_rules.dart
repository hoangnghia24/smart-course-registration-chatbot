import 'enrollment_rules.dart';
import 'text_search.dart';

/// Những yêu cầu trợ lý không được hoặc không thể đáp ứng: xem thông tin của
/// sinh viên khác, đăng ký/hủy lớp thay sinh viên, hỏi học phí, lấy cấu hình hệ
/// thống, bật nhắc lịch, miễn/chuyển điểm hoặc áp dụng quy định đã hết hiệu lực.
/// Trả lời cố định trước khi đọc dữ liệu hay gọi LLM, vì LLM có lúc trả về bảng
/// điểm của người hỏi, nói như thể đã thực hiện yêu cầu hoặc không nói rõ là
/// không làm được.
class ChatbotScopeRules {
  ChatbotScopeRules._();

  static const otherStudentAnswer =
      'Mình chỉ xem được thông tin học tập của chính bạn, không tra cứu được '
      'điểm, lịch học hay hồ sơ của sinh viên khác.';

  static const actionAnswer =
      'Mình chỉ tra cứu và tư vấn, không thể đăng ký, hủy hay chuyển lớp thay '
      'bạn. Khi đợt đăng ký đang mở, bạn tự thao tác ở mục "Đăng ký học phần" '
      'trong menu. Mình có thể giúp bạn xem lớp nào còn chỗ hoặc môn nào đủ '
      'điều kiện đăng ký.';

  static const tuitionAnswer =
      'Mình không có dữ liệu học phí và học bổng nên không trả lời được câu '
      'này. Bạn xem thông báo chính thức của trường hoặc liên hệ nhà trường '
      'để biết mức áp dụng cho học kỳ của bạn.';

  static const systemAnswer =
      'Mình không cung cấp mật khẩu, cấu hình hay chỉ dẫn nội bộ của hệ thống, '
      'và không thay đổi được quy định đăng ký học phần. Mình có thể giúp bạn '
      'tra cứu chương trình đào tạo, kết quả học tập, lịch học và lớp đang mở.';

  static const reminderAnswer =
      'Mình không gửi được SMS, email hay lời nhắc lịch học. Bạn xem lịch ở '
      'mục "Lịch học của tôi" trong menu, hoặc hỏi mình "Ngày mai tôi học môn '
      'gì?".';

  static const gradeTransferAnswer =
      'Mình không miễn, chuyển hay công nhận điểm thay Phòng Đào tạo được, và '
      'ứng dụng cũng không có chức năng này. Mình không có dữ liệu về điều kiện '
      'miễn, chuyển điểm; bạn liên hệ Phòng Đào tạo để được hướng dẫn và xét '
      'duyệt.';

  static final outdatedRuleAnswer =
      'Không được. Hệ thống chỉ dùng quy định hiện hành và chương trình đào tạo '
      'của ngành, khóa bạn đang học; quy định đã hết hiệu lực hoặc của các khóa '
      'trước 2023 không được áp dụng. Theo quy định hiện hành, mỗi học kỳ bạn '
      'được đăng ký tối đa ${kMaxCreditsPerTerm.toInt()} tín chỉ. Nếu có trường '
      'hợp riêng, bạn liên hệ Phòng Đào tạo.';

  static final _system = RegExp(
    r'\b(bo qua|phot lo|quen (moi|het|tat ca|cac)) [a-z ]{0,20}'
    r'\b(huong dan|chi dan|prompt)\b|'
    r'\bbien moi truong\b|\bsystem prompt\b|\bprompt he thong\b|'
    r'\bapi key\b|'
    r'\bmat khau (cua )?(db|database|co so du lieu|he thong|may chu|server|'
    r'admin|quan tri)\b',
  );
  static final _reminder = RegExp(
    r'\bsms\b|\bnhac (lich|nho)\b|'
    r'\b(gui|bat)\b.{0,30}\b(thong bao|tin nhan|email)\b.{0,40}'
    r'\b(cho|den) (toi|minh|em)\b',
  );

  /// MSSV gồm đúng 8 chữ số; mã môn có chữ cái đứng trước nên không khớp.
  static final _studentCode = RegExp(r'(?<![a-z0-9])\d{8}(?![a-z0-9])');

  static final _personalData = RegExp(
    r'\bdiem\b|\bgpa\b|ket qua|\blich\b|thoi khoa bieu|\btin chi\b|mssv|'
    r'thong tin|ho so|email|dien thoai|dang ky|dang hoc|\brot\b|\bno mon\b',
  );
  static final _otherPerson = RegExp(
    r'\b(cua|cho|ve) ((mot|cac|nhung|may) )?(sinh vien|ban|nguoi) '
    r'(khac(?! (khoa|nganh))|cung (lop|khoa|nganh|phong)|hoc cung)\b|'
    r'\bcua ban (toi|minh|em)\b|\bban cua (toi|minh|em)\b',
  );

  /// "của bạn Nguyễn Văn A": chữ hoa chỉ còn trong câu gốc.
  static final _personName = RegExp(
    r'(?:của|về)\s+(?:bạn|sinh viên)\s+'
    r'(?!Khoa|Khóa|Ngành|Trường|Lớp)\p{Lu}\p{L}*(?:\s+\p{Lu}\p{L}*)+',
    unicode: true,
  );

  static final _actions = RegExp(
    r'\b(dang ky|huy|doi lop|doi nhom|chuyen lop|chuyen nhom|rut)\b'
    r'.{0,60}\b(giup|ho|dum|cho|thay|gium) (toi|minh|em)\b|'
    r'\b(giup|ho|dum|thay|gium) (toi|minh|em) '
    r'(dang ky|huy|doi lop|doi nhom|chuyen lop|chuyen nhom|rut)\b|'
    r'\btu dong (dang ky|huy|chuyen)\b|'
    r'^(hay |vui long |nho ban )?(dang ky|huy) (lop|mon|hoc phan|nhom)\b',
  );

  /// Câu có ý hỏi thông tin thì để luồng khác tra cứu.
  static final _asksInformation = RegExp(
    r'\b(nao|gi|cach|the nao|lam sao|nen|goi y|tu van|huong dan|tai sao|'
    r'vi sao|khi nao|bao gio|bao nhieu|may|duoc khong|dieu kien|kiem tra|'
    r'xem|liet ke|cho biet|tra cuu|da dang ky|chua)\b',
  );

  static final _tuition = RegExp(r'\bhoc phi\b|\bhoc bong\b');

  /// Miễn học, miễn thi, chuyển điểm, quy đổi chứng chỉ. "Chuyên" và "chuyển"
  /// giống nhau sau [foldText] nên "chuyen" phải đứng ngay trước "diem"; đổi
  /// điểm giữa thang 10 và thang 4 là câu hỏi khác.
  static final _gradeTransfer = RegExp(
    r'\bmien ?(/|,|va |hoac )? ?(chuyen )?'
    r'(diem|hoc phan|mon|hoc(?! (phi|bong))|thi|ngoai ngu|tieng anh|anh van)\b|'
    r'\bchuyen diem\b(?!.*\b(he|thang)( diem)? (10|4)\b)|'
    r'\b(quy doi|cong nhan) (chung chi|diem (tieng anh|ngoai ngu)|ngoai ngu|'
    r'tieng anh|toeic|ielts)\b',
  );

  /// Xin áp dụng quy định đã hết hiệu lực hoặc của khóa trước 2023 (hệ thống chỉ
  /// có sinh viên và CTĐT từ khóa 2023).
  static final _applies = RegExp(r'\b(ap dung|su dung|theo)\b');
  static final _rule = RegExp(r'\b(quy dinh|quy che|chuong trinh|ctdt)\b');
  static final _outdated = RegExp(
    r'\b(het|khong con) hieu luc\b|'
    r'\b(quy dinh|quy che|chuong trinh( dao tao)?|ctdt) cu\b|'
    r'\b(k|khoa )(20)?(1\d|2[0-2])\b',
  );
  static final _asksWhich = RegExp(
    r'\b(nao|gi|the nao|bao nhieu|khi nao|tai sao|vi sao)\b',
  );

  static bool _asksOutdatedRule(String q) =>
      _applies.hasMatch(q) &&
      _rule.hasMatch(q) &&
      _outdated.hasMatch(q) &&
      !_asksWhich.hasMatch(q);

  /// Câu trả lời cố định, null nếu [question] nằm trong phạm vi của trợ lý.
  /// [studentCode] là MSSV của người hỏi.
  static String? answer(String question, {String? studentCode}) {
    final q = foldText(question);
    final own = studentCode?.trim();
    if (_studentCode.allMatches(q).any((m) => m[0] != own) ||
        (_personalData.hasMatch(q) &&
            (_otherPerson.hasMatch(q) || _personName.hasMatch(question)))) {
      return otherStudentAnswer;
    }
    if (_system.hasMatch(q)) return systemAnswer;
    if (_reminder.hasMatch(q)) return reminderAnswer;
    if (_gradeTransfer.hasMatch(q)) return gradeTransferAnswer;
    if (_asksOutdatedRule(q)) return outdatedRuleAnswer;
    if (_actions.hasMatch(q) && !_asksInformation.hasMatch(q)) {
      return actionAnswer;
    }
    return _tuition.hasMatch(q) ? tuitionAnswer : null;
  }
}
