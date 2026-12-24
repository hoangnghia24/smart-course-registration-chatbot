/// Gio Viet Nam (UTC+7, khong doi gio mua he). Database va API luon dung UTC;
/// chi doi sang gio Viet Nam khi so sanh theo ngay hoac ghi van ban cho nguoi
/// doc.
const _vietnamOffset = Duration(hours: 7);

/// Ngay theo lich Viet Nam cua [value], bieu dien bang 00:00 UTC de so sanh.
DateTime vietnamDay(DateTime value) {
  final local = value.toUtc().add(_vietnamOffset);
  return DateTime.utc(local.year, local.month, local.day);
}

/// "01/12/2026" theo gio Viet Nam; "?" neu chua co.
String formatVietnamDate(DateTime? value) {
  if (value == null) return '?';
  final day = vietnamDay(value);
  return '${_two(day.day)}/${_two(day.month)}/${day.year}';
}

/// "01/12/2026 07:30" theo gio Viet Nam; "?" neu chua co.
String formatVietnamDateTime(DateTime? value) {
  if (value == null) return '?';
  final local = value.toUtc().add(_vietnamOffset);
  return '${formatVietnamDate(value)} ${_two(local.hour)}:${_two(local.minute)}';
}

String _two(int value) => value.toString().padLeft(2, '0');
