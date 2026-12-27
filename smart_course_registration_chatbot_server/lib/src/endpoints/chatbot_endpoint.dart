import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/ai/ai_service.dart';
import '../services/ai/chatbot_conversation_rules.dart';
import '../services/ai/rag_service.dart';
import '../services/academic_advisory_service.dart';
import '../services/academic_question_service.dart';
import '../services/chatbot_scope_rules.dart';
import '../services/registration_plan_rules.dart';
import '../services/student_question_service.dart';

typedef ChatbotAnswerGenerator =
    Future<String> Function(
      Session session,
      String message,
      List<ChatbotMessage> history,
    );

class ChatbotEndpoint extends Endpoint {
  ChatbotEndpoint({ChatbotAnswerGenerator? answerGenerator})
    : _answerGenerator = answerGenerator;

  final ChatbotAnswerGenerator? _answerGenerator;

  /// Câu trả lời cho câu hỏi CTĐT chung, dùng lại giữa các sinh viên cùng
  /// ngành và khóa. Dữ liệu RAG chỉ đổi khi khởi động lại server.
  static final answerCache = AnswerCache(maxEntries: 200);

  static Future<String> _generateAnswer(
    Session session,
    String question,
    int studentId,
    List<ChatbotMessage> history,
  ) async {
    final student = await Student.db.findById(session, studentId);

    // Dữ liệu của sinh viên khác, yêu cầu thao tác thay, học phí: trả lời cố
    // định, không đọc dữ liệu và không gọi LLM.
    final outOfScope = ChatbotScopeRules.answer(
      question,
      studentCode: student?.studentCode,
    );
    if (outOfScope != null) return outOfScope;

    // Vào chuyên ngành cần gì, điểm trung bình và xếp loại từng học kỳ.
    final academicResult = student == null
        ? null
        : await AcademicQuestionService.answer(session, student, question);
    if (academicResult != null) return academicResult;

    // Câu hỏi chỉ liệt kê điểm/kết quả: backend tự trả lời, không gọi LLM.
    StudentAcademicContext? academic;
    if (student != null &&
        isPersonalAdvisory(question, const []) &&
        AcademicAdvisoryService.isGradeListQuestion(question) &&
        !StudentQuestionService.asksRemainingCourses(question) &&
        !AiService.refersToHistory(question)) {
      academic = await AcademicAdvisoryService.getStudentAcademicContext(
        session,
        student,
      );
      final quick = academic == null
          ? null
          : AcademicAdvisoryService.quickGradeAnswer(academic, question);
      if (quick != null) return quick;
    }

    // Tín chỉ còn thiếu/đã tích lũy: backend đã tính sẵn, LLM dễ đọc nhầm số.
    if (student != null &&
        AcademicAdvisoryService.isCreditBalanceQuestion(question)) {
      academic ??= await AcademicAdvisoryService.getStudentAcademicContext(
        session,
        student,
      );
      final credits = academic == null
          ? null
          : AcademicAdvisoryService.creditBalanceAnswer(academic.progress);
      if (credits != null) return credits;
    }

    // Môn học trước, lớp còn chỗ, môn đang đăng ký, điều kiện đăng ký: đáp án
    // nằm trong database nên trả lời thẳng, không để LLM diễn đạt lại.
    final factual = student == null
        ? null
        : await StudentQuestionService.answerFollowUp(
                session,
                student,
                question,
                history,
              ) ??
              await StudentQuestionService.answer(session, student, question);
    if (factual != null) return factual;

    final retrievalQuery = await AiService.instance.rewriteRetrievalQuery(
      question,
      history,
    );
    // Câu hỏi tiếp theo có thể chỉ rõ môn sau khi LLM viết lại.
    if (student != null && retrievalQuery != question) {
      final followUp = await StudentQuestionService.answer(
        session,
        student,
        retrievalQuery,
      );
      if (followUp != null) return followUp;
    }
    if (isPersonalAdvisory(retrievalQuery, history)) {
      if (student == null) {
        return 'Chưa tìm thấy hồ sơ sinh viên để lập lộ trình học tập.';
      }
      academic ??= await AcademicAdvisoryService.getStudentAcademicContext(
        session,
        student,
      );
      if (academic == null) {
        return 'Chưa đủ dữ liệu chương trình đào tạo để tư vấn lộ trình cá nhân.';
      }
      return _answerPersonalQuestion(
        question,
        retrievalQuery,
        academic,
        history,
      );
    }
    return _answerCurriculumQuestion(
      session,
      question,
      retrievalQuery,
      student,
      history,
    );
  }

