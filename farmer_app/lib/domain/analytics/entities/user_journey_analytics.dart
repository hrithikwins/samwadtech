import 'analytics_base.dart';

class UserJourneyMetrics {
  final String userId;
  final List<JourneyStageMetrics> stageMetrics;
  final List<JourneyProgressMetrics> progressMetrics;

  UserJourneyMetrics({
    required this.userId,
    required this.stageMetrics,
    required this.progressMetrics,
  });
}

class JourneyStageMetrics {
  final String stageName; // e.g., 'Discovery', 'Engagement', 'Commitment', 'Leadership'
  final DateTime enteredAt;
  final List<MetricValue> engagementSignals;

  JourneyStageMetrics({
    required this.stageName,
    required this.enteredAt,
    required this.engagementSignals,
  });
}

class JourneyProgressMetrics {
  final String domain; // e.g., 'Pilgrimage', 'Seva', 'Learning'
  final double completionPercentage;
  final int totalMilestones;
  final int achievedMilestones;

  JourneyProgressMetrics({
    required this.domain,
    required this.completionPercentage,
    required this.totalMilestones,
    required this.achievedMilestones,
  });
}
