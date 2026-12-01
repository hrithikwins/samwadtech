class CommunityEngagement {
  final String communityId;
  final int dailyActiveMembers;
  final int weeklyActiveMembers;
  final int monthlyActiveMembers;
  final DateTime recordedAt;

  CommunityEngagement({
    required this.communityId,
    required this.dailyActiveMembers,
    required this.weeklyActiveMembers,
    required this.monthlyActiveMembers,
    required this.recordedAt,
  });
}
