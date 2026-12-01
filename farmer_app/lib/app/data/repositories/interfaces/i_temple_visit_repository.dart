import '../../models/pilgrimage/temple_visit.dart';

abstract class ITempleVisitRepository {
  Future<List<TempleVisit>> getUserVisits(String userId);
  Future<TempleVisit?> getVisit(String visitId);
  Future<void> recordVisit(TempleVisit visit);
  Future<void> verifyVisit(String visitId, VerificationStatus status, VerificationMethod method);
  Future<List<TempleVisit>> getTempleVisits(String templeUid);
}
