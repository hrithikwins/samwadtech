/// Supported discoverable entity types in the Dharma ecosystem.
enum DiscoveryEntityType {
  temple,
  ashram,
  matha,
  mission,
  trust,
  event,
  pilgrimage,
  teacher,
  astrologer,
  pandit,
  yogaTeacher,
  ayurvedacharya,
  course,
  volunteerOpportunity,
  community,
  donationCampaign,
}

/// Types of relationships between nodes in the Dharma Graph.
enum RelationshipType {
  follows,
  volunteersAt,
  completed,
  learnedFrom,
  visited,
  donatedTo,
  joined,
  memberOf,
}

/// Source of a recommendation.
enum RecommendationSource {
  algorithmic,
  manual,
  social,
  nearby,
}

/// Priority level for a recommendation.
enum RecommendationPriority {
  low,
  medium,
  high,
  urgent,
}

/// High-level stages of a seeker's journey.
enum JourneyStage {
  newUser,
  activeVolunteer,
  emergingTeacher,
  pilgrim,
  scholar,
  communityBuilder,
}

// --- Phase 2: Discovery Domain Models ---

class DiscoveryProfile {
  final String userId;
  final JourneyStage currentStage;
  final List<AffinityScore> affinities;
  final List<DiscoveryPreference> preferences;
  final DateTime lastUpdated;

  DiscoveryProfile({
    required this.userId,
    required this.currentStage,
    required this.affinities,
    required this.preferences,
    required this.lastUpdated,
  });
}

class DiscoveryPreference {
  final String key;
  final dynamic value;
  final bool isExplicit; // True if user set it, false if inferred

  DiscoveryPreference({
    required this.key,
    required this.value,
    this.isExplicit = true,
  });
}

class Recommendation {
  final String id;
  final String targetUserId;
  final DiscoveryEntityType entityType;
  final String entityId;
  final RecommendationPriority priority;
  final RecommendationSource source;
  final List<RecommendationReason> reasons;
  final double confidenceScore;
  final DateTime generatedAt;
  final Map<String, dynamic> metadata;

  Recommendation({
    required this.id,
    required this.targetUserId,
    required this.entityType,
    required this.entityId,
    required this.priority,
    required this.source,
    required this.reasons,
    required this.confidenceScore,
    required this.generatedAt,
    this.metadata = const {},
  });
}

class RecommendationReason {
  final String description;
  final String? signalId; // Optional reference to the signal that triggered this

  RecommendationReason({
    required this.description,
    this.signalId,
  });
}

class AffinityScore {
  final String categoryId; // e.g., 'Vedanta', 'Shiva Temples'
  final double score; // 0.0 to 1.0
  final DateTime lastUpdated;

  AffinityScore({
    required this.categoryId,
    required this.score,
    required this.lastUpdated,
  });
}

class InterestGraph {
  final List<InterestProfile> userInterests;
  final List<InterestRelationship> relationships;

  InterestGraph({
    required this.userInterests,
    required this.relationships,
  });
}

class JourneySuggestion {
  final String userId;
  final JourneyStage suggestedStage;
  final String rationale;
  final List<JourneyOpportunity> immediateOpportunities;

  JourneySuggestion({
    required this.userId,
    required this.suggestedStage,
    required this.rationale,
    required this.immediateOpportunities,
  });
}

class DiscoverySignal {
  final String id;
  final String userId;
  final String signalType; // e.g., 'TEMPLE_VISIT', 'COURSE_COMPLETED'
  final String entityId;
  final DateTime timestamp;
  final Map<String, dynamic> payload;

  DiscoverySignal({
    required this.id,
    required this.userId,
    required this.signalType,
    required this.entityId,
    required this.timestamp,
    this.payload = const {},
  });
}

// --- Phase 4: Dharma Graph Foundation ---

class DharmaGraphNode {
  final String id;
  final DiscoveryEntityType type;
  final Map<String, dynamic> properties;

