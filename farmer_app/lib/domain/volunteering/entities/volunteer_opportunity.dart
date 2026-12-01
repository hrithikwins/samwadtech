class VolunteerOpportunity {
  final String id;
  final String organizationId;
  final String? programId;
  final String title;
  final String description;
  final String category; // e.g., Temple Service, Annadanam, Teaching, etc.
  final List<String> requiredSkills;
  final String location;
  final bool isDigital;
  final String status;

  VolunteerOpportunity({
    required this.id,
    required this.organizationId,
    this.programId,
    required this.title,
    required this.description,
    required this.category,
    required this.requiredSkills,
    required this.location,
    required this.isDigital,
    required this.status,
  });
}
