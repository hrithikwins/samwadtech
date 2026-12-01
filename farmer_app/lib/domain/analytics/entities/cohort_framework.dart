class Cohort {
  final String id;
  final CohortDefinition definition;
  final List<String> memberIds;
  final DateTime createdAt;

  Cohort({
    required this.id,
    required this.definition,
    required this.memberIds,
    required this.createdAt,
  });
}

class CohortDefinition {
  final String name;
  final String description;
  final Map<String, dynamic> criteria; // Filter criteria for cohort membership

  CohortDefinition({
    required this.name,
    required this.description,
    required this.criteria,
  });
}

class CohortAnalysis {
  final String cohortId;
  final Map<String, dynamic> results;
  final DateTime analyzedAt;

  CohortAnalysis({
    required this.cohortId,
    required this.results,
    required this.analyzedAt,
  });
}
