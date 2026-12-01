class VolunteerLeadership {
  final String id;
  final String volunteerId;
  final String organizationId;
  final LeadershipRole role;
  final DateTime startDate;
  final DateTime? endDate;
  final String authorizedBy;
  final String status; // active, completed, historical

  VolunteerLeadership({
    required this.id,
    required this.volunteerId,
    required this.organizationId,
    required this.role,
    required this.startDate,
    this.endDate,
    required this.authorizedBy,
    required this.status,
  });
}

class LeadershipRole {
  final String id;
  final String title; // Volunteer, Senior Volunteer, Coordinator, Team Lead, etc.
  final int rank; // For hierarchical progression

  LeadershipRole({
    required this.id,
    required this.title,
    required this.rank,
  });

  static List<LeadershipRole> get standardPath => [
    LeadershipRole(id: 'v', title: 'Volunteer', rank: 1),
    LeadershipRole(id: 'sv', title: 'Senior Volunteer', rank: 2),
    LeadershipRole(id: 'c', title: 'Coordinator', rank: 3),
    LeadershipRole(id: 'tl', title: 'Team Lead', rank: 4),
    LeadershipRole(id: 'cl', title: 'Community Lead', rank: 5),
    LeadershipRole(id: 'rl', title: 'Regional Lead', rank: 6),
    LeadershipRole(id: 'm', title: 'Mentor', rank: 7),
  ];
}
