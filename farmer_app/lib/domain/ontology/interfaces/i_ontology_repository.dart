import '../entities/ontology_core.dart';

abstract class IOntologyRepository {
  Future<OntologyEntity?> getEntity(String id);
  Future<List<OntologyEntity>> searchEntities(String term);
  Future<void> saveEntity(OntologyEntity entity);
  Future<void> deleteEntity(String id);
  Future<List<OntologyType>> getEntityTypes();
}
