import 'package:dharma_kendra/domain/search/entities/search_document.dart';
import 'package:dharma_kendra/domain/search/entities/search_result.dart';
import 'package:dharma_kendra/domain/search/entities/search_index.dart';
import 'package:dharma_kendra/domain/search/entities/knowledge_retrieval.dart';
import 'package:dharma_kendra/domain/search/value_objects/search_query.dart';

abstract class ISearchRepository {
  Future<SearchResponse> search(SearchQuery query);
  Future<List<String>> getSuggestions(String partialText, SearchContext context);
}

abstract class ISearchIndexRepository {
  Future<SearchIndex> getIndex(String indexId);
  Future<void> updateIndexConfig(String indexId, Map<String, String> config);
  Future<Map<String, dynamic>> getIndexStats(String indexId);
}

abstract class ISearchDocumentRepository {
  Future<void> indexDocument(String indexId, SearchDocument document);
  Future<void> deleteDocument(String indexId, String documentId);
  Future<SearchDocument?> getDocument(String indexId, String documentId);
  Future<void> updateMetadata(String indexId, String documentId, DocumentMetadata metadata);
}

abstract class IKnowledgeRetrievalRepository {
  Future<KnowledgeResult> retrieveKnowledge(KnowledgeRetrieval request);
  Future<List<KnowledgeMatch>> findSupportingMatches(String query, List<DocumentType> scope);
}
