class CommunityContribution {
  final String id;
  final String userId;
  final String communityId;
  final String contributionType;
  final double value; // Could be hours, points, or currency
  final DateTime contributedAt;

  CommunityContribution({
    required this.id,
    required this.userId,
    required this.communityId,
    required this.contributionType,
    required this.value,
    required this.contributedAt,
  });
}
