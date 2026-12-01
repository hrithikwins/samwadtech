abstract class CommunityEngine {
  Future<String> createThread(String userId, String topic);
  Future<void> sendMessage(String userId, String threadId, String content);
}
