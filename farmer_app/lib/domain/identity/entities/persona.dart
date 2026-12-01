class Persona {
  final String id;
  final String userId;
  final String type; // e.g., SEEKER, PANDIT, VOLUNTEER
  final Map<String, dynamic> metadata;

  Persona({
    required this.id,
    required this.userId,
    required this.type,
    this.metadata = const {},
  });
}
