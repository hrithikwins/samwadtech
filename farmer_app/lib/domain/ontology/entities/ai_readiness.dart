import 'package:meta/meta.dart';

@immutable
class EmbeddingReference {
  final String id;
  final String entityId;
  final String modelName;
  final List<double> dimensions; // Not the vector itself, but metadata
  final String storagePath;

  const EmbeddingReference({
    required this.id,
    required this.entityId,
    required this.modelName,
    required this.dimensions,
    required this.storagePath,
  });
}

@immutable
class SemanticReference {
  final String id;
  final String ontologyEntityId;
  final String semanticId; // References SemanticEntity

  const SemanticReference({
    required this.id,
    required this.ontologyEntityId,
    required this.semanticId,
  });
}

@immutable
class KnowledgeContext {
  final String id;
  final List<String> nodeIds;
  final List<String> edgeIds;
  final Map<String, dynamic> summary;

  const KnowledgeContext({
    required this.id,
    required this.nodeIds,
    required this.edgeIds,
    this.summary = const {},
  });
}

@immutable
class ReasoningContext {
  final String id;
  final String goal;
  final List<String> constraints;
  final Map<String, dynamic> variables;

  const ReasoningContext({
    required this.id,
    required this.goal,
    this.constraints = const [],
    this.variables = const {},
  });
}
