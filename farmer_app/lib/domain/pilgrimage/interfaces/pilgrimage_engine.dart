import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_journey.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/temple_visit.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_progress.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_certificate.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/dharma_passport_entry.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_route.dart';

abstract class PilgrimageEngine {
  // Hub Aggregate
  Future<PilgrimageHubData> getPilgrimageHubData(String userId);

  // Route Explorer
  Future<RouteExplorerData> getRouteExplorerData(String userId, String routeId);

  // Visit Logging
  Future<void> logTempleVisit(TempleVisit visit);

  // Passport
  Future<List<DharmaPassportEntry>> getPassportEntries(String userId);

  // Legacy/Simplified recording
  Future<void> recordVisit(String userId, String templeUid);

  // Status
  Future<String> getPilgrimageStatus(String userId, String routeId);
}

class PilgrimageHubData {
  final List<PilgrimageJourney> myJourneys;
  final List<PilgrimageRoute> sacredRoutes;
  final List<TempleVisit> recentVisits;
  final List<PilgrimageCertificate> certificates;
  final List<dynamic> milestones; // Integration with Achievement Engine

  PilgrimageHubData({
    required this.myJourneys,
    required this.sacredRoutes,
    required this.recentVisits,
    required this.certificates,
    required this.milestones,
  });
}

class RouteExplorerData {
  final PilgrimageRoute route;
  final List<dynamic> checkpoints; // Can include temple details
  final PilgrimageProgress? progress;
  final bool isCompleted;

  RouteExplorerData({
    required this.route,
    required this.checkpoints,
    this.progress,
    required this.isCompleted,
  });
}
