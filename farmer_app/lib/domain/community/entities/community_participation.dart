class CommunityParticipation {
  final String id;
  final String userId;
  final String communityId;
  final String activityType; // e.g., 'event', 'study', 'volunteer'
  final String activityId;
  final DateTime occurredAt;
  final Map<String, dynamic> metadata;

  CommunityParticipation({
    required this.id,
    required this.userId,
    required this.communityId,
    required this.activityType,
    required this.activityId,
    required this.occurredAt,
    this.metadata = const {},
  });
}
