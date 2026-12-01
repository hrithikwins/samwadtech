abstract class CommunityEvent {
  final DateTime occurredAt;
  CommunityEvent() : occurredAt = DateTime.now();
}

class CommunityCreated extends CommunityEvent {
  final String communityId;
  final String creatorId;

  CommunityCreated({
    required this.communityId,
    required this.creatorId,
  });
}

class MemberJoinedCommunity extends CommunityEvent {
  final String communityId;
  final String userId;

  MemberJoinedCommunity({
    required this.communityId,
    required this.userId,
  });
}

class MemberLeftCommunity extends CommunityEvent {
  final String communityId;
  final String userId;

  MemberLeftCommunity({
    required this.communityId,
    required this.userId,
  });
}

class CommunityMilestoneReached extends CommunityEvent {
  final String communityId;
  final String milestoneId;

  CommunityMilestoneReached({
    required this.communityId,
    required this.milestoneId,
  });
}

class CommunityRecognitionAwarded extends CommunityEvent {
  final String communityId;
  final String userId;
  final String recognitionId;

  CommunityRecognitionAwarded({
    required this.communityId,
    required this.userId,
    required this.recognitionId,
  });
}

class CommunityLeadershipAssigned extends CommunityEvent {
  final String communityId;
  final String userId;
  final String position;

  CommunityLeadershipAssigned({
    required this.communityId,
    required this.userId,
    required this.position,
  });
}
