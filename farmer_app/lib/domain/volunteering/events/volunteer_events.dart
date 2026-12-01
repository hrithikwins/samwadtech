abstract class VolunteerEvent {
  final DateTime occurredAt;
  VolunteerEvent() : occurredAt = DateTime.now();
}

class VolunteerJoined extends VolunteerEvent {
  final String userId;
  final String organizationId;

  VolunteerJoined({
    required this.userId,
    required this.organizationId,
  });
}

class VolunteerAssigned extends VolunteerEvent {
  final String userId;
  final String opportunityId;

  VolunteerAssigned({
    required this.userId,
    required this.opportunityId,
  });
}

class VolunteerSessionCompleted extends VolunteerEvent {
  final String sessionId;
  final String userId;
  final double hours;

  VolunteerSessionCompleted({
    required this.sessionId,
    required this.userId,
    required this.hours,
  });
}

class VolunteerHoursRecorded extends VolunteerEvent {
  final String userId;
  final String organizationId;
  final double hours;

  VolunteerHoursRecorded({
    required this.userId,
    required this.organizationId,
    required this.hours,
  });
}

class VolunteerImpactRecorded extends VolunteerEvent {
  final String userId;
  final String impactRecordId;

  VolunteerImpactRecorded({
    required this.userId,
    required this.impactRecordId,
  });
}

class VolunteerRecognized extends VolunteerEvent {
  final String userId;
  final String recognitionId;

  VolunteerRecognized({
    required this.userId,
    required this.recognitionId,
  });
}

class VolunteerPromoted extends VolunteerEvent {
  final String userId;
  final String leadershipId;
  final String newLevel;

  VolunteerPromoted({
    required this.userId,
    required this.leadershipId,
    required this.newLevel,
  });
}

class VolunteerCertified extends VolunteerEvent {
  final String userId;
  final String certificateId;

  VolunteerCertified({
    required this.userId,
    required this.certificateId,
  });
}
