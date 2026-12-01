abstract class AchievementEvent {
  final DateTime timestamp;
  final String userId;

  AchievementEvent({required this.timestamp, required this.userId});
}

class AchievementUnlocked extends AchievementEvent {
  final String achievementId;
  final String? badgeId;

  AchievementUnlocked({
    required super.timestamp,
    required super.userId,
    required this.achievementId,
    this.badgeId,
  });
}

class AchievementProgressUpdated extends AchievementEvent {
  final String achievementId;
  final double newValue;
  final double increment;

  AchievementProgressUpdated({
    required super.timestamp,
    required super.userId,
    required this.achievementId,
    required this.newValue,
    required this.increment,
  });
}

class BadgeAwarded extends AchievementEvent {
  final String badgeId;
  final String? achievementId;

  BadgeAwarded({
    required super.timestamp,
    required super.userId,
    required this.badgeId,
    this.achievementId,
  });
}

class BadgeRevoked extends AchievementEvent {
  final String badgeId;
  final String reason;

  BadgeRevoked({
    required super.timestamp,
    required super.userId,
    required this.badgeId,
    required this.reason,
  });
}

class ReputationGranted extends AchievementEvent {
  final String categoryId;
  final int points;
  final String reason;

  ReputationGranted({
    required super.timestamp,
    required super.userId,
    required this.categoryId,
    required this.points,
    required this.reason,
  });
}

class ReputationRemoved extends AchievementEvent {
  final String categoryId;
  final int points;
  final String reason;

  ReputationRemoved({
    required super.timestamp,
    required super.userId,
    required this.categoryId,
    required this.points,
    required this.reason,
  });
}

class MilestoneReached extends AchievementEvent {
  final String milestoneId;
  final String? achievementId;
  final double threshold;

  MilestoneReached({
    required super.timestamp,
    required super.userId,
    required this.milestoneId,
    this.achievementId,
    required this.threshold,
  });
}
