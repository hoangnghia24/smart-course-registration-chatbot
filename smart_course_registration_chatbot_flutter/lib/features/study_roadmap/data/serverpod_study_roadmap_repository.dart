import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../domain/study_roadmap_models.dart';
import 'study_roadmap_repository.dart';

/// Ngoại lệ báo rõ Backend/Generated Client chưa bàn giao RPC
/// `student.getMyStudyRoadmap()` để UI hiển thị trạng thái lỗi an toàn,
/// tuyệt đối không tạo DTO giả hoặc dữ liệu mẫu trong production.
class StudyRoadmapRpcUnavailableException implements Exception {
  const StudyRoadmapRpcUnavailableException([
    this.message =
        'API student.getMyStudyRoadmap() chưa được bàn giao trong Generated Client.',
  ]);

  final String message;

  @override
  String toString() => 'StudyRoadmapRpcUnavailableException: $message';
}

/// Repository kết nối Serverpod theo API Contract V1.1.
///
/// - Không tạo DTO giả hoặc sửa Generated Client khi BE chưa bàn giao RPC.
/// - Cung cấp bộ ánh xạ 1:1 `mapStudyRoadmapResponseJson` khớp hoàn toàn với
///   cấu trúc JSON `.toJson()` của `StudyRoadmapResponse` theo API Contract V1.1,
///   sẵn sàng nối trực tiếp `client.student.getMyStudyRoadmap()` ngay khi BE
///   bàn giao Generated Client.
class ServerpodStudyRoadmapRepository implements StudyRoadmapRepository {
  ServerpodStudyRoadmapRepository(Client client)
    : _loadJson = (() async {
        // Khi BE bàn giao `client.student.getMyStudyRoadmap()` trong Generated
        // Client, thay dòng dưới bằng:
        //   final dto = await client.student.getMyStudyRoadmap();
        //   return dto?.toJson();
        // Giữ tham chiếu `client` để đảm bảo đúng kiến trúc DI một Client chung.
        final _ = client;
        throw const StudyRoadmapRpcUnavailableException();
      });

  /// Khởi tạo từ hàm tải payload JSON của `StudyRoadmapResponse.toJson()`
  /// phục vụ kiểm thử hợp đồng API Contract V1.1 và ánh xạ 1:1.
  const ServerpodStudyRoadmapRepository.fromContractJson(this._loadJson);

  final Future<Map<String, dynamic>?> Function() _loadJson;

  @override
  Future<StudyRoadmap?> getMyStudyRoadmap() async {
    final json = await _loadJson();
    if (json == null) return null;
    return mapStudyRoadmapResponseJson(json);
  }
}

/// Ánh xạ 1:1 payload `StudyRoadmapResponse` theo đúng API Contract V1.1.
///
/// - Không tự tính tổng tín chỉ toàn khóa.
/// - Không tự tạo học kỳ nếu `semesters` không chứa.
/// - Giữ đúng thứ tự `semesters` Backend trả về.
/// - Ánh xạ độc lập 3 cột `prerequisiteCourses`, `priorCourses`,
///   `equivalentCourses`.
StudyRoadmap mapStudyRoadmapResponseJson(Map<String, dynamic> json) {
  final rawProgram = json['program'];
  if (rawProgram is! Map) {
    throw const FormatException(
      'STUDY_ROADMAP_CONTRACT_INVALID: program là bắt buộc.',
    );
  }
  final rawSemesters = json['semesters'];
  if (rawSemesters != null && rawSemesters is! List) {
    throw const FormatException(
      'STUDY_ROADMAP_CONTRACT_INVALID: semesters phải là danh sách.',
    );
  }

  final program = _mapProgram(Map<String, dynamic>.from(rawProgram));
  final semesters = rawSemesters is List
      ? rawSemesters
            .whereType<Map>()
            .map((item) => _mapSemester(Map<String, dynamic>.from(item)))
            .toList(growable: false)
      : const <StudyRoadmapSemesterInfo>[];

  return StudyRoadmap(
    program: program,
    semesters: List.unmodifiable(semesters),
  );
}

