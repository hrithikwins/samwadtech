class CommunityMilestone {
  final String id;
  final String communityId;
  final String title;
  final String description;
  final double targetValue;
  final String metricType;
  final bool isReached;

  CommunityMilestone({
    required this.id,
    required this.communityId,
    required this.title,
    required this.description,
    required this.targetValue,
    required this.metricType,
    this.isReached = false,
  });
}
