import 'package:dharma_kendra/domain/search/entities/search_document.dart';

class KnowledgeReference {
  final String sourceId;
  final String sourceType; // scripture, article, discourse
  final String? passage;
  final String? location; // chapter, verse, page

  const KnowledgeReference({
    required this.sourceId,
    required this.sourceType,
    this.passage,
    this.location,
  });
}

class KnowledgeMatch {
  final String content;
  final double confidence;
  final KnowledgeReference reference;

  const KnowledgeMatch({
    required this.content,
    required this.confidence,
    required this.reference,
  });
}

class KnowledgeResult {
  final String query;
  final String answer;
  final List<KnowledgeMatch> supportingMatches;
  final Map<String, dynamic> metadata;

  const KnowledgeResult({
    required this.query,
    required this.answer,
    required this.supportingMatches,
    this.metadata = const {},
  });
}

class KnowledgeRetrieval {
  final String id;
  final String query;
  final List<DocumentType> scope; // Restrict retrieval to specific types
  final DateTime timestamp;

  const KnowledgeRetrieval({
    required this.id,
    required this.query,
    required this.scope,
    required this.timestamp,
  });
}
