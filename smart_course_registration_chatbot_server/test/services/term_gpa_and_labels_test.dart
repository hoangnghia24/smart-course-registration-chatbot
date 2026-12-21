import 'package:smart_course_registration_chatbot_server/src/services/academic_progress_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/term_planning_rules.dart';
import 'package:test/test.dart';

void main() {
  group('calculateTermGpa', () {
    test('NO_DATA when the term has no counted result', () {
      final r = calculateTermGpa(const []);
      expect(r.status, 'NO_DATA');
      expect(r.gpa, isNull);
      expect(r.gpa4, isNull);
    });

    test('AVAILABLE when every result is published, weighted by credits', () {
      final r = calculateTermGpa([
        (score: 8.6, credits: 3, published: true),
        (score: 6.0, credits: 2, published: true),
      ]);
      // (8.6*3 + 6*2) / 5 = 7.56; (3.7*3 + 2*2) / 5 = 3.02
      expect(r.status, 'AVAILABLE');
      expect(r.gpa, 7.56);
      expect(r.gpa4, 3.02);
    });

    test('PARTIAL computes only from published results', () {
      final r = calculateTermGpa([
        (score: 9.0, credits: 2, published: true),
        (score: 5.0, credits: 3, published: false),
      ]);
      expect(r.status, 'PARTIAL');
      expect(r.gpa, 9.0);
      expect(r.gpa4, 4.0);
    });

    test('PENDING when nothing is published yet', () {
      final r = calculateTermGpa([(score: 7.0, credits: 3, published: false)]);
      expect(r.status, 'PENDING');
      expect(r.gpa, isNull);
    });

    test('zero-credit results are ignored', () {
      final r = calculateTermGpa([(score: 3.0, credits: 0, published: true)]);
      expect(r.status, 'NO_DATA');
    });
  });

  test('academicStatusLabel maps known codes and keeps unknown ones', () {
    expect(academicStatusLabel('STUDYING'), 'Đang học');
    expect(academicStatusLabel('SUSPENDED'), 'Đình chỉ học tập');
    expect(academicStatusLabel('OTHER'), 'OTHER');
    expect(academicStatusLabel(null), isNull);
  });

  test('slotPlaceLabel shows Trực tuyến for ONLINE sections', () {
    expect(slotPlaceLabel('ONLINE', ''), 'Trực tuyến');
    expect(slotPlaceLabel('ONLINE', 'A101'), 'Trực tuyến');
    expect(slotPlaceLabel('ONSITE', 'A101'), 'phòng A101');
    expect(slotPlaceLabel('ONSITE', ' '), 'chưa xếp phòng');
  });
}
