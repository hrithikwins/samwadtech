class VolunteerCertificate {
  final String id;
  final String volunteerId;
  final String issuerId;
  final String templateId;
  final String verificationCode;
  final DateTime issuedAt;
  final String certificateUrl;

  VolunteerCertificate({
    required this.id,
    required this.volunteerId,
    required this.issuerId,
    required this.templateId,
    required this.verificationCode,
    required this.issuedAt,
    required this.certificateUrl,
  });
}

class CertificateIssuer {
  final String id;
  final String organizationId;
  final String name;

  CertificateIssuer({
    required this.id,
    required this.organizationId,
    required this.name,
  });
}

class CertificateTemplate {
  final String id;
  final String organizationId;
  final String title;
  final String body;

  CertificateTemplate({
    required this.id,
    required this.organizationId,
    required this.title,
    required this.body,
  });
}

class CertificateRecord {
  final String certificateId;
  final String volunteerId;
  final DateTime achievementDate;

  CertificateRecord({
    required this.certificateId,
    required this.volunteerId,
    required this.achievementDate,
  });
}
