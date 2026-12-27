import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'course_facts_service.dart';
import 'schedule_book.dart';
import 'teaching_schedule_rules.dart';
import 'term_planning_rules.dart';

typedef SectionProblem = ({String code, String message});

/// Phong dang hoat dong cua truong, sap theo ma. Du lieu phong nap san bang
/// seed; du an khong co chuc nang them/sua phong.
Future<List<Room>> loadActiveRooms(
  Session session, {
  Transaction? transaction,
}) => Room.db.find(
  session,
  where: (t) => t.isActive.equals(true),
  orderBy: (t) => t.code,
  transaction: transaction,
);

/// Dieu kien mo lop, dung chung cho mo mot lop, mo hang loat, luu lop voi
/// trang thai OPEN, de khong con duong nao lach duoc.
///
/// So trung phong/giang vien chi xet lop khong con la DRAFT: hai lop nhap
/// trung nhau thi lop mo truoc duoc mo, lop sau bi tu choi.
class SectionOpenRules {
  SectionOpenRules({
    required this.book,
    required List<Room> rooms,
    required this.facts,
  }) : rooms = {for (final r in rooms) normalizeRoom(r.code): r};

  final ScheduleBook book;

  /// Phong dang hoat dong theo ma da chuan hoa.
  final Map<String, Room> rooms;
  final Map<int, CourseFacts> facts;

  static Future<SectionOpenRules> load(
    Session session,
    AcademicTerm term,
    Set<int> courseIds, {
    Transaction? transaction,
  }) async => SectionOpenRules(
    book: await ScheduleBook.load(session, term, transaction: transaction),
    rooms: await loadActiveRooms(session, transaction: transaction),
    facts: await CourseFactsService.load(
      session,
      courseIds,
      transaction: transaction,
    ),
  );

  /// Ly do lop [section] voi lich [slots] chua mo duoc; null = mo duoc.
  SectionProblem? openProblem(CourseSection section, List<RoomSlot> slots) {
    if (slots.isEmpty) return missingSchedule;
    if (slots.any((s) => !isValidWeeklySlot(s.slot))) return invalidTimetable;
    final range = ScheduleBook.phaseRange(book.term, section.teachingPhase);
    if (range == null) {
      return (
        code: 'TERM_PHASE_NOT_CONFIGURED',
        message: 'Học kỳ chưa cấu hình đợt học.',
      );
    }
    final place = section.deliveryMode == kDeliveryOnline
        ? onlineProblem(section.courseId)
        : roomProblem(section, slots);
    if (place != null) return place;
    final busy = book.lecturerConflict(
      lecturerId: section.lecturerId,
      range: range,
      slots: [for (final s in slots) s.slot],
      exceptSectionId: section.id,
      ignoreDrafts: true,
    );
    return busy == null ? null : lecturerConflict(busy.sectionCode);
  }

  /// Ly do khong duoc phan lop tu dong vao lop. Dang ky co hieu luc ngay nen
  /// chi nhan lop chinh thuc; lop DRAFT phai duoc Admin mo truoc.
  SectionProblem? assignProblem(CourseSection section, List<RoomSlot> slots) {
    if (section.status == 'DRAFT') return notOpened;
    if (slots.isEmpty) return missingSchedule;
    return roomProblem(section, slots);
  }

  /// Dieu kien phong (R19); lop truc tuyen luon dat.
  SectionProblem? roomProblem(CourseSection section, List<RoomSlot> slots) {
    if (section.deliveryMode == kDeliveryOnline) return null;
    for (final s in slots) {
      final problem = roomFitProblem(s.room, section.capacity);
      if (problem != null) return problem;
    }
    final conflict = book.roomConflict(
      teachingPhase: section.teachingPhase,
      slots: slots,
      exceptSectionId: section.id,
      ignoreDrafts: true,
    );
    return conflict == null
        ? null
        : roomConflict(conflict.room, conflict.section.sectionCode);
  }

  /// Phong [code] (da chuan hoa) co dang dung va du [capacity] cho khong.
  SectionProblem? roomFitProblem(String code, int capacity) {
    final room = rooms[code];
    if (room == null) {
      return (
        code: 'ROOM_NOT_AVAILABLE',
        message: code.isEmpty
            ? 'Lớp học trực tiếp chưa có phòng.'
            : 'Phòng $code không có trong danh sách phòng đang sử dụng.',
      );
    }
    if (room.capacity < capacity) {
      return (
        code: 'ROOM_CAPACITY_EXCEEDED',
        message:
            'Phòng $code chỉ có ${room.capacity} chỗ, lớp cần $capacity chỗ.',
      );
    }
    return null;
  }

  /// R21: mon chi duoc hoc truc tiep.
  SectionProblem? onlineProblem(int courseId) {
    final fact = facts[courseId];
    return fact == null || fact.canOpenOnline
        ? null
        : onlineNotAllowed(fact.course.code);
  }

  static const SectionProblem missingSchedule = (
    code: 'SECTION_INCOMPLETE',
    message: 'Lớp phải có lịch học trước khi mở.',
  );

  static const SectionProblem invalidTimetable = (
    code: 'INVALID_TIMETABLE',
    message: kInvalidTimetableMessage,
  );

  static const SectionProblem notOpened = (
    code: 'SECTION_NOT_OPENED',
    message: 'Lớp còn là bản nháp, cần mở lớp trước khi phân lớp.',
  );

  static SectionProblem onlineNotAllowed(String courseCode) => (
    code: 'ONLINE_NOT_ALLOWED',
    message: 'Môn $courseCode chỉ được học trực tiếp, không mở lớp trực tuyến.',
  );

  static SectionProblem roomConflict(String room, String sectionCode) => (
    code: 'ROOM_CONFLICT',
    message: 'Phòng $room bị trùng giờ với lớp $sectionCode.',
  );

  static SectionProblem lecturerConflict(String sectionCode) => (
    code: 'LECTURER_TIMETABLE_CONFLICT',
    message: 'Giảng viên bị trùng lịch với lớp $sectionCode.',
  );
}

/// Nem [problem] thanh AppException neu khac null.
void throwIfProblem(SectionProblem? problem) {
  if (problem == null) return;
  throw AppException(code: problem.code, message: problem.message);
}
