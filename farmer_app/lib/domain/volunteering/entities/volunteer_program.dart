class VolunteerProgram {
  final String id;
  final String organizationId;
  final String title;
  final String description;
  final String category;
  final DateTime startDate;
  final DateTime? endDate;
  final String status;

  VolunteerProgram({
    required this.id,
    required this.organizationId,
    required this.title,
    required this.description,
    required this.category,
    required this.startDate,
    this.endDate,
    required this.status,
  });
}
