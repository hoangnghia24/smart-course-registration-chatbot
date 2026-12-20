import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'enrollment_rules.dart';
import 'section_open_rules.dart';

/// So lop neu ten trong thong bao; con lai chi bao so luong.
const _listedSections = 10;

/// Tao lop va phan lop dua tren ket qua hoc tap, nen giang vien phai cong bo
/// xong diem hoc ky gan nhat co sinh vien hoc truoc [term]: moi lop khong bi
/// huy deu co ket qua chinh thuc cho tat ca sinh vien cua lop.
///
/// Tra ve ly do con thieu (kem ma lop), hoac null khi da chot het diem. Hoc
/// ky dau tien va lop khong co sinh vien khong bi chan.
Future<SectionProblem?> previousTermGradesProblem(
  Session session,
  AcademicTerm term, {
  Transaction? transaction,
}) async {
  // Ky gan nhat co sinh vien hoc: ky trong o giua khong lam mat dieu kien.
  final latest = await session.db.unsafeQuery(
    '''
    SELECT t.id
    FROM app_academic_term t
    WHERE t."startAt" < @startAt AND EXISTS (
      SELECT 1 FROM app_course_section s
      JOIN app_enrollment e ON e."sectionId" = s.id
      WHERE s."termId" = t.id AND s.status <> 'CANCELLED'
        AND e.status = ANY(@statuses))
    ORDER BY t."startAt" DESC
    LIMIT 1
  ''',
    parameters: QueryParameters.named({
      'startAt': term.startAt,
      'statuses': kSectionMemberStatuses.toList(),
    }),
    transaction: transaction,
  );
  if (latest.isEmpty) return null;
  final previous = await AcademicTerm.db.findById(
    session,
    latest.first[0] as int,
    transaction: transaction,
  );
  if (previous == null) return null;
  final rows = await session.db.unsafeQuery(
    '''
    SELECT DISTINCT s."sectionCode"
    FROM app_course_section s
    JOIN app_enrollment e ON e."sectionId" = s.id
    WHERE s."termId" = @termId AND s.status <> 'CANCELLED'
      AND e.status = ANY(@statuses)
      AND NOT (e."gradeStatus" = 'PUBLISHED' AND e."publishedAt" IS NOT NULL
        AND e."resultStatus" IN ('PASSED', 'FAILED'))
    ORDER BY s."sectionCode"
  ''',
    parameters: QueryParameters.named({
      'termId': previous.id!,
      'statuses': kSectionMemberStatuses.toList(),
    }),
    transaction: transaction,
  );
  if (rows.isEmpty) return null;
  final codes = [for (final row in rows) row[0] as String];
  final more = codes.length - _listedSections;
  return (
    code: 'PREVIOUS_GRADES_NOT_FINAL',
    message:
        '${previous.termName} ${previous.academicYear} còn '
        '${codes.length} lớp chưa chốt điểm: '
        '${codes.take(_listedSections).join(', ')}'
        '${more > 0 ? ' và $more lớp khác' : ''}. '
        'Giảng viên cần công bố hết điểm trước khi tạo lớp và phân lớp.',
  );
}

/// Nem loi neu hoc ky truoc [term] chua chot het diem.
Future<void> requirePreviousTermGrades(
  Session session,
  AcademicTerm term, {
  Transaction? transaction,
}) async => throwIfProblem(
  await previousTermGradesProblem(session, term, transaction: transaction),
);
