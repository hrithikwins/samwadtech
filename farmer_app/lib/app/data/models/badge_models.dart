enum BadgeTier {
  bronze,
  silver,
  gold,
  platinum,
  diamond,
  legacy
}

enum BadgeVisibility {
  public,
  private,
  membersOnly
}

class Badge {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final BadgeTier tier;
  final String categoryId;
  final BadgeVisibility visibility;
  final String issuerType; // 'PLATFORM' or 'ORGANIZATION'
  final String? issuerId; // Null if PLATFORM

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.tier,
    required this.categoryId,
    this.visibility = BadgeVisibility.public,
    this.issuerType = 'PLATFORM',
    this.issuerId,
  });

  factory Badge.fromMap(Map<String, dynamic> map) {
    return Badge(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      imageUrl: map['image_url'],
      tier: BadgeTier.values.firstWhere(
        (e) => e.name.toUpperCase() == map['tier']?.toString().toUpperCase(),
        orElse: () => BadgeTier.bronze,
      ),
      categoryId: map['category_id'],
      visibility: BadgeVisibility.values.firstWhere(
        (e) => e.name.toUpperCase() == map['visibility']?.toString().toUpperCase(),
        orElse: () => BadgeVisibility.public,
      ),
      issuerType: map['issuer_type'] ?? 'PLATFORM',
      issuerId: map['issuer_id'],
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'image_url': imageUrl,
        'tier': tier.name.toUpperCase(),
        'category_id': categoryId,
        'visibility': visibility.name.toUpperCase(),
        'issuer_type': issuerType,
        'issuer_id': issuerId,
      };
}

class UserBadge {
  final String userId;
  final String badgeId;
  final DateTime awardedAt;
  final String? achievementId;
  final Map<String, dynamic> metadata;

  UserBadge({
    required this.userId,
    required this.badgeId,
    required this.awardedAt,
    this.achievementId,
    this.metadata = const {},
  });

  factory UserBadge.fromMap(Map<String, dynamic> map) {
    return UserBadge(
      userId: map['user_id'],
      badgeId: map['badge_id'],
      awardedAt: DateTime.parse(map['awarded_at']),
      achievementId: map['achievement_id'],
      metadata: map['metadata'] ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'badge_id': badgeId,
        'awarded_at': awardedAt.toIso8601String(),
        'achievement_id': achievementId,
        'metadata': metadata,
      };
}
