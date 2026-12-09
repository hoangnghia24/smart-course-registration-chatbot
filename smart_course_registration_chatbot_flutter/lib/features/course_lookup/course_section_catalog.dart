import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import 'data/course_lookup_repository.dart';
import '../curriculum_lookup/data/curriculum_lookup_repository.dart';

class CurriculumGroup {
  const CurriculumGroup({required this.code, required this.name, this.order});

  final String code;
  final String name;
  final int? order;
}

/// Only expose groups whose official identity, label and order are unambiguous.
List<CurriculumGroup> curriculumGroups(List<CurriculumCourse> items) {
  final byCode = <String, List<CurriculumCourse>>{};
  for (final item in items) {
    final code = item.groupCode?.trim() ?? '';
    if (code.isNotEmpty) byCode.putIfAbsent(code, () => []).add(item);
  }
  final groups = <CurriculumGroup>[];
  for (final entry in byCode.entries) {
    final names = entry.value
        .map((item) => item.groupName?.trim() ?? '')
        .toSet();
    final orders = entry.value
        .map((item) => item.groupOrder)
        .whereType<int>()
        .toSet();
    if (names.length != 1 || names.single.isEmpty || orders.length > 1) {
      continue;
    }
    groups.add(
      CurriculumGroup(
        code: entry.key,
        name: names.single,
        order: orders.singleOrNull,
      ),
    );
  }
  groups.sort((a, b) {
    final order = (a.order ?? 0x7fffffff).compareTo(b.order ?? 0x7fffffff);
    return order != 0 ? order : a.code.compareTo(b.code);
  });
  return groups;
}

/// F05 supplies the open sections; F37 optionally limits them to the curriculum.
List<CourseInfo> coursesWithOpenSections(
  List<CourseSectionDto> sections, {
  required int termId,
  required String query,
  required CourseLookupFilter filter,
  List<CurriculumCourse>? curriculumItems,
  String? groupCode,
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
    if (groupCode != null &&
        (group?.$1?.trim() != groupCode ||
            (group?.$2?.trim().isNotEmpty ?? false) == false)) {
      continue;
    }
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