  static Future<String> _answerPersonalQuestion(
    String question,
    String retrievalQuery,
    StudentAcademicContext academic,
    List<ChatbotMessage> history,
  ) {
    final target =
        _requestedSemester(retrievalQuery) ??
        AcademicAdvisoryService.defaultTargetSemester(academic, question);
    final advisoryData = AcademicAdvisoryService.buildPromptData(
      academic,
      retrievalQuery,
      targetSemester: target,
      termCount: _asksTwoTerms(retrievalQuery) ? 2 : 1,
      requestedCredits: _requestedCredits(retrievalQuery),
      allowAdvance: RegExp(
        r'học vượt|hoc vuot|học trước|hoc truoc|tốt nghiệp sớm|tot nghiep som|tín chỉ trống|tin chi trong',
      ).hasMatch(retrievalQuery.toLowerCase()),
    );
    return AiService.instance.generateAnswer(
      question,
      advisoryData,
      history: history,
    );
  }

  static Future<String> _answerCurriculumQuestion(
    Session session,
    String question,
    String retrievalQuery,
    Student? student,
    List<ChatbotMessage> history,
  ) async {
    // Ngành/khóa chỉ cần cho câu hỏi CTĐT chung (luồng RAG).
    final versionId = student?.curriculumVersionId;
    final version = versionId == null
        ? null
        : await CurriculumVersion.db.findById(
            session,
            versionId,
          );
    final curriculum = version == null
        ? null
        : await Curriculum.db.findById(session, version.curriculumId);
    final program = _resolveRagProgram(curriculum, student?.studentCode);
    final cohort = _resolveRagCohort(student, version);

    final profile = await _studentProfileHeader(
      session,
      curriculum,
      student,
      version,
      courseFacts: student == null
          ? null
          : await StudentQuestionService.courseFacts(
              session,
              student,
              retrievalQuery,
            ),
    );

    // Chỉ cache câu hỏi mở đầu hội thoại: câu trả lời không phụ thuộc lịch sử.
    // Khóa gồm cả hồ sơ đã gửi cho LLM, nên chỉ sinh viên cùng ngành, khóa,
    // chuyên ngành và học kỳ mới dùng chung câu trả lời.
    final cacheKey = history.isEmpty
        ? '$program|$cohort|${version?.id}|$profile|'
              '${AnswerCache.normalize(retrievalQuery)}'
        : null;
    final cached = cacheKey == null ? null : answerCache.get(cacheKey);
    if (cached != null) return cached;

    final context = await RagService.instance().retrieve(
      retrievalQuery,
      defaultProgram: program,
      defaultCohort: cohort,
    );
    session.log(
      'RAG: program=${program ?? 'unknown'}, cohort=${cohort ?? 'unknown'}, '
      '${context.length} ký tự ngữ cảnh.',
      level: LogLevel.info,
    );

    if (_requiresRagClarification(context) ||
        context == RagService.outOfScopeAnswer) {
      return context;
    }
    final answer = AiService.hideDocumentCohort(
      await AiService.instance.generateAnswer(
        question,
        profile == null ? context : '$profile\n\n$context',
        history: history,
      ),
      question: '$question $retrievalQuery',
    );
    if (cacheKey != null) answerCache.put(cacheKey, answer);
    return answer;
  }

