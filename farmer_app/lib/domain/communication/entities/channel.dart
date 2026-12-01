import '../value_objects/communication_enums.dart';

class Channel {
  final String id;
  final String conversationId; // Channels are a type of conversation
  final String name;
  final String? description;
  final ConversationOwnershipType ownerType;
  final String ownerId;
  final bool isPrivate;
  final DateTime createdAt;

  Channel({
    required this.id,
    required this.conversationId,
    required this.name,
    this.description,
    required this.ownerType,
    required this.ownerId,
    this.isPrivate = false,
    required this.createdAt,
  });
}

class ChannelMember {
  final String channelId;
  final String userId;
  final String roleId;
  final DateTime joinedAt;

  ChannelMember({
    required this.channelId,
    required this.userId,
    required this.roleId,
    required this.joinedAt,
  });
}
