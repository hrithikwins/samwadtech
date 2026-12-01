class PilgrimageCertificate {
  final String id;
  final String userId;
  final String routeId;
  final String journeyId;
  final DateTime issuedAt;
  final String? issuerOrganizationId;
  final String certificateUrl;
  final String? blockchainReference;
  final Map<String, dynamic> metadata;

  PilgrimageCertificate({
    required this.id,
    required this.userId,
    required this.routeId,
    required this.journeyId,
    required this.issuedAt,
    this.issuerOrganizationId,
    required this.certificateUrl,
    this.blockchainReference,
    this.metadata = const {},
  });

  factory PilgrimageCertificate.fromMap(Map<String, dynamic> map) {
    return PilgrimageCertificate(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      routeId: map['route_id']?.toString() ?? '',
      journeyId: map['journey_id']?.toString() ?? '',
      issuedAt: map['issued_at'] != null
          ? DateTime.tryParse(map['issued_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      issuerOrganizationId: map['issuer_organization_id']?.toString(),
      certificateUrl: map['certificate_url']?.toString() ?? '',
      blockchainReference: map['blockchain_reference']?.toString(),
      metadata: map['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'route_id': routeId,
        'journey_id': journeyId,
        'issued_at': issuedAt.toIso8601String(),
        'issuer_organization_id': issuerOrganizationId,
        'certificate_url': certificateUrl,
        'blockchain_reference': blockchainReference,
        'metadata': metadata,
      };
}
