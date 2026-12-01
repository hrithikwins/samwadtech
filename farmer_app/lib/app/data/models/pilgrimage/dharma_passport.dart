class DharmaPassport {
  final String userId;
  final List<String> entryIds;
  final Map<String, dynamic> stats;
  final DateTime lastUpdatedAt;

  DharmaPassport({
    required this.userId,
    this.entryIds = const [],
    this.stats = const {},
    required this.lastUpdatedAt,
  });

  factory DharmaPassport.fromMap(Map<String, dynamic> map) {
    return DharmaPassport(
      userId: map['user_id']?.toString() ?? '',
      entryIds: (map['entry_ids'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      stats: map['stats'] as Map<String, dynamic>? ?? {},
      lastUpdatedAt: map['last_updated_at'] != null
          ? DateTime.tryParse(map['last_updated_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'entry_ids': entryIds,
        'stats': stats,
        'last_updated_at': lastUpdatedAt.toIso8601String(),
      };
}
