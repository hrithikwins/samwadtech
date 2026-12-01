class ImpactMetric {
  final String id;
  final String categoryId;
  final String name;
  final double value;
  final String unit;
  final DateTime timestamp;

  ImpactMetric({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.value,
    required this.unit,
    required this.timestamp,
  });
}

class ImpactCategory {
  final String id;
  final String name;
  final String description;

  ImpactCategory({
    required this.id,
    required this.name,
    required this.description,
  });
}

class ImpactReport {
  final String id;
  final String ownerId; // Org, User, or Community ID
  final List<ImpactOutcome> outcomes;
  final DateTime periodStart;
  final DateTime periodEnd;

  ImpactReport({
    required this.id,
    required this.ownerId,
    required this.outcomes,
    required this.periodStart,
    required this.periodEnd,
  });
}

class ImpactOutcome {
  final String title;
  final String description;
  final List<ImpactMetric> contributingMetrics;

  ImpactOutcome({
    required this.title,
    required this.description,
    required this.contributingMetrics,
  });
}
