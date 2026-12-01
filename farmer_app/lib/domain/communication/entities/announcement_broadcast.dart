import '../value_objects/announcement_broadcast_meta.dart';
import '../value_objects/communication_enums.dart';

class Announcement {
  final String id;
  final String title;
  final String content;
  final AnnouncementCategory category;
  final AnnouncementPriority priority;
  final AnnouncementAudience audience;
  final ConversationOwnershipType ownerType;
  final String ownerId;
  final DateTime publishedAt;
  final DateTime? expiresAt;

  Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.priority,
    required this.audience,
    required this.ownerType,
    required this.ownerId,
    required this.publishedAt,
    this.expiresAt,
  });
}

class Broadcast {
  final String id;
  final String title;
  final String content;
  final BroadcastTarget target;
  final BroadcastAudience audience;
  final String senderId; // Organization or Admin ID
  final DateTime sentAt;
  final Map<String, dynamic> metadata;

  Broadcast({
    required this.id,
    required this.title,
    required this.content,
    required this.target,
    required this.audience,
    required this.senderId,
    required this.sentAt,
    this.metadata = const {},
  });
}
