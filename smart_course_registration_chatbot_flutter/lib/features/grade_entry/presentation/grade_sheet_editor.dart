import 'package:flutter/widgets.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../data/grade_entry_view_models.dart';

/// Điểm giảng viên đang gõ cho cả lớp, chưa gửi lên máy chủ.
class GradeSheetEditor extends ChangeNotifier {
  List<GradeRowEditor> rows = const [];

  bool get isDirty => rows.any((row) => row.isDirty);
  bool get hasErrors => rows.any((row) => row.error != null);
  int get incompleteCount => rows.where((row) => !row.isComplete).length;

  /// Các dòng đã sửa, để lưu tạm.
  List<GradeDraftInput> get changes => [
    for (final row in rows)
      if (row.isDirty) row.toInput(),
  ];

  /// Thay toàn bộ dòng bằng điểm máy chủ vừa trả về.
  void load(SectionGradeSheetDto sheet) {
    final old = rows;
    rows = [
      for (final row in sheet.rows) GradeRowEditor(row, notifyListeners),
    ];
    notifyListeners();
    // Ô nhập cũ chỉ gỡ sau khi khung hình kế tiếp đã dùng ô mới.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final row in old) {
        row.dispose();
      }
    });
  }

  @override
  void dispose() {
    for (final row in rows) {
      row.dispose();
    }
    super.dispose();
  }
}

/// Ba ô điểm của một sinh viên.
class GradeRowEditor {
  GradeRowEditor(this.row, VoidCallback onChanged)
    : _saved = row.hasDraft
          ? [row.draftProcessScore, row.draftFinalExamScore, row.draftScore]
          : [row.processScore, row.finalExamScore, row.score] {
    fields = [
      for (final score in _saved)
        TextEditingController(text: gradeInputText(score))
          ..addListener(onChanged),
    ];
  }

  static const labels = ['Quá trình', 'Cuối kỳ', 'Tổng kết'];

  final SectionGradeRowDto row;
  final List<double?> _saved;

  /// Quá trình, Cuối kỳ, Tổng kết.
  late final List<TextEditingController> fields;

  bool get isDirty {
    for (var i = 0; i < fields.length; i++) {
      final text = fields[i].text.trim();
      if (text.isEmpty ? _saved[i] != null : parseGrade(text) != _saved[i]) {
        return true;
      }
    }
    return false;
  }

  bool get isComplete => fields.every((f) => parseGrade(f.text) != null);

  /// Lỗi của dòng; null khi hợp lệ. Ô trống là chưa nhập, không phải lỗi.
  String? get error {
    for (var i = 0; i < fields.length; i++) {
      if (fields[i].text.trim().isNotEmpty &&
          parseGrade(fields[i].text) == null) {
        return 'Điểm ${labels[i]} phải là số từ 0 đến 10.';
      }
    }
    if (!isComplete) return null;
    final [process, finalExam, total] = [
      for (final f in fields) parseGrade(f.text)!,
    ];
    final (low, high) = process <= finalExam
        ? (process, finalExam)
        : (finalExam, process);
    // Máy chủ cho lệch 0,05 do làm tròn một chữ số thập phân.
    const tolerance = 0.05 + 1e-9;
    if (total < low - tolerance || total > high + tolerance) {
      return 'Điểm Tổng kết phải nằm giữa điểm Quá trình và điểm Cuối kỳ.';
    }
    return null;
  }

  GradeDraftInput toInput() => GradeDraftInput(
    enrollmentId: row.enrollmentId,
    processScore: parseGrade(fields[0].text),
    finalExamScore: parseGrade(fields[1].text),
    totalScore: parseGrade(fields[2].text),
  );

  void dispose() {
    for (final field in fields) {
      field.dispose();
    }
  }
}

/// Điểm 0–10 từ chữ người dùng gõ, nhận cả "8,5" và "8.5".
double? parseGrade(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value == null || value < 0 || value > 10 ? null : value;
}

/// 8.0 → "8", 8.25 → "8.25", null → "".
String gradeInputText(double? score) {
  if (score == null) return '';
  return score == score.roundToDouble()
      ? score.toStringAsFixed(0)
      : score.toString();
}
