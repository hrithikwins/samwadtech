class EventMilestone {
  final String id;
  final String eventId;
  final String title;
  final String? description;
  final DateTime? reachedAt;
  final bool isRequired;

  EventMilestone({
    required this.id,
    required this.eventId,
    required this.title,
    this.description,
    this.reachedAt,
    this.isRequired = false,
  });
}
