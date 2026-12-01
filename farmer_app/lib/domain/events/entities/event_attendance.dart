class EventAttendance {
  final String id;
  final String eventId;
  final String? sessionId;
  final String userId;
  final DateTime recordedAt;
  final String? verifiedBy; // User ID of the verifier (organizer/volunteer)

  EventAttendance({
    required this.id,
    required this.eventId,
    this.sessionId,
    required this.userId,
    required this.recordedAt,
    this.verifiedBy,
  });
}
