import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/chat/data/chatbot_data_source_exception.dart';
import 'package:smart_course_registration_chatbot_flutter/features/chat/data/chatbot_repository_impl.dart';
import 'package:smart_course_registration_chatbot_flutter/features/chat/data/serverpod_chatbot_data_source.dart';
import 'package:smart_course_registration_chatbot_flutter/features/chat/domain/chatbot_message.dart'
    as domain;
import 'package:smart_course_registration_chatbot_flutter/features/chat/domain/chatbot_repository_exception.dart';

void main() {
  group('ServerpodChatbotDataSource & UUID v4 generator', () {
    test(
      'generateChatbotRequestUuidV4 creates valid RFC 4122 v4 UUIDs (36 chars, 1..128 limit)',
      () {
        final uuidRegex = RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        );
        final generated = <String>{};
        for (var i = 0; i < 32; i++) {
          final id = generateChatbotRequestUuidV4();
          expect(id.length, 36);
          expect(
            uuidRegex.hasMatch(id),
            isTrue,
            reason: 'Invalid UUID v4: $id',
          );
          expect(generated.add(id), isTrue);
        }
      },
    );

    test(
      'first turn sends conversationId = null, receives ChatbotReplyDto(conversationId: 101, answer), and second turn sends conversationId = 101',
      () async {
        final recordedMessages = <String>[];
        final recordedConversationIds = <int?>[];
        final recordedRequestIds = <String>[];

        final fixedNow = DateTime.utc(2026, 11, 29, 8, 0);
        final dataSource = ServerpodChatbotDataSource.fromRpc(
          clock: () => fixedNow,
          sendMessageRpc: (message, conversationId, clientRequestId) async {
            recordedMessages.add(message);
            recordedConversationIds.add(conversationId);
            recordedRequestIds.add(clientRequestId);
            return ChatbotReplyDto(
              conversationId: 101,
              answer:
                  '  Theo CTĐT ngành CNTT, bạn nên học Nhập môn lập trình trước.  ',
            );
          },
        );

        final first = await dataSource.sendMessage(
          message: '  Em nên học môn nào trước?  ',
          conversationId: null,
          clientRequestId: '550e8400-e29b-41d4-a716-446655440000',
        );

        expect(recordedMessages, ['Em nên học môn nào trước?']);
        expect(recordedConversationIds, [null]);
        expect(recordedRequestIds, ['550e8400-e29b-41d4-a716-446655440000']);

        expect(first.conversation.id, '101');
        expect(first.userMessage.conversationId, '101');
        expect(first.userMessage.role, domain.ChatbotMessageRole.user);
        expect(first.userMessage.content, 'Em nên học môn nào trước?');
        expect(first.assistantMessage.conversationId, '101');
        expect(
          first.assistantMessage.role,
          domain.ChatbotMessageRole.assistant,
        );
        expect(
          first.assistantMessage.content,
          'Theo CTĐT ngành CNTT, bạn nên học Nhập môn lập trình trước.',
        );
        // Không tự bịa dữ liệu học vụ/nguồn tham khảo/học phần liên quan
        expect(first.assistantMessage.evidenceStatus, isNull);
        expect(first.assistantMessage.sources, isEmpty);
        expect(first.assistantMessage.relatedCourses, isEmpty);

        // Lượt thứ 2: truyền conversationId = '101' nhận được từ lượt 1
        final second = await dataSource.sendMessage(
          message: 'Môn đó có mấy tín chỉ?',
          conversationId: first.conversation.id,
          clientRequestId: '550e8400-e29b-41d4-a716-446655440001',
        );

        expect(recordedConversationIds, [null, 101]);
        expect(recordedRequestIds, [
          '550e8400-e29b-41d4-a716-446655440000',
          '550e8400-e29b-41d4-a716-446655440001',
        ]);
        expect(second.conversation.id, '101');
      },
    );

    test(
      'generates non-empty UUID v4 clientRequestId when caller omits it',
      () async {
        String? receivedRequestId;
        final dataSource = ServerpodChatbotDataSource.fromRpc(
          sendMessageRpc: (message, conversationId, clientRequestId) async {
            receivedRequestId = clientRequestId;
            return ChatbotReplyDto(conversationId: 205, answer: 'Câu trả lời.');
          },
        );

        final result = await dataSource.sendMessage(
          message: 'Câu hỏi kiểm tra requestId tự sinh',
          conversationId: null,
          clientRequestId: null,
        );

        expect(receivedRequestId, isNotNull);
        expect(receivedRequestId!.length, 36);
        expect(result.conversation.id, '205');
      },
    );

    test(
      'rejects clientRequestId longer than 128 characters without calling RPC',
      () async {
        var rpcCalled = false;
        final dataSource = ServerpodChatbotDataSource.fromRpc(
          sendMessageRpc: (message, conversationId, clientRequestId) async {
            rpcCalled = true;
            return ChatbotReplyDto(conversationId: 1, answer: 'Không nên gọi');
          },
        );

        await expectLater(
          () => dataSource.sendMessage(
            message: 'Câu hỏi hợp lệ',
            clientRequestId: 'r' * 129,
          ),
          throwsA(
            isA<ChatbotDataSourceException>().having(
              (e) => e.code,
              'code',
              ChatbotFailureCode.validationError,
            ),
          ),
        );
        expect(rpcCalled, isFalse);
      },
    );

    test(
      'rejects invalid non-local conversationId without calling RPC',
      () async {
        var rpcCalled = false;
        final dataSource = ServerpodChatbotDataSource.fromRpc(
          sendMessageRpc: (message, conversationId, clientRequestId) async {
            rpcCalled = true;
            return ChatbotReplyDto(conversationId: 1, answer: 'Không nên gọi');
          },
        );

        await expectLater(
          () => dataSource.sendMessage(
            message: 'Câu hỏi hợp lệ',
            conversationId: 'fake-conversation-99',
          ),
          throwsA(
            isA<ChatbotDataSourceException>().having(
              (e) => e.code,
              'code',
              ChatbotFailureCode.validationError,
            ),
          ),
        );
        expect(rpcCalled, isFalse);
      },
    );

    test(
      'maps CHAT_REQUEST_CONFLICT and CHAT_CONVERSATION_EXPIRED through ChatbotRepositoryImpl',
      () async {
        var mode = 'conflict';
        final dataSource = ServerpodChatbotDataSource.fromRpc(
          sendMessageRpc: (message, conversationId, clientRequestId) async {
            if (mode == 'conflict') {
              throw AppException(
                code: 'CHAT_REQUEST_CONFLICT',
                message: 'Request ID đã được sử dụng cho yêu cầu khác.',
              );
            }
            throw AppException(
              code: 'CHAT_CONVERSATION_EXPIRED',
              message: 'Hội thoại đã hết hạn. Hãy bắt đầu hội thoại mới.',
            );
          },
        );
        final repository = ChatbotRepositoryImpl(dataSource: dataSource);

        await expectLater(
          () => repository.sendMessage(
            message: 'Câu hỏi xung đột',
            clientRequestId: 'dup-req-1',
          ),
          throwsA(
            isA<ChatbotRepositoryException>()
                .having(
                  (e) => e.code,
                  'code',
                  ChatbotFailureCode.validationError,
                )
                .having((e) => e.isRetryable, 'isRetryable', isFalse),
          ),
        );

        mode = 'expired';
        await expectLater(
          () => repository.sendMessage(
            message: 'Câu hỏi hội thoại hết hạn',
            conversationId: '101',
            clientRequestId: 'exp-req-2',
          ),
          throwsA(
            isA<ChatbotRepositoryException>()
                .having(
                  (e) => e.code,
                  'code',
                  ChatbotFailureCode.conversationNotFound,
                )
                .having((e) => e.isRetryable, 'isRetryable', isFalse),
          ),
        );
      },
    );

    test(
      'returns empty conversation and message pages in single-session mode',
      () async {
        final dataSource = ServerpodChatbotDataSource.fromRpc(
          sendMessageRpc: (_, _, _) async =>
              ChatbotReplyDto(conversationId: 1, answer: 'OK'),
        );

        final convPage = await dataSource.getConversations();
        expect(convPage.conversations, isEmpty);
        expect(convPage.total, 0);
        expect(convPage.hasMore, isFalse);

        final msgPage = await dataSource.getMessages(conversationId: '101');
        expect(msgPage.messages, isEmpty);
        expect(msgPage.hasMore, isFalse);
      },
    );
  });
}
