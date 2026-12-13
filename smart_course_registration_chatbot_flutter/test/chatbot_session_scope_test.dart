import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/smart_course_app.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/chat/chatbot_figma_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/chat/chatbot_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/chat/chatbot_session_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/chat/data/chatbot_repository_impl.dart';
import 'package:smart_course_registration_chatbot_flutter/features/chat/data/serverpod_chatbot_data_source.dart';
import 'package:smart_course_registration_chatbot_flutter/features/chat/domain/chatbot_response.dart';
import 'package:smart_course_registration_chatbot_flutter/features/chat/presentation/chatbot_controller.dart';

import 'helpers/chatbot_test_support.dart';

class _FakeF01AuthGateway implements F01AuthGateway {
  F01User? currentUser;

  @override
  Future<F01User> getCurrentUser() async {
    final user = currentUser;
    if (user == null) {
      throw const F01NotSignedInException();
    }
    return user;
  }

  @override
  Future<F01User> signIn(String email, String password) async {
    final user = F01User(
      accountId: email.contains('sv2') ? 202 : 101,
      role: F01Role.student,
      status: 'active',
      studentCode: email.contains('sv2') ? '23110002' : '23110001',
    );
    currentUser = user;
    return user;
  }

  @override
  Future<void> signOut() async {
    currentUser = null;
  }
}

Future<void> _openChatbotFromDrawer(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
  await tester.pumpAndSettle();
  final item = find.byKey(const ValueKey('drawer-chatbot'));
  await tester.ensureVisible(item);
  await tester.pumpAndSettle();
  await tester.tap(item);
  await tester.pumpAndSettle();
}

