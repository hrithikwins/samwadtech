class EventCertificate {
  final String id;
  final String eventId;
  final String userId;
  final String type; // PARTICIPATION, ATTENDANCE, VOLUNTEER, TEACHING
  final String? certificateUrl;
  final DateTime issuedAt;
  final String issuedBy; // Organization ID

  EventCertificate({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.type,
    this.certificateUrl,
    required this.issuedAt,
    required this.issuedBy,
  });
}