StudyRoadmapProgramInfo _mapProgram(Map<String, dynamic> map) {
  final curriculumCode = _nonEmptyString(map['curriculumCode']) ?? '';
  final curriculumName = _nonEmptyString(map['curriculumName']) ?? '';
  if (curriculumCode.isEmpty && curriculumName.isEmpty) {
    throw const FormatException(
      'STUDY_ROADMAP_CONTRACT_INVALID: thiếu mã và tên chương trình đào tạo.',
    );
  }

  return StudyRoadmapProgramInfo(
    curriculumId: _asInt(map['curriculumId']),
    curriculumCode: curriculumCode,
    curriculumName: curriculumName,
    majorCode: _nonEmptyString(map['majorCode']),
    majorName: _nonEmptyString(map['majorName']),
    curriculumVersionId: _asInt(map['curriculumVersionId']),
    curriculumVersionCode: _nonEmptyString(map['curriculumVersionCode']),
    effectiveYear: _asInt(map['effectiveYear']),
    facultyName: _nonEmptyString(map['facultyName']),
    totalCredits: _asInt(map['totalCredits']),
    specializationName: _nonEmptyString(map['specializationName']),
  );
}

StudyRoadmapSemesterInfo _mapSemester(Map<String, dynamic> map) {
  final semesterNumber = _asInt(map['semesterNumber']);
  if (semesterNumber == null) {
    throw const FormatException(
      'STUDY_ROADMAP_CONTRACT_INVALID: semesterNumber là bắt buộc.',
    );
  }
  final semesterCode = _nonEmptyString(map['semesterCode']);
  final semesterTitle =
      _nonEmptyString(map['semesterTitle']) ?? 'Học kỳ $semesterNumber';

  final requiredCourses = _mapCourseList(map['requiredCourses']);
  final electiveGroups = _mapElectiveGroupList(map['electiveGroups']);

  return StudyRoadmapSemesterInfo(
    semesterNumber: semesterNumber,
    semesterCode: semesterCode,
    semesterTitle: semesterTitle,
    requiredCourses: List.unmodifiable(requiredCourses),
    electiveGroups: List.unmodifiable(electiveGroups),
  );
}

List<StudyRoadmapElectiveGroupInfo> _mapElectiveGroupList(Object? raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((item) => _mapElectiveGroup(Map<String, dynamic>.from(item)))
      .toList(growable: false);
}

StudyRoadmapElectiveGroupInfo _mapElectiveGroup(Map<String, dynamic> map) {
  final groupCode = _nonEmptyString(map['groupCode']);
  final groupName =
      _nonEmptyString(map['groupName']) ?? groupCode ?? 'Nhóm tự chọn';
  return StudyRoadmapElectiveGroupInfo(
    groupId: _asInt(map['groupId']),
    groupCode: groupCode,
    groupName: groupName,
    requiredCredits: _asInt(map['requiredCredits']),
    minCourses: _asInt(map['minCourses']),
    selectionNote: _nonEmptyString(map['selectionNote']),
    displayOrder: _asInt(map['displayOrder']),
    courses: List.unmodifiable(_mapCourseList(map['courses'])),
  );
}

List<StudyRoadmapCourseInfo> _mapCourseList(Object? raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((item) => _mapCourse(Map<String, dynamic>.from(item)))
      .toList(growable: false);
}

StudyRoadmapCourseInfo _mapCourse(Map<String, dynamic> map) {
  final courseCode = _nonEmptyString(map['courseCode']);
  final courseName = _nonEmptyString(map['courseName']);
  final credits = _asInt(map['credits']);
  if (courseCode == null || courseName == null || credits == null) {
    throw const FormatException(
      'STUDY_ROADMAP_CONTRACT_INVALID: học phần thiếu courseCode, courseName hoặc credits.',
    );
  }
  return StudyRoadmapCourseInfo(
    courseId: _asInt(map['courseId']) ?? 0,
    courseCode: courseCode,
    courseName: courseName,
    credits: credits,
    theoryPeriods: _asInt(map['theoryPeriods']),
    practicePeriods: _asInt(map['practicePeriods']),
    displayOrder: _asInt(map['displayOrder']),
    prerequisiteCourses: List.unmodifiable(
      _mapCourseRefList(map['prerequisiteCourses']),
    ),
    priorCourses: List.unmodifiable(_mapCourseRefList(map['priorCourses'])),
    equivalentCourses: List.unmodifiable(
      _mapCourseRefList(map['equivalentCourses']),
    ),
  );
}

List<StudyRoadmapCourseRef> _mapCourseRefList(Object? raw) {
  if (raw is! List) return const [];
  final refs = <StudyRoadmapCourseRef>[];
  for (final entry in raw) {
    if (entry is! Map) continue;
    final map = Map<String, dynamic>.from(entry);
    final code = _nonEmptyString(map['courseCode']) ?? '';
    final name = _nonEmptyString(map['courseName']) ?? '';
    if (code.isEmpty && name.isEmpty) continue;
    refs.add(
      StudyRoadmapCourseRef(
        courseId: _asInt(map['courseId']) ?? 0,
        courseCode: code,
        courseName: name,
      ),
    );
  }
  return refs;
}

String? _nonEmptyString(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}
