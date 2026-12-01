class AchievementCategory {
  final String id;
  final String name;
  final String? description;
  final String? icon;

  AchievementCategory({
    required this.id,
    required this.name,
    this.description,
    this.icon,
  });

  factory AchievementCategory.fromMap(Map<String, dynamic> map) {
    return AchievementCategory(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      icon: map['icon'],
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'icon': icon,
      };
}

enum AchievementTier {
  bronze,
  silver,
  gold,
  platinum,
  diamond,
  legacy
}

class Achievement {
  final String id;
  final String categoryId;
  final String title;
  final String description;
  final AchievementTier tier;
  final List<AchievementRequirement> requirements;
  final String? iconUrl;
  final bool isHidden;

  Achievement({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.tier,
    required this.requirements,
    this.iconUrl,
    this.isHidden = false,
  });

  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      id: map['id'],
      categoryId: map['category_id'],
      title: map['title'],
      description: map['description'],
      tier: AchievementTier.values.firstWhere(
        (e) => e.name.toUpperCase() == map['tier']?.toString().toUpperCase(),
        orElse: () => AchievementTier.bronze,
      ),
      requirements: (map['requirements'] as List? ?? [])
          .map((r) => AchievementRequirement.fromMap(r))
          .toList(),
      iconUrl: map['icon_url'],
      isHidden: map['is_hidden'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'category_id': categoryId,
        'title': title,
        'description': description,
        'tier': tier.name.toUpperCase(),
        'requirements': requirements.map((r) => r.toMap()).toList(),
        'icon_url': iconUrl,
        'is_hidden': isHidden,
      };
}

class AchievementRequirement {
  final String id;
  final String description;
  final String type; // e.g., 'PROGRESS', 'ACTION', 'ACHIEVEMENT'
  final Map<String, dynamic> criteria;

  AchievementRequirement({
    required this.id,
    required this.description,
    required this.type,
    required this.criteria,
  });

  factory AchievementRequirement.fromMap(Map<String, dynamic> map) {
    return AchievementRequirement(
      id: map['id'],
      description: map['description'],
      type: map['type'],
      criteria: map['criteria'] ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'description': description,
        'type': type,
        'criteria': criteria,
      };
}

class AchievementProgress {
  final String userId;
  final String achievementId;
  final double currentValue;
  final double targetValue;
  final DateTime lastUpdated;
  final Map<String, dynamic> metadata;

  AchievementProgress({
    required this.userId,
    required this.achievementId,
    required this.currentValue,
    required this.targetValue,
    required this.lastUpdated,
    this.metadata = const {},
  });

  bool get isCompleted => currentValue >= targetValue;
  double get percentage => (currentValue / targetValue).clamp(0.0, 1.0);

  factory AchievementProgress.fromMap(Map<String, dynamic> map) {
    return AchievementProgress(
      userId: map['user_id'],
      achievementId: map['achievement_id'],
      currentValue: (map['current_value'] as num).toDouble(),
      targetValue: (map['target_value'] as num).toDouble(),
      lastUpdated: DateTime.parse(map['last_updated']),
      metadata: map['metadata'] ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'achievement_id': achievementId,
        'current_value': currentValue,
        'target_value': targetValue,
        'last_updated': lastUpdated.toIso8601String(),
        'metadata': metadata,
      };
}

class UserAchievement {
  final String userId;
  final String achievementId;
  final DateTime unlockedAt;
  final String? badgeId;

  UserAchievement({
    required this.userId,
    required this.achievementId,
    required this.unlockedAt,
    this.badgeId,
  });

  factory UserAchievement.fromMap(Map<String, dynamic> map) {
    return UserAchievement(
      userId: map['user_id'],
      achievementId: map['achievement_id'],
      unlockedAt: DateTime.parse(map['unlocked_at']),
      badgeId: map['badge_id'],
    );
  }

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'achievement_id': achievementId,
        'unlocked_at': unlockedAt.toIso8601String(),
        'badge_id': badgeId,
      };
}

class Milestone {
  final String id;
  final String? achievementId;
  final String label;
  final double threshold;
  final String? iconUrl;

  Milestone({
    required this.id,
    this.achievementId,
    required this.label,
    required this.threshold,
    this.iconUrl,
  });

  factory Milestone.fromMap(Map<String, dynamic> map) {
    return Milestone(
      id: map['id'],
      achievementId: map['achievement_id'],
      label: map['label'],
      threshold: (map['threshold'] as num).toDouble(),
      iconUrl: map['icon_url'],
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'achievement_id': achievementId,
        'label': label,
        'threshold': threshold,
        'icon_url': iconUrl,
      };
}
