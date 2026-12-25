import 'dart:async';

import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../domain/study_roadmap_models.dart';
import 'study_roadmap_repository.dart';

/// Ngoại lệ báo rõ Backend/Generated Client chưa hỗ trợ RPC
/// `student.getMyStudyRoadmap()`.
class StudyRoadmapRpcUnavailableException implements Exception {
  const StudyRoadmapRpcUnavailableException([
    this.message =
        'API student.getMyStudyRoadmap() chưa được hỗ trợ trên máy chủ.',
  ]);

  final String message;

  @override
  String toString() => 'StudyRoadmapRpcUnavailableException: $message';
}

/// Repository kết nối Serverpod thật qua RPC `client.student.getMyStudyRoadmap()`
/// theo API Contract V1.1.
///
/// - Không sử dụng dữ liệu giả trong production.
/// - Không lưu cache giữa các phiên đăng nhập để tránh lộ dữ liệu khi đổi tài khoản.
/// - Cung cấp cả ánh xạ trực tiếp từ DTO `StudyRoadmapResponse` lẫn từ JSON
///   `mapStudyRoadmapResponseJson` khớp hoàn toàn với API Contract V1.1.
class ServerpodStudyRoadmapRepository implements StudyRoadmapRepository {
  ServerpodStudyRoadmapRepository(
    Client client, {
    Duration requestTimeout = const Duration(seconds: 20),
  }) : _loadRoadmap = (() async {
         final dto = await client.student.getMyStudyRoadmap().timeout(
           requestTimeout,
         );
         if (dto == null) return null;
         return mapStudyRoadmapResponseDto(dto);
       });

  /// Khởi tạo từ hàm gọi RPC trả về DTO [StudyRoadmapResponse] (phục vụ kiểm
  /// thử ánh xạ DTO, timeout và xử lý lỗi).
  ServerpodStudyRoadmapRepository.fromRpc(
    Future<StudyRoadmapResponse?> Function() loadDto, {
    Duration requestTimeout = const Duration(seconds: 20),
  }) : _loadRoadmap = (() async {
         final dto = await loadDto().timeout(requestTimeout);
         if (dto == null) return null;
         return mapStudyRoadmapResponseDto(dto);
       });

  /// Khởi tạo từ hàm tải payload JSON của `StudyRoadmapResponse.toJson()`
  /// phục vụ kiểm thử hợp đồng API Contract V1.1 và ánh xạ 1:1.
  ServerpodStudyRoadmapRepository.fromContractJson(
    Future<Map<String, dynamic>?> Function() loadJson, {
    Duration requestTimeout = const Duration(seconds: 20),
  }) : _loadRoadmap = (() async {
         final json = await loadJson().timeout(requestTimeout);
         if (json == null) return null;
         return mapStudyRoadmapResponseJson(json);
       });

  final Future<StudyRoadmap?> Function() _loadRoadmap;

  @override
  Future<StudyRoadmap?> getMyStudyRoadmap() => _loadRoadmap();
}

/// Ánh xạ 1:1 DTO [StudyRoadmapResponse] từ Serverpod Generated Client sang
/// domain model [StudyRoadmap] theo đúng API Contract V1.1.
StudyRoadmap mapStudyRoadmapResponseDto(StudyRoadmapResponse dto) {
  final programDto = dto.program;
  final curriculumCode = _nonEmptyString(programDto.curriculumCode) ?? '';
  final curriculumName = _nonEmptyString(programDto.curriculumName) ?? '';
  if (curriculumCode.isEmpty && curriculumName.isEmpty) {
    throw const FormatException(
      'STUDY_ROADMAP_CONTRACT_INVALID: thiếu mã và tên chương trình đào tạo.',
    );
  }

  final program = StudyRoadmapProgramInfo(
    curriculumId: programDto.curriculumId,
    curriculumCode: curriculumCode,
    curriculumName: curriculumName,
    majorCode: _nonEmptyString(programDto.majorCode),
    majorName: _nonEmptyString(programDto.majorName),
    curriculumVersionId: programDto.curriculumVersionId,
    curriculumVersionCode: _nonEmptyString(programDto.curriculumVersionCode),
    effectiveYear: programDto.effectiveYear,
    facultyName: _nonEmptyString(programDto.facultyName),
    totalCredits: programDto.totalCredits,
    specializationName: _nonEmptyString(programDto.specializationName),
  );

  final semesters = dto.semesters
      .map(
        (semester) => StudyRoadmapSemesterInfo(
          semesterNumber: semester.semesterNumber,
          semesterCode: _nonEmptyString(semester.semesterCode),
          semesterTitle:
              _nonEmptyString(semester.semesterTitle) ??
              'Học kỳ ${semester.semesterNumber}',
          requiredCourses: List.unmodifiable(
            semester.requiredCourses.map(_mapCourseDto),
          ),
          electiveGroups: List.unmodifiable(
            semester.electiveGroups.map(_mapElectiveGroupDto),
          ),
        ),
      )
      .toList(growable: false);

  return StudyRoadmap(
    program: program,
    semesters: List.unmodifiable(semesters),
  );
}

StudyRoadmapElectiveGroupInfo _mapElectiveGroupDto(
  StudyRoadmapElectiveGroup group,
) {
  final groupCode = _nonEmptyString(group.groupCode);
  final groupName =
      _nonEmptyString(group.groupName) ?? groupCode ?? 'Nhóm tự chọn';
  return StudyRoadmapElectiveGroupInfo(
    groupId: group.groupId,
    groupCode: groupCode,
    groupName: groupName,
    requiredCredits: group.requiredCredits,
    minCourses: group.minCourses,
    selectionNote: _nonEmptyString(group.selectionNote),
    displayOrder: group.displayOrder,
    courses: List.unmodifiable(group.courses.map(_mapCourseDto)),
  );
}

StudyRoadmapCourseInfo _mapCourseDto(StudyRoadmapCourse course) {
  final courseCode = _nonEmptyString(course.courseCode);
  final courseName = _nonEmptyString(course.courseName);
  final credits = course.credits;
  if (courseCode == null || courseName == null || credits == null) {
    throw const FormatException(
      'STUDY_ROADMAP_CONTRACT_INVALID: học phần thiếu courseCode, courseName hoặc credits.',
    );
  }
  return StudyRoadmapCourseInfo(
    courseId: course.courseId,
    courseCode: courseCode,
    courseName: courseName,
    credits: credits,
    theoryPeriods: course.theoryPeriods,
    practicePeriods: course.practicePeriods,
    displayOrder: course.displayOrder,
    countsTowardDegree: course.countsTowardDegree ?? true,
    prerequisiteCourses: List.unmodifiable(
      _mapCourseRefDtos(course.prerequisiteCourses),
    ),
    priorCourses: List.unmodifiable(_mapCourseRefDtos(course.priorCourses)),
    equivalentCourses: List.unmodifiable(
      _mapCourseRefDtos(course.equivalentCourses),
    ),
  );
}

List<StudyRoadmapCourseRef> _mapCourseRefDtos(
  List<StudyRoadmapCourseReference> refs,
) {
  final result = <StudyRoadmapCourseRef>[];
  for (final ref in refs) {
    final code = _nonEmptyString(ref.courseCode) ?? '';
    final name = _nonEmptyString(ref.courseName) ?? '';
    if (code.isEmpty && name.isEmpty) continue;
    result.add(
      StudyRoadmapCourseRef(
        courseId: ref.courseId,
        courseCode: code,
        courseName: name,
      ),
    );
  }
  return result;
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
    countsTowardDegree: map['countsTowardDegree'] != false,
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
