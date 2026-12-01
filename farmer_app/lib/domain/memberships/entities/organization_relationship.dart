class OrganizationRelationship {
  final String userId;
  final String organizationId;
  final String relationshipType; // MEMBER, FOLLOWER, ALUMNI
  final DateTime establishedAt;

  OrganizationRelationship({
    required this.userId,
    required this.organizationId,
    required this.relationshipType,
    required this.establishedAt,
  });
}
