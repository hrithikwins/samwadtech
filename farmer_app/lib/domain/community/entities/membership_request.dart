class MembershipRequest {
  final String id;
  final String userId;
  final String communityId;
  final String? message;
  final DateTime requestedAt;

  MembershipRequest({
    required this.id,
    required this.userId,
    required this.communityId,
    this.message,
    required this.requestedAt,
  });
}
