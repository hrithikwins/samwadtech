import 'package:dharma_kendra/domain/trust/entities/trust_profile.dart';

abstract class ITrustRepository {
  Future<TrustProfile?> getProfileByEntity(String entityId, String entityType);
  Future<void> saveProfile(TrustProfile profile);
  Future<void> addSignal(TrustSignal signal);
  Future<void> addMilestone(TrustMilestone milestone);
  Future<List<TrustHistory>> getHistory(String profileId);
}