  /// Ngành, khóa, chuyên ngành và học kỳ hiện tại của sinh viên, để LLM biết
  /// CTĐT nào áp dụng và không hỏi lại. Không thêm MSSV, điểm hay môn đã học:
  /// câu trả lời được dùng chung cho mọi sinh viên có cùng dòng hồ sơ này.
  ///
  /// Câu hỏi về môn cụ thể thì thay khóa, chuyên ngành và học kỳ bằng
  /// [courseFacts]: LLM hay gán học kỳ và chuyên ngành của sinh viên cho môn.
  static Future<String?> _studentProfileHeader(
    Session session,
    Curriculum? curriculum,
    Student? student,
    CurriculumVersion? version, {
    required String? courseFacts,
  }) async {
    if (curriculum == null || student == null || version == null) return null;
    final now = DateTime.now().toUtc();
    final specializationId = student.specializationId;
    final (terms, specialization) = await (
      AcademicTerm.db.find(
        session,
        where: (t) => (t.startAt <= now) & (t.endAt >= now),
        orderBy: (t) => t.startAt,
      ),
      specializationId == null
          ? Future<Specialization?>.value(null)
          : Specialization.db.findById(session, specializationId),
    ).wait;
    final term = AcademicAdvisoryService.ongoingTerm(terms, now);
    final semester = term == null
        ? null
        : resolvePlannedSemester(student, version, term);
    final majorName = curriculum.majorName?.trim();
    final major = majorName == null || majorName.isEmpty
        ? curriculum.name
        : majorName;
    final parts = [
      'Ngành của sinh viên: $major (mã ngành ${curriculum.majorCode})',
      'chương trình ${curriculum.name} (${curriculum.code})',
      if (curriculum.trainingType != null) 'hệ ${curriculum.trainingType}',
      if (courseFacts == null) ...[
        if (student.admissionYear case final year?) 'khóa tuyển sinh $year',
        'chuyên ngành: ${specialization?.name ?? 'chưa chọn'}',
        if (semester != null) 'đang ở học kỳ $semester của CTĐT',
      ],
    ];
    return [
      'HỒ SƠ SINH VIÊN (backend): ${parts.join(', ')}.',
      if (courseFacts != null) 'MÔN ĐƯỢC HỎI (backend): $courseFacts',
    ].join('\n');
  }

  /// Câu hỏi cần dữ liệu cá nhân (tiến độ, điểm, lộ trình) của sinh viên.
  static bool isPersonalAdvisory(
    String question,
    List<ChatbotMessage> history,
  ) {
    final q = question.toLowerCase();
    // Bảng điểm/kết quả học tập luôn là dữ liệu của chính sinh viên đăng nhập.
    if (RegExp(
      r'bảng điểm|bang diem|kết quả học tập|ket qua hoc tap|gpa|'
      r'điểm trung bình|diem trung binh|môn nào rớt|mon nao rot|'
      r'rớt môn|rot mon|nợ môn|no mon|có điểm|co diem|'
      r'điểm cao nhất|diem cao nhat|điểm thấp nhất|diem thap nhat|'
      r'điểm (trên|dưới|từ) \d|diem (tren|duoi|tu) \d',
    ).hasMatch(q)) {
      return true;
    }
    // Lớp/môn đang mở và đợt đăng ký chỉ có trong database, không có trong RAG.
    if (AcademicAdvisoryService.isOpenCourseQuestion(q)) return true;
    final personal = RegExp(
      r'\b(tôi|toi|mình|minh|em|của tôi|cua toi)\b',
    ).hasMatch(q);
    // Hồ sơ (ngành, khoa, chuyên ngành, khóa, MSSV) và môn đang học/của mình.
    if (personal &&
        (AcademicAdvisoryService.isProfileQuestion(q) ||
            RegExp(
              r'đang học|dang hoc|(môn|học phần|hoc phan)[^?]{0,20}'
              r'(của|cua) (tôi|toi|mình|minh|em)',
            ).hasMatch(q))) {
      return true;
    }
    final intent = RegExp(
      r'(phải|phai|cần|can) (học|hoc)|(học|hoc) (những |nhung |các |cac )?(môn|mon) (gì|gi|nào|nao)|'
      r'tín chỉ|tin chi|tiến độ|tien do|đã học|da hoc|còn thiếu|con thieu|'
      r'trượt|truot|rớt|học lại|hoc lai|điểm|diem|đậu|qua môn|qua mon|học xong|hoc xong|học vượt|hoc vuot|học trước|hoc truoc|tốt nghiệp sớm|tot nghiep som|'
      r'gợi ý|goi y|đề xuất|de xuat|nen hoc|nên học|đăng ký môn|dang ky mon|lộ trình|lo trinh|'
      r'ưu tiên|uu tien|đủ điều kiện|du dieu kien|chưa học|chua hoc|hoàn thành|hoan thanh|môn bắt buộc|mon bat buoc|chưa thể học|chua the hoc|tiên quyết|tien quyet|đợt 1|đợt 2|dot 1|dot 2',
    ).hasMatch(q);
    if (personal && intent) return true;
    if (RegExp(
          r'kỳ tiếp theo|ky tiep theo|kỳ tới|ky toi|hai học kỳ|hai hoc ky',
        ).hasMatch(q) &&
        personal) {
      return true;
    }
    final followUp = RegExp(
      r'môn đó|mon do|tại sao|tai sao|18 tín chỉ|18 tin chi|chỉ muốn|chi muon|không muốn|khong muon|hai kỳ|2 kỳ',
    ).hasMatch(q);
    if (!followUp) return false;
    return history
        .where((m) => m.role == ChatbotMessageRole.user)
        .toList()
        .reversed
        .take(2)
        .any((m) => isPersonalAdvisory(m.content, const []));
  }