  DharmaGraphNode({
    required this.id,
    required this.type,
    this.properties = const {},
  });
}

class DharmaGraphEdge {
  final String id;
  final String fromNodeId;
  final String toNodeId;
  final RelationshipType relationship;
  final Map<String, dynamic> metadata;
  final double strength;

  DharmaGraphEdge({
    required this.id,
    required this.fromNodeId,
    required this.toNodeId,
    required this.relationship,
    this.metadata = const {},
    this.strength = 1.0,
  });
}

class GraphSignal {
  final String edgeId;
  final String signalType;
  final double delta;
  final DateTime timestamp;

  GraphSignal({
    required this.edgeId,
    required this.signalType,
    required this.delta,
    required this.timestamp,
  });
}

// --- Phase 5: Interest Graph ---

class Interest {
  final String id;
  final String name;
  final String categoryId;
  final String description;

  Interest({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.description,
  });
}

class InterestCategory {
  final String id;
  final String name;
  final String? parentCategoryId;

  InterestCategory({
    required this.id,
    required this.name,
    this.parentCategoryId,
  });
}

class InterestProfile {
  final String userId;
  final List<String> interestIds;
  final Map<String, double> interestWeights;

  InterestProfile({
    required this.userId,
    required this.interestIds,
    required this.interestWeights,
  });
}

class InterestRelationship {
  final String interestIdA;
  final String interestIdB;
  final double correlation;

  InterestRelationship({
    required this.interestIdA,
    required this.interestIdB,
    required this.correlation,
  });
}

// --- Phase 6: Recommendation Framework ---

class RecommendationRule {
  final String id;
  final String name;
  final String description;
  final bool isActive;
  final Map<String, dynamic> criteria;

  RecommendationRule({
    required this.id,
    required this.name,
    required this.description,
    this.isActive = true,
    required this.criteria,
  });
}

// --- Phase 7: Location Discovery Foundation ---

class LocationAffinity {
  final String userId;
  final String regionId;
  final double affinityScore;

  LocationAffinity({
    required this.userId,
    required this.regionId,
    required this.affinityScore,
  });
}

class NearbyEntity {
  final String entityId;
  final DiscoveryEntityType entityType;
  final double distanceInMeters;
  final Map<String, dynamic> contextualData;

  NearbyEntity({
    required this.entityId,
    required this.entityType,
    required this.distanceInMeters,
    this.contextualData = const {},
  });
}

class SacredRegion {
  final String id;
  final String name;
  final String description;
  final List<String> associatedDeities;

  SacredRegion({
    required this.id,
    required this.name,
    required this.description,
    this.associatedDeities = const [],
  });
}

class PilgrimageRegion {
  final String id;
  final String name;
  final List<String> circuitEntityIds; // IDs of temples/sites in the circuit

  PilgrimageRegion({
    required this.id,
    required this.name,
    required this.circuitEntityIds,
  });
}

// --- Phase 8: Journey Recommendation Framework ---

class JourneyRecommendation {
  final String id;
  final String userId;
  final JourneyStage targetStage;
  final List<JourneyMilestone> milestones;
  final DateTime createdAt;

  JourneyRecommendation({
    required this.id,
    required this.userId,
    required this.targetStage,
    required this.milestones,
    required this.createdAt,
  });
}

class JourneyMilestone {
  final String id;
  final String title;
  final String description;
  final bool isRequired;
  final DiscoveryEntityType? relatedEntityType;
  final String? relatedEntityId;

  JourneyMilestone({
    required this.id,
    required this.title,
    required this.description,
    this.isRequired = true,
    this.relatedEntityType,
    this.relatedEntityId,
  });
}

class JourneyOpportunity {
  final String id;
  final String title;
  final String description;
  final DiscoveryEntityType entityType;
  final String entityId;

  JourneyOpportunity({
    required this.id,
    required this.title,
    required this.description,
    required this.entityType,
    required this.entityId,
  });
}
