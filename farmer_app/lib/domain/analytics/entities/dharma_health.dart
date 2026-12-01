class DharmaHealthScore {
  final String targetId;
  final String targetType; // 'organization', 'community', 'ecosystem'
  final double overallScore; // 0.0 to 100.0
  final List<DharmaIndicator> indicators;
  final DateTime calculatedAt;

  DharmaHealthScore({
    required this.targetId,
    required this.targetType,
    required this.overallScore,
    required this.indicators,
    required this.calculatedAt,
  });
}

class DharmaIndicator {
  final String name;
  final double score;
  final String weight; // How much this indicator contributes to the health score
  final List<HealthSignal> contributingSignals;

  DharmaIndicator({
    required this.name,
    required this.score,
    required this.weight,
    required this.contributingSignals,
  });
}

class HealthSignal {
  final String sourceId;
  final String signalType; // e.g., 'VolunteerGrowth', 'LearningEngagement'
  final dynamic value;
  final DateTime timestamp;

  HealthSignal({
    required this.sourceId,
    required this.signalType,
    required this.value,
    required this.timestamp,
  });
}
