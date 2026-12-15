// UI models for the F19 screens. The production repository does not fabricate
// these values while the corresponding Serverpod RPCs are unavailable.
class GradeWindowStatus {
  const GradeWindowStatus({
    required this.sectionId,
    required this.state,
    required this.serverNow,
    required this.canUpload,
    required this.canExtend,
    this.startAt,
    this.endAt,
    this.extensionEndAt,
    this.reopenStartAt,
    this.reopenEndAt,
  });

  final int sectionId;
  final String state;
  final DateTime serverNow;
  final bool canUpload;
  final bool canExtend;
  final DateTime? startAt;
  final DateTime? endAt;
  final DateTime? extensionEndAt;
  final DateTime? reopenStartAt;
  final DateTime? reopenEndAt;
}

class GradeHistory {
  const GradeHistory({
    required this.action,
    required this.createdAt,
    this.actorName,
    this.details,
  });

  final String action;
  final DateTime createdAt;
  final String? actorName;
  final String? details;
}

class GradePreview {
  const GradePreview({
    required this.totalStudents,
    required this.validRows,
    required this.errorRows,
    required this.isValid,
    required this.rows,
    required this.errors,
  });

  final int totalStudents;
  final int validRows;
  final int errorRows;
  final bool isValid;
  final List<GradePreviewRow> rows;
  final List<GradeValidationError> errors;
}

class GradePreviewRow {
  const GradePreviewRow({
    required this.rowNumber,
    required this.studentCode,
    required this.studentName,
    this.processScore,
    this.finalExamScore,
    this.totalScore,
  });

  final int rowNumber;
  final String studentCode;
  final String studentName;
  final double? processScore;
  final double? finalExamScore;
  final double? totalScore;
}

class GradeValidationError {
  const GradeValidationError({
    this.rowNumber,
    this.studentCode,
    required this.message,
  });

  final int? rowNumber;
  final String? studentCode;
  final String message;
}
