class TrustProfile {
  final String id;
  final String entityId;
  final String entityType;
  final List<TrustSignal> signals;
  final List<TrustMilestone> milestones;
  final DateTime lastUpdatedAt;

  const TrustProfile({
    required this.id,
    required this.entityId,
    required this.entityType,
    this.signals = const [],
    this.milestones = const [],
    required this.lastUpdatedAt,
  });
}

class TrustSignal {
  final String id;
  final String profileId;
  final String name; // Years Active, Verified Contributions, etc.
  final String value;
  final String category;
  final DateTime capturedAt;

  const TrustSignal({
    required this.id,
    required this.profileId,
    required this.name,
    required this.value,
    required this.category,
    required this.capturedAt,
  });
}

class TrustHistory {
  final String id;
  final String profileId;
  final String eventType;
  final String description;
  final DateTime occurredAt;
  final Map<String, dynamic> metadata;

  const TrustHistory({
    required this.id,
    required this.profileId,
    required this.eventType,
    required this.description,
    required this.occurredAt,
    this.metadata = const {},
  });
}

class TrustMilestone {
  final String id;
  final String profileId;
  final String title;
  final String description;
  final DateTime achievedAt;

  const TrustMilestone({
    required this.id,
    required this.profileId,
    required this.title,
    required this.description,
    required this.achievedAt,
  });
}
