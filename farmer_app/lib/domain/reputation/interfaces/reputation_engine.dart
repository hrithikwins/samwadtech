abstract class ReputationEngine {
  Future<void> updateReputation(String userId, String domain, int delta, String reason);
  Future<int> getScore(String userId, String domain);
}
