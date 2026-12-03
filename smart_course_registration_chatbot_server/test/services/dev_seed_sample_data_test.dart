import 'package:smart_course_registration_chatbot_server/src/services/seed/dev_seed_sample_data.dart';
import 'package:test/test.dart';

void main() {
  test('DEV, K26 and RAG seed catalogs match model constraints', () {
    expect(DevSeedSampleData.validateSeedData(), isEmpty);
  });
}
