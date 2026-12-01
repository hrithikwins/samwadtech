import 'package:dharma_kendra/domain/pilgrimage/value_objects/pilgrimage_status.dart';

class PilgrimageJourney {
  final String journeyId;
  final String userId;
  final String routeId;
  final PilgrimageStatus status;
  final DateTime startedAt;
  final DateTime? completedAt;
  final Map<String, dynamic> metadata;

  PilgrimageJourney({
    required this.journeyId,
    required this.userId,
    required this.routeId,
    this.status = PilgrimageStatus.active,
    required this.startedAt,
    this.completedAt,
    this.metadata = const {},
  });
}
