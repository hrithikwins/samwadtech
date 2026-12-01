import 'package:get/get.dart';
import '../../../data/services/consultation/consultation_service.dart';
import '../../../data/models/consultation/consultation_models.dart';
import '../../../data/services/realtime_communication_service.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../sangha/controllers/sangha_controller.dart';

class ConsultationRoomController extends GetxController {
  final ConsultationAggregateService _service = ConsultationAggregateService.to;

  final isLoading = true.obs;
  final room = Rxn<ConsultationRoom>();
  final events = <ConsultationTimelineEvent>[].obs;
  final recommendations = <ConsultationRecommendation>[].obs;
  final documents = <ConsultationDocument>[].obs;

  late String providerId;
  late String consultantType;
  late String title;
  late bool isAnonymous;
  String? userAlias;
  late String providerName;
  String? providerImageUrl;
  String? existingRoomId;

  // New WebSocket states
  final chatMessages = <Map<String, dynamic>>[].obs;
  final isTyping = false.obs;
  late Worker _evtWorker;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments as Map<String, dynamic>? ?? {};

    if (args.containsKey('id')) {
      existingRoomId = args['id'];
      providerId = args['providerId'] ?? '';
      consultantType = args['consultantType'] ?? '';
      title = args['title'] ?? 'Consultation';
      isAnonymous = args['isAnonymous'] ?? false;
      userAlias = args['userAlias'];
      providerName = args['providerName'] ?? 'Consultant';
      providerImageUrl = args['providerImageUrl'];
      _loadExistingRoom(existingRoomId!);
    } else {
      providerId = args['providerId'] ?? '';
      consultantType = args['consultantType'] ?? 'Consultant';
      title = args['title'] ?? 'New Consultation';
      isAnonymous = args['isAnonymous'] ?? false;
      userAlias = args['userAlias'];
      providerName = args['providerName'] ?? 'Consultant';
      providerImageUrl = args['providerImageUrl'];
      _initializeNewRoom();
    }

