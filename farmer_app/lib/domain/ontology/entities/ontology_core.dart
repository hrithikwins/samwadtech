import 'package:meta/meta.dart';

@immutable
class OntologyEntity {
  final String id;
  final String name;
  final String typeId; // References OntologyType
  final String? description;
  final OntologyMetadata metadata;
  final String? externalReferenceId; // Optional link to existing entities (Temple, Org, etc.)

  const OntologyEntity({
    required this.id,
    required this.name,
    required this.typeId,
    this.description,
    required this.metadata,
    this.externalReferenceId,
  });
}

@immutable
class OntologyType {
  final String id;
  final String name;
  final String? description;
  final bool isExtensible;

  const OntologyType({
    required this.id,
    required this.name,
    this.description,
    this.isExtensible = true,
  });
}

@immutable
class OntologyRelationship {
  final String id;
  final String sourceEntityId;
  final String targetEntityId;
  final String relationshipTypeId; // References RelationshipType
  final OntologyMetadata metadata;

  const OntologyRelationship({
    required this.id,
    required this.sourceEntityId,
    required this.targetEntityId,
    required this.relationshipTypeId,
    required this.metadata,
  });
}

@immutable
class RelationshipType {
  final String id;
  final String name;
  final String? inverseName;
  final String? description;

  const RelationshipType({
    required this.id,
    required this.name,
    this.inverseName,
    this.description,
  });
}

@immutable
class OntologyFact {
  final String id;
  final String entityId;
  final String statement;
  final List<OntologyEvidence> evidence;
  final OntologyMetadata metadata;
  final bool isVerified;

  const OntologyFact({
    required this.id,
    required this.entityId,
    required this.statement,
    required this.evidence,
    required this.metadata,
    this.isVerified = false,
  });
}

@immutable
class OntologySource {
  final String id;
  final String name;
  final String? type; // Scripture, Historical Record, Expert, etc.
  final String? url;
  final Map<String, dynamic> metadata;

  const OntologySource({
    required this.id,
    required this.name,
    this.type,
    this.url,
    this.metadata = const {},
  });
}

@immutable
class OntologyReference {
  final String id;
  final String entityId;
  final String sourceSystem; // e.g., 'TEMPLE_CORE', 'INSTITUTIONAL_GOVERNANCE'
  final String externalId;
  final Map<String, dynamic> metadata;

  const OntologyReference({
    required this.id,
    required this.entityId,
    required this.sourceSystem,
    required this.externalId,
    this.metadata = const {},
  });
}

@immutable
class OntologyEvidence {
  final String id;
  final String factId;
  final String sourceId;
  final String? details;
  final String? proofUrl;
  final String verifiedBy; // UserId of the verifier
  final DateTime verifiedAt;

  const OntologyEvidence({
    required this.id,
    required this.factId,
    required this.sourceId,
    this.details,
    this.proofUrl,
    required this.verifiedBy,
    required this.verifiedAt,
  });
}

@immutable
class OntologyMetadata {
  final String createdBy;
  final DateTime createdAt;
  final String? lastModifiedBy;
  final DateTime? lastModifiedAt;
  final int version;
  final Map<String, dynamic> customAttributes;

  const OntologyMetadata({
    required this.createdBy,
    required this.createdAt,
    this.lastModifiedBy,
    this.lastModifiedAt,
    this.version = 1,
    this.customAttributes = const {},
  });
}
