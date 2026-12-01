import 'package:dharma_kendra/domain/pilgrimage/interfaces/pilgrimage_engine.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_journey.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_route.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/temple_visit.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_certificate.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/dharma_passport_entry.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_progress.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_checkpoint.dart';
import 'package:dharma_kendra/domain/pilgrimage/config/sacred_routes.dart';

class PilgrimageAggregateServiceImpl implements PilgrimageEngine {
  final List<TempleVisit> _visits = [];
  final List<PilgrimageJourney> _journeys = [];
  final List<PilgrimageCertificate> _certificates = [];

  PilgrimageAggregateServiceImpl() {
    // Initialize journeys for initial sacred routes
    for (var config in INITIAL_SACRED_ROUTES) {
      final routeId = config.name.toLowerCase().replaceAll(' ', '-');
      _journeys.add(
        PilgrimageJourney(
          journeyId: 'journey-$routeId',
          userId: 'current-user-uuid',
          routeId: routeId,
          startedAt: DateTime.now().subtract(const Duration(days: 30)),
        )
      );
    }
  }

  @override
  Future<PilgrimageHubData> getPilgrimageHubData(String userId) async {
    return PilgrimageHubData(
      myJourneys: _journeys.where((j) => j.userId == userId).toList(),
      sacredRoutes: INITIAL_SACRED_ROUTES.map((config) => PilgrimageRoute(
        routeId: config.name.toLowerCase().replaceAll(' ', '-'),
        name: config.name,
        description: config.description,
        routeType: config.type,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      )).toList(),
      recentVisits: _visits.where((v) => v.userId == userId).toList(),
      certificates: _certificates.where((c) => c.userId == userId).toList(),
      milestones: [],
    );
  }

  @override
  Future<RouteExplorerData> getRouteExplorerData(String userId, String routeId) async {
    final config = INITIAL_SACRED_ROUTES.firstWhere(
      (c) => c.name.toLowerCase().replaceAll(' ', '-') == routeId,
      orElse: () => INITIAL_SACRED_ROUTES.first,
    );

    final route = PilgrimageRoute(
      routeId: routeId,
      name: config.name,
      description: config.description,
      routeType: config.type,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final checkpoints = config.templeUids.asMap().entries.map((entry) => PilgrimageCheckpoint(
      checkpointId: 'cp-${routeId}-${entry.key}',
      routeId: routeId,
      templeUid: entry.value,
      sequenceOrder: entry.key,
      createdAt: DateTime.now(),
    )).toList();

    final completedIds = _visits
        .where((v) => v.userId == userId && config.templeUids.contains(v.templeUid))
        .map((v) => 'cp-${routeId}-${config.templeUids.indexOf(v.templeUid)}')
        .toSet()
        .toList();

    return RouteExplorerData(
      route: route,
      checkpoints: checkpoints,
      progress: PilgrimageProgress(
        journeyId: 'journey-$routeId',
        totalCheckpoints: checkpoints.length,
        completedCheckpoints: completedIds.length,
        completedCheckpointIds: completedIds,
        percentage: checkpoints.isEmpty ? 0 : completedIds.length / checkpoints.length,
        lastUpdatedAt: DateTime.now(),
      ),
      isCompleted: completedIds.length == checkpoints.length,
    );
  }

  @override
  Future<void> logTempleVisit(TempleVisit visit) async {
    _visits.add(visit);

    // Check if any route is now completed
    for (var config in INITIAL_SACRED_ROUTES) {
      final routeId = config.name.toLowerCase().replaceAll(' ', '-');
      final completedCount = _visits
          .where((v) => v.userId == visit.userId && config.templeUids.contains(v.templeUid))
          .map((v) => v.templeUid)
          .toSet()
          .length;

      if (completedCount == config.templeUids.length) {
        // Issue certificate if not already issued
        if (!_certificates.any((c) => c.userId == visit.userId && c.routeId == routeId)) {
          _certificates.add(
            PilgrimageCertificate(
              certificateId: 'cert-$routeId-${visit.userId}',
              userId: visit.userId,
              routeId: routeId,
              journeyId: 'journey-$routeId',
              issuedAt: DateTime.now(),
              certificateUrl: 'https://dharma-kendra.com/certs/$routeId',
            )
          );
        }
      }
    }
  }

  @override
  Future<List<DharmaPassportEntry>> getPassportEntries(String userId) async {
    return [];
  }

  @override
  Future<void> recordVisit(String userId, String templeUid) async {
    final visit = TempleVisit(
      visitId: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      templeUid: templeUid,
      timestamp: DateTime.now(),
    );
    await logTempleVisit(visit);
  }

  @override
  Future<String> getPilgrimageStatus(String userId, String routeId) async {
    return 'in_progress';
  }
}
