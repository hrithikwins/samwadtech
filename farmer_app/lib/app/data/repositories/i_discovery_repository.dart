import '../models/discovery_engine.dart';

/// Repository for managing Discovery Profiles and general Discovery logic.
abstract class IDiscoveryRepository {
  Future<DiscoveryProfile> getProfile(String userId);
  Future<void> updateProfile(DiscoveryProfile profile);
  Future<List<NearbyEntity>> getNearbyEntities(double lat, double lng, {double radiusInMeters});
  Future<void> recordSignal(DiscoverySignal signal);
}

/// Repository for managing entity and journey recommendations.
abstract class IRecommendationRepository {
  Future<List<Recommendation>> getRecommendations(String userId, {int limit});
  Future<void> dismissRecommendation(String recommendationId);
  Future<void> recordFeedback(String recommendationId, bool wasHelpful);
}

/// Repository for managing user interests and the interest graph.
abstract class IInterestRepository {
  Future<List<Interest>> getAllInterests();
  Future<InterestProfile> getUserInterests(String userId);
  Future<void> addInterest(String userId, String interestId);
  Future<void> removeInterest(String userId, String interestId);
  Future<List<InterestCategory>> getCategories();
}

/// Repository for managing the Dharma Graph relationships.
abstract class IGraphRepository {
  Future<List<DharmaGraphEdge>> getRelationships(String nodeId);
  Future<void> addRelationship(DharmaGraphEdge edge);
  Future<void> updateRelationshipStrength(String edgeId, double delta);
  Future<DharmaGraphNode> getNode(String nodeId, DiscoveryEntityType type);
}

/// Repository for managing high-level Journey Recommendations.
abstract class IJourneyRecommendationRepository {
  Future<JourneyRecommendation?> getCurrentJourney(String userId);
  Future<void> completeMilestone(String userId, String milestoneId);
  Future<List<JourneyOpportunity>> getOpportunities(String userId);
}
