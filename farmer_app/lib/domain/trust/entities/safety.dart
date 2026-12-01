enum SafetyIncidentSeverity {
  low,
  medium,
  high,
  critical
}

enum SafetyActionType {
  warning,
  contentRemoval,
  temporarySuspension,
  permanentBan,
  escalation
}

class SafetyReport {
  final String id;
  final String reporterId;
  final String targetId;
  final String targetType;
  final String category; // Fraud, Impersonation, Harassment, etc.
  final String description;
  final List<String> evidenceUrls;
  final DateTime reportedAt;
  final bool isResolved;

  const SafetyReport({
    required this.id,
    required this.reporterId,
    required this.targetId,
    required this.targetType,
    required this.category,
    required this.description,
    this.evidenceUrls = const [],
    required this.reportedAt,
    this.isResolved = false,
  });
}

class SafetyIncident {
  final String id;
  final List<String> reportIds;
  final String targetId;
  final SafetyIncidentSeverity severity;
  final String status;
  final DateTime createdAt;
  final DateTime? resolvedAt;

  const SafetyIncident({
    required this.id,
    required this.reportIds,
    required this.targetId,
    required this.severity,
    required this.status,
    required this.createdAt,
    this.resolvedAt,
  });
}

class SafetyReview {
  final String id;
  final String incidentId;
  final String reviewerId;
  final String notes;
  final DateTime reviewedAt;
  final List<SafetyAction> recommendedActions;

  const SafetyReview({
    required this.id,
    required this.incidentId,
    required this.reviewerId,
    required this.notes,
    required this.reviewedAt,
    this.recommendedActions = const [],
  });
}

class SafetyAction {
  final String id;
  final String incidentId;
  final SafetyActionType type;
  final String executorId;
  final String reason;
  final DateTime executedAt;
  final DateTime? expiresAt;

  const SafetyAction({
    required this.id,
    required this.incidentId,
    required this.type,
    required this.executorId,
    required this.reason,
    required this.executedAt,
    this.expiresAt,
  });
}
