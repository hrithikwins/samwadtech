import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_route.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_checkpoint.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_journey.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/temple_visit.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/visit_verification.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_progress.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_certificate.dart';

abstract class IPilgrimageRepository {
  // Routes
  Future<List<PilgrimageRoute>> getAllRoutes();
  Future<PilgrimageRoute?> getRouteById(String routeId);
  Future<List<PilgrimageCheckpoint>> getCheckpointsByRouteId(String routeId);

  // Journeys
  Future<List<PilgrimageJourney>> getJourneysByUserId(String userId);
  Future<PilgrimageJourney?> getJourneyById(String journeyId);
  Future<void> createJourney(PilgrimageJourney journey);
  Future<void> updateJourneyStatus(String journeyId, String status);

  // Progress
  Future<PilgrimageProgress?> getProgressByJourneyId(String journeyId);
  Future<void> updateProgress(PilgrimageProgress progress);

  // Visits
  Future<List<TempleVisit>> getVisitsByUserId(String userId);
  Future<TempleVisit?> getVisitById(String visitId);
  Future<void> recordVisit(TempleVisit visit);

  // Verifications
  Future<void> addVerification(VisitVerification verification);
  Future<List<VisitVerification>> getVerificationsByVisitId(String visitId);

  // Certificates
  Future<List<PilgrimageCertificate>> getCertificatesByUserId(String userId);
  Future<void> issueCertificate(PilgrimageCertificate certificate);
}
