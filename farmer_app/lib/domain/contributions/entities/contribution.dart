class Contribution {
  final String id;
  final String userId;
  final String targetEntityId; // e.g., temple slug
  final String status; // PENDING, VERIFIED, REJECTED
  final DateTime submittedAt;

  Contribution({
    required this.id,
    required this.userId,
    required this.targetEntityId,
    required this.status,
    required this.submittedAt,
  });
}
