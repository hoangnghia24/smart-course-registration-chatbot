import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'course_facts_service.dart';

/// Ket qua dong bo danh sach mon du kien mo cua mot hoc ky.
class TermCourseChange {
  const TermCourseChange({required this.added, required this.removed});

  /// Ma mon duoc them / bi bo chon, sap xep theo ma.
  final List<String> added;
  final List<String> removed;

  bool get isEmpty => added.isEmpty && removed.isEmpty;

  /// Mo ta ngan cho nhat ky F35.
  String describe(AcademicTerm term) {
    String list(List<String> codes) => codes.isEmpty ? '-' : codes.join(', ');
    return '${term.termName} ${term.academicYear}: '
        'thêm [${list(added)}]; bỏ chọn [${list(removed)}]';
  }
}

/// F10 - Danh sach mon hoc du kien mo theo hoc ky.
///
/// Moi ham ghi deu yeu cau transaction da khoa dong hoc ky (xem
/// `lockTermRow`), dung quy tac khoa chung voi F11.
class TermCourseService {
  TermCourseService._();

  /// Gioi han so mon trong mot lan luu, chan request bat thuong.
  static const maxCourseIds = 1000;

  /// Chuan hoa danh sach ID: bo trung, tu choi ID khong hop le.
  static Set<int> normalizeCourseIds(List<int> courseIds) {
    if (courseIds.length > maxCourseIds) {
      throw AppException(
        code: 'INVALID_COURSE_IDS',
        message: 'Danh sách môn học vượt quá $maxCourseIds phần tử.',
      );
    }
    if (courseIds.any((id) => id <= 0)) {
      throw AppException(
        code: 'INVALID_COURSE_IDS',
        message: 'Danh sách môn học chứa ID không hợp lệ.',
      );
    }
    return courseIds.toSet();
  }

  /// Dua danh sach mon cua [termId] ve dung [courseIds].
  ///
  /// - Mon them moi phai ton tai va dang hoat dong.
  /// - Mon bi bo chon khong duoc co lop hoc phan nao trong hoc ky (ke ca lop
  ///   da huy).
  /// - Mon da luu truoc do giu nguyen du nay da ngung hoat dong.
  /// Loi bat ky lam transaction cua nguoi goi rollback toan bo.
  static Future<TermCourseChange> sync(
    Session session,
    int termId,
    List<int> courseIds, {
    required Transaction transaction,
  }) async {
    final target = normalizeCourseIds(courseIds);
    final existing = (await AcademicTermCourse.db.find(
      session,
      where: (t) => t.termId.equals(termId),
      transaction: transaction,
    )).map((link) => link.courseId).toSet();

    final toAdd = target.difference(existing);
    final toRemove = existing.difference(target);
    if (toAdd.isEmpty && toRemove.isEmpty) {
      return const TermCourseChange(added: [], removed: []);
    }

    // Bien co kieu ro rang: literal trong `inSet` bi suy ra Set<int?>.
    final changedIds = <int>{...toAdd, ...toRemove};
    final courses = {
      for (final course in await Course.db.find(
        session,
        where: (t) => t.id.inSet(changedIds),
        transaction: transaction,
      ))
        course.id!: course,
    };
    String code(int id) => courses[id]?.code ?? '#$id';

    for (final id in _sorted(toAdd)) {
      final course = courses[id];
      if (course == null) {
        throw AppException(
          code: 'COURSE_NOT_FOUND',
          message: 'Không tìm thấy môn học #$id.',
        );
      }
      if (!course.isActive) {
        throw AppException(
          code: 'COURSE_INACTIVE',
          message: 'Môn ${course.code} đã ngừng hoạt động, không thể chọn mới.',
        );
      }
    }

    if (toRemove.isNotEmpty) {
      final blocked = await _courseIdsWithSections(
        session,
        termId,
        toRemove,
        transaction: transaction,
      );
      if (blocked.isNotEmpty) {
        final codes = _sorted(blocked).map(code).join(', ');
        throw AppException(
          code: 'COURSE_HAS_SECTIONS',
          message:
              'Không thể bỏ chọn môn đã có lớp học phần trong học kỳ: $codes.',
        );
      }
      await AcademicTermCourse.db.deleteWhere(
        session,
        where: (t) => t.termId.equals(termId) & t.courseId.inSet(toRemove),
        transaction: transaction,
      );
    }

    if (toAdd.isNotEmpty) {
      await AcademicTermCourse.db.insert(
        session,
        [
          for (final id in _sorted(toAdd))
            AcademicTermCourse(termId: termId, courseId: id),
        ],
        transaction: transaction,
      );
    }

    return TermCourseChange(
      added: (toAdd.map(code).toList()..sort()),
      removed: (toRemove.map(code).toList()..sort()),
    );
  }

  /// Danh sach mon da chon cua hoc ky, sap xep theo ma mon.
  static Future<List<AcademicTermCourseDto>> load(
    Session session,
    int termId, {
    Transaction? transaction,
  }) async {
    final courseIds = (await AcademicTermCourse.db.find(
      session,
      where: (t) => t.termId.equals(termId),
      transaction: transaction,
    )).map((link) => link.courseId).toSet();
    if (courseIds.isEmpty) return [];

    final courses = await Course.db.find(
      session,
      where: (t) => t.id.inSet(courseIds),
      orderByList: (t) => [Order(column: t.code), Order(column: t.id)],
      transaction: transaction,
    );
    final withSections = await _courseIdsWithSections(
      session,
      termId,
      courseIds,
      transaction: transaction,
    );
    final facts = await CourseFactsService.load(
      session,
      courseIds,
      transaction: transaction,
    );
    return [
      for (final course in courses)
        AcademicTermCourseDto(
          courseId: course.id!,
          code: course.code,
          name: course.name,
          credits: course.credits,
          isActive: course.isActive,
          hasSections: withSections.contains(course.id),
          canOpenOnline: facts[course.id]!.canOpenOnline,
        ),
    ];
  }

  /// F11: mon phai duoc chon mo trong hoc ky truoc khi tao/chuyen lop vao.
  static Future<void> requireOffered(
    Session session,
    int termId,
    int courseId, {
    required Transaction transaction,
  }) async {
    final link = await AcademicTermCourse.db.findFirstRow(
      session,
      where: (t) => t.termId.equals(termId) & t.courseId.equals(courseId),
      transaction: transaction,
    );
    if (link == null) {
      throw AppException(
        code: 'COURSE_NOT_OFFERED_IN_TERM',
        message: 'Môn học chưa được chọn mở trong học kỳ này.',
      );
    }
  }

  /// Them cap (hoc ky, mon) cho moi lop hoc phan da co, khong tao trung.
  /// Cung cau lenh voi backfill trong migration; seed goi sau khi tao lop.
  static Future<int> backfillFromSections(Session session) =>
      session.db.unsafeExecute(backfillSql);

  static const backfillSql = '''
INSERT INTO "app_academic_term_course" ("termId", "courseId")
SELECT DISTINCT "termId", "courseId" FROM "app_course_section"
ON CONFLICT ("termId", "courseId") DO NOTHING''';

  static Future<Set<int>> _courseIdsWithSections(
    Session session,
    int termId,
    Set<int> courseIds, {
    Transaction? transaction,
  }) async {
    final sections = await CourseSection.db.find(
      session,
      where: (t) => t.termId.equals(termId) & t.courseId.inSet(courseIds),
      transaction: transaction,
    );
    return sections.map((section) => section.courseId).toSet();
  }

  static List<int> _sorted(Iterable<int> ids) => ids.toList()..sort();
}
