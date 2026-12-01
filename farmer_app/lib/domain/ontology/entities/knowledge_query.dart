import 'package:meta/meta.dart';

@immutable
class OntologyQuery {
  final String? entityTypeId;
  final String? searchTerm;
  final Map<String, dynamic> filters;
  final int limit;

  const OntologyQuery({
    this.entityTypeId,
    this.searchTerm,
    this.filters = const {},
    this.limit = 20,
  });
}

@immutable
class GraphQuery {
  final String startNodeId;
  final List<String> relationshipTypeIds;
  final int maxDepth;
  final bool includeProperties;

  const GraphQuery({
    required this.startNodeId,
    this.relationshipTypeIds = const [],
    this.maxDepth = 3,
    this.includeProperties = true,
  });
}

@immutable
class KnowledgeTraversal {
  final String id;
  final String name;
  final GraphQuery query;
  final String traversalStrategy; // BFS, DFS, etc.

  const KnowledgeTraversal({
    required this.id,
    required this.name,
    required this.query,
    this.traversalStrategy = 'BFS',
  });
}

@immutable
class RelationshipTraversal {
  final String sourceEntityId;
  final String targetEntityId;
  final List<String> allowedRelationshipTypes;

  const RelationshipTraversal({
    required this.sourceEntityId,
    required this.targetEntityId,
    this.allowedRelationshipTypes = const [],
  });
}
