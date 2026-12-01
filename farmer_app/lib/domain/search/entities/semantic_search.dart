class SemanticReference {
  final String documentId;
  final String vectorId;
  final String modelName;

  const SemanticReference({
    required this.documentId,
    required this.vectorId,
    required this.modelName,
  });
}

class SemanticContext {
  final Map<String, dynamic> embeddings;
  final String domain; // e.g., 'vedanta', 'yoga', 'ayurveda'
  final List<String> concepts;

  const SemanticContext({
    required this.embeddings,
    required this.domain,
    required this.concepts,
  });
}

class SemanticSimilarity {
  final double score;
  final String metric; // 'cosine', 'euclidean', etc.

  const SemanticSimilarity({
    required this.score,
    this.metric = 'cosine',
  });
}

class SemanticDocument {
  final SemanticReference reference;
  final SemanticContext context;
  final List<double> vector;

  const SemanticDocument({
    required this.reference,
    required this.context,
    required this.vector,
  });
}
