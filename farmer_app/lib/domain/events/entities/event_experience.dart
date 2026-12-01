import '../value_objects/experience_metadata.dart';

class EventExperience {
  final String id;
  final String eventId;
  final String userId;
  final ExperienceMetadata metadata;
  final DateTime capturedAt;

  EventExperience({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.metadata,
    required this.capturedAt,
  });
}