  static int? _requestedSemester(String question) {
    final match = RegExp(
      r'(?:học kỳ|hoc ky|kỳ|ky)\s*(\d{1,2})',
      caseSensitive: false,
    ).firstMatch(question);
    final value = int.tryParse(match?.group(1) ?? '');
    return value != null && value >= 1 && value <= 12 ? value : null;
  }

  static bool _asksTwoTerms(String question) => RegExp(
    r'(?:hai|2)\s*(?:học\s*)?kỳ',
    caseSensitive: false,
  ).hasMatch(question);

  static double? _requestedCredits(String question) {
    if (!RegExp(
      r'chỉ muốn|chi muon|muốn học|muon hoc|đăng ký|dang ky|tối đa|toi da',
      caseSensitive: false,
    ).hasMatch(question)) {
      return null;
    }
    final match = RegExp(
      r'(\d{1,2})\s*(?:tín chỉ|tin chi)',
      caseSensitive: false,
    ).firstMatch(question);
    return double.tryParse(match?.group(1) ?? '');
  }

  static bool _requiresRagClarification(String context) =>
      context.startsWith('Chưa xác định được chương trình') ||
      context.startsWith('Chưa xác định được khóa') ||
      context.startsWith('Câu hỏi đang nhắc đến nhiều chương trình') ||
      context.startsWith('Dữ liệu RAG hiện chỉ hỗ trợ khóa');

  static String? _resolveRagProgram(
    Curriculum? curriculum,
    String? studentCode,
  ) {
    final curriculumCode = curriculum?.code.trim().toUpperCase();
    if (curriculumCode != null) {
      if (const {'CNTT', 'ATTT', 'KTDL', 'CNTT-JP'}.contains(curriculumCode)) {
        return curriculumCode;
      }
      if (curriculumCode.contains('CNTT') &&
          (curriculumCode.contains('JP') || curriculumCode.contains('NHAT'))) {
        return 'CNTT-JP';
      }
    }

    final majorCode = curriculum?.majorCode.trim();
    const programsByMajorCode = {
      '7480201': 'CNTT',
      '7480202': 'ATTT',
      '7480203': 'KTDL',
    };
    final programByMajor = programsByMajorCode[majorCode];
    if (programByMajor != null) return programByMajor;

    final normalizedStudentCode = studentCode?.trim();
    if (normalizedStudentCode != null &&
        RegExp(r'^\d{8}$').hasMatch(normalizedStudentCode) &&
        normalizedStudentCode.substring(2, 5) == '110') {
      return 'CNTT';
    }
    return null;
  }

