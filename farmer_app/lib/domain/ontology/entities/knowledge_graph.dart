import 'package:meta/meta.dart';

@immutable
class KnowledgeNode {
  final String id;
  final String entityId;
  final List<String> tagIds;
  final Map<String, dynamic> properties;

  const KnowledgeNode({
    required this.id,
    required this.entityId,
    this.tagIds = const [],
    this.properties = const {},
  });
}

@immutable
class KnowledgeEdge {
  final String id;
  final String sourceNodeId;
  final String targetNodeId;
  final String relationshipTypeId;
  final double strength; // Reliability or weight of the relationship (0.0 to 1.0)
  final Map<String, dynamic> metadata;

  const KnowledgeEdge({
    required this.id,
    required this.sourceNodeId,
    required this.targetNodeId,
    required this.relationshipTypeId,
    this.strength = 1.0,
    this.metadata = const {},
  });
}

@immutable
class KnowledgePath {
  final List<KnowledgeEdge> edges;
  final double totalStrength;

  const KnowledgePath({
    required this.edges,
    required this.totalStrength,
  });
}

@immutable
class KnowledgeCluster {
  final String id;
  final String name;
  final List<String> nodeIds;
  final String? description;

  const KnowledgeCluster({
    required this.id,
    required this.name,
    required this.nodeIds,
    this.description,
  });
}

@immutable
class KnowledgeSubgraph {
  final List<KnowledgeNode> nodes;
  final List<KnowledgeEdge> edges;

  const KnowledgeSubgraph({
    required this.nodes,
    required this.edges,
  });
}
