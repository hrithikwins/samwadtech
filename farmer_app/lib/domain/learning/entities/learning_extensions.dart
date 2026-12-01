class CurriculumModule {
  final String id;
  final String title;
  final String description;
  final int order;

  CurriculumModule({
    required this.id,
    required this.title,
    required this.description,
    required this.order,
  });
}

class CurriculumTrack {
  final String id;
  final String name;
  final List<String> curriculumIds;

  CurriculumTrack({
    required this.id,
    required this.name,
    required this.curriculumIds,
  });
}

class CurriculumVersion {
  final String curriculumId;
  final int version;
  final String changeLog;
  final DateTime publishedAt;

  CurriculumVersion({
    required this.curriculumId,
    required this.version,
    required this.changeLog,
    required this.publishedAt,
  });
}

class GurukulProgram {
  final String id;
  final String organizationId;
  final String title;
  final String description;
  final String type; // Traditional, Online, Hybrid
  final bool isResidential;

  GurukulProgram({
    required this.id,
    required this.organizationId,
    required this.title,
    required this.description,
    required this.type,
    required this.isResidential,
  });
}

class ResidentialProgram {
  final String gurukulProgramId;
  final String accommodationDetails;
  final String dailyRoutine;
  final List<String> facilities;

  ResidentialProgram({
    required this.gurukulProgramId,
    required this.accommodationDetails,
    required this.dailyRoutine,
    required this.facilities,
  });
}

class AcharyaAssignment {
  final String gurukulProgramId;
  final String teacherId;
  final String responsibility;

  AcharyaAssignment({
    required this.gurukulProgramId,
    required this.teacherId,
    required this.responsibility,
  });
}

class StudentBatch {
  final String id;
  final String targetId; // CourseId or GurukulProgramId
  final String name;
  final List<String> studentIds;
  final DateTime startDate;
  final DateTime? endDate;

  StudentBatch({
    required this.id,
    required this.targetId,
    required this.name,
    required this.studentIds,
    required this.startDate,
    this.endDate,
  });
}

class Certificate {
  final String id;
  final String userId;
  final String issuerId; // OrganizationId
  final String title;
  final String type; // Course, Mastery, Traditional
  final DateTime issuedAt;
  final String? verificationUrl;
  final String? metadata;

  Certificate({
    required this.id,
    required this.userId,
    required this.issuerId,
    required this.title,
    required this.type,
    required this.issuedAt,
    this.verificationUrl,
    this.metadata,
  });
}

class CertificateType {
  final String id;
  final String name;
  final String description;

  CertificateType({
    required this.id,
    required this.name,
    required this.description,
  });
}

class CertificateIssuer {
  final String organizationId;
  final String authorityName;
  final String? accreditationDetails;

  CertificateIssuer({
    required this.organizationId,
    required this.authorityName,
    this.accreditationDetails,
  });
}

class CertificateVerification {
  final String certificateId;
  final bool isValid;
  final DateTime verifiedAt;
  final String? verifiedBy;

  CertificateVerification({
    required this.certificateId,
    required this.isValid,
    required this.verifiedAt,
    this.verifiedBy,
  });
}
