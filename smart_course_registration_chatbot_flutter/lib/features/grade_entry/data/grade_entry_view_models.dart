import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

extension GradeRowDraft on SectionGradeRowDto {
  /// Dòng có điểm đang lưu tạm, chưa công bố.
  bool get hasDraft =>
      draftProcessScore != null ||
      draftFinalExamScore != null ||
      draftScore != null;
}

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
    this.canEdit = false,
    this.fileUploadedAt,
    this.lockedAt,
  });

  final int sectionId;
  final String state;
  final DateTime serverNow;
  final bool canUpload;

  /// Được sửa điểm, lưu tạm và khóa điểm trên ứng dụng.
  final bool canEdit;
  final bool canExtend;
  final DateTime? startAt;
  final DateTime? endAt;
  final DateTime? extensionEndAt;
  final DateTime? reopenStartAt;
  final DateTime? reopenEndAt;

  /// Lúc tải file điểm lên; khác null thì không tải được nữa.
  final DateTime? fileUploadedAt;

  /// Lúc giảng viên lưu chính thức và khóa điểm.
  final DateTime? lockedAt;

  bool get isLocked => state == 'locked';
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
