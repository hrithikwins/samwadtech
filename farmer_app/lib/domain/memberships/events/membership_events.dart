abstract class MembershipEvent {
  final DateTime occurredAt;
  MembershipEvent() : occurredAt = DateTime.now();
}

class UserJoinedOrganization extends MembershipEvent {
  final String userId;
  final String organizationId;
  final String role;

  UserJoinedOrganization({
    required this.userId,
    required this.organizationId,
    required this.role,
  });
}
