import 'package:meta/meta.dart';

@immutable
class Evidence {
  final String id;
  final String typeId; // References EvidenceType
  final String sourceId; // References EvidenceSource
  final String? content;
  final String? referenceUrl;
  final EvidenceVerification verification;

  const Evidence({
    required this.id,
    required this.typeId,
    required this.sourceId,
    this.content,
    this.referenceUrl,
    required this.verification,
  });
}

@immutable
class EvidenceType {
  final String id;
  final String name; // Research, Organization Source, Scripture, etc.
  final String? description;

  const EvidenceType({
    required this.id,
    required this.name,
    this.description,
  });
}

@immutable
class EvidenceSource {
  final String id;
  final String name;
  final String category; // Historical Record, Expert Review, etc.
  final Map<String, dynamic> metadata;

  const EvidenceSource({
    required this.id,
    required this.name,
    required this.category,
    this.metadata = const {},
  });
}

@immutable
class EvidenceVerification {
  final String id;
  final String status; // Pending, Verified, Disputed, Rejected
  final String verifiedBy;
  final DateTime verifiedAt;
  final String? comments;

  const EvidenceVerification({
    required this.id,
    required this.status,
    required this.verifiedBy,
    required this.verifiedAt,
    this.comments,
  });
}

@immutable
class Citation {
  final String id;
  final String referenceId; // References CitationReference
  final String targetEntityId;
  final String relationshipId; // References CitationRelationship
  final CitationVerification verification;

  const Citation({
    required this.id,
    required this.referenceId,
    required this.targetEntityId,
    required this.relationshipId,
    required this.verification,
  });
}

@immutable
class CitationReference {
  final String id;
  final String title;
  final String author;
  final String? publication;
  final String? pageNumber;
  final String? url;

  const CitationReference({
    required this.id,
    required this.title,
    required this.author,
    this.publication,
    this.pageNumber,
    this.url,
  });
}

@immutable
class CitationRelationship {
  final String id;
  final String name; // supports, contradicts, mentions
  final String? description;

  const CitationRelationship({
    required this.id,
    required this.name,
    this.description,
  });
}

@immutable
class CitationVerification {
  final String id;
  final bool isVerified;
  final String verifiedBy;
  final DateTime verifiedAt;

  const CitationVerification({
    required this.id,
    this.isVerified = false,
    required this.verifiedBy,
    required this.verifiedAt,
  });
}
