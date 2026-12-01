import '../value_objects/participant_role.dart';
import '../value_objects/participation_status.dart';

class EventParticipation {
  final String id;
  final String eventId;
  final String userId;
  final List<ParticipantRole> roles;
  final ParticipationStatus status;
  final DateTime registeredAt;

  EventParticipation({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.roles,
    required this.status,
    required this.registeredAt,
  });
}
