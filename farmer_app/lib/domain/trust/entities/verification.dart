enum VerificationStatus {
  pending,
  underReview,
  communityVerified,
  organizationVerified,
  expertVerified,
  platformVerified,
  officialVerified,
  rejected,
  revoked
}

enum VerificationType {
  identity,
  credential,
  legitimacy,
  authenticity,
  completion,
  contribution
}

class Verification {
  final String id;
  final String targetId;
  final String targetType; // User, Organization, Event, etc.
  final VerificationType type;
  final VerificationStatus status;
  final String authorityId;
  final DateTime createdAt;
  final DateTime? verifiedAt;
  final DateTime? expiresAt;
  final Map<String, dynamic> metadata;

  const Verification({
    required this.id,
    required this.targetId,
    required this.targetType,
    required this.type,
    required this.status,
    required this.authorityId,
    required this.createdAt,
    this.verifiedAt,
    this.expiresAt,
    this.metadata = const {},
  });
}

class VerificationRequest {
  final String id;
  final String requesterId;
  final String targetId;
  final String targetType;
  final VerificationType type;
  final List<String> evidenceIds;
  final DateTime requestedAt;
  final String? notes;

  const VerificationRequest({
    required this.id,
    required this.requesterId,
    required this.targetId,
    required this.targetType,
    required this.type,
    required this.evidenceIds,
    required this.requestedAt,
    this.notes,
  });
}

class VerificationEvidence {
  final String id;
  final String requestId;
  final String type; // Document, Image, Link, Testimonial
  final String contentUrl;
  final String? hash;
  final Map<String, dynamic> metadata;

  const VerificationEvidence({
    required this.id,
    required this.requestId,
    required this.type,
    required this.contentUrl,
    this.hash,
    this.metadata = const {},
  });
}

class VerificationAuthority {
  final String id;
  final String name;
  final String type; // Platform, Organization, Expert, Community
  final String? organizationId; // if applicable
  final bool isActive;

  const VerificationAuthority({
    required this.id,
    required this.name,
    required this.type,
    this.organizationId,
    this.isActive = true,
  });
}
