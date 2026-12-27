import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_flutter/core/curriculum/course_type_label.dart';

void main() {
  String label(
    String name, {
    bool required = false,
    bool counts = false,
    String? group,
  }) => courseTypeLabel(
    isRequired: required,
    countsTowardDegree: counts,
    courseName: name,
    groupName: group,
  );

  test('môn tính tín chỉ giữ nhãn Bắt buộc và Tự chọn', () {
    expect(label('Toán 1', required: true, counts: true), 'Bắt buộc');
    expect(label('Thương mại điện tử', counts: true), 'Tự chọn');
  });

  test('GDTC và GDQP là bắt buộc nhưng không tính tín chỉ tốt nghiệp', () {
    const expected = 'Bắt buộc, không tính tín chỉ tốt nghiệp';
    expect(label('Giáo dục thể chất 2'), expected);
    expect(label('GDQP 1 (ĐH)', group: 'Giáo dục quốc phòng'), expected);
    expect(label('Môn điều kiện', required: true), expected);
  });

  test('môn khác không tính tín chỉ không bị gọi là Tự chọn', () {
    expect(label('Anh văn bổ sung'), 'Không tính tín chỉ tốt nghiệp');
  });
}
