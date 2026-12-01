abstract class EventDomainEvent {
  final String eventId;
  final DateTime occurredAt;

  EventDomainEvent(this.eventId, this.occurredAt);
}

class EventCreated extends EventDomainEvent {
  final String title;
  final String organizationId;
  EventCreated(super.eventId, super.occurredAt, this.title, this.organizationId);
}

class EventPublished extends EventDomainEvent {
  EventPublished(super.eventId, super.occurredAt);
}

class RegistrationOpened extends EventDomainEvent {
  RegistrationOpened(super.eventId, super.occurredAt);
}

class ParticipantRegistered extends EventDomainEvent {
  final String userId;
  ParticipantRegistered(super.eventId, super.occurredAt, this.userId);
}

class AttendanceRecorded extends EventDomainEvent {
  final String userId;
  final String? sessionId;
  AttendanceRecorded(super.eventId, super.occurredAt, this.userId, this.sessionId);
}

class EventCompleted extends EventDomainEvent {
  EventCompleted(super.eventId, super.occurredAt);
}

class CertificateIssued extends EventDomainEvent {
  final String userId;
  final String certificateId;
  CertificateIssued(super.eventId, super.occurredAt, this.userId, this.certificateId);
}
