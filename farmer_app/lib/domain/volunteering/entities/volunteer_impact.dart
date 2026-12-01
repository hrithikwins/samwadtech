class VolunteerImpact {
  final String volunteerId;
  final List<ImpactRecord> records;
  final Map<String, double> aggregateImpact; // categoryName -> totalValue

  VolunteerImpact({
    required this.volunteerId,
    required this.records,
    this.aggregateImpact = const {},
  });
}

class ImpactCategory {
  final String id;
  final String name; // e.g., Meals Served, People Assisted, etc.
  final String unit; // e.g., Count, Liters, Kgs

  ImpactCategory({
    required this.id,
    required this.name,
    required this.unit,
  });
}

class ImpactRecord {
  final String id;
  final String volunteerId;
  final String organizationId;
  final String categoryId;
  final double value;
  final DateTime recordedAt;
  final String? eventId;
  final VerificationLevel verificationLevel;

  ImpactRecord({
    required this.id,
    required this.volunteerId,
    required this.organizationId,
    required this.categoryId,
    required this.value,
    required this.recordedAt,
    this.eventId,
    required this.verificationLevel,
  });
}

enum VerificationLevel {
  selfReported,
  organizationVerified,
  eventVerified,
  platformVerified
}

class ImpactMetricType {
  static const String peopleHelped = 'People Helped';
  static const String mealsServed = 'Meals Served';
  static const String eventsSupported = 'Events Supported';
  static const String pilgrimsAssisted = 'Pilgrims Assisted';
  static const String coursesSupported = 'Courses Supported';
  static const String communitiesServed = 'Communities Served';
}
