class PilgrimageCertificate {
  final String certificateId;
  final String userId;
  final String routeId;
  final String journeyId;
  final DateTime issuedAt;
  final String? issuerOrganizationId;
  final String certificateUrl;
  final String? blockchainReference;
  final Map<String, dynamic> metadata;

  PilgrimageCertificate({
    required this.certificateId,
    required this.userId,
    required this.routeId,
    required this.journeyId,
    required this.issuedAt,
    this.issuerOrganizationId,
    required this.certificateUrl,
    this.blockchainReference,
    this.metadata = const {},
  });
}
