class CommunityReputation {
  final String userId;
  final String communityId;
  final Map<String, double> scores; // participation, attendance, contribution, leadership, mentorship, seva
  final DateTime lastUpdatedAt;

  CommunityReputation({
    required this.userId,
    required this.communityId,
    this.scores = const {
      'participation': 0.0,
      'attendance': 0.0,
      'contribution': 0.0,
      'leadership': 0.0,
      'mentorship': 0.0,
      'seva': 0.0,
    },
    required this.lastUpdatedAt,
  });
}

class CommunityHealth {
  final String communityId;
  final double memberGrowth;
  final double participationRate;
  final double leadershipActivity;
  final double eventActivity;
  final double learningActivity;
  final double volunteerActivity;
  final DateTime timestamp;

  CommunityHealth({
    required this.communityId,
    required this.memberGrowth,
    required this.participationRate,
    required this.leadershipActivity,
    required this.eventActivity,
    required this.learningActivity,
    required this.volunteerActivity,
    required this.timestamp,
  });
}

class CommunityContribution {
  final String id;
  final String userId;
  final String communityId;
  final String type; // post, resource, teaching, mentoring, volunteer_work
  final String content;
  final DateTime timestamp;
  final Map<String, dynamic> impactData;

  CommunityContribution({
    required this.id,
    required this.userId,
    required this.communityId,
    required this.type,
    required this.content,
    required this.timestamp,
    this.impactData = const {},
  });
}
