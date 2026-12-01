import 'package:get/get.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/broadcaster_repository.dart';
import '../../auth/controllers/auth_controller.dart';
import '../models/communication_models.dart';

class CommunicationController extends GetxController {
  final _chatRepo = ChatRepository();
  final _broadcastRepo = BroadcasterRepository();

  final feed = <CommunicationItem>[].obs;
  final speakingUsers = <String>[].obs;
  final activeVoiceSpaces = <VoiceSpace>[].obs;
  final messages = <ChatMessage>[].obs;
  final announcements = <Announcement>[].obs;
  final filteredFeed = <CommunicationItem>[].obs;
  final isLoading = false.obs;
  final selectedFilter = CommunicationType.message.obs;
  final showFilterBar = true.obs;
  final isVoiceSpaceJoined = false.obs;
  final joinedVoiceSpace = Rx<VoiceSpace?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    isLoading.value = true;
    await Future.wait([
      fetchMessages(),
      fetchAnnouncements(),
    ]);
    rebuildFeed();
    isLoading.value = false;
  }

  Future<void> fetchMessages() async {
    try {
      final raw = await _chatRepo.getMessages('kashi-vishwanath');
      messages.value = raw.map((m) => ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        senderId: m['sender'] ?? 'unknown',
        senderName: m['sender'] ?? 'Unknown',
        content: m['content'] ?? '',
        createdAt: DateTime.now(),
      )).toList();
    } catch (_) {}
  }

  Future<void> fetchAnnouncements() async {
    try {
      final raw = await _broadcastRepo.getBroadcastFeed();
      announcements.value = raw.map((a) => Announcement(
        id: a['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: a['title'] ?? '',
        content: a['content'] ?? '',
        category: a['category'],
        publishedAt: DateTime.tryParse(a['publishedAt']?.toString() ?? '') ?? DateTime.now(),
      )).toList();
    } catch (_) {}
  }

  void rebuildFeed() {
    final items = <CommunicationItem>[];
    for (final msg in messages) {
      items.add(CommunicationItem(
        id: msg.id,
        type: CommunicationType.message,
        createdAt: msg.createdAt,
        senderName: msg.senderName,
        senderId: msg.senderId,
        content: msg.content,
      ));
    }
    for (final space in activeVoiceSpaces) {
      items.add(CommunicationItem(
        id: space.id,
        type: CommunicationType.voiceSpace,
        createdAt: space.createdAt,
        title: space.title,
        metadata: {
          'speakerCount': space.speakerCount,
          'listenerCount': space.listenerCount,
          'hostName': space.hostName,
        },
      ));
    }
    for (final ann in announcements) {
      items.add(CommunicationItem(
        id: ann.id,
        type: CommunicationType.announcement,
        createdAt: ann.publishedAt,
        title: ann.title,
        content: ann.content,
      ));
    }
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    feed.value = items;
    applyFilter(selectedFilter.value);
  }

  void applyFilter(CommunicationType filter) {
    selectedFilter.value = filter;
    if (filter == CommunicationType.message) {
      filteredFeed.value = feed.where((i) =>
        i.type == CommunicationType.message ||
        i.type == CommunicationType.notification
      ).toList();
    } else {
      filteredFeed.value = feed.where((i) => i.type == filter).toList();
    }
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;
    final uid = Get.isRegistered<AuthController>() ? Get.find<AuthController>().currentUserId : '1';
    await _chatRepo.sendMessage('kashi-vishwanath', uid, content);
    await fetchMessages();
    rebuildFeed();
  }

  void joinActiveVoiceSpace(CommunicationItem item) {
    try {
      final space = activeVoiceSpaces.firstWhere((s) => s.id == item.id);
      joinVoiceSpace(space);
    } catch (_) {}
  }

  void addVoiceSpace(VoiceSpace space) {
    activeVoiceSpaces.add(space);
    rebuildFeed();
  }

  void joinVoiceSpace(VoiceSpace space) {
    isVoiceSpaceJoined.value = true;
    joinedVoiceSpace.value = space;
    final updated = space.copyWith(
      listenerCount: space.listenerCount + 1,
    );
    final idx = activeVoiceSpaces.indexWhere((s) => s.id == space.id);
    if (idx >= 0) {
      activeVoiceSpaces[idx] = updated;
    }
    rebuildFeed();
  }

  void leaveVoiceSpace() {
    final space = joinedVoiceSpace.value;
    if (space != null) {
      isVoiceSpaceJoined.value = false;
      joinedVoiceSpace.value = null;
      final updated = space.copyWith(
        listenerCount: (space.listenerCount - 1).clamp(0, 999),
      );
      final idx = activeVoiceSpaces.indexWhere((s) => s.id == space.id);
      if (idx >= 0) {
        activeVoiceSpaces[idx] = updated;
      }
      rebuildFeed();
    }
  }

  void updateSpeakingState(String userId, bool isSpeaking) {
    if (isSpeaking) {
      if (!speakingUsers.contains(userId)) {
        speakingUsers.add(userId);
      }
    } else {
      speakingUsers.remove(userId);
    }
  }

  void addSpeakingUser(String userId) {
    if (!speakingUsers.contains(userId)) {
      speakingUsers.add(userId);
    }
  }

  void removeSpeakingUser(String userId) {
    speakingUsers.remove(userId);
  }

  void addNotification(String text) {
    feed.insert(0, CommunicationItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: CommunicationType.notification,
      createdAt: DateTime.now(),
      content: text,
    ));
    applyFilter(selectedFilter.value);
  }
}
