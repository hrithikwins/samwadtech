abstract class AchievementEvent {
  final DateTime occurredAt;
  AchievementEvent() : occurredAt = DateTime.now();
}

class AchievementUnlocked extends AchievementEvent {
  final String userId;
  final String achievementId;

  AchievementUnlocked({
    required this.userId,
    required this.achievementId,
  });
}

class BadgeAwarded extends AchievementEvent {
  final String userId;
  final String badgeId;

  BadgeAwarded({
    required this.userId,
    required this.badgeId,
  });
}