void main() {
  final textInput = find.byKey(const Key('chatbot_question_input'));
  final sendButton = find.byKey(const Key('chatbot_send_button'));
  final resetButton = find.byKey(const Key('chatbot_new_conversation_button'));
  final backButton = find.byKey(const Key('chatbot_back_button'));

  group('Multi-turn conversationId, UUID v4 clientRequestId & retry triple', () {
    test(
      'turn 1 sends conversationId = null, stores reply.conversationId = 101, turn 2 sends 101 with new UUID v4, and retry reuses exact (message, conversationId, clientRequestId)',
      () async {
        final recordedCalls =
            <({String message, int? conversationId, String clientRequestId})>[];
        var shouldFailSecondTurnFirstAttempt = true;

        final dataSource = ServerpodChatbotDataSource.fromRpc(
          sendMessageRpc: (message, conversationId, clientRequestId) async {
            recordedCalls.add((
              message: message,
              conversationId: conversationId,
              clientRequestId: clientRequestId,
            ));
            if (recordedCalls.length == 2 && shouldFailSecondTurnFirstAttempt) {
              shouldFailSecondTurnFirstAttempt = false;
              throw AppException(
                code: 'AI_TIMEOUT',
                message: 'Ollama phản hồi quá lâu.',
              );
            }
            return ChatbotReplyDto(
              conversationId: 101,
              answer: 'Trả lời cho: $message (lần gọi ${recordedCalls.length})',
            );
          },
        );
        final repository = ChatbotRepositoryImpl(dataSource: dataSource);
        final controller = ChatbotController(repository: repository);
        addTearDown(controller.dispose);
        await controller.initialize();

        // 1. Câu hỏi đầu tiên: conversationId = null
        await controller.sendMessage('Ngành CNTT học những môn nào ở kỳ 1?');
        expect(recordedCalls, hasLength(1));
        expect(recordedCalls[0].conversationId, isNull);
        expect(recordedCalls[0].clientRequestId.length, 36);
        expect(controller.state.activeConversationId, '101');
        expect(controller.state.messages, hasLength(2));

        // 2. Câu hỏi thứ hai (lần thử đầu gặp lỗi AI_TIMEOUT): gửi conversationId = 101 và request ID mới
        await controller.sendMessage('Môn đó có mấy tín chỉ?');
        expect(recordedCalls, hasLength(2));
        expect(recordedCalls[1].conversationId, 101);
        expect(
          recordedCalls[1].clientRequestId,
          isNot(recordedCalls[0].clientRequestId),
        );
        expect(controller.state.sendError, isNotNull);
        expect(controller.state.sendError!.isRetryable, isTrue);
        // Không thêm bubble bị lỗi khi request thất bại
        expect(controller.state.messages, hasLength(2));

        // 3. Bấm Retry: BẮT BUỘC giữ nguyên (message, conversationId = 101, clientRequestId)
        await controller.retrySendMessage();
        expect(recordedCalls, hasLength(3));
        expect(recordedCalls[2].message, recordedCalls[1].message);
        expect(recordedCalls[2].conversationId, 101);
        expect(
          recordedCalls[2].clientRequestId,
          recordedCalls[1].clientRequestId,
        );
        expect(controller.state.sendError, isNull);
        // Không thêm trùng bubble tin nhắn
        expect(controller.state.messages, hasLength(4));

        // 4. Tin nhắn mới tiếp theo phải có clientRequestId mới
        await controller.sendMessage('Còn môn điều kiện tiên quyết thì sao?');
        expect(recordedCalls, hasLength(4));
        expect(recordedCalls[3].conversationId, 101);
        expect(
          recordedCalls[3].clientRequestId,
          isNot(recordedCalls[2].clientRequestId),
        );
        expect(controller.state.messages, hasLength(6));

        // 5. Reset xóa conversationId về null, câu tiếp theo gửi conversationId = null
        controller.resetConversationInMemory();
        expect(controller.state.activeConversationId, isNull);
        expect(controller.state.messages, isEmpty);

        await controller.sendMessage('Câu hỏi mới sau khi reset');
        expect(recordedCalls, hasLength(5));
        expect(recordedCalls[4].conversationId, isNull);
      },
    );

    test(
      'resetConversationInMemory clears messages, sending state, conversationId, and ignores late responses',
      () async {
        final completer = Completer<ChatbotSendMessageResult>();
        final repository = TestChatbotRepository();
        repository.onSendMessage =
            ({
              required message,
              conversationId,
              clientRequestId,
            }) => completer.future;

        final controller = ChatbotController(repository: repository);
        addTearDown(controller.dispose);
        await controller.initialize();

        final sendFuture = controller.sendMessage('Câu hỏi đang chờ AI');
        expect(controller.state.isSending, isTrue);

        // Người dùng bấm Reset trong lúc request vẫn đang chờ
        controller.resetConversationInMemory();
        expect(controller.state.isSending, isFalse);
        expect(controller.state.messages, isEmpty);
        expect(controller.state.activeConversationId, isNull);

        // Phản hồi trễ từ request cũ hoàn tất (trả về conversationId '101')
        completer.complete(
          testSendResult('101', message: 'Câu hỏi đang chờ AI'),
        );
        await sendFuture;

        // Phản hồi trễ không được phép cập nhật activeConversationId hay tin nhắn
        expect(controller.state.messages, isEmpty);
        expect(controller.state.activeConversationId, isNull);
        expect(controller.state.isSending, isFalse);
      },
    );

    test(
      'disposed controller during pending AI request does not throw',
      () async {
        final completer = Completer<ChatbotSendMessageResult>();
        final repository = TestChatbotRepository();
        repository.onSendMessage =
            ({
              required message,
              conversationId,
              clientRequestId,
            }) => completer.future;

        final controller = ChatbotController(repository: repository);
        await controller.initialize();

        final sendFuture = controller.sendMessage(
          'Câu hỏi trước khi đăng xuất',
        );
        expect(controller.state.isSending, isTrue);

        controller.dispose();
        completer.complete(
          testSendResult(
            'disposed-conv',
            message: 'Câu hỏi trước khi đăng xuất',
          ),
        );
        await sendFuture;

        expect(controller.state.messages, isEmpty);
      },
    );
  });

  group('ChatbotSessionScope & Navigation / Auth lifecycle', () {
    testWidgets(
      'preserves messages and real conversationId across screen navigation, and resets conversationId to null on reset',
      (tester) async {
        final recordedConversationIds = <int?>[];
        var callCount = 0;
        final dataSource = ServerpodChatbotDataSource.fromRpc(
          sendMessageRpc: (message, conversationId, clientRequestId) async {
            callCount += 1;
            recordedConversationIds.add(conversationId);
            return ChatbotReplyDto(
              conversationId: 101,
              answer: 'Phản hồi AI lần $callCount cho: $message',
            );
          },
        );
        final repository = ChatbotRepositoryImpl(dataSource: dataSource);

        final gateway = _FakeF01AuthGateway()
          ..currentUser = const F01User(
            accountId: 101,
            role: F01Role.student,
            status: 'active',
            studentCode: '23110001',
          );

        await tester.pumpWidget(
          ChatbotRepositoryScope(
            repository: repository,
            child: SmartCourseApp(f01Gateway: gateway),
          ),
        );
        await tester.pumpAndSettle();

        // Mở Chatbot qua Drawer của Student.
        await _openChatbotFromDrawer(tester);

        // Gửi tin nhắn AI lượt 1 -> gửi conversationId = null, nhận về 101
        await tester.enterText(textInput, 'Tôi nên học môn nào?');
        await tester.tap(sendButton);
        await tester.pumpAndSettle();
        expect(recordedConversationIds, [null]);
        expect(
          find.text('Phản hồi AI lần 1 cho: Tôi nên học môn nào?'),
          findsOneWidget,
        );

        // Quay về Dashboard rồi mở lại Chatbot: hội thoại và conversationId = 101 vẫn giữ nguyên
        expect(backButton, findsNothing);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<Text>(find.byKey(const ValueKey('shared-header-title')))
              .data,
          'TỔNG QUAN',
        );

        await _openChatbotFromDrawer(tester);
        expect(find.text('Tôi nên học môn nào?'), findsOneWidget);

        // Gửi tin nhắn lượt 2 sau khi quay lại màn hình -> gửi conversationId = 101
        await tester.enterText(textInput, 'Môn đó học kỳ mấy?');
        await tester.tap(sendButton);
        await tester.pumpAndSettle();
        expect(recordedConversationIds, [null, 101]);

        // Bấm nút reset: xóa hội thoại và conversationId trong RAM
        await tester.tap(resetButton);
        await tester.pumpAndSettle();
        expect(find.text('Tôi nên học môn nào?'), findsNothing);
        expect(find.byKey(const Key('chatbot_empty_state')), findsOneWidget);

        // Gửi câu hỏi sau khi reset (đóng SnackBar thông báo trước hoặc submit từ bàn phím) -> gửi conversationId = null
        ScaffoldMessenger.of(tester.element(textInput)).clearSnackBars();
        await tester.pumpAndSettle();
        await tester.enterText(textInput, 'Câu hỏi mới sau reset');
        await tester.tap(sendButton);
        await tester.pumpAndSettle();
        expect(recordedConversationIds, [null, 101, null]);
      },
    );

    testWidgets(
      'signing out clears RAM conversation & conversationId, prevents late AI response from leaking, and starts next login with conversationId = null',
      (tester) async {
        final pendingCompleter = Completer<ChatbotReplyDto>();
        final recordedConversationIds = <int?>[];
        var callIndex = 0;
        final dataSource = ServerpodChatbotDataSource.fromRpc(
          sendMessageRpc: (message, conversationId, clientRequestId) {
            callIndex += 1;
            recordedConversationIds.add(conversationId);
            if (callIndex == 1) {
              return Future.value(
                ChatbotReplyDto(
                  conversationId: 101,
                  answer: 'Trả lời lượt 1 của phiên cũ',
                ),
              );
            }
            if (callIndex == 2) {
              return pendingCompleter.future;
            }
            return Future.value(
              ChatbotReplyDto(
                conversationId: 202,
                answer: 'Trả lời của phiên mới',
              ),
            );
          },
        );
        final repository = ChatbotRepositoryImpl(dataSource: dataSource);
        final gateway = _FakeF01AuthGateway()
          ..currentUser = const F01User(
            accountId: 101,
            role: F01Role.student,
            status: 'active',
            studentCode: '23110001',
          );

        await tester.pumpWidget(
          ChatbotRepositoryScope(
            repository: repository,
            child: SmartCourseApp(f01Gateway: gateway),
          ),
        );
        await tester.pumpAndSettle();

        // Mở Chatbot và gửi lượt 1 thành công (nhận conversationId = 101)
        await _openChatbotFromDrawer(tester);

        await tester.enterText(textInput, 'Câu hỏi phiên 1');
        await tester.tap(sendButton);
        await tester.pumpAndSettle();
        expect(recordedConversationIds, [null]);
        expect(find.text('Trả lời lượt 1 của phiên cũ'), findsOneWidget);

        // Gửi lượt 2 (gửi conversationId = 101) nhưng AI chưa trả về ngay
        await tester.enterText(textInput, 'Câu hỏi treo khi đăng xuất');
        await tester.tap(sendButton);
        await tester.pump();
        expect(recordedConversationIds, [null, 101]);
        expect(
          find.byKey(const Key('chatbot_sending_indicator')),
          findsOneWidget,
        );

        // Quay lại Dashboard và Đăng xuất ngay trong lúc request lượt 2 đang chờ
        expect(backButton, findsNothing);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('dashboard-sign-out')));
        await tester.pumpAndSettle();

        // Đã về màn hình đăng nhập
        expect(find.byKey(const ValueKey('login-submit')), findsOneWidget);

        // Đăng nhập lại (cùng tài khoản sv1@ou.edu.vn)
        await tester.enterText(
          find.byKey(const ValueKey('login-username')),
          'sv1@ou.edu.vn',
        );
        await tester.enterText(
          find.byKey(const ValueKey('login-password')),
          'secret123',
        );
        await tester.tap(find.byKey(const ValueKey('login-submit')));
        await tester.pumpAndSettle();

        // Phản hồi trễ của phiên cũ hoàn tất SAU khi đã đăng nhập phiên mới
        pendingCompleter.complete(
          ChatbotReplyDto(
            conversationId: 101,
            answer: 'Phản hồi trễ từ phiên cũ',
          ),
        );
        await tester.pumpAndSettle();

        // Mở lại Chatbot ở phiên mới: phải hoàn toàn trống và bắt đầu với conversationId = null
        await _openChatbotFromDrawer(tester);

        expect(find.byKey(const Key('chatbot_empty_state')), findsOneWidget);
        expect(find.text('Câu hỏi phiên 1'), findsNothing);
        expect(find.text('Phản hồi trễ từ phiên cũ'), findsNothing);

        // Gửi câu hỏi đầu tiên của phiên mới -> phải gửi conversationId = null, KHÔNG dùng 101 của phiên trước
        await tester.enterText(textInput, 'Câu hỏi mới ở phiên đăng nhập mới');
        await tester.tap(sendButton);
        await tester.pumpAndSettle();
        expect(recordedConversationIds, [null, 101, null]);
        expect(find.text('Trả lời của phiên mới'), findsOneWidget);
      },
    );

    testWidgets(
      'direct ChatbotSessionScope swaps controller on account change',
      (tester) async {
        final repository = TestChatbotRepository();
        String? sessionKey = 'user-1';

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return ChatbotRepositoryScope(
                repository: repository,
                child: ChatbotSessionScope(
                  sessionKey: sessionKey,
                  isSimulatedSource: false,
                  child: MaterialApp(
                    home: Column(
                      children: [
                        TextButton(
                          key: const Key('switch_session_button'),
                          onPressed: () =>
                              setState(() => sessionKey = 'user-2'),
                          child: const Text('Đổi tài khoản'),
                        ),
                        const Expanded(child: ChatbotFigmaScreen()),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(textInput, 'Tin nhắn user 1');
        await tester.tap(sendButton);
        await tester.pumpAndSettle();
        expect(find.text('Tin nhắn user 1'), findsOneWidget);

        await tester.tap(find.byKey(const Key('switch_session_button')));
        await tester.pumpAndSettle();

        expect(find.text('Tin nhắn user 1'), findsNothing);
        expect(find.byKey(const Key('chatbot_empty_state')), findsOneWidget);
      },
    );
  });
}
