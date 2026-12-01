class CommunityImpact {
  final String communityId;
  final String impactMetric;
  final double totalValue;
  final DateTime lastUpdatedAt;

  CommunityImpact({
    required this.communityId,
    required this.impactMetric,
    required this.totalValue,
    required this.lastUpdatedAt,
  });
}
