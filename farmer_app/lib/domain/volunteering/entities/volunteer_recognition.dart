class VolunteerRecognition {
  final String id;
  final String volunteerId;
  final String organizationId;
  final String categoryId;
  final String levelId;
  final String issuerId;
  final DateTime issuedAt;

  VolunteerRecognition({
    required this.id,
    required this.volunteerId,
    required this.organizationId,
    required this.categoryId,
    required this.levelId,
    required this.issuerId,
    required this.issuedAt,
  });
}

class RecognitionCategory {
  final String id;
  final String name; // e.g., Volunteer of Month, Outstanding Service

  RecognitionCategory({
    required this.id,
    required this.name,
  });
}

class RecognitionIssuer {
  final String id;
  final String organizationId;
  final String name;
  final String role;

  RecognitionIssuer({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.role,
  });
}

class RecognitionLevel {
  final String id;
  final String name; // e.g., Local, Regional, National
  final int rank;

  RecognitionLevel({
    required this.id,
    required this.name,
    required this.rank,
  });
}
