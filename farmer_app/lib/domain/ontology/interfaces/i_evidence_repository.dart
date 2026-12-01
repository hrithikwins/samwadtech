import '../entities/knowledge_verification.dart';

abstract class IEvidenceRepository {
  Future<List<Evidence>> getEvidence(String factId);
  Future<void> saveEvidence(Evidence evidence);
  Future<void> updateVerification(String evidenceId, EvidenceVerification verification);
  Future<List<EvidenceType>> getEvidenceTypes();
}
