import 'package:dharma_kendra/domain/trust/entities/verification.dart';

abstract class IVerificationRepository {
  Future<Verification?> getById(String id);
  Future<List<Verification>> getByTarget(String targetId, String targetType);
  Future<void> saveVerification(Verification verification);
  Future<void> requestVerification(VerificationRequest request);
  Future<void> saveEvidence(VerificationEvidence evidence);
  Future<List<VerificationRequest>> getPendingRequests();
}
