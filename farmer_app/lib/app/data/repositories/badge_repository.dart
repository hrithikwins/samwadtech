import 'package:dharma_kendra/app/data/models/badge_models.dart';

abstract class BadgeRepository {
  Future<List<Badge>> getBadges({BadgeTier? tier, String? categoryId});
  Future<Badge?> getBadgeById(String id);
  Future<List<UserBadge>> getUserBadges(String userId);
  Future<void> awardBadge(String userId, String badgeId, {String? achievementId, Map<String, dynamic>? metadata});
  Future<void> revokeBadge(String userId, String badgeId, String reason);
}
