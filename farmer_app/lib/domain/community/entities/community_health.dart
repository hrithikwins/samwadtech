class CommunityHealth {
  final String communityId;
  final double engagementScore; // 0.0 to 1.0
  final double growthRate;
  final double retentionRate;
  final DateTime assessedAt;

  CommunityHealth({
    required this.communityId,
    required this.engagementScore,
    required this.growthRate,
    required this.retentionRate,
    required this.assessedAt,
  });
}
