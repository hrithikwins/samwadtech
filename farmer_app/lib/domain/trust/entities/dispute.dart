enum DisputeStatus {
  opened,
  underInvestigation,
  mediation,
  resolved,
  closed,
  appealed
}

class Dispute {
  final String id;
  final String category; // Provider, Booking, Donation, etc.
  final List<DisputeParticipant> participants;
  final String initiatorId;
  final String reason;
  final DisputeStatus status;
  final DateTime createdAt;
  final DateTime? resolvedAt;

  const Dispute({
    required this.id,
    required this.category,
    required this.participants,
    required this.initiatorId,
    required this.reason,
    required this.status,
    required this.createdAt,
    this.resolvedAt,
  });
}

class DisputeParticipant {
  final String entityId;
  final String role; // Claimant, Defendant, Mediator, Arbitrator
  final String entityType; // User, Organization

  const DisputeParticipant({
    required this.entityId,
    required this.role,
    required this.entityType,
  });
}

class DisputeResolution {
  final String id;
  final String disputeId;
  final String outcome;
  final String reasoning;
  final String mediatorId;
  final List<String> actionsTaken;
  final DateTime resolvedAt;

  const DisputeResolution({
    required this.id,
    required this.disputeId,
    required this.outcome,
    required this.reasoning,
    required this.mediatorId,
    this.actionsTaken = const [],
    required this.resolvedAt,
  });
}
