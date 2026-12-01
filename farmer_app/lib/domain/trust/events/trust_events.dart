abstract class TrustEvent {
  final String id;
  final DateTime occurredAt;

  const TrustEvent({
    required this.id,
    required this.occurredAt,
  });
}

class VerificationRequested extends TrustEvent {
  final String requestId;
  final String targetId;
  final String requesterId;

  const VerificationRequested({
    required super.id,
    required super.occurredAt,
    required this.requestId,
    required this.targetId,
    required this.requesterId,
  });
}

class VerificationGranted extends TrustEvent {
  final String verificationId;
  final String targetId;
  final String authorityId;

  const VerificationGranted({
    required super.id,
    required super.occurredAt,
    required this.verificationId,
    required this.targetId,
    required this.authorityId,
  });
}

class VerificationRevoked extends TrustEvent {
  final String verificationId;
  final String targetId;
  final String reason;

  const VerificationRevoked({
    required super.id,
    required super.occurredAt,
    required this.verificationId,
    required this.targetId,
    required this.reason,
  });
}

class DisputeCreated extends TrustEvent {
  final String disputeId;
  final String initiatorId;
  final String category;

  const DisputeCreated({
    required super.id,
    required super.occurredAt,
    required this.disputeId,
    required this.initiatorId,
    required this.category,
  });
}

class DisputeResolved extends TrustEvent {
  final String disputeId;
  final String resolutionId;
  final String outcome;

  const DisputeResolved({
    required super.id,
    required super.occurredAt,
    required this.disputeId,
    required this.resolutionId,
    required this.outcome,
  });
}

class SafetyIncidentReported extends TrustEvent {
  final String reportId;
  final String targetId;
  final String category;

  const SafetyIncidentReported({
    required super.id,
    required super.occurredAt,
    required this.reportId,
    required this.targetId,
    required this.category,
  });
}

class CertificationIssued extends TrustEvent {
  final String certificationId;
  final String recipientId;
  final String issuerId;

  const CertificationIssued({
    required super.id,
    required super.occurredAt,
    required this.certificationId,
    required this.recipientId,
    required this.issuerId,
  });
}
