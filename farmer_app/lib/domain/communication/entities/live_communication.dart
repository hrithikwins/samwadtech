import '../value_objects/communication_enums.dart';
import '../value_objects/live_communication_meta.dart';

class VoiceSpace {
  final String id;
  final String title;
  final VoiceTopic topic;
  final String hostId;
  final ConversationOwnershipType ownerType;
  final String ownerId;
  final DateTime scheduledAt;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final bool isRecorded;

  VoiceSpace({
    required this.id,
    required this.title,
    required this.topic,
    required this.hostId,
    required this.ownerType,
    required this.ownerId,
    required this.scheduledAt,
    this.startedAt,
    this.endedAt,
    this.isRecorded = false,
  });
}

class VoiceParticipant {
  final String voiceSpaceId;
  final String userId;
  final VoiceRole role;
  final DateTime joinedAt;
  final bool isMuted;

  VoiceParticipant({
    required this.voiceSpaceId,
    required this.userId,
    required this.role,
    required this.joinedAt,
    this.isMuted = true,
  });
}

class Livestream {
  final String id;
  final String title;
  final String description;
  final String hostId;
  final ConversationOwnershipType ownerType;
  final String ownerId;
  final LivestreamStatus status;
  final DateTime scheduledAt;
  final DateTime? startedAt;
  final DateTime? endedAt;

  Livestream({
    required this.id,
    required this.title,
    required this.description,
    required this.hostId,
    required this.ownerType,
    required this.ownerId,
    required this.status,
    required this.scheduledAt,
    this.startedAt,
    this.endedAt,
  });
}

class LivestreamSession {
  final String id;
  final String livestreamId;
  final String streamUrl;
  final DateTime startedAt;
  final DateTime? endedAt;

  LivestreamSession({
    required this.id,
    required this.livestreamId,
    required this.streamUrl,
    required this.startedAt,
    this.endedAt,
  });
}

class LivestreamParticipation {
  final String livestreamId;
  final String userId;
  final DateTime joinedAt;
  final DateTime? leftAt;

  LivestreamParticipation({
    required this.livestreamId,
    required this.userId,
    required this.joinedAt,
    this.leftAt,
  });
}

class LivestreamChat {
  final String id;
  final String livestreamId;
  final String conversationId;

  LivestreamChat({
    required this.id,
    required this.livestreamId,
    required this.conversationId,
  });
}
