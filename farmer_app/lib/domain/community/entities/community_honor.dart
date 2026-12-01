class CommunityHonor {
  final String id;
  final String userId;
  final String communityId;
  final String honorTitle;
  final DateTime conferredAt;

  CommunityHonor({
    required this.id,
    required this.userId,
    required this.communityId,
    required this.honorTitle,
    required this.conferredAt,
  });
}
