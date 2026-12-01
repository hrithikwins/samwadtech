class ProviderOrganizationRelationship {
  final String id;
  final String serviceProfileId;
  final String organizationId; // References Temple, Ashram, etc.
  final String relationshipType; // Resident, Affiliated, Guest, etc.
  final DateTime joinedAt;
  final bool isVerifiedByOrganization;

  const ProviderOrganizationRelationship({
    required this.id,
    required this.serviceProfileId,
    required this.organizationId,
    required this.relationshipType,
    required this.joinedAt,
    this.isVerifiedByOrganization = false,
  });
}
