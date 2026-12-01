class CommunityJourney {
  final String id;
  final String userId;
  final String communityId;
  final DateTime startedAt;
  final List<String> completedMilestoneIds;

  CommunityJourney({
    required this.id,
    required this.userId,
    required this.communityId,
    required this.startedAt,
    this.completedMilestoneIds = const [],
  });
}
