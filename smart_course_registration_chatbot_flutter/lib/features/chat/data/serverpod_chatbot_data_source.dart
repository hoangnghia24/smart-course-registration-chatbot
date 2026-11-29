import 'dart:math';

import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../domain/chatbot_conversation.dart';
import '../domain/chatbot_message.dart' as domain;
import '../domain/chatbot_repository_exception.dart';
import '../domain/chatbot_response.dart';
import 'chatbot_data_source.dart';
import 'chatbot_data_source_exception.dart';
import 'chatbot_error_mapper.dart';

/// Chữ ký RPC mới tương ứng với `client.chatbot.sendMessage`.
typedef ChatbotSendMessageRpc = Future<ChatbotReplyDto> Function(
  String message,
  int? conversationId,
  String clientRequestId,
);

/// Sinh UUID v4 hợp lệ (36 ký tự, nằm trong giới hạn 1..128 ký tự của Backend)
/// mà không cần thêm dependency bên ngoài.
String generateChatbotRequestUuidV4([Random? random]) {
  final rng = _resolveRandom(random);
  final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
  // RFC 4122 version 4
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  // RFC 4122 variant 1
  bytes[8] = (bytes[8] & 0x3f) | 0x80;

  String hex(int byte) => byte.toRadixString(16).padLeft(2, '0');
  final b = bytes.map(hex).toList(growable: false);
  return '${b[0]}${b[1]}${b[2]}${b[3]}-'
      '${b[4]}${b[5]}-'
      '${b[6]}${b[7]}-'
      '${b[8]}${b[9]}-'
      '${b[10]}${b[11]}${b[12]}${b[13]}${b[14]}${b[15]}';
}

Random _resolveRandom(Random? provided) {
  if (provided != null) return provided;
  try {
    return Random.secure();
  } on UnsupportedError {
    return Random();
  }
}

/// Adapter kết nối FE-08 với `EndpointChatbot` của Serverpod theo hợp đồng API mới.
///
/// Đặc điểm:
/// - `client.chatbot.sendMessage(message, conversationId, clientRequestId)`
///   trả về `Future<ChatbotReplyDto>` gồm `int conversationId` và `String answer`.
/// - Adapter hoàn toàn **stateless** đối với `conversationId` (không lưu
///   `conversationId` trong singleton adapter dùng chung ở `main.dart`).
///   Trạng thái `activeConversationId` chỉ được lưu trong RAM của
///   `ChatbotController` thuộc phiên đăng nhập hiện tại (`ChatbotSessionScope`).
/// - Không gửi ID RAM cục bộ lên Server: `conversationId == null` ở lượt đầu
///   sẽ gửi `null`; khi Backend trả về `reply.conversationId` (ví dụ `101`),
///   Controller lưu `'101'` và ở lượt sau adapter parse thành `101` gửi lên Server.
/// - Không tự tạo dữ liệu học vụ, nguồn trích dẫn (`sources`), học phần liên quan
///   (`relatedCourses`) hay trạng thái căn cứ (`evidenceStatus`).
class ServerpodChatbotDataSource implements ChatbotDataSource {
  ServerpodChatbotDataSource(
    Client client, {
    DateTime Function()? clock,
    String Function()? requestIdGenerator,
  }) : this.fromRpc(
          sendMessageRpc: client.chatbot.sendMessage,
          clock: clock,
          requestIdGenerator: requestIdGenerator,
        );

  ServerpodChatbotDataSource.fromRpc({
    required ChatbotSendMessageRpc sendMessageRpc,
    DateTime Function()? clock,
    String Function()? requestIdGenerator,
  })  : _sendMessageRpc = sendMessageRpc,
        _clock = clock ?? DateTime.now,
        _requestIdGenerator =
            requestIdGenerator ?? generateChatbotRequestUuidV4;

  /// Tiền tố phân biệt ID nháp trong RAM của Flutter (nếu có) với ID số của PostgreSQL.
  static const String localSessionConversationPrefix = 'local-ram-session-';

  final ChatbotSendMessageRpc _sendMessageRpc;
  final DateTime Function() _clock;
  final String Function() _requestIdGenerator;

  int _localMessageSequence = 0;

  /// Phân tích `conversationId` ở tầng domain sang `int?` của PostgreSQL.
  ///
  /// - Trả về `null` nếu là `null` hoặc là ID phiên RAM cục bộ (`local-ram-session-*`).
  /// - Trả về `int` dương nếu chuỗi là số nguyên dương hợp lệ từ `ChatbotReplyDto.conversationId`.
  /// - Ném lỗi `validationError` nếu truyền ID không hợp lệ để không gửi ID giả.
  static int? resolveBackendConversationId(String? conversationId) {
    if (conversationId == null) return null;
    final trimmed = conversationId.trim();
    if (trimmed.isEmpty) {
      throw const ChatbotDataSourceException(
        code: ChatbotFailureCode.validationError,
        message: 'Mã hội thoại không hợp lệ.',
      );
    }
    if (trimmed.startsWith(localSessionConversationPrefix)) {
      return null;
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0) {
      throw const ChatbotDataSourceException(
        code: ChatbotFailureCode.validationError,
        message: 'Mã hội thoại không hợp lệ.',
      );
    }
    return parsed;
  }

