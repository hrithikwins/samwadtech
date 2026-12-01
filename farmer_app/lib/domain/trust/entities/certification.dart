class Certification {
  final String id;
  final String targetId; // User, Organization, etc.
  final String title;
  final String description;
  final String issuerId;
  final DateTime issuedAt;
  final DateTime? expiresAt;
  final String certificateUrl;
  final String? blockchainHash;
  final Map<String, dynamic> metadata;

  const Certification({
    required this.id,
    required this.targetId,
    required this.title,
    required this.description,
    required this.issuerId,
    required this.issuedAt,
    this.expiresAt,
    required this.certificateUrl,
    this.blockchainHash,
    this.metadata = const {},
  });
}

class CertificationIssuer {
  final String id;
  final String name;
  final String organizationId;
  final bool isAuthorized;
  final List<String> authorizedCategories;

  const CertificationIssuer({
    required this.id,
    required this.name,
    required this.organizationId,
    this.isAuthorized = true,
    this.authorizedCategories = const [],
  });
}

class CertificationRecord {
  final String id;
  final String certificationId;
  final String recipientId;
  final String status; // Valid, Revoked, Expired
  final DateTime updatedAt;

  const CertificationRecord({
    required this.id,
    required this.certificationId,
    required this.recipientId,
    required this.status,
    required this.updatedAt,
  });
}

class CertificationVerification {
  final String id;
  final String certificationId;
  final String verifierId;
  final bool isValid;
  final DateTime verifiedAt;
  final String? notes;

  const CertificationVerification({
    required this.id,
    required this.certificationId,
    required this.verifierId,
    required this.isValid,
    required this.verifiedAt,
    this.notes,
  });
}
