class JourneySummary {
  final String userId;
  final int totalVisits;
  final int completedPilgrimages;
  final int activePilgrimages;
  final List<String> topSacredSites;
  final Map<String, dynamic> yatraHistory;

  JourneySummary({
    required this.userId,
    this.totalVisits = 0,
    this.completedPilgrimages = 0,
    this.activePilgrimages = 0,
    this.topSacredSites = const [],
    this.yatraHistory = const {},
  });

  factory JourneySummary.fromMap(Map<String, dynamic> map) {
    return JourneySummary(
      userId: map['user_id']?.toString() ?? '',
      totalVisits: int.tryParse(map['total_visits']?.toString() ?? '0') ?? 0,
      completedPilgrimages: int.tryParse(map['completed_pilgrimages']?.toString() ?? '0') ?? 0,
      activePilgrimages: int.tryParse(map['active_pilgrimages']?.toString() ?? '0') ?? 0,
      topSacredSites: (map['top_sacred_sites'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      yatraHistory: map['yatra_history'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'total_visits': totalVisits,
        'completed_pilgrimages': completedPilgrimages,
        'active_pilgrimages': activePilgrimages,
        'top_sacred_sites': topSacredSites,
        'yatra_history': yatraHistory,
      };
}
