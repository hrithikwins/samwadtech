import 'package:get/get.dart';
import '../../../data/services/realtime_communication_service.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../sangha/controllers/sangha_controller.dart';

class InstitutionTopicChatController extends GetxController {
  final isLoading = true.obs;

  late String institutionId;
  late String topicSlug;
  late String topicTitle;
  late String institutionName;
  late String roomId;

  // WebSocket states
  final chatMessages = <Map<String, dynamic>>[].obs;
  final isTyping = false.obs;
  final typingUsers = <String>[].obs; // Track multiple typing users since it's a group chat
  late Worker _evtWorker;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments as Map<String, dynamic>? ?? {};
    institutionId = args['institutionId'] ?? '';
    topicSlug = args['topicSlug'] ?? '';
    topicTitle = args['topicTitle'] ?? 'Discussion';
    institutionName = args['institutionName'] ?? 'Institution';
    
    // Deterministic roomId for topic chat
    roomId = '${institutionId}_$topicSlug';

    _evtWorker = ever(RealtimeCommunicationService.to.lastInstTopicEvent, _onInstTopicEvent);
    _initializeChat();
  }

  void _onInstTopicEvent(Map<String, dynamic>? eventData) {
    if (eventData == null) return;
    final topic = eventData['topic'] as String;
    final event = eventData['event'] as String;
    final payload = eventData['payload'] as Map<String, dynamic>;

    if (topic == 'inst_topic_chat:$roomId') {
      if (event == 'new_message') {
        final msgId = payload['message_id']?.toString() ?? payload['id']?.toString() ?? '';
        final senderId = payload['sender_id']?.toString() ?? '';
        final isMe = senderId == Get.find<AuthController>().currentUserId;
        final body = payload['body']?.toString() ?? '';
        final timestamp = payload['timestamp']?.toString() ?? DateTime.now().toIso8601String();
        
        final newMsg = {
          'id': msgId,
          'is_me': isMe,
          'senderName': payload['sender_name']?.toString() ?? (isMe ? 'You' : 'Seeker'),
          'content': body,
          'timestamp': timestamp,
        };
        
        if (!chatMessages.any((m) => m['id'] == msgId)) {
          chatMessages.add(newMsg);
        }

        // Record interaction in SanghaController so it appears in unified inbox
        try {
          Get.find<SanghaController>().recordInstTopicInteraction(
            institutionId: institutionId,
            institutionName: institutionName,
            topicSlug: topicSlug,
            topicTitle: topicTitle,
            latestMessage: body,
          );
        } catch (_) {}
      } else if (event == 'typing') {
        final senderId = payload['sender_id']?.toString();
        if (senderId != null && senderId != Get.find<AuthController>().currentUserId) {
          if (!typingUsers.contains(senderId)) {
            typingUsers.add(senderId);
          }
          isTyping.value = typingUsers.isNotEmpty;
        }
      } else if (event == 'typing_stopped') {
        final senderId = payload['sender_id']?.toString();
        if (senderId != null) {
          typingUsers.remove(senderId);
          isTyping.value = typingUsers.isNotEmpty;
        }
      }
    }
  }

  Future<void> _initializeChat() async {
    isLoading.value = true;
    try {
      RealtimeCommunicationService.to.joinInstTopicChat(roomId);
      await _loadHistory();
    } catch (e) {
      Get.snackbar('Error', 'Could not connect to topic channel');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadHistory() async {
    try {
      final res = await RealtimeCommunicationService.to.getInstTopicHistory(roomId);
      final list = res['messages'] as List? ?? [];
      final currentUserId = Get.find<AuthController>().currentUserId;
      
      final historyMsgs = list.map((m) {
        final mId = m['message_id']?.toString() ?? m['id']?.toString() ?? '';
        final senderId = m['sender_id']?.toString() ?? '';
        final isMe = senderId == currentUserId;
        return {
          'id': mId,
          'is_me': isMe,
          'senderName': m['sender_name']?.toString() ?? (isMe ? 'You' : 'Seeker'),
          'content': m['body']?.toString() ?? '',
          'timestamp': m['timestamp']?.toString() ?? DateTime.now().toIso8601String(),
        };
      }).toList();

      chatMessages.assignAll(historyMsgs);
    } catch (e) {
      // Fallback message if history is empty / fails
      if (chatMessages.isEmpty) {
        chatMessages.add({
          'id': 'initial',
          'is_me': false,
          'senderName': 'System',
          'content': 'Hari Om. Welcome to the $topicTitle discussion board.',
          'timestamp': DateTime.now().subtract(const Duration(minutes: 1)).toIso8601String(),
        });
      }
    }
  }

  void sendMessage(String body) {
    if (body.trim().isEmpty) return;
    
    final msgId = DateTime.now().millisecondsSinceEpoch.toString();
    RealtimeCommunicationService.to.sendInstTopicMessage(roomId, body, messageId: msgId);
    
    final newMsg = {
      'id': msgId,
      'is_me': true,
      'senderName': 'You',
      'content': body,
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    if (!chatMessages.any((m) => m['id'] == msgId)) {
      chatMessages.add(newMsg);
    }

    try {
      Get.find<SanghaController>().recordInstTopicInteraction(
        institutionId: institutionId,
        institutionName: institutionName,
        topicSlug: topicSlug,
        topicTitle: topicTitle,
        latestMessage: body,
      );
    } catch (_) {}
  }

  void sendTyping() {
    RealtimeCommunicationService.to.sendInstTopicTyping(roomId);
  }

  void sendTypingStopped() {
    RealtimeCommunicationService.to.sendInstTopicTypingStopped(roomId);
  }

  @override
  void onClose() {
    RealtimeCommunicationService.to.leaveInstTopicChat(roomId);
    _evtWorker.dispose();
    super.onClose();
  }
}
