enum CommunicationType {
  message,
  voiceSpace,
  announcement,
  notification,
  event,
}

enum VoiceRole { host, speaker, listener }

enum CallType { incoming, outgoing, missed }

class CommunicationItem {
  final String id;
  final CommunicationType type;
  final DateTime createdAt;
  final String? title;
  final String? senderName;
  final String? senderId;
  final String? content;
  final Map<String, dynamic> metadata;

  const CommunicationItem({
    required this.id,
    required this.type,
    required this.createdAt,
    this.title,
    this.senderName,
    this.senderId,
    this.content,
    this.metadata = const {},
  });
}

class VoiceSpace {
  final String id;
  final String title;
  final String hostId;
  final String hostName;
  final int listenerCount;
  final int speakerCount;
  final DateTime createdAt;
  final bool isActive;
  final List<VoiceParticipant> participants;

  const VoiceSpace({
    required this.id,
    required this.title,
    required this.hostId,
    required this.hostName,
    this.listenerCount = 0,
    this.speakerCount = 0,
    required this.createdAt,
    this.isActive = true,
    this.participants = const [],
  });

  VoiceSpace copyWith({
    String? id,
    String? title,
    String? hostId,
    String? hostName,
    int? listenerCount,
    int? speakerCount,
    DateTime? createdAt,
    bool? isActive,
    List<VoiceParticipant>? participants,
  }) {
    return VoiceSpace(
      id: id ?? this.id,
      title: title ?? this.title,
      hostId: hostId ?? this.hostId,
      hostName: hostName ?? this.hostName,
      listenerCount: listenerCount ?? this.listenerCount,
      speakerCount: speakerCount ?? this.speakerCount,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      participants: participants ?? this.participants,
    );
  }
}

class VoiceParticipant {
  final String id;
  final String name;
  final VoiceRole role;
  final bool isSpeaking;
  final bool isMuted;

  const VoiceParticipant({
    required this.id,
    required this.name,
    this.role = VoiceRole.listener,
    this.isSpeaking = false,
    this.isMuted = false,
  });

  VoiceParticipant copyWith({
    String? id,
    String? name,
    VoiceRole? role,
    bool? isSpeaking,
    bool? isMuted,
  }) {
    return VoiceParticipant(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      isMuted: isMuted ?? this.isMuted,
    );
  }
}

class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String content;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.createdAt,
  });
}

class Announcement {
  final String id;
  final String title;
  final String content;
  final String? category;
  final DateTime publishedAt;

  const Announcement({
    required this.id,
    required this.title,
    required this.content,
    this.category,
    required this.publishedAt,
  });
}

class CallLog {
  final String id;
  final String callerName;
  final String callerId;
  final CallType type;
  final DateTime timestamp;
  final int durationSeconds;

  const CallLog({
    required this.id,
    required this.callerName,
    required this.callerId,
    required this.type,
    required this.timestamp,
    this.durationSeconds = 0,
  });
}

class MessageReaction {
  final String emoji;
  final String userId;
  final DateTime createdAt;

  const MessageReaction({
    required this.emoji,
    required this.userId,
    required this.createdAt,
  });
}

class ReplyTo {
  final String messageId;
  final String senderName;
  final String content;

  const ReplyTo({
    required this.messageId,
    required this.senderName,
    required this.content,
  });
}
