class ConsultationRoomEntity {
  final String id;
  final String title;
  final String providerId;
  final String userId;
  final bool isAnonymous;
  final String? userAlias;
  final String consultantType;
  final String status;
  final DateTime createdAt;
  final DateTime lastActivityAt;
  final Map<String, dynamic> metadata;

  ConsultationRoomEntity({
    required this.id,
    required this.title,
    required this.providerId,
    required this.userId,
    required this.isAnonymous,
    this.userAlias,
    required this.consultantType,
    required this.status,
    required this.createdAt,
    required this.lastActivityAt,
    this.metadata = const {},
  });
}

class ConsultationTimelineEventEntity {
  final String id;
  final String roomId;
  final String eventType;
  final String title;
  final String? description;
  final DateTime createdAt;
  final Map<String, dynamic> metadata;

  ConsultationTimelineEventEntity({
    required this.id,
    required this.roomId,
    required this.eventType,
    required this.title,
    this.description,
    required this.createdAt,
    this.metadata = const {},
  });
}

class ConsultationRecommendationEntity {
  final String id;
  final String roomId;
  final String? messageId;
  final String tag;
  final String content;
  final DateTime createdAt;

  ConsultationRecommendationEntity({
    required this.id,
    required this.roomId,
    this.messageId,
    required this.tag,
    required this.content,
    required this.createdAt,
  });
}

class ConsultationDocumentEntity {
  final String id;
  final String roomId;
  final String uploaderId;
  final String documentType;
  final String fileUrl;
  final String fileName;
  final DateTime createdAt;

  ConsultationDocumentEntity({
    required this.id,
    required this.roomId,
    required this.uploaderId,
    required this.documentType,
    required this.fileUrl,
    required this.fileName,
    required this.createdAt,
  });
}