    _evtWorker = ever(RealtimeCommunicationService.to.lastConsultEvent, _onConsultEvent);
  }

  void _onConsultEvent(Map<String, dynamic>? eventData) {
    if (eventData == null) return;
    final topic = eventData['topic'] as String;
    final event = eventData['event'] as String;
    final payload = eventData['payload'] as Map<String, dynamic>;

    if (room.value != null && topic == 'consult_chat:${room.value!.id}') {
      if (event == 'new_message') {
        final msgId = payload['message_id']?.toString() ?? payload['id']?.toString() ?? '';
        final senderId = payload['sender_id']?.toString() ?? '';
        final isMe = senderId == Get.find<AuthController>().currentUserId;
        final body = payload['body']?.toString() ?? '';
        final timestamp = payload['timestamp']?.toString() ?? DateTime.now().toIso8601String();
        
        final newMsg = {
          'id': msgId,
          'is_me': isMe,
          'senderName': payload['sender_name']?.toString() ?? (isMe ? 'You' : providerName),
          'content': body,
          'timestamp': timestamp,
        };
        
        if (!chatMessages.any((m) => m['id'] == msgId)) {
          chatMessages.add(newMsg);
        }

        try {
          Get.find<SanghaController>().recordConsultInteraction(
            providerId: providerId,
            name: providerName,
            specialty: consultantType,
            roomId: room.value!.id,
            latestMessage: body,
          );
        } catch (_) {}
      } else if (event == 'typing') {
        final senderId = payload['sender_id']?.toString();
        if (senderId != null && senderId != Get.find<AuthController>().currentUserId) {
          isTyping.value = true;
        }
      } else if (event == 'typing_stopped') {
        final senderId = payload['sender_id']?.toString();
        if (senderId != null && senderId != Get.find<AuthController>().currentUserId) {
          isTyping.value = false;
        }
      }
    }
  }

  Future<void> _initializeNewRoom() async {
    isLoading.value = true;
    try {
      final currentUserId = Get.find<AuthController>().currentUserId;
      final newRoom = await _service.createRoom(
        providerId: providerId,
        userId: currentUserId,
        consultantType: consultantType,
        title: title,
        isAnonymous: isAnonymous,
        userAlias: userAlias,
      );
      room.value = newRoom;
      
      RealtimeCommunicationService.to.joinConsultChat(newRoom.id);
      await _loadHistory(newRoom.id);
      await _loadRoomData(newRoom.id);
    } catch (e) {
      Get.snackbar('Error', 'Could not create consultation room');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadExistingRoom(String roomId) async {
    isLoading.value = true;
    try {
      final fetchedRoom = await _service.getRoomById(roomId);
      if (fetchedRoom != null) {
        room.value = fetchedRoom;
      } else {
        final currentUserId = Get.find<AuthController>().currentUserId;
        room.value = ConsultationRoom(
          id: roomId,
          title: title,
          providerId: providerId,
          userId: currentUserId,
          isAnonymous: isAnonymous,
          userAlias: userAlias,
          consultantType: consultantType,
          status: 'active',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          lastActivityAt: DateTime.now(),
        );
      }
      
      RealtimeCommunicationService.to.joinConsultChat(room.value!.id);
      await _loadHistory(room.value!.id);
      await _loadRoomData(room.value!.id);
    } catch (e) {
      Get.snackbar('Error', 'Could not load consultation room');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadHistory(String roomId) async {
    try {
      final res = await RealtimeCommunicationService.to.getConsultHistory(roomId);
      final list = res['messages'] as List? ?? [];
      final currentUserId = Get.find<AuthController>().currentUserId;
      
      final historyMsgs = list.map((m) {
        final mId = m['message_id']?.toString() ?? m['id']?.toString() ?? '';
        final senderId = m['sender_id']?.toString() ?? '';
        final isMe = senderId == currentUserId;
        return {
          'id': mId,
          'is_me': isMe,
          'senderName': m['sender_name']?.toString() ?? (isMe ? 'You' : providerName),
          'content': m['body']?.toString() ?? '',
          'timestamp': m['timestamp']?.toString() ?? DateTime.now().toIso8601String(),
        };
      }).toList();

      chatMessages.assignAll(historyMsgs);
    } catch (e) {
      if (chatMessages.isEmpty) {
        chatMessages.add({
          'id': 'initial',
          'is_me': false,
          'senderName': providerName,
          'content': 'Hari Om. How may I guide you today?',
          'timestamp': DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
        });
      }
    }
  }

  Future<void> _loadRoomData(String roomId) async {
    events.value = await _service.getTimelineEvents(roomId);
    recommendations.value = await _service.getRecommendations(roomId);
    documents.value = await _service.getDocuments(roomId);

    if (recommendations.isEmpty) {
      recommendations.add(ConsultationRecommendation(
        id: 'rec-1',
        roomId: roomId,
        tag: 'recommendation',
        content: 'Daily Surya Namaskar',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ));
    }
  }

  void sendMessage(String body) {
    if (body.trim().isEmpty) return;
    if (room.value == null) return;
    
    final rId = room.value!.id;
    final msgId = DateTime.now().millisecondsSinceEpoch.toString();
    
    RealtimeCommunicationService.to.sendConsultMessage(rId, body, messageId: msgId);
    
    final newMsg = {
      'id': msgId,
      'is_me': true,
      'senderName': isAnonymous ? (userAlias ?? 'Seeker') : 'You',
      'content': body,
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    if (!chatMessages.any((m) => m['id'] == msgId)) {
      chatMessages.add(newMsg);
    }

    try {
      Get.find<SanghaController>().recordConsultInteraction(
        providerId: providerId,
        name: providerName,
        specialty: consultantType,
        roomId: rId,
        latestMessage: body,
      );
    } catch (_) {}
  }

  void sendTyping() {
    if (room.value == null) return;
    RealtimeCommunicationService.to.sendConsultTyping(room.value!.id);
  }

  void sendTypingStopped() {
    if (room.value == null) return;
    RealtimeCommunicationService.to.sendConsultTypingStopped(room.value!.id);
  }

  void archiveRoom() {
    if (room.value != null) {
      final updated = ConsultationRoom.fromJson({
        ...room.value!.toJson(),
        'status': 'archived',
      });
      room.value = updated;
      Get.snackbar('Archived', 'Consultation room has been archived.');
    }
  }

  @override
  void onClose() {
    if (room.value != null) {
      RealtimeCommunicationService.to.leaveConsultChat(room.value!.id);
    }
    _evtWorker.dispose();
    super.onClose();
  }
}
