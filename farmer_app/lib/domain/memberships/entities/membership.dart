class Membership {
  final String id;
  final String userId;
  final String organizationId;
  final String status; // PENDING, ACTIVE, INACTIVE
  final String role;
  final DateTime joinedAt;

  Membership({
    required this.id,
    required this.userId,
    required this.organizationId,
    required this.status,
    required this.role,
    required this.joinedAt,
  });
}
