class VerificationEvidence {
  final String id;
  final String verificationId;
  final String type; // Document, Link, Video, PeerReview
  final String metadata; // URL or content

  const VerificationEvidence({
    required this.id,
    required this.verificationId,
    required this.type,
    required this.metadata,
  });
}
