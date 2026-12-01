abstract class AchievementEngine {
  Future<void> evaluateProgress(String userId, String eventType, Map<String, dynamic> payload);
  Future<List<String>> getUserBadges(String userId);
}
