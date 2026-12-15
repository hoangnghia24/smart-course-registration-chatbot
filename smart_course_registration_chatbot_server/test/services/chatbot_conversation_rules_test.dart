import 'package:smart_course_registration_chatbot_server/src/services/ai/chatbot_conversation_rules.dart';
import 'package:test/test.dart';

void main() {
  test('conversation expires at the 24-hour boundary', () {
    final now = DateTime.utc(2026, 12, 13, 12);
    final cutoff = chatbotConversationCutoff(now);

    expect(isChatbotConversationExpired(cutoff, now), isTrue);
    expect(
      isChatbotConversationExpired(
        cutoff.add(const Duration(microseconds: 1)),
        now,
      ),
      isFalse,
    );
  });
}
