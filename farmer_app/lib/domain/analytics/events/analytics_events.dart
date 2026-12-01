abstract class AnalyticsEvent {
  final String id;
  final DateTime occurredAt;

  AnalyticsEvent({
    required this.id,
    required this.occurredAt,
  });
}

class MetricRecorded extends AnalyticsEvent {
  final String metricDefinitionId;
  final dynamic value;
  final Map<String, String> dimensions;

  MetricRecorded({
    required super.id,
    required super.occurredAt,
    required this.metricDefinitionId,
    required this.value,
    required this.dimensions,
  });
}

class SnapshotGenerated extends AnalyticsEvent {
  final String snapshotId;
  final String targetId;
  final String targetType;

  SnapshotGenerated({
    required super.id,
    required super.occurredAt,
    required this.snapshotId,
    required this.targetId,
    required this.targetType,
  });
}

class InsightGenerated extends AnalyticsEvent {
  final String insightId;
  final String insightType;

  InsightGenerated({
    required super.id,
    required super.occurredAt,
    required this.insightId,
    required this.insightType,
  });
}

class TrendDetected extends AnalyticsEvent {
  final String metricDefinitionId;
  final String direction;

  TrendDetected({
    required super.id,
    required super.occurredAt,
    required this.metricDefinitionId,
    required this.direction,
  });
}

class ImpactCalculated extends AnalyticsEvent {
  final String impactReportId;
  final String ownerId;

  ImpactCalculated({
    required super.id,
    required super.occurredAt,
    required this.impactReportId,
    required this.ownerId,
  });
}
