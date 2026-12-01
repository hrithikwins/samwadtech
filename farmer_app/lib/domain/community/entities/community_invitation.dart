class CommunityInvitation {
  final String id;
  final String communityId;
  final String invitedUserId;
  final String invitedByUserId;
  final DateTime invitedAt;
  final DateTime? expiresAt;

  CommunityInvitation({
    required this.id,
    required this.communityId,
    required this.invitedUserId,
    required this.invitedByUserId,
    required this.invitedAt,
    this.expiresAt,
  });
}
