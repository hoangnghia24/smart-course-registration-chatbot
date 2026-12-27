import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:file_saver/file_saver.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../domain/admin_academic_term.dart';

typedef UnassignedExcelSaver =
    Future<void> Function({required String fileName, required Uint8List bytes});

/// Tạo file XLSX thật (OOXML) cho danh sách sinh viên chưa phân lớp.
abstract final class TermUnassignedExcelExporter {
  static const String sheetName = 'ChuaPhanLop';

  static const List<String> headers = [
    'STT',
    'MSSV',
    'Họ và tên',
    'Mã môn học',
    'Mã lý do',
    'Lý do chưa phân lớp',
  ];

  /// Tạo tên file hợp lệ có chứa thông tin học kỳ và phạm vi xuất (toàn bộ / đang lọc).
  static String buildFileName({
    required AdminAcademicTerm term,
    String? reasonCodeFilter,
  }) {
    final termPart = _slug('${term.termName}_${term.academicYear}');
    final scopePart =
        (reasonCodeFilter == null || reasonCodeFilter.trim().isEmpty)
        ? 'tat_ca'
        : 'loc_${_slug(reasonCodeFilter)}';
    return 'Chua_phan_lop_${termPart}_$scopePart';
  }

  /// Sinh dữ liệu binary `.xlsx` hợp lệ cho [items].
  /// Ném [StateError] nếu [items] rỗng.
  static Uint8List buildWorkbookBytes(
    List<TermAutoAssignmentUnassigned> items,
  ) {
    if (items.isEmpty) {
      throw StateError('Không có dữ liệu sinh viên chưa phân lớp để xuất.');
    }
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != sheetName) {
      excel.rename(defaultSheet, sheetName);
    }
    final sheet = excel[sheetName];
    sheet.appendRow([for (final h in headers) TextCellValue(h)]);

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final fullName = (item.studentName?.trim().isNotEmpty ?? false)
          ? item.studentName!.trim()
          : '';
      sheet.appendRow([
        IntCellValue(i + 1),
        TextCellValue(item.studentCode),
        TextCellValue(fullName),
        TextCellValue(item.courseCode),
        TextCellValue(item.reasonCode),
        TextCellValue(item.reason),
      ]);
    }

    final encoded = excel.save();
    if (encoded == null || encoded.isEmpty) {
      throw StateError('Không thể tạo nội dung file Excel.');
    }
    return Uint8List.fromList(encoded);
  }

  /// Xuất file `.xlsx` bằng [FileSaver] (hoặc [customSaver] khi kiểm thử).
  static Future<String> export({
    required AdminAcademicTerm term,
    required List<TermAutoAssignmentUnassigned> items,
    String? reasonCodeFilter,
    UnassignedExcelSaver? customSaver,
  }) async {
    final bytes = buildWorkbookBytes(items);
    final fileName = buildFileName(
      term: term,
      reasonCodeFilter: reasonCodeFilter,
    );
    if (customSaver != null) {
      await customSaver(fileName: fileName, bytes: bytes);
    } else {
      await FileSaver.instance.saveAs(
        name: fileName,
        bytes: bytes,
        fileExtension: 'xlsx',
        mimeType: MimeType.microsoftExcel,
      );
    }
    return '$fileName.xlsx';
  }

  static String _slug(String input) {
    const replacements = <String, String>{
      'à': 'a',
      'á': 'a',
      'ạ': 'a',
      'ả': 'a',
      'ã': 'a',
      'â': 'a',
      'ầ': 'a',
      'ấ': 'a',
      'ậ': 'a',
      'ẩ': 'a',
      'ẫ': 'a',
      'ă': 'a',
      'ằ': 'a',
      'ắ': 'a',
      'ặ': 'a',
      'ẳ': 'a',
      'ẵ': 'a',
      'è': 'e',
      'é': 'e',
      'ẹ': 'e',
      'ẻ': 'e',
      'ẽ': 'e',
      'ê': 'e',
      'ề': 'e',
      'ế': 'e',
      'ệ': 'e',
      'ể': 'e',
      'ễ': 'e',
      'ì': 'i',
      'í': 'i',
      'ị': 'i',
      'ỉ': 'i',
      'ĩ': 'i',
      'ò': 'o',
      'ó': 'o',
      'ọ': 'o',
      'ỏ': 'o',
      'õ': 'o',
      'ô': 'o',
      'ồ': 'o',
      'ố': 'o',
      'ộ': 'o',
      'ổ': 'o',
      'ỗ': 'o',
      'ơ': 'o',
      'ờ': 'o',
      'ớ': 'o',
      'ợ': 'o',
      'ở': 'o',
      'ỡ': 'o',
      'ù': 'u',
      'ú': 'u',
      'ụ': 'u',
      'ủ': 'u',
      'ũ': 'u',
      'ư': 'u',
      'ừ': 'u',
      'ứ': 'u',
      'ự': 'u',
      'ử': 'u',
      'ữ': 'u',
      'ỳ': 'y',
      'ý': 'y',
      'ỵ': 'y',
      'ỷ': 'y',
      'ỹ': 'y',
      'đ': 'd',
    };
    final lower = input.toLowerCase();
    final buf = StringBuffer();
    for (var i = 0; i < lower.length; i++) {
      final ch = lower[i];
      buf.write(replacements[ch] ?? ch);
    }
    return buf
        .toString()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }
}
