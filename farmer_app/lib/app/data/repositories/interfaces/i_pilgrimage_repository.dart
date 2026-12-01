import '../../models/pilgrimage/pilgrimage_journey.dart';
import '../../models/pilgrimage/pilgrimage_progress.dart';
import '../../models/pilgrimage/pilgrimage_completion.dart';

abstract class IPilgrimageRepository {
  Future<List<PilgrimageJourney>> getUserJourneys(String userId);
  Future<PilgrimageJourney?> getJourney(String journeyId);
  Future<void> startJourney(PilgrimageJourney journey);
  Future<void> updateJourneyStatus(String journeyId, JourneyStatus status);
  Future<PilgrimageProgress?> getProgress(String journeyId);
  Future<void> completePilgrimage(PilgrimageCompletion completion);
}