  static int? _resolveRagCohort(
    Student? student,
    CurriculumVersion? version,
  ) {
    // CTĐT đã gán cho tài khoản quyết định; năm nhập học chỉ dùng khi chưa gán.
    final effectiveYear = version?.effectiveYear;
    if (effectiveYear == 2023 || effectiveYear == 2026) return effectiveYear;

    final admissionYear =
        student?.admissionYear ?? _admissionYearFromCode(student?.studentCode);
    if (admissionYear == null) return null;
    return RagService.cohortForAdmissionYear(admissionYear);
  }

  static int? _admissionYearFromCode(String? studentCode) {
    final value = studentCode?.trim();
    if (value == null || !RegExp(r'^\d{8}$').hasMatch(value)) return null;
    return 2000 + int.parse(value.substring(0, 2));
  }

  @override
  bool get requireLogin => true;

  /// Hàm để sinh viên gửi câu hỏi.
  Future<ChatbotReplyDto> sendMessage(
    Session session,
    String message,
    int? conversationId,
    String clientRequestId,
  ) async {
    return _send(
      session,
      message,
      conversationId: conversationId,
      clientRequestId: clientRequestId,
    );
  }

  /// Hàm private xử lý câu hỏi.
  Future<ChatbotReplyDto> _send(
    Session session,
    String message, {
    required int? conversationId,
    required String clientRequestId,
  }) async {
    // 1. Kiểm tra nội dung trước khi truy vấn database hoặc gọi AI.
    final question = message.trim();

    if (question.isEmpty || question.runes.length > 2000) {
      throw AppException(
        code: 'CHAT_MESSAGE_INVALID',
        message: 'Tin nhắn phải có từ 1 đến 2000 ký tự.',
      );
    }

    if (conversationId != null && conversationId <= 0) {
      throw AppException(
        code: 'CHAT_CONVERSATION_INVALID',
        message: 'ID hội thoại không hợp lệ.',
      );
    }

    final requestId = clientRequestId.trim();
    if (requestId.isEmpty || requestId.length > 128) {
      throw AppException(
        code: 'CHAT_REQUEST_INVALID',
        message: 'Request ID phải có từ 1 đến 128 ký tự.',
      );
    }

    final studentId = await AccountGuard.requireStudentId(session);
    final existing = await _findExistingReply(
      session,
      studentId,
      requestId,
      question,
      conversationId,
    );
    if (existing != null) return existing;

    // Kiểm tra quyền trước khi đọc lịch sử hoặc gọi AI.
    if (conversationId != null) {
      await _requireOwnedConversation(
        session,
        conversationId,
        studentId,
      );
    }

    final history = conversationId == null
        ? <ChatbotMessage>[]
        : await _loadRecentHistory(session, conversationId);

    // 3. Gọi Local LLM thông qua Ollama trước transaction để không giữ
    // transaction database trong lúc chờ tác vụ mạng có thể kéo dài.
    // Không sử dụng Gemini API.
    final answer = _answerGenerator == null
        ? await _generateAnswer(session, question, studentId, history)
        : await _answerGenerator(session, question, history);

    // 4. Chỉ khi AI trả lời thành công mới lưu trọn vẹn lượt trao đổi.
    try {
      return await session.db.transaction((transaction) async {
        final now = DateTime.now().toUtc();
        late final ChatbotConversation conversation;

        if (conversationId == null) {
          conversation = await ChatbotConversation.db.insertRow(
            session,
            ChatbotConversation(
              studentId: studentId,
              title: _buildTitle(question),
              createdAt: now,
              updatedAt: now,
            ),
            transaction: transaction,
          );
        } else {
          // Kiểm tra lại trong transaction để không ghi vào hội thoại đã bị
          // xóa hoặc đổi quyền sở hữu giữa lúc AI đang xử lý.
          conversation = await _requireOwnedConversation(
            session,
            conversationId,
            studentId,
            transaction: transaction,
          );
          conversation.updatedAt = now;
          await ChatbotConversation.db.updateRow(
            session,
            conversation,
            columns: (t) => [t.updatedAt],
            transaction: transaction,
          );
        }

        final savedConversationId = conversation.id!;
        await ChatbotMessage.db.insert(
          session,
          [
            ChatbotMessage(
              conversationId: savedConversationId,
              role: ChatbotMessageRole.user,
              content: question,
              createdAt: now,
            ),
            ChatbotMessage(
              conversationId: savedConversationId,
              role: ChatbotMessageRole.assistant,
              content: answer,
              createdAt: now,
            ),
          ],
          transaction: transaction,
        );
        await ChatbotRequest.db.insertRow(
          session,
          ChatbotRequest(
            studentId: studentId,
            conversationId: savedConversationId,
            requestedConversationId: conversationId,
            clientRequestId: requestId,
            question: question,
            answer: answer,
            createdAt: now,
          ),
          transaction: transaction,
        );
        return ChatbotReplyDto(
          conversationId: savedConversationId,
          answer: answer,
        );
      });
    } on DatabaseQueryException catch (e) {
      if (e.code == '23505' &&
          e.constraintName == 'chatbot_request_student_request_idx') {
        final existing = await _findExistingReply(
          session,
          studentId,
          requestId,
          question,
          conversationId,
        );
        if (existing != null) return existing;
      }
      rethrow;
    }
  }

