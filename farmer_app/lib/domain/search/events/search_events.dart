import 'package:dharma_kendra/domain/search/value_objects/search_query.dart';
import 'package:dharma_kendra/domain/search/entities/search_result.dart';
import 'package:dharma_kendra/domain/search/entities/search_document.dart';
import 'package:dharma_kendra/domain/search/entities/knowledge_retrieval.dart';

abstract class SearchEvent {
  final String id;
  final DateTime timestamp;

  const SearchEvent({
    required this.id,
    required this.timestamp,
  });
}

class SearchPerformed extends SearchEvent {
  final SearchQuery query;

  const SearchPerformed({
    required super.id,
    required super.timestamp,
    required this.query,
  });
}

class SearchResultReturned extends SearchEvent {
  final String queryId;
  final SearchResponse response;

  const SearchResultReturned({
    required super.id,
    required super.timestamp,
    required this.queryId,
    required this.response,
  });
}

class SearchDocumentIndexed extends SearchEvent {
  final String indexId;
  final SearchDocument document;

  const SearchDocumentIndexed({
    required super.id,
    required super.timestamp,
    required this.indexId,
    required this.document,
  });
}

class SearchIntentDetected extends SearchEvent {
  final String queryId;
  final SearchIntent intent;

  const SearchIntentDetected({
    required super.id,
    required super.timestamp,
    required this.queryId,
    required this.intent,
  });
}

class KnowledgeRetrieved extends SearchEvent {
  final String retrievalId;
  final KnowledgeResult result;

  const KnowledgeRetrieved({
    required super.id,
    required super.timestamp,
    required this.retrievalId,
    required this.result,
  });
}
