import 'insight.dart';

enum MetricCategory {
  identity,
  organization,
  volunteering,
  pilgrimage,
  learning,
  community,
  events,
  donations,
  provider,
  booking,
  system
}

class MetricDefinition {
  final String id;
  final String name;
  final String description;
  final MetricCategory category;
  final String unit; // e.g., 'count', 'hours', 'percentage'
  final String aggregationType; // e.g., 'sum', 'avg', 'max'

  MetricDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.unit,
    required this.aggregationType,
  });
}

class MetricValue {
  final String metricDefinitionId;
  final dynamic value;
  final DateTime timestamp;
  final Map<String, String> dimensions; // e.g., {'org_id': '...', 'region': '...'}

  MetricValue({
    required this.metricDefinitionId,
    required this.value,
    required this.timestamp,
    required this.dimensions,
  });
}

class Metric {
  final MetricDefinition definition;
  final List<MetricValue> values;

  Metric({
    required this.definition,
    required this.values,
  });
}

class AnalyticsSnapshot {
  final String id;
  final String targetId; // ID of the entity (User, Org, Community)
  final String targetType; // 'user', 'organization', 'community'
  final DateTime capturedAt;
  final List<MetricValue> metrics;

  AnalyticsSnapshot({
    required this.id,
    required this.targetId,
    required this.targetType,
    required this.capturedAt,
    required this.metrics,
  });
}

class AnalyticsReport {
  final String id;
  final String title;
  final String description;
  final DateTime generatedAt;
  final DateTime periodStart;
  final DateTime periodEnd;
  final List<Metric> metrics;
  final List<Insight> insights;

  AnalyticsReport({
    required this.id,
    required this.title,
    required this.description,
    required this.generatedAt,
    required this.periodStart,
    required this.periodEnd,
    required this.metrics,
    required this.insights,
  });
}

enum TrendDirection { rising, falling, stable }

class Trend {
  final String metricDefinitionId;
  final TrendDirection direction;
  final double rateOfChange;
  final String description;

  Trend({
    required this.metricDefinitionId,
    required this.direction,
    required this.rateOfChange,
    required this.description,
  });
}
