class EventSeries {
  final String id;
  final String title;
  final String organizationId;
  final String recurrenceRule; // iCal format or similar
  final DateTime startDate;
  final DateTime? endDate;

  EventSeries({
    required this.id,
    required this.title,
    required this.organizationId,
    required this.recurrenceRule,
    required this.startDate,
    this.endDate,
  });
}
