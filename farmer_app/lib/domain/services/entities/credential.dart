class Credential {
  final String id;
  final String serviceProfileId;
  final String type; // certification, lineage, etc.
  final String title;
  final String issuer;
  final DateTime issuedAt;
  final DateTime? expiresAt;
  final String verificationId;

  const Credential({
    required this.id,
    required this.serviceProfileId,
    required this.type,
    required this.title,
    required this.issuer,
    required this.issuedAt,
    this.expiresAt,
    required this.verificationId,
  });
}
