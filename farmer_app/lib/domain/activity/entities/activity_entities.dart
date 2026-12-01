import '../value_objects/activity_values.dart';

class Activity {
  final String id;
  final String actorId;
  final ActivityType type;
  final ActivitySource source;
  final ActivityTarget? target;
  final ActivityMetadata metadata;
  final ActivityVisibility visibility;
  final DateTime createdAt;

  Activity({
    required this.id,
    required this.actorId,
    required this.type,
    required this.source,
    this.target,
    required this.metadata,
    required this.visibility,
    required this.createdAt,
  });
}

class TimelineEntry {
  final String id;
  final String activityId;
  final String userId;
  final DateTime entryDate;
  final bool isMilestone;

  TimelineEntry({
    required this.id,
    required this.activityId,
    required this.userId,
    required this.entryDate,
    this.isMilestone = false,
  });
}
