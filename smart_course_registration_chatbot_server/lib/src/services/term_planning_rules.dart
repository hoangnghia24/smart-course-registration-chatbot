import '../generated/protocol.dart';
import 'teaching_schedule_rules.dart';

/// Quy tac thuan (khong truy van DB) cho viec mo lop theo hoc ky.

/// Lop hoc truc tiep, bat buoc co phong.
const kDeliveryOnsite = 'ONSITE';

/// Lop hoc truc tuyen, khong can phong.
const kDeliveryOnline = 'ONLINE';

/// Mon thuc hanh ma CTDT ghi thieu tin chi thuc hanh.
const kLabCourseCodes = {'PHYS111202', 'PRBE214262'};

/// Mon chi hoc truc tiep du CTDT khong ghi tin chi thuc hanh: the chat,
/// quoc phong va thi nghiem. Migration va seed danh dau
/// `Course.onlineAllowed = false` cho cac mon nay.
const kOnsiteOnlyCourseCodes = {
  'PHED110130', 'PHED110513', 'PHED110613', 'PHED130715', //
  'BADM112330', 'BASK112330', 'CHES112330', 'CHIN112330', //
  'FOOT112330', 'KARA112330', 'PICK112330', 'TENN112330', //
  'VOLL112330', //
  'GDQP008031', 'GDQP110131', 'GDQP110231', 'GDQP110331', //
  'GDQP110431', //
  ...kLabCourseCodes,
};

/// So tiet mot buoi: ca 5 tiet cho mon co thuc hanh, con lai 3 tiet.
int suggestedSessionPeriods({
  required bool hasPractice,
  required String courseCode,
}) => hasPractice || kLabCourseCodes.contains(courseCode) ? 5 : 3;

/// Ma phong chuan hoa: in hoa, bo moi khoang trang.
String normalizeRoom(String room) =>
    room.replaceAll(RegExp(r'\s+'), '').toUpperCase();

/// So tuan hoc cua mot dot, toi thieu 1.
int teachingWeeks(TeachingPhaseRange range) {
  final weeks = (range.end.difference(range.start).inHours / (24 * 7)).round();
  return weeks < 1 ? 1 : weeks;
}

/// So buoi moi tuan de day het [totalPeriods] tiet trong [weeks] tuan.
int sessionsPerWeek({
  required int totalPeriods,
  required int weeks,
  required int sessionPeriods,
}) {
  final perSession = weeks * sessionPeriods;
  final sessions = (totalPeriods + perSession - 1) ~/ perSession;
  return sessions < 1 ? 1 : sessions;
}

/// Tong so tiet moi tuan cua mot lich.
int weeklyPeriodsOf(Iterable<WeeklySlot> slots) =>
    slots.fold(0, (sum, s) => sum + s.end - s.start + 1);

/// Dot de xuat khi cac khoa ghi dot khac nhau. [studentsByPhase] chi gom khoa
/// that su hoc mon trong ky; khoa null = CTDT khong ghi dot.
({int? phase, bool conflict}) resolvePhase(Map<int?, int> studentsByPhase) {
  final one = studentsByPhase[1] ?? 0;
  final two = studentsByPhase[2] ?? 0;
  if (one == 0 && two == 0) return (phase: null, conflict: false);
  return (phase: two > one ? 2 : 1, conflict: one > 0 && two > 0);
}

/// [count] ma `<prefix>-NN` chua co trong [used], bat dau sau so thu tu lon
/// nhat dang co cua cung tien to. Ma tra ve duoc them vao [used].
List<String> nextSectionCodes(
  Set<String> used, {
  required String prefix,
  required int count,
}) {
  final pattern = RegExp('^${RegExp.escape(prefix)}-(\\d+)\$');
  var next = 1;
  for (final code in used) {
    final match = pattern.firstMatch(code);
    if (match == null) continue;
    final number = int.parse(match.group(1)!);
    if (number >= next) next = number + 1;
  }
  final codes = <String>[];
  while (codes.length < count) {
    final code = '$prefix-${next.toString().padLeft(2, '0')}';
    next++;
    if (used.add(code)) codes.add(code);
  }
  return codes;
}

/// Nhan dia diem cua mot buoi hoc de hien thi (chatbot, thong bao):
/// lop ONLINE -> "Trực tuyến" thay cho phong; lop ONSITE chua xep phong ->
/// "chưa xếp phòng".
String slotPlaceLabel(String deliveryMode, String room) {
  if (deliveryMode.trim().toUpperCase() == kDeliveryOnline) {
    return 'Trực tuyến';
  }
  final value = room.trim();
  return value.isEmpty ? 'chưa xếp phòng' : 'phòng $value';
}

/// Hinh thuc hoc hop le; nem `INVALID_DELIVERY_MODE` neu khac ONSITE/ONLINE.
String requireDeliveryMode(String value) {
  final mode = value.trim().toUpperCase();
  if (mode != kDeliveryOnsite && mode != kDeliveryOnline) {
    throw AppException(
      code: 'INVALID_DELIVERY_MODE',
      message: 'Hình thức học chỉ nhận trực tiếp hoặc trực tuyến.',
    );
  }
  return mode;
}
