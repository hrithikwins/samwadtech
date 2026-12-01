import '../../models/pilgrimage/pilgrimage_certificate.dart';

abstract class IPilgrimageCertificateRepository {
  Future<List<PilgrimageCertificate>> getUserCertificates(String userId);
  Future<PilgrimageCertificate?> getCertificate(String certificateId);
  Future<void> issueCertificate(PilgrimageCertificate certificate);
}
