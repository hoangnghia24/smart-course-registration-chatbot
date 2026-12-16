import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/chatbot_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/services/ai/ai_service.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:test/test.dart';

void main() {
  test('limits chatbot scope to course selection and registration', () async {
    late Map<String, dynamic> requestBody;
    final service = AiService(
      client: MockClient((request) async {
        requestBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'message': {'content': 'Câu trả lời học vụ'},
            }),
          ),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    await service.generateAnswer(
      'Tại sao nên chọn học phần này?',
      '[CNTT 2023] Học phần kiểm thử',
    );

    final messages = requestBody['messages'] as List;
    final systemPrompt =
        (messages.first as Map<String, dynamic>)['content'] as String;
    expect(systemPrompt, contains('PHẠM VI DUY NHẤT'));
    expect(systemPrompt, contains('Không tư vấn nghề nghiệp'));
    expect(systemPrompt, contains('Không hỏi sinh viên muốn làm nghề gì'));
    expect(systemPrompt, contains('hướng dẫn đăng ký'));
    expect(systemPrompt, contains('Giải thích vì sao nên chọn'));
  });
  test('rewrites follow-up and forwards history to the answer model', () async {
    final requests = <Map<String, dynamic>>[];
    final service = AiService(
      client: MockClient((request) async {
        requests.add(jsonDecode(request.body) as Map<String, dynamic>);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'message': {
                'content': requests.length == 1
                    ? 'Môn Cơ sở dữ liệu có tiên quyết gì?'
                    : 'Câu trả lời học vụ',
              },
            }),
          ),
          200,
        );
      }),
    );
    final history = [
      ChatbotMessage(
        conversationId: 1,
        role: ChatbotMessageRole.user,
        content: 'Môn Cơ sở dữ liệu có bao nhiêu tín chỉ?',
        createdAt: DateTime.utc(2026),
      ),
      ChatbotMessage(
        conversationId: 1,
        role: ChatbotMessageRole.assistant,
        content: 'Thông tin tín chỉ',
        createdAt: DateTime.utc(2026),
      ),
    ];
    final query = await service.rewriteRetrievalQuery(
      'Môn đó có tiên quyết gì?',
      history,
    );
    expect(query, 'Môn Cơ sở dữ liệu có tiên quyết gì?');
    await service.generateAnswer(
      'Môn đó có tiên quyết gì?',
      'RAG mới',
      history: history,
    );
    for (final request in requests) {
      final messages = request['messages'] as List;
      expect(messages.map((m) => m['role']).toList(), [
        'system',
        'user',
        'assistant',
        'user',
      ]);
    }
    expect(
      (requests.last['messages'] as List).last['content'],
      contains('RAG mới'),
    );
    // Cùng num_ctx để Ollama không nạp lại model giữa hai request.
    expect(
      requests.map((r) => (r['options'] as Map)['num_ctx']).toSet(),
      {AiService.chatContextSize},
    );
  });

  test('skips the rewrite call for standalone questions', () async {
    var calls = 0;
    final service = AiService(
      client: MockClient((request) async {
        calls++;
        return http.Response('{}', 500);
      }),
    );
    final history = [
      ChatbotMessage(
        conversationId: 1,
        role: ChatbotMessageRole.user,
        content: 'Môn Cơ sở dữ liệu có bao nhiêu tín chỉ?',
        createdAt: DateTime.utc(2026),
      ),
    ];
    const question = 'Học phần Mạng máy tính có điều kiện tiên quyết gì?';
    expect(await service.rewriteRetrievalQuery(question, history), question);
    expect(calls, 0);
  });

  test('detects follow-up questions that need rewriting', () {
    for (final question in [
      'Môn đó có tiên quyết gì?',
      'Còn ngành ATTT khóa 2026 thì sao?',
      'Tại sao tôi chưa thể học môn Cơ sở dữ liệu?',
      'Nếu tôi chỉ muốn học 18 tín chỉ thì sao?',
      'Hãy lập lộ trình cho hai học kỳ tiếp theo.',
      'mon do co tien quyet gi vay ban oi',
      'Kỳ 3?',
    ]) {
      expect(AiService.needsRewrite(question), isTrue, reason: question);
    }
    for (final question in [
      'Học phần Mạng máy tính có điều kiện tiên quyết gì?',
      'Tôi đã hoàn thành những môn nào trong chương trình?',
      'Ngành CNTT khóa 2023 học kỳ 5 gồm những học phần gì?',
    ]) {
      expect(AiService.needsRewrite(question), isFalse, reason: question);
    }
  });

  test('grade questions use the personal advisory path', () {
    for (final question in [
      'Tôi đã rớt những môn nào?',
      'Cho mình xem bảng điểm',
      'Điểm môn Cơ sở dữ liệu của tôi là bao nhiêu?',
      'Kết quả học tập kỳ trước thế nào?',
      'Mình đã học xong những môn nào?',
      'Em đã qua môn Lập trình C chưa?',
      'môn tôi có điểm cao nhất',
      'Những môn có điểm dưới 5',
      'Tôi học ngành gì?',
      'Chuyên ngành của mình là gì?',
      'Mình thuộc khoa nào?',
      'Kỳ này tôi đang học những môn nào?',
      'Các môn học của tôi',
      'Kỳ này đang mở những môn nào?',
      'Đợt 2 có lớp nào còn chỗ?',
      'Khi nào mở đăng ký học phần?',
    ]) {
      expect(
        ChatbotEndpoint.isPersonalAdvisory(question, const []),
        isTrue,
        reason: question,
      );
    }
    for (final question in [
      'Ngành CNTT khóa 2023 học kỳ 5 gồm những học phần gì?',
      'Học phần Mạng máy tính có điều kiện tiên quyết gì?',
    ]) {
      expect(
        ChatbotEndpoint.isPersonalAdvisory(question, const []),
        isFalse,
        reason: question,
      );
    }
  });

  test('answer cache normalizes keys and evicts the oldest entry', () {
    final cache = AnswerCache(maxEntries: 2);
    expect(
      AnswerCache.normalize('  Kỳ 5   học gì? '),
      AnswerCache.normalize('kỳ 5 học gì'),
    );
    cache.put('a', '1');
    cache.put('b', '2');
    expect(cache.get('a'), '1'); // a vừa dùng, b là cũ nhất.
    cache.put('c', '3');
    expect(cache.get('b'), isNull);
    expect(cache.get('a'), '1');
    expect(cache.get('c'), '3');
  });

  test('answer length stays bounded', () async {
    late Map<String, dynamic> body;
    final service = AiService(
      client: MockClient((request) async {
        body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'message': {'content': 'ok'},
            }),
          ),
          200,
        );
      }),
    );
    await service.generateAnswer('Kỳ 5 học gì?', 'RAG');
    expect((body['options'] as Map)['num_predict'], lessThanOrEqualTo(450));
  });
}
