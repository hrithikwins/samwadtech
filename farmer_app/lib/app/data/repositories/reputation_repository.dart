import 'package:dharma_kendra/app/data/models/reputation_models.dart';

abstract class ReputationRepository {
  Future<ReputationProfile?> getProfile(String userId);
  Future<List<ReputationSnapshot>> getSnapshots(String userId, {DateTime? start, DateTime? end});
  Future<void> updateProfileScore(String userId, String categoryId, int pointDelta);
}

abstract class ReputationLedgerRepository {
  Future<void> recordEvent(ReputationEvent event);
  Future<List<ReputationEvent>> getEvents(String userId, {String? categoryId, int? limit});
  Future<ReputationLedger> getFullLedger(String userId);
}
