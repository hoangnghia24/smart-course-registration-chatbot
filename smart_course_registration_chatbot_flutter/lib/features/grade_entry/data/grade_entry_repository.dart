import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import 'grade_entry_view_models.dart';

class PickedGradeFile {
  const PickedGradeFile(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

abstract class GradeEntryRepository {
  bool get supportsF19Api => true;

  Future<List<AcademicTerm>> gradeTerms();
  Future<List<CourseSectionDto>> gradeSections(int termId);
  Future<SectionGradeSheetDto> sectionGrades(int sectionId);

  Future<List<CourseSectionDto>> mySections();
  Future<List<CourseSectionDto>> adminSections();
  Future<List<RegisteredStudentDto>> students(int sectionId);
  Future<GradeWindowStatus> status(int sectionId);

  /// Trạng thái nhập điểm của mọi lớp trong học kỳ (Admin).
  Future<List<GradeWindowStatus>> termStatuses(int termId);
  Future<List<GradeHistory>> history(int sectionId);
  Future<GradePreview> validate(int sectionId, Uint8List bytes);

  /// Tải file điểm lên (mỗi lớp một lần); điểm chỉ lưu tạm.
  Future<int> upload(int sectionId, Uint8List bytes);

  /// Lưu tạm điểm sửa trên ứng dụng; trả về bảng điểm mới nhất.
  Future<SectionGradeSheetDto> saveDrafts(
    int sectionId,
    List<GradeDraftInput> rows,
  );

  /// Lưu chính thức: công bố điểm và khóa lớp. Trả về số sinh viên của lớp.
  Future<int> lock(int sectionId);
  Future<void> download(int sectionId, String sectionCode);
  Future<PickedGradeFile?> pickFile();
  Future<void> extend(int sectionId);
  Future<void> setWindow(int sectionId, DateTime start, DateTime end);
  Future<GradeWindowStatus> decide(
    int sectionId,
    bool approve,
    String reason,
    DateTime? start,
    DateTime? end,
  );
}

class ServerpodGradeEntryRepository implements GradeEntryRepository {
  const ServerpodGradeEntryRepository(this.client);
  final Client client;

  @override
  bool get supportsF19Api => true;

  @override
  Future<List<AcademicTerm>> gradeTerms() => client.academicTerm.getTerms();

  @override
  Future<List<CourseSectionDto>> gradeSections(int termId) async {
    final sections = <CourseSectionDto>[];
    for (var page = 1; ; page++) {
      final result = await client.courseSection.getSections(
        termId: termId,
        page: page,
        pageSize: 100,
      );
      sections.addAll(result.items);
      if (sections.length >= result.total || result.items.isEmpty) break;
    }
    return sections;
  }

  @override
  Future<SectionGradeSheetDto> sectionGrades(int sectionId) =>
      client.courseSection.getSectionGrades(sectionId);

  @override
  Future<List<CourseSectionDto>> mySections() =>
      client.courseSection.getMyTeachingSections();

  @override
  Future<List<CourseSectionDto>> adminSections() async {
    final all = <CourseSectionDto>[];
    for (var page = 1; ; page++) {
      final result = await client.courseSection.getSections(
        page: page,
        pageSize: 100,
      );
      all.addAll(result.items);
      if (all.length >= result.total || result.items.isEmpty) break;
    }
    return all;
  }

  @override
  Future<List<RegisteredStudentDto>> students(int sectionId) =>
      client.courseSection.getRegisteredStudents(sectionId);

  @override
  Future<GradeWindowStatus> status(int sectionId) async => mapWindowStatus(
    await client.courseSection.getGradeWindowStatus(sectionId),
  );

  @override
  Future<List<GradeWindowStatus>> termStatuses(int termId) async =>
      (await client.courseSection.getTermGradeWindowStatuses(
        termId,
      )).map(mapWindowStatus).toList(growable: false);

  @override
  Future<List<GradeHistory>> history(int sectionId) async =>
      (await client.courseSection.getGradeHistory(
        sectionId,
      )).map(mapHistory).toList(growable: false);

  @override
  Future<GradePreview> validate(int sectionId, Uint8List bytes) async =>
      mapPreview(
        await client.courseSection.validateGradeFile(sectionId, bytes),
      );

  @override
  Future<int> upload(int sectionId, Uint8List bytes) =>
      client.courseSection.uploadGrades(sectionId, bytes);

  @override
  Future<SectionGradeSheetDto> saveDrafts(
    int sectionId,
    List<GradeDraftInput> rows,
  ) => client.courseSection.saveGradeDrafts(sectionId, rows);

  @override
  Future<int> lock(int sectionId) => client.courseSection.lockGrades(sectionId);

  @override
  Future<void> download(int sectionId, String sectionCode) async {
    final bytes = await client.courseSection.downloadGradeTemplate(sectionId);
    await FileSaver.instance.saveAs(
      name:
          'Danh_sach_${sectionCode.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}',
      bytes: Uint8List.fromList(bytes),
      fileExtension: 'xlsx',
      mimeType: MimeType.microsoftExcel,
    );
  }

  @override
  Future<PickedGradeFile?> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.single;
    if (file.bytes == null) throw StateError('Không đọc được file đã chọn.');
    return PickedGradeFile(file.name, file.bytes!);
  }

  @override
  Future<void> extend(int sectionId) async {
    await client.courseSection.requestGradeExtension(sectionId);
  }

  @override
  Future<void> setWindow(int sectionId, DateTime start, DateTime end) async {
    await client.courseSection.setGradeEntryWindow(
      sectionId,
      start.toUtc(),
      end.toUtc(),
    );
  }

  @override
  Future<GradeWindowStatus> decide(
    int sectionId,
    bool approve,
    String reason,
    DateTime? start,
    DateTime? end,
  ) async => mapWindowStatus(
    await client.courseSection.decideGradeReopen(
      sectionId,
      approve,
      reason,
      start?.toUtc(),
      end?.toUtc(),
    ),
  );

  static GradeWindowStatus mapWindowStatus(GradeWindowStatusDto dto) =>
      GradeWindowStatus(
        sectionId: dto.sectionId,
        state: dto.state,
        serverNow: dto.serverNow,
        canUpload: dto.canUpload,
        canEdit: dto.canEdit,
        canExtend: dto.canExtend,
        startAt: dto.startAt,
        endAt: dto.endAt,
        extensionEndAt: dto.extensionEndAt,
        reopenStartAt: dto.reopenStartAt,
        reopenEndAt: dto.reopenEndAt,
        fileUploadedAt: dto.fileUploadedAt,
        lockedAt: dto.lockedAt,
      );

  static GradeHistory mapHistory(GradeHistoryDto dto) => GradeHistory(
    action: dto.action,
    createdAt: dto.createdAt,
    actorName: dto.actorName,
    details: dto.details,
  );

  static GradePreview mapPreview(GradePreviewDto dto) => GradePreview(
    totalStudents: dto.totalStudents,
    validRows: dto.validRows,
    errorRows: dto.errorRows,
    isValid: dto.isValid,
    rows: dto.rows
        .map(
          (row) => GradePreviewRow(
            rowNumber: row.rowNumber,
            studentCode: row.studentCode,
            studentName: row.studentName,
            processScore: row.processScore,
            finalExamScore: row.finalExamScore,
            totalScore: row.totalScore,
          ),
        )
        .toList(growable: false),
    errors: dto.errors
        .map(
          (error) => GradeValidationError(
            rowNumber: error.rowNumber,
            studentCode: error.studentCode,
            message: error.message,
          ),
        )
        .toList(growable: false),
  );
}
