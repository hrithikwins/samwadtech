abstract class LearningEngine {
  Future<void> enroll(String userId, String targetId, String targetType);
  Future<void> logSadhana(String userId, String activityType, int count);
  Future<void> completeModule(String userId, String moduleId);
  Future<void> completeCourse(String userId, String courseId);
}
