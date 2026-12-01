class CommunityMetrics {
  final String communityId;
  final int memberCount;
  final int activeEvents;
  final double volunteerHours;
  final int learningHours;
  final DateTime updatedAt;

  CommunityMetrics({
    required this.communityId,
    required this.memberCount,
    required this.activeEvents,
    required this.volunteerHours,
    required this.learningHours,
    required this.updatedAt,
  });
}
