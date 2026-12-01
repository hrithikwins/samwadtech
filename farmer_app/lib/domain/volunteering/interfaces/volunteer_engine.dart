abstract class VolunteerEngine {
  Future<void> logHours(String userId, String taskId, int hours);
  Future<List<String>> getAvailableTasks(String userId);
}
