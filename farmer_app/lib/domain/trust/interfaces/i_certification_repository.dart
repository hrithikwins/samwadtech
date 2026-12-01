import 'package:dharma_kendra/domain/trust/entities/certification.dart';

abstract class ICertificationRepository {
  Future<Certification?> getById(String id);
  Future<List<Certification>> getByRecipient(String recipientId);
  Future<void> issueCertification(Certification certification);
  Future<void> revokeCertification(String certificationId, String reason);
  Future<void> verifyCertification(CertificationVerification verification);
}
