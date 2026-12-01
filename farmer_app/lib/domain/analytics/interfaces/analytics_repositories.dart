import '../entities/analytics_base.dart';
import '../entities/insight.dart';
import '../entities/impact_framework.dart';

abstract class IAnalyticsRepository {
  Future<AnalyticsReport> getReport(String reportId);
  Future<List<AnalyticsReport>> getReportsForTarget(String targetId, String targetType);
  Future<void> saveReport(AnalyticsReport report);
}

abstract class IMetricsRepository {
  Future<void> recordMetricValue(MetricValue value);
  Future<List<MetricValue>> getMetricHistory(String definitionId, DateTime start, DateTime end, {Map<String, String>? dimensions});
  Future<MetricDefinition?> getMetricDefinition(String id);
  Future<List<MetricDefinition>> listMetricDefinitions({MetricCategory? category});
}

abstract class IInsightRepository {
  Future<void> saveInsight(Insight insight);
  Future<List<Insight>> getInsightsForTarget(String targetId, {InsightType? type});
  Future<List<Trend>> getLatestTrends({MetricCategory? category});
}

abstract class IImpactRepository {
  Future<void> saveImpactReport(ImpactReport report);
  Future<ImpactReport?> getLatestImpactReport(String ownerId);
  Future<List<ImpactMetric>> getImpactMetrics(String ownerId, {String? categoryId});
}

abstract class ISnapshotRepository {
  Future<void> saveSnapshot(AnalyticsSnapshot snapshot);
  Future<AnalyticsSnapshot?> getLatestSnapshot(String targetId, String targetType);
  Future<List<AnalyticsSnapshot>> getSnapshotHistory(String targetId, String targetType, DateTime start, DateTime end);
}
