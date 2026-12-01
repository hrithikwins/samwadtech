import 'analytics_base.dart';

class OrganizationMetrics {
  final String organizationId;
  final List<MetricValue> coreMetrics;
  final List<OrganizationImpact> impacts;

  OrganizationMetrics({
    required this.organizationId,
    required this.coreMetrics,
    required this.impacts,
  });
}

class OrganizationSnapshot {
  final String organizationId;
  final DateTime capturedAt;
  final int totalMembers;
  final int activeVolunteers;
  final double totalImpactScore;
  final Map<String, dynamic> metadata;

  OrganizationSnapshot({
    required this.organizationId,
    required this.capturedAt,
    required this.totalMembers,
    required this.activeVolunteers,
    required this.totalImpactScore,
    required this.metadata,
  });
}

class OrganizationImpact {
  final String category; // e.g., 'Educational', 'Social', 'Spiritual'
  final String description;
  final double value;
  final String unit;

  OrganizationImpact({
    required this.category,
    required this.description,
    required this.value,
    required this.unit,
  });
}
