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
