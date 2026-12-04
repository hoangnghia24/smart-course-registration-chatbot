import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import 'data/course_lookup_repository.dart';
import '../curriculum_lookup/data/curriculum_lookup_repository.dart';

/// F05 supplies the open sections; F37 optionally limits them to the curriculum.
List<CourseInfo> coursesWithOpenSections(
  List<CourseSectionDto> sections, {
  required int termId,
  required String query,
  required CourseLookupFilter filter,
  List<CurriculumCourse>? curriculumItems,
}) {
  final byCourse = <String, List<CourseSectionDto>>{};
  final curriculumByCode = <String, List<CurriculumCourse>>{};
  for (final item in curriculumItems ?? const <CurriculumCourse>[]) {
    curriculumByCode.putIfAbsent(item.code, () => []).add(item);
  }
  for (final section in sections) {
    if (section.termId != termId || section.status != 'OPEN') continue;
    if (curriculumItems != null &&
        !curriculumByCode.containsKey(section.courseCode)) {
      continue;
    }
    final key = curriculumItems == null
        ? 'id:${section.courseId}'
        : 'code:${section.courseCode}';
    byCourse.putIfAbsent(key, () => []).add(section);
  }
  final keyword = _normalize(query.trim());
  final courses = <CourseInfo>[];
  for (final entry in byCourse.entries) {
    final first = entry.value.first;
    final items = curriculumByCode[first.courseCode];
    final requiredValues = items?.map((item) => item.isRequired).toSet();
    final isRequired = requiredValues?.length == 1
        ? requiredValues!.single
        : null;
    final groups = items
        ?.map((item) => (item.groupCode, item.groupName))
        .toSet();
    final group = groups?.length == 1 ? groups!.single : null;
    if (filter == CourseLookupFilter.mandatory && isRequired != true) continue;
    if (filter == CourseLookupFilter.elective && isRequired != false) continue;
    if (filter == CourseLookupFilter.threeCredits && first.credits != 3) {
      continue;
    }
    if (keyword.isNotEmpty &&
        !_normalize(first.courseName).contains(keyword) &&
        !_normalize(first.courseCode).contains(keyword) &&
        !entry.value.any(
          (section) => _normalize(section.sectionCode).contains(keyword),
        )) {
      continue;
    }
    courses.add(
      CourseInfo(
        id: first.courseId,
        code: first.courseCode,
        name: first.courseName,
        credits: first.credits,
        inMajor: true,
        isCompleted: false,
        isRequired: isRequired,
        groupCode: group?.$1,
        groupName: group?.$2,
        groupConflict: groups != null && groups.length > 1,
      ),
    );
  }
  courses.sort((a, b) => a.code.compareTo(b.code));
  return courses;
}

String _normalize(String value) {
  const marks = [
    'àáạảãâầấậẩẫăằắặẳẵ',
    'èéẹẻẽêềếệểễ',
    'ìíịỉĩ',
    'òóọỏõôồốộổỗơờớợởỡ',
    'ùúụủũưừứựửữ',
    'ỳýỵỷỹ',
    'đ',
  ];
  const bases = ['a', 'e', 'i', 'o', 'u', 'y', 'd'];
  var result = value.toLowerCase();
  for (var i = 0; i < marks.length; i++) {
    for (final mark in marks[i].split('')) {
      result = result.replaceAll(mark, bases[i]);
    }
  }
  return result;
}