  /// Chuẩn hóa và kiểm tra `clientRequestId` (bắt buộc 1..128 ký tự theo hợp đồng mới).
  String _resolveClientRequestId(String? clientRequestId) {
    final candidate =
        (clientRequestId == null || clientRequestId.trim().isEmpty)
            ? _requestIdGenerator().trim()
            : clientRequestId.trim();
    if (candidate.isEmpty || candidate.length > 128) {
      throw const ChatbotDataSourceException(
        code: ChatbotFailureCode.validationError,
        message: 'Request ID phải có từ 1 đến 128 ký tự.',
      );
    }
    return candidate;
  }

  @override
  Future<ChatbotSendMessageResult> sendMessage({
    required String message,
    String? conversationId,
    String? clientRequestId,
  }) async {
    final normalizedMessage = message.trim();
    if (normalizedMessage.isEmpty || normalizedMessage.runes.length > 2000) {
      throw const ChatbotDataSourceException(
        code: ChatbotFailureCode.validationError,
        message: 'Tin nhắn phải có từ 1 đến 2000 ký tự.',
      );
    }

    final backendConversationId = resolveBackendConversationId(conversationId);
    final resolvedRequestId = _resolveClientRequestId(clientRequestId);

    late final ChatbotReplyDto reply;
    try {
      reply = await _sendMessageRpc(
        normalizedMessage,
        backendConversationId,
        resolvedRequestId,
      );
    } catch (error) {
      throw mapChatbotDataSourceError(error);
    }

    if (reply.conversationId <= 0) {
      throw const ChatbotDataSourceException(
        code: ChatbotFailureCode.aiUnavailable,
        message: 'Máy chủ trả về mã hội thoại không hợp lệ.',
        isRetryable: false,
      );
    }

    final answer = reply.answer.trim();
    if (answer.isEmpty) {
      throw const ChatbotDataSourceException(
        code: ChatbotFailureCode.aiUnavailable,
        message: 'Trợ lý AI chưa trả về nội dung hợp lệ.',
        isRetryable: false,
      );
    }

    final now = _clock();
    final savedConversationId = '${reply.conversationId}';

    final userMessageId = 'local-msg-${++_localMessageSequence}';
    final assistantMessageId = 'local-msg-${++_localMessageSequence}';

    final userMessage = domain.ChatbotMessage(
      id: userMessageId,
      conversationId: savedConversationId,
      role: domain.ChatbotMessageRole.user,
      content: normalizedMessage,
      createdAt: now,
    );

    final assistantMessage = domain.ChatbotMessage(
      id: assistantMessageId,
      conversationId: savedConversationId,
      role: domain.ChatbotMessageRole.assistant,
      content: answer,
      createdAt: now,
    );

    final conversation = ChatbotConversation(
      id: savedConversationId,
      title: _buildTitle(normalizedMessage),
      createdAt: now,
      updatedAt: now,
      messageCount: 2,
      lastMessagePreview: answer,
    );

    return ChatbotSendMessageResult(
      conversation: conversation,
      userMessage: userMessage,
      assistantMessage: assistantMessage,
    );
  }

  @override
  Future<ChatbotConversationPage> getConversations({
    int page = 1,
    int pageSize = 20,
  }) async {
    if (page < 1 || pageSize < 1) {
      throw const ChatbotDataSourceException(
        code: ChatbotFailureCode.validationError,
        message: 'Tham số phân trang không hợp lệ.',
      );
    }
    return ChatbotConversationPage(
      conversations: const [],
      page: page,
      pageSize: pageSize,
      total: 0,
      hasMore: false,
    );
  }

  @override
  Future<ChatbotMessagePage> getMessages({
    required String conversationId,
    String? cursor,
    int limit = 30,
  }) async {
    if (conversationId.trim().isEmpty || limit < 1) {
      throw const ChatbotDataSourceException(
        code: ChatbotFailureCode.validationError,
        message: 'Tham số truy vấn lịch sử tin nhắn không hợp lệ.',
      );
    }
    return ChatbotMessagePage(
      conversationId: conversationId.trim(),
      messages: const [],
      hasMore: false,
      nextCursor: null,
    );
  }

  @override
  Future<void> deleteConversation({
    required String conversationId,
  }) async {
    if (conversationId.trim().isEmpty) {
      throw const ChatbotDataSourceException(
        code: ChatbotFailureCode.validationError,
        message: 'Mã hội thoại không được để trống.',
      );
    }
  }

  static String _buildTitle(String message) {
    const maxTitleLength = 80;
    final characters = message.runes.toList(growable: false);
    if (characters.length <= maxTitleLength) return message;
    return '${String.fromCharCodes(characters.take(maxTitleLength))}…';
  }
}
