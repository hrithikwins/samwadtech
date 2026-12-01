import 'temple_visit.dart';
import 'pilgrimage_journey.dart';
import 'pilgrimage_checkpoint.dart';
import 'pilgrimage_completion.dart';
import 'pilgrimage_certificate.dart';
import 'dharma_passport.dart';

abstract class PilgrimageEvent {
  final DateTime timestamp;
  final String userId;

  PilgrimageEvent({required this.userId}) : timestamp = DateTime.now();
}

class TempleVisited extends PilgrimageEvent {
  final TempleVisit visit;
  TempleVisited({required super.userId, required this.visit});
}

class VisitVerified extends PilgrimageEvent {
  final String visitId;
  final VerificationStatus status;
  final VerificationMethod method;
  VisitVerified({
    required super.userId,
    required this.visitId,
    required this.status,
    required this.method,
  });
}

class PilgrimageStarted extends PilgrimageEvent {
  final PilgrimageJourney journey;
  PilgrimageStarted({required super.userId, required this.journey});
}

class CheckpointReached extends PilgrimageEvent {
  final String journeyId;
  final PilgrimageCheckpoint checkpoint;
  CheckpointReached({
    required super.userId,
    required this.journeyId,
    required this.checkpoint,
  });
}

class PilgrimageCompleted extends PilgrimageEvent {
  final PilgrimageCompletion completion;
  PilgrimageCompleted({required super.userId, required this.completion});
}

class PassportUpdated extends PilgrimageEvent {
  final DharmaPassport passport;
  PassportUpdated({required super.userId, required this.passport});
}

class CertificateIssued extends PilgrimageEvent {
  final PilgrimageCertificate certificate;
  CertificateIssued({required super.userId, required this.certificate});
}
