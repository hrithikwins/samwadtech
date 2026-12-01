class CommunityRecognition {
  final String id;
  final String userId;
  final String communityId;
  final String title;
  final String reason;
  final String type; // badge, honor, leadership_position
  final DateTime awardedAt;

  CommunityRecognition({
    required this.id,
    required this.userId,
    required this.communityId,
    required this.title,
    required this.reason,
    required this.type,
    required this.awardedAt,
  });
}
