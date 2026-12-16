import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Nem loi nghiep vu tra ve client (dung chung cho endpoint va service).
Never failWith(String code, String message) =>
    throw AppException(code: code, message: message);

/// Kiem tra tham so phan trang (trang bat dau tu 1).
void requireValidPage(
  int page,
  int pageSize, {
  int maxPageSize = 100,
  int? maxPage,
}) {
  if (page < 1 ||
      (maxPage != null && page > maxPage) ||
      pageSize < 1 ||
      pageSize > maxPageSize) {
    failWith('INVALID_PAGINATION', 'Tham số phân trang không hợp lệ.');
  }
}

/// Hoc ky theo id; loi TERM_NOT_FOUND neu khong ton tai.
Future<AcademicTerm> requireTerm(
  Session session,
  int termId, {
  Transaction? transaction,
}) async {
  final term = await AcademicTerm.db.findById(
    session,
    termId,
    transaction: transaction,
  );
  if (term == null) failWith('TERM_NOT_FOUND', 'Không tìm thấy học kỳ.');
  return term;
}

/// Lop hoc phan theo id; loi SECTION_NOT_FOUND neu khong ton tai.
Future<CourseSection> requireSection(
  Session session,
  int sectionId, {
  Transaction? transaction,
}) async {
  final section = await CourseSection.db.findById(
    session,
    sectionId,
    transaction: transaction,
  );
  if (section == null) {
    failWith('SECTION_NOT_FOUND', 'Không tìm thấy lớp học phần.');
  }
  return section;
}
