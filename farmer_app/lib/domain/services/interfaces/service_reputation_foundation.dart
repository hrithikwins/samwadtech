abstract class ServiceReputationFoundation {
  Future<double> getTeachingReputation(String userId);
  Future<double> getAstrologyReputation(String userId);
  Future<double> getYogaReputation(String userId);
  Future<double> getAyurvedaReputation(String userId);
  Future<double> getGuideReputation(String userId);
}
