class VolunteerProfile {
  final String userId;
  final String bio;
  final List<String> interests;
  final DateTime joinedAt;

  VolunteerProfile({
    required this.userId,
    required this.bio,
    required this.interests,
    required this.joinedAt,
  });
}

class VolunteerRelationship {
  final String userId;
  final String organizationId;
  final DateTime joinDate;
  final DateTime? lastActiveDate;
  final String status; // Active, Inactive, Completed
  final List<String> rolesHeld; // Historical roles
  final List<String> eventsSupported; // Event IDs
  final double totalHours;
  final String impactSummary;
  final List<String> recognitions;
  final String currentLeadershipLevel;

  VolunteerRelationship({
    required this.userId,
    required this.organizationId,
    required this.joinDate,
    this.lastActiveDate,
    required this.status,
    required this.rolesHeld,
    required this.eventsSupported,
    required this.totalHours,
    required this.impactSummary,
    required this.recognitions,
    required this.currentLeadershipLevel,
  });

  int get yearsActive => DateTime.now().difference(joinDate).inDays ~/ 365;
}