  Future<List<ChatbotMessage>> _loadRecentHistory(
    Session session,
    int conversationId,
  ) async {
    final messages = await ChatbotMessage.db.find(
      session,
      where: (t) => t.conversationId.equals(conversationId),
      orderBy: (t) => t.id,
      orderDescending: true,
      limit: 8,
    );
    return messages.reversed.toList(growable: false);
  }

  Future<ChatbotReplyDto?> _findExistingReply(
    Session session,
    int studentId,
    String requestId,
    String question,
    int? requestedConversationId,
  ) async {
    final request = await ChatbotRequest.db.findFirstRow(
      session,
      where: (t) =>
          t.studentId.equals(studentId) & t.clientRequestId.equals(requestId),
    );
    if (request == null) return null;
    if (request.question != question ||
        request.requestedConversationId != requestedConversationId) {
      throw AppException(
        code: 'CHAT_REQUEST_CONFLICT',
        message: 'Request ID đã được sử dụng cho yêu cầu khác.',
      );
    }
    await _requireOwnedConversation(session, request.conversationId, studentId);
    return ChatbotReplyDto(
      conversationId: request.conversationId,
      answer: request.answer,
    );
  }

  Future<ChatbotConversation> _requireOwnedConversation(
    Session session,
    int conversationId,
    int studentId, {
    Transaction? transaction,
  }) async {
    final conversation = await ChatbotConversation.db.findFirstRow(
      session,
      where: (t) => t.id.equals(conversationId) & t.studentId.equals(studentId),
      transaction: transaction,
    );

    if (conversation == null) {
      throw AppException(
        code: 'CHAT_CONVERSATION_NOT_FOUND',
        message: 'Không tìm thấy hội thoại.',
      );
    }

    if (isChatbotConversationExpired(conversation.updatedAt, DateTime.now())) {
      throw AppException(
        code: 'CHAT_CONVERSATION_EXPIRED',
        message: 'Hội thoại đã hết hạn. Hãy bắt đầu hội thoại mới.',
      );
    }
    return conversation;
  }

  String _buildTitle(String message) {
    const maxTitleLength = 80;
    final characters = message.runes.toList(growable: false);
    if (characters.length <= maxTitleLength) return message;

    return '${String.fromCharCodes(characters.take(maxTitleLength))}…';
  }
}

/// Cache LRU đơn giản trong bộ nhớ cho câu trả lời của LLM.
class AnswerCache {
  AnswerCache({required this.maxEntries});

  final int maxEntries;
  final _entries = <String, String>{};

  /// Chuẩn hóa câu hỏi để các cách gõ khác nhau dùng chung một khóa.
  static String normalize(String question) => question
      .toLowerCase()
      .replaceAll(RegExp(r'[?!.,;:]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  String? get(String key) {
    final value = _entries.remove(key);
    if (value != null) _entries[key] = value; // Đưa lên mới dùng gần nhất.
    return value;
  }

  void put(String key, String value) {
    _entries.remove(key);
    _entries[key] = value;
    if (_entries.length > maxEntries) _entries.remove(_entries.keys.first);
  }

  void clear() => _entries.clear();
}
