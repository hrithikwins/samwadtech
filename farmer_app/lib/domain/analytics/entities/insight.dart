enum InsightType { growth, impact, participation, health, outcome }
enum InsightSource { metric, trend, cohort_analysis, pattern_detection }

class Insight {
  final String id;
  final String title;
  final String description;
  final InsightType type;
  final InsightSource source;
  final List<String> relatedMetricIds;
  final List<InsightRecommendation> recommendations;
  final DateTime detectedAt;

  Insight({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.source,
    required this.relatedMetricIds,
    required this.recommendations,
    required this.detectedAt,
  });
}

class InsightRecommendation {
  final String action;
  final String rationale;
  final String expectedImpact;

  InsightRecommendation({
    required this.action,
    required this.rationale,
    required this.expectedImpact,
  });
}
