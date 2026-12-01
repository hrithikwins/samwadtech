class PilgrimageProgress {
  final String journeyId;
  final int totalCheckpoints;
  final int completedCheckpoints;
  final List<String> completedCheckpointIds;
  final double percentage;
  final DateTime lastUpdatedAt;

  PilgrimageProgress({
    required this.journeyId,
    required this.totalCheckpoints,
    required this.completedCheckpoints,
    this.completedCheckpointIds = const [],
    required this.percentage,
    required this.lastUpdatedAt,
  });

  factory PilgrimageProgress.fromMap(Map<String, dynamic> map) {
    return PilgrimageProgress(
      journeyId: map['journey_id']?.toString() ?? '',
      totalCheckpoints: int.tryParse(map['total_checkpoints']?.toString() ?? '0') ?? 0,
      completedCheckpoints: int.tryParse(map['completed_checkpoints']?.toString() ?? '0') ?? 0,
      completedCheckpointIds: (map['completed_checkpoint_ids'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      percentage: double.tryParse(map['percentage']?.toString() ?? '0.0') ?? 0.0,
      lastUpdatedAt: map['last_updated_at'] != null
          ? DateTime.tryParse(map['last_updated_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'journey_id': journeyId,
        'total_checkpoints': totalCheckpoints,
        'completed_checkpoints': completedCheckpoints,
        'completed_checkpoint_ids': completedCheckpointIds,
        'percentage': percentage,
        'last_updated_at': lastUpdatedAt.toIso8601String(),
      };
}
