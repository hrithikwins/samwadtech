import 'package:dharma_kendra/domain/pilgrimage/value_objects/pilgrimage_enums.dart';

class TempleVisit {
  final String visitId;
  final String userId;
  final String templeUid;
  final DateTime timestamp;
  final VisitType visitType;
  final VerificationStatus verificationStatus;
  final VerificationMethod? verificationMethod;
  final String? notes;
  final Map<String, dynamic> metadata;

  TempleVisit({
    required this.visitId,
    required this.userId,
    required this.templeUid,
    required this.timestamp,
    this.visitType = VisitType.casual,
    this.verificationStatus = VerificationStatus.pending,
    this.verificationMethod,
    this.notes,
    this.metadata = const {},
  });
}
