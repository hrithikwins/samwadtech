import '../entities/ontology_core.dart';

abstract class IRelationshipRepository {
  Future<List<OntologyRelationship>> getRelationships(String entityId);
  Future<List<RelationshipType>> getRelationshipTypes();
  Future<void> saveRelationship(OntologyRelationship relationship);
  Future<void> deleteRelationship(String id);
}
