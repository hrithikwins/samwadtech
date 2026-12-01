class SacredMilestone {
  final String id;
  final String userId;
  final String title;
  final String description;
  final DateTime achievedAt;
  final String? badgeId;
  final Map<String, dynamic> metadata;

  SacredMilestone({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.achievedAt,
    this.badgeId,
    this.metadata = const {},
  });

  factory SacredMilestone.fromMap(Map<String, dynamic> map) {
    return SacredMilestone(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      achievedAt: map['achieved_at'] != null
          ? DateTime.tryParse(map['achieved_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      badgeId: map['badge_id']?.toString(),
      metadata: map['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'description': description,
        'achieved_at': achievedAt.toIso8601String(),
        'badge_id': badgeId,
        'metadata': metadata,
      };
}
