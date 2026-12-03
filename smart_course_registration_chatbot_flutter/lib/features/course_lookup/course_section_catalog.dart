import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import 'data/course_lookup_repository.dart';

/// F05 là nguồn danh sách học phần cho Student trong cửa sổ đăng ký.
List<CourseInfo> coursesWithOpenSections(
  List<CourseSectionDto> sections, {
  required int termId,
  required String query,
  required CourseLookupFilter filter,
}) {
  final byCourse = <int, List<CourseSectionDto>>{};
  for (final section in sections) {
    if (section.termId != termId || section.status != 'OPEN') continue;
    byCourse.putIfAbsent(section.courseId, () => []).add(section);
  }
  final keyword = _normalize(query.trim());
  final courses = <CourseInfo>[];
  for (final entry in byCourse.entries) {
    final first = entry.value.first;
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
