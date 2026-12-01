class MilestoneEvent {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String? activityId;
  final DateTime occurredAt;

  MilestoneEvent({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    this.activityId,
    required this.occurredAt,
  });
}

class CelebrationEvent {
  final String id;
  final String milestoneId;
  final String type; // e.g. "Anniversary", "MilestoneReached"
  final Map<String, dynamic> celebrationData;

  CelebrationEvent({
    required this.id,
    required this.milestoneId,
    required this.type,
    required this.celebrationData,
  });
}

class RecognitionEvent {
  final String id;
  final String milestoneId;
  final String recognizedBy; // Organization ID or User ID
  final String message;

  RecognitionEvent({
    required this.id,
    required this.milestoneId,
    required this.recognizedBy,
    required this.message,
  });
}
