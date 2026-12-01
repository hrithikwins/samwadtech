enum DocumentType {
  temple,
  ashram,
  matha,
  mission,
  organization,
  event,
  pilgrimage,
  community,
  course,
  teacher,
  practitioner, // Astrologers, Pandits, Yoga Teachers, etc.
  volunteerOpportunity,
  donationCampaign,
  knowledgeArticle,
  scripture,
  discussion,
  other
}

class DocumentReference {
  final String entityId;
  final String engine;
  final DocumentType type;

  const DocumentReference({
    required this.entityId,
    required this.engine,
    required this.type,
  });

  Map<String, dynamic> toMap() => {
    'entityId': entityId,
    'engine': engine,
    'type': type.name,
  };
}

class DocumentMetadata {
  final Map<String, dynamic> data;

  const DocumentMetadata(this.data);

  Map<String, dynamic> toMap() => data;
}

class SearchDocument {
  final String id;
  final DocumentReference reference;
  final String title;
  final String description;
  final String content;
  final DocumentMetadata metadata;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SearchDocument({
    required this.id,
    required this.reference,
    required this.title,
    required this.description,
    required this.content,
    required this.metadata,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'reference': reference.toMap(),
    'title': title,
    'description': description,
    'content': content,
    'metadata': metadata.toMap(),
    'tags': tags,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}
