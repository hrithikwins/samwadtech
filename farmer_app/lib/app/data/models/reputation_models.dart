class ReputationCategory {
  final String id;
  final String name;
  final String? description;

  ReputationCategory({
    required this.id,
    required this.name,
    this.description,
  });

  factory ReputationCategory.fromMap(Map<String, dynamic> map) {
    return ReputationCategory(
      id: map['id'],
      name: map['name'],
      description: map['description'],
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
      };
}

class ReputationProfile {
  final String userId;
  final Map<String, int> scores; // Category ID -> Score
  final int totalReputation;
  final String currentRank;

  ReputationProfile({
    required this.userId,
    this.scores = const {},
    this.totalReputation = 0,
    this.currentRank = 'SEEKER',
  });

  factory ReputationProfile.fromMap(Map<String, dynamic> map) {
    return ReputationProfile(
      userId: map['user_id'],
      scores: Map<String, int>.from(map['scores'] ?? {}),
      totalReputation: int.tryParse(map['total_reputation']?.toString() ?? '0') ?? 0,
      currentRank: map['current_rank'] ?? 'SEEKER',
    );
  }

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'scores': scores,
        'total_reputation': totalReputation,
        'current_rank': currentRank,
      };
}

class ReputationEvent {
  final String id;
  final String userId;
  final String categoryId;
  final int points;
  final String sourceEngine;
  final String reason;
  final String? referenceEntityId;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  ReputationEvent({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.points,
    required this.sourceEngine,
    required this.reason,
    this.referenceEntityId,
    required this.timestamp,
    this.metadata = const {},
  });

  factory ReputationEvent.fromMap(Map<String, dynamic> map) {
    return ReputationEvent(
      id: map['id'],
      userId: map['user_id'],
      categoryId: map['category_id'] ?? 'GENERAL',
      points: int.tryParse(map['points']?.toString() ?? '0') ?? 0,
      sourceEngine: map['source_engine'],
      reason: map['reason'],
      referenceEntityId: map['reference_entity_id'],
      timestamp: DateTime.parse(map['timestamp']),
      metadata: map['metadata'] ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'category_id': categoryId,
        'points': points,
        'source_engine': sourceEngine,
        'reason': reason,
        'reference_entity_id': referenceEntityId,
        'timestamp': timestamp.toIso8601String(),
        'metadata': metadata,
      };
}

class ReputationLedger {
  final List<ReputationEvent> events;

  ReputationLedger({required this.events});

  int getTotalForCategory(String categoryId) {
    return events
        .where((e) => e.categoryId == categoryId)
        .fold(0, (sum, e) => sum + e.points);
  }

  int get overallTotal => events.fold(0, (sum, e) => sum + e.points);
}

class ReputationSnapshot {
  final String userId;
  final DateTime snapshotDate;
  final int totalPoints;
  final Map<String, int> categoryBreakdown;

  ReputationSnapshot({
    required this.userId,
    required this.snapshotDate,
    required this.totalPoints,
    required this.categoryBreakdown,
  });

  factory ReputationSnapshot.fromMap(Map<String, dynamic> map) {
    return ReputationSnapshot(
      userId: map['user_id'],
      snapshotDate: DateTime.parse(map['snapshot_date']),
      totalPoints: int.tryParse(map['total_points']?.toString() ?? '0') ?? 0,
      categoryBreakdown: Map<String, int>.from(map['category_breakdown'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'snapshot_date': snapshotDate.toIso8601String(),
        'total_points': totalPoints,
        'category_breakdown': categoryBreakdown,
      };
}
