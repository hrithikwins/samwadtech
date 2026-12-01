class EventProgram {
  final String id;
  final String eventId;
  final String title;
  final String? description;
  final List<String> sessionIds;

  EventProgram({
    required this.id,
    required this.eventId,
    required this.title,
    this.description,
    required this.sessionIds,
  });
}
