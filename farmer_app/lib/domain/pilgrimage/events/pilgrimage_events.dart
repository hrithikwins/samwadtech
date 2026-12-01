abstract class PilgrimageEvent {
  final DateTime occurredAt;
  PilgrimageEvent() : occurredAt = DateTime.now();
}

class TempleVisited extends PilgrimageEvent {
  final String userId;
  final String templeUid;
  final String visitId;

  TempleVisited({
    required this.userId,
    required this.templeUid,
    required this.visitId,
  });
}

class PilgrimageStarted extends PilgrimageEvent {
  final String userId;
  final String routeId;
  final String journeyId;

  PilgrimageStarted({
    required this.userId,
    required this.routeId,
    required this.journeyId,
  });
}

class CheckpointReached extends PilgrimageEvent {
  final String userId;
  final String journeyId;
  final String checkpointId;

  CheckpointReached({
    required this.userId,
    required this.journeyId,
    required this.checkpointId,
  });
}

class PilgrimageCompleted extends PilgrimageEvent {
  final String userId;
  final String routeId;
  final String journeyId;

  PilgrimageCompleted({
    required this.userId,
    required this.routeId,
    required this.journeyId,
  });
}

class CertificateIssued extends PilgrimageEvent {
  final String userId;
  final String certificateId;
  final String routeId;

  CertificateIssued({
    required this.userId,
    required this.certificateId,
    required this.routeId,
  });
}

class PassportEntryCreated extends PilgrimageEvent {
  final String userId;
  final String entryId;
  final String entryType;

  PassportEntryCreated({
    required this.userId,
    required this.entryId,
    required this.entryType,
  });
}
