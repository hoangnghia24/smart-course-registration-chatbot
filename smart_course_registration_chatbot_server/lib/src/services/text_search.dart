const _accented = {
  'a': 'àáảãạăằắẳẵặâầấẩẫậ',
  'e': 'èéẻẽẹêềếểễệ',
  'i': 'ìíỉĩị',
  'o': 'òóỏõọôồốổỗộơờớởỡợ',
  'u': 'ùúủũụưừứửữự',
  'y': 'ỳýỷỹỵ',
  'd': 'đ',
};

final _baseLetter = {
  for (final entry in _accented.entries)
    for (final rune in entry.value.runes) rune: entry.key,
};

/// Dấu rời của chữ gõ dạng tổ hợp (NFD).
final _combiningMarks = RegExp('[\u0300-\u036f]');

/// Chữ thường, bỏ dấu tiếng Việt và gộp khoảng trắng để so khớp từ khóa:
/// "Lập trình  Web" và "lap trinh web" cho cùng một kết quả.
String foldText(String value) {
  final buffer = StringBuffer();
  for (final rune in value.toLowerCase().runes) {
    buffer.write(_baseLetter[rune] ?? String.fromCharCode(rune));
  }
  return buffer
      .toString()
      .replaceAll(_combiningMarks, '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// [keyword] (đã qua [foldText]) có trong một trong các [values] không;
/// từ khóa rỗng khớp mọi giá trị.
bool matchesText(String keyword, Iterable<String> values) =>
    keyword.isEmpty || values.any((v) => foldText(v).contains(keyword));

/// [phrase] xuất hiện trong [text] như các từ trọn vẹn ("mon 1" không khớp
/// "mon 10"). Cả hai đã qua [foldText].
bool containsPhrase(String text, String phrase) =>
    phrase.isNotEmpty &&
    RegExp(
      '(?<![a-z0-9])${RegExp.escape(phrase)}(?![a-z0-9])',
    ).hasMatch(text);

/// Các cách gọi một môn (đã qua [foldText]): mã, tên đầy đủ, tên bỏ phần
/// trong ngoặc, ví dụ "Phân tích dữ liệu lớn (Big Data Analysis)", và tên gọi
/// ngắn ([shortCourseName]).
List<String> courseLabels(String code, String name) => [
  foldText(code),
  foldText(name),
  if (name.contains('(')) foldText(name.replaceAll(RegExp(r'\([^)]*\)'), ' ')),
  ?shortCourseName(name),
];

/// Tên gọi ngắn quen dùng (đã qua [foldText]): bỏ "Mác - Lênin" ở cuối, hoặc
/// phần sau chữ "và" khi phần trước đủ dài để không lẫn với cụm từ khác
/// ("Cấu trúc dữ liệu và giải thuật" -> "cau truc du lieu"). Null nếu không có.
String? shortCourseName(String name) {
  final full = foldText(name);
  final philosophy = RegExp(r'^(.+?) mac\s*[-–]?\s*lenin$').firstMatch(full);
  if (philosophy != null) return philosophy[1];
  final head = full.split(' va ').first;
  return head != full && head.split(' ').length >= 3 ? head : null;
}

/// Thứ trong tuần: 1 = Thứ 2 ... 7 = Chủ nhật.
String weekdayLabel(int day) => day == 7 ? 'Chủ nhật' : 'Thứ ${day + 1}';
