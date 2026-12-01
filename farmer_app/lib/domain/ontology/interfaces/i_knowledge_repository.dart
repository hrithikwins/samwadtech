import '../entities/knowledge_graph.dart';
import '../entities/knowledge_query.dart';

abstract class IKnowledgeRepository {
  Future<KnowledgeNode?> getNode(String id);
  Future<KnowledgeSubgraph> getSubgraph(GraphQuery query);
  Future<KnowledgePath> findPath(RelationshipTraversal traversal);
  Future<void> saveNode(KnowledgeNode node);
  Future<void> saveEdge(KnowledgeEdge edge);
  Future<List<KnowledgeCluster>> getClusters();
}
