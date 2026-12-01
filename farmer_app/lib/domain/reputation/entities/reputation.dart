class Reputation {
  final String userId;
  final String domain; // VOLUNTEER, SCHOLAR, PILGRIM
  final int score;
  final DateTime lastUpdated;

  Reputation({
    required this.userId,
    required this.domain,
    required this.score,
    required this.lastUpdated,
  });
}
