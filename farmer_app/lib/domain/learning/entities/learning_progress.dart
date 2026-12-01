class LearningProgress {
  final String userId;
  final String courseId;
  final double completionPercentage;
  final DateTime? completedAt;

  LearningProgress({
    required this.userId,
    required this.courseId,
    this.completionPercentage = 0.0,
    this.completedAt,
  });
}
