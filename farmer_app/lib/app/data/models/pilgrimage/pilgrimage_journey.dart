enum JourneyStatus { active, completed, abandoned, paused }

class PilgrimageJourney {
  final String id;
  final String userId;
  final String routeId;
  final JourneyStatus status;
  final DateTime startedAt;
  final DateTime? completedAt;
  final Map<String, dynamic> metadata;

  PilgrimageJourney({
    required this.id,
    required this.userId,
    required this.routeId,
    this.status = JourneyStatus.active,
    required this.startedAt,
    this.completedAt,
    this.metadata = const {},
  });

  factory PilgrimageJourney.fromMap(Map<String, dynamic> map) {
    return PilgrimageJourney(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      routeId: map['route_id']?.toString() ?? '',
      status: JourneyStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => JourneyStatus.active,
      ),
      startedAt: map['started_at'] != null
          ? DateTime.tryParse(map['started_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      completedAt: map['completed_at'] != null
          ? DateTime.tryParse(map['completed_at'].toString())
          : null,
      metadata: map['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'route_id': routeId,
        'status': status.name,
        'started_at': startedAt.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
        'metadata': metadata,
      };
}
