class CommunityLeadership {
  final String userId;
  final String communityId;
  final String position;
  final DateTime appointedAt;
  final DateTime? termEndsAt;

  CommunityLeadership({
    required this.userId,
    required this.communityId,
    required this.position,
    required this.appointedAt,
    this.termEndsAt,
  });
}
