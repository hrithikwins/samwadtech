class Experience {
  final String id;
  final String credentialId;
  final String role;
  final String organization;
  final DateTime startDate;
  final DateTime? endDate;
  final String description;

  const Experience({
    required this.id,
    required this.credentialId,
    required this.role,
    required this.organization,
    required this.startDate,
    this.endDate,
    required this.description,
  });
}
