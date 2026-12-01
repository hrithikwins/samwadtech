import '../value_objects/communication_enums.dart';

class Conversation {
  final String id;
  final String? title;
  final String? description;
  final CommunicationType type;
  final ConversationOwnershipType ownerType;
  final String ownerId;
  final DateTime createdAt;
  final Map<String, dynamic> metadata;

  Conversation({
    required this.id,
    this.title,
    this.description,
    required this.type,
    required this.ownerType,
    required this.ownerId,
    required this.createdAt,
    this.metadata = const {},
  });
}

class ConversationMember {
  final String conversationId;
  final String userId;
  final String role;
  final DateTime joinedAt;
  final bool isMuted;

  ConversationMember({
    required this.conversationId,
    required this.userId,
    required this.role,
    required this.joinedAt,
    this.isMuted = false,
  });
}
