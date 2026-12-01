enum CommunityRole {
  member,
  moderator,
  coordinator,
  teacher,
  volunteerLead,
  organizer,
  admin,
  founder,
  studyCircleLead,
  pilgrimageLead,
  mentor,
  regionalLead
}

class RoleHistory {
  final String userId;
  final String communityId;
  final CommunityRole role;
  final DateTime startedAt;
  final DateTime? endedAt;

  RoleHistory({
    required this.userId,
    required this.communityId,
    required this.role,
    required this.startedAt,
    this.endedAt,
  });
}
