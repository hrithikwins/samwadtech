import 'package:dharma_kendra/app/data/models/achievement_models.dart';

abstract class AchievementRepository {
  Future<List<AchievementCategory>> getCategories();
  Future<List<Achievement>> getAchievements({String? categoryId});
  Future<Achievement?> getAchievementById(String id);
  Future<List<UserAchievement>> getUserAchievements(String userId);
  Future<void> unlockAchievement(String userId, String achievementId);
}

abstract class AchievementProgressRepository {
  Future<AchievementProgress?> getProgress(String userId, String achievementId);
  Future<List<AchievementProgress>> getAllProgress(String userId);
  Future<void> updateProgress(String userId, String achievementId, double increment, {Map<String, dynamic>? metadata});
  Future<List<Milestone>> getMilestones(String achievementId);
}
