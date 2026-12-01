import '../entities/learning_core.dart';
import '../entities/learning_framework.dart';
import '../entities/learning_extensions.dart';

abstract class LearningRepository {
  Future<LearningProgram?> getProgram(String id);
  Future<List<LearningProgram>> listPrograms();
  Future<Course?> getCourse(String id);
  Future<List<Course>> listCoursesByProgram(String programId);
}

abstract class EnrollmentRepository {
  Future<void> enroll(Enrollment enrollment);
  Future<Enrollment?> getEnrollment(String id);
  Future<List<Enrollment>> getEnrollmentsByUser(String userId);
}

abstract class CurriculumRepository {
  Future<Curriculum?> getCurriculum(String id);
  Future<void> saveCurriculum(Curriculum curriculum);
}

abstract class TeacherRepository {
  Future<TeacherProfile?> getTeacherProfile(String serviceProfileId);
  Future<List<TeachingAssignment>> getAssignmentsByTeacher(String teacherId);
}

abstract class CertificateRepository {
  Future<void> issueCertificate(Certificate certificate);
  Future<Certificate?> getCertificate(String id);
  Future<List<Certificate>> getCertificatesByUser(String userId);
}
