/// Môn GDTC, GDQP: sinh viên phải học nhưng không tính tín chỉ tốt nghiệp.
bool isPhysicalOrDefense(String courseName, String? groupName) {
  bool matches(String? value) {
    final text = value?.trim().toLowerCase() ?? '';
    return text.startsWith('giáo dục thể chất') ||
        text.startsWith('giáo dục quốc phòng');
  }

  return matches(courseName) || matches(groupName);
}

/// Nhãn loại môn trong chương trình đào tạo.
String courseTypeLabel({
  required bool isRequired,
  required bool countsTowardDegree,
  required String courseName,
  String? groupName,
}) {
  if (countsTowardDegree) return isRequired ? 'Bắt buộc' : 'Tự chọn';
  return isRequired || isPhysicalOrDefense(courseName, groupName)
      ? 'Bắt buộc, không tính tín chỉ tốt nghiệp'
      : 'Không tính tín chỉ tốt nghiệp';
}
