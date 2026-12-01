class EventSession {
  final String id;
  final String eventId;
  final String title;
  final DateTime startTime;
  final DateTime endTime;
  final String? location;

  EventSession({
    required this.id,
    required this.eventId,
    required this.title,
    required this.startTime,
    required this.endTime,
    this.location,
  });
}
