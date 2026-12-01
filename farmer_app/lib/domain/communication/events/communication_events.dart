abstract class CommunicationEvent {
  final String eventId;
  final DateTime occurredAt;

  CommunicationEvent({
    required this.eventId,
    required this.occurredAt,
  });
}

class ConversationCreated extends CommunicationEvent {
  final String conversationId;
  final String ownerId;

  ConversationCreated({
    required super.eventId,
    required super.occurredAt,
    required this.conversationId,
    required this.ownerId,
  });
}

class MemberJoinedConversation extends CommunicationEvent {
  final String conversationId;
  final String userId;

  MemberJoinedConversation({
    required super.eventId,
    required super.occurredAt,
    required this.conversationId,
    required this.userId,
  });
}

class MessageSent extends CommunicationEvent {
  final String messageId;
  final String conversationId;
  final String senderId;

  MessageSent({
    required super.eventId,
    required super.occurredAt,
    required this.messageId,
    required this.conversationId,
    required this.senderId,
  });
}

class AnnouncementPublished extends CommunicationEvent {
  final String announcementId;
  final String ownerId;

  AnnouncementPublished({
    required super.eventId,
    required super.occurredAt,
    required this.announcementId,
    required this.ownerId,
  });
}

class BroadcastSent extends CommunicationEvent {
  final String broadcastId;
  final String senderId;

  BroadcastSent({
    required super.eventId,
    required super.occurredAt,
    required this.broadcastId,
    required this.senderId,
  });
}

class VoiceSpaceCreated extends CommunicationEvent {
  final String voiceSpaceId;
  final String hostId;

  VoiceSpaceCreated({
    required super.eventId,
    required super.occurredAt,
    required this.voiceSpaceId,
    required this.hostId,
  });
}

class LivestreamStarted extends CommunicationEvent {
  final String livestreamId;
  final String hostId;

  LivestreamStarted({
    required super.eventId,
    required super.occurredAt,
    required this.livestreamId,
    required this.hostId,
  });
}

class ModerationActionTaken extends CommunicationEvent {
  final String actionId;
  final String moderatorId;
  final String targetUserId;

  ModerationActionTaken({
    required super.eventId,
    required super.occurredAt,
    required this.actionId,
    required this.moderatorId,
    required this.targetUserId,
  });
}
