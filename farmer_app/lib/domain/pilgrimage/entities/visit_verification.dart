import 'package:dharma_kendra/domain/pilgrimage/value_objects/pilgrimage_enums.dart';

class VisitVerification {
  final String verificationId;
  final String visitId;
  final EvidenceType evidenceType;
  final String storageUrl;
  final DateTime? capturedAt;
  final String? verifiedBy;
  final Map<String, dynamic> metadata;

  VisitVerification({
    required this.verificationId,
    required this.visitId,
    required this.evidenceType,
    required this.storageUrl,
    this.capturedAt,
    this.verifiedBy,
    this.metadata = const {},
  });
}
