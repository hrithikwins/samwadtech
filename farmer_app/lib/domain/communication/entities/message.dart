class Message {
  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final String? threadId;
  final DateTime sentAt;
  final DateTime? editedAt;
  final bool isDeleted;
  final Map<String, dynamic> metadata;

  Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    this.threadId,
    required this.sentAt,
    this.editedAt,
    this.isDeleted = false,
    this.metadata = const {},
  });
}

class MessageThread {
  final String id;
  final String originalMessageId;
  final String conversationId;
  final int replyCount;
  final DateTime lastReplyAt;

  MessageThread({
    required this.id,
    required this.originalMessageId,
    required this.conversationId,
    required this.replyCount,
    required this.lastReplyAt,
  });
}
