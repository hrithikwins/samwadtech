import 'package:meta/meta.dart';

@immutable
abstract class OntologyEvent {
  final String id;
  final DateTime occurredAt;

  const OntologyEvent({
    required this.id,
    required this.occurredAt,
  });
}

class OntologyEntityCreated extends OntologyEvent {
  final String entityId;
  final String typeId;
  final String name;

  const OntologyEntityCreated({
    required super.id,
    required super.occurredAt,
    required this.entityId,
    required this.typeId,
    required this.name,
  });
}

class RelationshipCreated extends OntologyEvent {
  final String relationshipId;
  final String sourceEntityId;
  final String targetEntityId;
  final String relationshipTypeId;

  const RelationshipCreated({
    required super.id,
    required super.occurredAt,
    required this.relationshipId,
    required this.sourceEntityId,
    required this.targetEntityId,
    required this.relationshipTypeId,
  });
}

class FactAdded extends OntologyEvent {
  final String factId;
  final String entityId;
  final String statement;

  const FactAdded({
    required super.id,
    required super.occurredAt,
    required this.factId,
    required this.entityId,
    required this.statement,
  });
}

class FactVerified extends OntologyEvent {
  final String factId;
  final String verifiedBy;
  final String status;

  const FactVerified({
    required super.id,
    required super.occurredAt,
    required this.factId,
    required this.verifiedBy,
    required this.status,
  });
}

class KnowledgeUpdated extends OntologyEvent {
  final String entityId;
  final Map<String, dynamic> changes;

  const KnowledgeUpdated({
    required super.id,
    required super.occurredAt,
    required this.entityId,
    required this.changes,
  });
}

class KnowledgeVersionCreated extends OntologyEvent {
  final String entityId;
  final int version;

  const KnowledgeVersionCreated({
    required super.id,
    required super.occurredAt,
    required this.entityId,
    required this.version,
  });
}
