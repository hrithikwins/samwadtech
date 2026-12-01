class TeacherProfile {
  final String serviceProfileId; // Reference to ServiceProviderEngine
  final List<String> specializations;
  final List<TeachingQualification> qualifications;
  final String? bio;
  final String? parampara;

  TeacherProfile({
    required this.serviceProfileId,
    required this.specializations,
    required this.qualifications,
    this.bio,
    this.parampara,
  });
}

class TeachingQualification {
  final String title;
  final String institution;
  final DateTime yearAwarded;
  final String? certificateUrl;

  TeachingQualification({
    required this.title,
    required this.institution,
    required this.yearAwarded,
    this.certificateUrl,
  });
}

class TeachingAssignment {
  final String teacherId;
  final String courseId;
  final String role; // MainAcharya, Assistant, Mentor
  final DateTime assignedAt;

  TeachingAssignment({
    required this.teacherId,
    required this.courseId,
    required this.role,
    required this.assignedAt,
  });
}

class TeachingSpecialization {
  final String id;
  final String name;
  final String category; // Sanskrit, Yoga, Vedanta, etc.

  TeachingSpecialization({
    required this.id,
    required this.name,
    required this.category,
  });
}

class StudentProfile {
  final String userId; // Reference to IdentityEngine
  final List<String> interests;
  final String? background;
  final List<String> enrolledProgramIds;

  StudentProfile({
    required this.userId,
    required this.interests,
    this.background,
    required this.enrolledProgramIds,
  });
}

class Enrollment {
  final String id;
  final String userId;
  final String targetId; // CourseId or ProgramId
  final String targetType; // Course, Program, Gurukul
  final DateTime enrolledAt;
  final String status; // Active, Completed, Dropped

  Enrollment({
    required this.id,
    required this.userId,
    required this.targetId,
    required this.targetType,
    required this.enrolledAt,
    required this.status,
  });
}

class LearningRecord {
  final String id;
  final String userId;
  final String courseId;
  final List<String> completedLessonIds;
  final List<String> completedModuleIds;
  final DateTime? completedAt;

  LearningRecord({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.completedLessonIds,
    required this.completedModuleIds,
    this.completedAt,
  });
}

class AcademicJourney {
  final String userId;
  final List<Enrollment> enrollments;
  final List<String> certificateIds;
  final Map<String, dynamic> metadata;

  AcademicJourney({
    required this.userId,
    required this.enrollments,
    required this.certificateIds,
    required this.metadata,
  });
}
