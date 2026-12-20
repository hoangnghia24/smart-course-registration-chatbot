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
/// F10 (luu danh sach mon du kien mo) va F11 (tao/doi lop hoc phan) deu khoa
/// hoc ky trong cung transaction truoc khi doc va ghi `app_academic_term_course`
/// hoac `app_course_section`, nen "bo mon" va "tao lop cho mon do" khong the
/// cung commit. Can khoa nhieu hoc ky thi khoa theo id tang dan.
/// Thu tu chung: sinh vien -> lop hoc phan -> hoc ky.
Future<bool> lockTermRow(Session session, Transaction tx, int id) =>
    _lockRow(session, tx, 'app_academic_term', id);

/// Khoa nhieu dong sinh vien trong mot truy van, theo id tang dan.
Future<void> lockStudentRows(Session session, Transaction tx, Set<int> ids) =>
    _lockRows(session, tx, 'app_student', ids);

/// Khoa nhieu dong lop hoc phan trong mot truy van, theo id tang dan.
Future<void> lockSectionRows(Session session, Transaction tx, Set<int> ids) =>
    _lockRows(session, tx, 'app_course_section', ids);

Future<void> _lockRows(
  Session session,
  Transaction tx,
  String table,
  Set<int> ids,
) async {
  if (ids.isEmpty) return;
  await session.db.unsafeQuery(
    'SELECT id FROM $table WHERE id = ANY(@ids) ORDER BY id FOR UPDATE',
    transaction: tx,
    parameters: QueryParameters.named({'ids': ids.toList()}),
  );
}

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
