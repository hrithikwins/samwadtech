import 'discovery_engine.dart';

/// Event emitted when a new interest is added to a user's profile.
class InterestAdded {
  final String userId;
  final String interestId;
  final DateTime timestamp;

  InterestAdded({
    required this.userId,
    required this.interestId,
    required this.timestamp,
  });
}

/// Event emitted when a user's discovery profile is updated.
class DiscoveryProfileUpdated {
  final String userId;
  final JourneyStage newStage;
  final DateTime timestamp;

  DiscoveryProfileUpdated({
    required this.userId,
    required this.newStage,
    required this.timestamp,
  });
}

/// Event emitted when a new recommendation is generated for a user.
class RecommendationGenerated {
  final String userId;
  final String recommendationId;
  final DiscoveryEntityType entityType;
  final String entityId;
  final DateTime timestamp;

  RecommendationGenerated({
    required this.userId,
    required this.recommendationId,
    required this.entityType,
    required this.entityId,
    required this.timestamp,
  });
}

/// Event emitted when an affinity score is updated.
class AffinityUpdated {
  final String userId;
  final String categoryId;
  final double newScore;
  final DateTime timestamp;

  AffinityUpdated({
    required this.userId,
    required this.categoryId,
    required this.newScore,
    required this.timestamp,
  });
}

/// Event emitted when a new journey recommendation is created.
class JourneyRecommendationCreated {
  final String userId;
  final JourneyStage suggestedStage;
  final DateTime timestamp;

  JourneyRecommendationCreated({
    required this.userId,
    required this.suggestedStage,
    required this.timestamp,
  });
}
