/// Hội thoại hết hạn sau 24 giờ không có tin nhắn mới.
const chatbotConversationRetention = Duration(hours: 24);

DateTime chatbotConversationCutoff(DateTime now) =>
    now.toUtc().subtract(chatbotConversationRetention);

bool isChatbotConversationExpired(DateTime updatedAt, DateTime now) =>
    !updatedAt.isAfter(chatbotConversationCutoff(now));
