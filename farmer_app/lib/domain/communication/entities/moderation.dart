enum ModerationActionType {
  warn,
  mute,
  kick,
  ban,
  deleteMessage,
}

class ModerationAction {
  final String id;
  final String moderatorId;
  final String targetUserId;
  final String? targetMessageId;
  final String conversationId;
  final ModerationActionType type;
  final String reason;
  final DateTime performedAt;
  final DateTime? expiresAt;

  ModerationAction({
    required this.id,
    required this.moderatorId,
    required this.targetUserId,
    this.targetMessageId,
    required this.conversationId,
    required this.type,
    required this.reason,
    required this.performedAt,
    this.expiresAt,
  });
}

class ModerationReport {
  final String id;
  final String reporterId;
  final String targetUserId;
  final String? targetMessageId;
  final String conversationId;
  final String reason;
  final DateTime reportedAt;
  final bool isResolved;

  ModerationReport({
    required this.id,
    required this.reporterId,
    required this.targetUserId,
    this.targetMessageId,
    required this.conversationId,
    required this.reason,
    required this.reportedAt,
    this.isResolved = false,
  });
}

class ModerationPolicy {
  final String id;
  final String name;
  final String description;
  final List<String> rules;

  ModerationPolicy({
    required this.id,
    required this.name,
    required this.description,
    required this.rules,
  });
}

class CommunityGuideline {
  final String id;
  final String title;
  final String content;
  final int order;

  CommunityGuideline({
    required this.id,
    required this.title,
    required this.content,
    required this.order,
  });
}
