enum VerificationStatus {
  communityVerified,
  organizationVerified,
  expertVerified,
  platformVerified,
  officialVerified,
  pending,
  rejected
}

class ProviderVerification {
  final String id;
  final String entityId; // profile or credential ID
  final VerificationStatus status;
  final List<String> evidenceIds;
  final String? reviewerId;
  final DateTime? verifiedAt;

  const ProviderVerification({
    required this.id,
    required this.entityId,
    required this.status,
    this.evidenceIds = const [],
    this.reviewerId,
    this.verifiedAt,
  });
}
