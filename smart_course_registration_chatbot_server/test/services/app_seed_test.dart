import 'package:smart_course_registration_chatbot_server/src/services/seed/app_seed.dart';
import 'package:test/test.dart';

void main() {
  group('AppSeed.isEnabled', () {
    test('development seeds unless SEED_DATA=false', () {
      expect(AppSeed.isEnabled('development', null), isTrue);
      expect(AppSeed.isEnabled('development', ''), isTrue);
      expect(AppSeed.isEnabled('development', 'TRUE'), isTrue);
      expect(AppSeed.isEnabled('development', 'false'), isFalse);
    });

    test('other run modes seed only with SEED_DATA=true', () {
      for (final mode in ['production', 'staging', 'test']) {
        expect(AppSeed.isEnabled(mode, null), isFalse);
        expect(AppSeed.isEnabled(mode, 'false'), isFalse);
        expect(AppSeed.isEnabled(mode, ' true '), isTrue);
      }
    });
  });
}
