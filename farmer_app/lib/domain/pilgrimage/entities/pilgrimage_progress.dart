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
    this.completedCheckpoints = 0,
    this.completedCheckpointIds = const [],
    this.percentage = 0.0,
    required this.lastUpdatedAt,
  });
}
