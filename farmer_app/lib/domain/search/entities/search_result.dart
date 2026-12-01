import 'package:dharma_kendra/domain/search/entities/search_document.dart';

class SearchRanking {
  final double score;
  final String method; // e.g., 'bm25', 'semantic', 'affinity_boosted'

  const SearchRanking({
    required this.score,
    required this.method,
  });
}

class SearchFacet {
  final String name;
  final String value;
  final int count;

  const SearchFacet({
    required this.name,
    required this.value,
    required this.count,
  });
}

class SearchResult {
  final SearchDocument document;
  final SearchRanking ranking;
  final String? snippet;

  const SearchResult({
    required this.document,
    required this.ranking,
    this.snippet,
  });
}

class SearchResponse {
  final String queryId;
  final List<SearchResult> results;
  final List<SearchFacet> facets;
  final int totalHits;
  final Duration latency;

  const SearchResponse({
    required this.queryId,
    required this.results,
    required this.facets,
    required this.totalHits,
    required this.latency,
  });
}
