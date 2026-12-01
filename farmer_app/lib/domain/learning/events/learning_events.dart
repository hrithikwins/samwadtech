class EnrollmentCreated {
  final String enrollmentId;
  final String userId;
  final String targetId;
  final DateTime occurredAt;

  EnrollmentCreated({
    required this.enrollmentId,
    required this.userId,
    required this.targetId,
    required this.occurredAt,
  });
}

class CourseStarted {
  final String userId;
  final String courseId;
  final DateTime occurredAt;

  CourseStarted({
    required this.userId,
    required this.courseId,
    required this.occurredAt,
  });
}

class ModuleCompleted {
  final String userId;
  final String moduleId;
  final DateTime occurredAt;

  ModuleCompleted({
    required this.userId,
    required this.moduleId,
    required this.occurredAt,
  });
}

class ProgramCompleted {
  final String userId;
  final String programId;
  final DateTime occurredAt;

  ProgramCompleted({
    required this.userId,
    required this.programId,
    required this.occurredAt,
  });
}

class CertificateIssued {
  final String certificateId;
  final String userId;
  final String issuerId;
  final DateTime occurredAt;

  CertificateIssued({
    required this.certificateId,
    required this.userId,
    required this.issuerId,
    required this.occurredAt,
  });
}

class TeacherAssigned {
  final String teacherId;
  final String courseId;
  final String role;
  final DateTime occurredAt;

  TeacherAssigned({
    required this.teacherId,
    required this.courseId,
    required this.role,
    required this.occurredAt,
  });
}

class CurriculumPublished {
  final String curriculumId;
  final int version;
  final DateTime occurredAt;

  CurriculumPublished({
    required this.curriculumId,
    required this.version,
    required this.occurredAt,
  });
}
