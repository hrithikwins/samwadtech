class VolunteerAssignment {
  final String id;
  final String volunteerId;
  final String opportunityId;
  final String status;
  final DateTime assignedAt;
  final DateTime? completedAt;

  VolunteerAssignment({
    required this.id,
    required this.volunteerId,
    required this.opportunityId,
    required this.status,
    required this.assignedAt,
    this.completedAt,
  });
}

class VolunteerParticipation {
  final String id;
  final String volunteerId;
  final String programId;
  final DateTime joinedAt;
  final String role;

  VolunteerParticipation({
    required this.id,
    required this.volunteerId,
    required this.programId,
    required this.joinedAt,
    required this.role,
  });
}
