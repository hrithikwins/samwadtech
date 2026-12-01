class VolunteerHours {
  final String volunteerId;
  final double totalHours;
  final Map<String, double> hoursByOrganization;

  VolunteerHours({
    required this.volunteerId,
    required this.totalHours,
    required this.hoursByOrganization,
  });
}

class VolunteerSession {
  final String id;
  final String volunteerId;
  final String opportunityId;
  final DateTime startTime;
  final DateTime? endTime;
  final String status;

  VolunteerSession({
    required this.id,
    required this.volunteerId,
    required this.opportunityId,
    required this.startTime,
    this.endTime,
    required this.status,
  });
}

class VolunteerTimeRecord {
  final String id;
  final String sessionId;
  final double durationInHours;
  final DateTime recordedAt;

  VolunteerTimeRecord({
    required this.id,
    required this.sessionId,
    required this.durationInHours,
    required this.recordedAt,
  });
}
