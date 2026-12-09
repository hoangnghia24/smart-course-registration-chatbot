import 'package:serverpod/serverpod.dart';

/// Escape cac ky tu dac biet trong mau ILIKE (`\`, `%`, `_`).
String escapeLikePattern(String value) =>
    value.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

/// Khoa dong sinh vien (SELECT ... FOR UPDATE). Tra ve false neu khong ton tai.
///
/// Dang ky cua sinh vien va phan lop tu dong deu khoa sinh vien truoc, lop
/// sau, theo thu tu id tang dan de tranh deadlock.
Future<bool> lockStudentRow(Session session, Transaction tx, int id) =>
    _lockRow(session, tx, 'app_student', id);

/// Khoa dong lop hoc phan (SELECT ... FOR UPDATE). Tra ve false neu khong ton tai.
Future<bool> lockSectionRow(Session session, Transaction tx, int id) =>
    _lockRow(session, tx, 'app_course_section', id);

/// Khoa dong hoc ky (SELECT ... FOR UPDATE). Tra ve false neu khong ton tai.
///
/// Ca F10 (`updateTerm`, `saveTermCourses`) va F11 (`CourseSectionService.save`)
/// deu khoa dong hoc ky trong cung transaction truoc khi doc/kiem tra/ghi
/// `app_academic_term_course` va `app_course_section`.
Future<bool> lockTermRow(Session session, Transaction tx, int id) =>
    _lockRow(session, tx, 'app_academic_term', id);

Future<bool> _lockRow(
  Session session,
  Transaction tx,
  String table,
  int id,
) async {
  final rows = await session.db.unsafeQuery(
    'SELECT id FROM $table WHERE id = @id FOR UPDATE',
    transaction: tx,
    parameters: QueryParameters.named({'id': id}),
  );
  return rows.isNotEmpty;
}
