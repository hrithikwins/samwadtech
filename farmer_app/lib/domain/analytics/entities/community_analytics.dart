import 'analytics_base.dart';

class CommunityMetrics {
  final String communityId;
  final CommunityGrowth growth;
  final CommunityHealth health;

  CommunityMetrics({
    required this.communityId,
    required this.growth,
    required this.health,
  });
}

class CommunityHealth {
  final double engagementRate;
  final double retentionRate;
  final double leadershipRatio; // Ratio of leaders to members
  final String status; // e.g., 'Thriving', 'Stable', 'Declining'

  CommunityHealth({
    required this.engagementRate,
    required this.retentionRate,
    required this.leadershipRatio,
    required this.status,
  });
}

class CommunityGrowth {
  final int newMembersCount;
  final double growthRate;
  final List<MetricValue> memberHistory;

  CommunityGrowth({
    required this.newMembersCount,
    required this.growthRate,
    required this.memberHistory,
  });
}
