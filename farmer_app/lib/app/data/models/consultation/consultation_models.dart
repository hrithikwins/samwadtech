import '../../../../domain/consultation/entities/consultation_entities.dart';

class ConsultationRoom extends ConsultationRoomEntity {
  ConsultationRoom({
    required super.id,
    required super.title,
    required super.providerId,
    required super.userId,
    required super.isAnonymous,
    super.userAlias,
    required super.consultantType,
    required super.status,
    required super.createdAt,
    required super.lastActivityAt,
    super.metadata,
  });

  factory ConsultationRoom.fromJson(Map<String, dynamic> json) {
    return ConsultationRoom(
      id: json['id'] as String,
      title: json['title'] as String,
      providerId: json['provider_id'] as String,
      userId: json['user_id'] as String,
      isAnonymous: json['is_anonymous'] as bool? ?? false,
      userAlias: json['user_alias'] as String?,
      consultantType: json['consultant_type'] as String,
      status: json['status'] as String? ?? 'active',
      createdAt: DateTime.parse(json['created_at'] as String),
      lastActivityAt: DateTime.parse(json['last_activity_at'] as String),
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'provider_id': providerId,
      'user_id': userId,
      'is_anonymous': isAnonymous,
      'user_alias': userAlias,
      'consultant_type': consultantType,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'last_activity_at': lastActivityAt.toIso8601String(),
      'metadata': metadata,
    };
  }
}

class ConsultationTimelineEvent extends ConsultationTimelineEventEntity {
  ConsultationTimelineEvent({
    required super.id,
    required super.roomId,
    required super.eventType,
    required super.title,
    super.description,
    required super.createdAt,
    super.metadata,
  });

  factory ConsultationTimelineEvent.fromJson(Map<String, dynamic> json) {
    return ConsultationTimelineEvent(
      id: json['id'] as String,
      roomId: json['room_id'] as String,
      eventType: json['event_type'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'event_type': eventType,
      'title': title,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'metadata': metadata,
    };
  }
}

class ConsultationRecommendation extends ConsultationRecommendationEntity {
  ConsultationRecommendation({
    required super.id,
    required super.roomId,
    super.messageId,
    required super.tag,
    required super.content,
    required super.createdAt,
  });

  factory ConsultationRecommendation.fromJson(Map<String, dynamic> json) {
    return ConsultationRecommendation(
      id: json['id'] as String,
      roomId: json['room_id'] as String,
      messageId: json['message_id'] as String?,
      tag: json['tag'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'message_id': messageId,
      'tag': tag,
      'content': content,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class ConsultationDocument extends ConsultationDocumentEntity {
  ConsultationDocument({
    required super.id,
    required super.roomId,
    required super.uploaderId,
    required super.documentType,
    required super.fileUrl,
    required super.fileName,
    required super.createdAt,
  });

  factory ConsultationDocument.fromJson(Map<String, dynamic> json) {
    return ConsultationDocument(
      id: json['id'] as String,
      roomId: json['room_id'] as String,
      uploaderId: json['uploader_id'] as String,
      documentType: json['document_type'] as String,
      fileUrl: json['file_url'] as String,
      fileName: json['file_name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'uploader_id': uploaderId,
      'document_type': documentType,
      'file_url': fileUrl,
      'file_name': fileName,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
