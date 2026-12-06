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

  Future<List<CourseSectionDto>> mySections();
  Future<List<CourseSectionDto>> adminSections();
  Future<List<RegisteredStudentDto>> students(int sectionId);
  Future<GradeWindowStatus> status(int sectionId);
  Future<List<GradeHistory>> history(int sectionId);
  Future<GradePreview> validate(int sectionId, Uint8List bytes);
  Future<int> upload(int sectionId, Uint8List bytes);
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
  bool get supportsF19Api => false;

  static UnsupportedError get _missingF19Api => UnsupportedError(
    'Backend chưa hỗ trợ kiểm tra file, trạng thái hạn, lịch sử và mở lại điểm F19.',
  );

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
  Future<GradeWindowStatus> status(int sectionId) =>
      Future.error(_missingF19Api);

  @override
  Future<List<GradeHistory>> history(int sectionId) =>
      Future.error(_missingF19Api);

  @override
  Future<GradePreview> validate(int sectionId, Uint8List bytes) =>
      Future.error(_missingF19Api);

  @override
  Future<int> upload(int sectionId, Uint8List bytes) =>
      Future.error(_missingF19Api);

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
    throw _missingF19Api;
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
  ) => Future.error(_missingF19Api);
}
