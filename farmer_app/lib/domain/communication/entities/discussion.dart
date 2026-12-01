import '../value_objects/communication_enums.dart';

class Discussion {
  final String id;
  final String conversationId; // Discussions map to a conversation
  final String title;
  final String? description;
  final ConversationOwnershipType ownerType;
  final String ownerId;
  final String? category;
  final DateTime createdAt;
  final Map<String, dynamic> metadata;

  Discussion({
    required this.id,
    required this.conversationId,
    required this.title,
    this.description,
    required this.ownerType,
    required this.ownerId,
    this.category,
    required this.createdAt,
    this.metadata = const {},
  });
}
