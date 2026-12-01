import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/constants/charcha_roles.dart';
import 'package:dharma_kendra/app/data/models/charcha_community_model.dart';
import 'package:dharma_kendra/app/data/models/charcha_channel_model.dart';
import 'package:dharma_kendra/app/data/models/charcha_message_model.dart';
import 'package:dharma_kendra/app/data/models/charcha_member_model.dart';
import 'package:dharma_kendra/app/data/models/charcha_participant_model.dart';
import 'package:dharma_kendra/app/data/services/api_service.dart';
import 'package:dharma_kendra/app/data/services/realtime_communication_service.dart';
import 'package:dharma_kendra/app/modules/auth/controllers/auth_controller.dart';
import 'package:dharma_kendra/app/modules/hub/controllers/media_controller.dart';
import 'package:dharma_kendra/app/modules/hub/services/hub_service.dart';

class CharchaController extends GetxController {
  static CharchaController get to => Get.find();

  final communities = <CharchaCommunityModel>[].obs;
  final selectedCommunity = Rxn<CharchaCommunityModel>();
  final channels = <CharchaChannelModel>[].obs;
  final selectedChannel = Rxn<CharchaChannelModel>();
  final messages = <CharchaMessageModel>[].obs;
  final pendingGuests = <CharchaMemberModel>[].obs;
  final communityMembers = <CharchaMemberModel>[].obs;
  final channelParticipants = <CharchaParticipantModel>[].obs;

  final isLoading = false.obs;
  final isHuddleActive = false.obs;
  final isMicOn = false.obs;
  final isCamOn = false.obs;
  final activeSpeakers = <String>[].obs; // list of user names or IDs currently speaking

  StreamSubscription? _commEventSub;
  StreamSubscription? _chanEventSub;

  int get currentUserId {
    try {
      final auth = Get.find<AuthController>();
      return int.tryParse(auth.currentUserId) ?? 1;
    } catch (_) {
      return 1;
    }
  }

  String get currentUserName {
    try {
      final auth = Get.find<AuthController>();
      return auth.currentUser.value?.name ?? 'Seeker';
    } catch (_) {
      return 'Seeker';
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchCommunities();
    _setupRealtimeEventListener();
  }

  void _setupRealtimeEventListener() {
    try {
      if (Get.isRegistered<RealtimeCommunicationService>()) {
        _chanEventSub = RealtimeCommunicationService.to.lastCharchaEvent.listen((evt) {
          if (evt == null) return;
          final topic = evt['topic'] as String? ?? '';
          final event = evt['event'] as String? ?? '';
          final payload = evt['payload'] as Map<String, dynamic>? ?? {};

          _handleRealtimeCharchaEvent(topic, event, payload);
        });
      }
    } catch (e) {
      debugPrint('[CharchaController] _setupRealtimeEventListener error: $e');
    }
  }

  void _handleRealtimeCharchaEvent(String topic, String event, Map<String, dynamic> payload) {
    final curChannel = selectedChannel.value;

    if (curChannel != null && topic == 'charcha:channel:${curChannel.id}') {
      if (event == 'presence_state') {
        _handlePresenceState(payload);
      } else if (event == 'presence_diff') {
        _handlePresenceDiff(payload);
      } else if (event == 'voice_state_changed') {
        _handleVoiceStateChanged(payload);
      } else if (event == 'message_received') {
        final newMsg = CharchaMessageModel.fromJson(payload);
        if (!messages.any((m) => m.id == newMsg.id)) {
          messages.add(newMsg);
        }
      }
    }

    final curCommunity = selectedCommunity.value;
    if (curCommunity != null && topic == 'charcha:community:${curCommunity.id}') {
      if (event == 'channels_update') {
        final chList = payload['channels'] as List?;
        if (chList != null) {
          channels.assignAll(chList.map((c) => CharchaChannelModel.fromJson(c)).toList());
        }
      } else if (event == 'member_role_updated') {
        fetchCommunityMembers(curCommunity.id);
        fetchPendingGuests(curCommunity.id);
      }
    }
  }

  void _handlePresenceState(Map<String, dynamic> presenceMap) {
    final List<CharchaParticipantModel> updated = [];
    final myId = currentUserId;
    bool hasMe = false;

    presenceMap.forEach((key, val) {
      if (val is Map) {
        final metas = val['metas'] as List?;
        if (metas != null && metas.isNotEmpty) {
          final meta = Map<String, dynamic>.from(metas.first as Map);
          final participant = CharchaParticipantModel.fromJson(meta, currentUserId: myId);
          if (participant.isMe) hasMe = true;
          updated.add(participant);
        }
      }
    });

    if (!hasMe) {
      updated.insert(0, CharchaParticipantModel(
        userId: myId,
        name: currentUserName,
        username: currentUserName.toLowerCase().replaceAll(' ', '_'),
        role: selectedCommunity.value?.myRole ?? CharchaRoles.guest,
        isMicOn: isMicOn.value,
        isSpeaking: false,
        isMe: true,
      ));
    }

    channelParticipants.assignAll(updated);
  }

  void _handlePresenceDiff(Map<String, dynamic> diff) {
    final joins = diff['joins'] as Map?;
    final leaves = diff['leaves'] as Map?;

    if (joins != null) {
      joins.forEach((key, val) {
        if (val is Map) {
          final metas = val['metas'] as List?;
          if (metas != null && metas.isNotEmpty) {
            final meta = Map<String, dynamic>.from(metas.first as Map);
            final participant = CharchaParticipantModel.fromJson(meta, currentUserId: currentUserId);
            final existingIdx = channelParticipants.indexWhere((p) => p.userId == participant.userId);
            if (existingIdx != -1) {
              channelParticipants[existingIdx] = participant;
            } else {
              channelParticipants.add(participant);
            }
          }
        }
      });
    }

    if (leaves != null) {
      leaves.forEach((key, val) {
        final uid = int.tryParse(key.toString());
        if (uid != null && uid != currentUserId) {
          channelParticipants.removeWhere((p) => p.userId == uid);
        }
      });
    }
  }

  void _handleVoiceStateChanged(Map<String, dynamic> payload) {
    final uid = int.tryParse(payload['user_id']?.toString() ?? '0') ?? 0;
    final isMic = payload['is_mic_on'] == true;
    final isSpeaking = payload['is_speaking'] == true;

    final idx = channelParticipants.indexWhere((p) => p.userId == uid);
    if (idx != -1) {
      channelParticipants[idx] = channelParticipants[idx].copyWith(
        isMicOn: isMic,
        isSpeaking: isSpeaking,
      );
    }
  }

  @override
  void onClose() {
    _commEventSub?.cancel();
    _chanEventSub?.cancel();
    leaveHuddle();
    super.onClose();
  }

  // --------------------------------------------------------------------------
  // Communities
  // --------------------------------------------------------------------------

  Future<void> fetchCommunities() async {
    isLoading.value = true;
    try {
      final api = ApiService.to;
      final res = await api.get('/api/v1/charcha/communities?user_id=$currentUserId');
      if (res['communities'] is List) {
        communities.assignAll(
          (res['communities'] as List).map((c) => CharchaCommunityModel.fromJson(c)).toList(),
        );
      }
    } catch (e) {
      debugPrint('[CharchaController] fetchCommunities error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> joinCommunity(CharchaCommunityModel community) async {
    try {
      final api = ApiService.to;
      final res = await api.post('/api/v1/charcha/communities/${community.id}/join', data: {
        'user_id': currentUserId,
      });
      if (res['success'] == true) {
        await fetchCommunities();
        final updated = communities.firstWhereOrNull((c) => c.id == community.id);
        if (updated != null) {
          openCommunity(updated);
        }
      }
    } catch (e) {
      debugPrint('[CharchaController] joinCommunity error: $e');
    }
  }

  void openCommunity(CharchaCommunityModel community) {
    selectedCommunity.value = community;
    fetchChannels(community.id);
    if (community.isModOrAdmin) {
      fetchPendingGuests(community.id);
      fetchCommunityMembers(community.id);
    }

    // Subscribe to community channel on RealtimeCommunicationService
    try {
      if (Get.isRegistered<RealtimeCommunicationService>()) {
        RealtimeCommunicationService.to.joinChannel('charcha:community:${community.id}');
      }
    } catch (_) {}
  }

  // --------------------------------------------------------------------------
  // Channels
  // --------------------------------------------------------------------------

  Future<void> fetchChannels(int communityId) async {
    try {
      final api = ApiService.to;
      final res = await api.get('/api/v1/charcha/communities/$communityId/channels?user_id=$currentUserId');
      if (res['channels'] is List) {
        channels.assignAll(
          (res['channels'] as List).map((ch) => CharchaChannelModel.fromJson(ch)).toList(),
        );
      }
    } catch (e) {
      debugPrint('[CharchaController] fetchChannels error: $e');
    }
  }

  Future<void> openChannel(CharchaChannelModel channel) async {
    if (channel.isLocked) {
      Get.snackbar(
        'Voice Verification Required',
        'Please join #verification-vc to introduce yourself and get approved by moderators.',
        backgroundColor: Colors.amber.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    selectedChannel.value = channel;
    fetchMessages(channel.id);

    // Initialize participants list starting with current user
    channelParticipants.assignAll([
      CharchaParticipantModel(
        userId: currentUserId,
        name: currentUserName,
        username: currentUserName.toLowerCase().replaceAll(' ', '_'),
        role: selectedCommunity.value?.myRole ?? CharchaRoles.guest,
        isMicOn: isMicOn.value,
        isSpeaking: false,
        isMe: true,
      ),
    ]);

    // Fetch existing live channel participants or community members
    fetchChannelParticipants(channel.id);

    try {
      if (Get.isRegistered<RealtimeCommunicationService>()) {
        RealtimeCommunicationService.to.joinChannel('charcha:channel:${channel.id}');
      }
    } catch (_) {}

    // If channel is voice_channel or verification_vc, start the Huddle media session
    if (channel.isVoiceChannel || channel.isVerificationVc) {
      startHuddle(channel);
    } else {
      leaveHuddle();
    }
  }

  Future<void> fetchChannelParticipants(int channelId) async {
    try {
      final api = ApiService.to;
      final res = await api.get('/api/v1/charcha/channels/$channelId/participants');
      if (res['participants'] is List) {
        final list = (res['participants'] as List)
            .map((p) => CharchaParticipantModel.fromJson(p, currentUserId: currentUserId))
            .toList();

        final meIdx = list.indexWhere((p) => p.isMe || p.userId == currentUserId);
        if (meIdx == -1) {
          list.insert(0, CharchaParticipantModel(
            userId: currentUserId,
            name: currentUserName,
            username: currentUserName.toLowerCase().replaceAll(' ', '_'),
            role: selectedCommunity.value?.myRole ?? CharchaRoles.guest,
            isMicOn: isMicOn.value,
            isSpeaking: false,
            isMe: true,
          ));
        } else {
          list[meIdx] = list[meIdx].copyWith(isMe: true, isMicOn: isMicOn.value);
        }
        channelParticipants.assignAll(list);
      }
    } catch (e) {
      debugPrint('[CharchaController] fetchChannelParticipants error: $e');
    }
  }

  // --------------------------------------------------------------------------
  // Messages
  // --------------------------------------------------------------------------

  Future<void> fetchMessages(int channelId) async {
    try {
      final api = ApiService.to;
      final res = await api.get('/api/v1/charcha/channels/$channelId/messages?limit=50');
      if (res['messages'] is List) {
        messages.assignAll(
          (res['messages'] as List).map((m) => CharchaMessageModel.fromJson(m)).toList(),
        );
      }
    } catch (e) {
      debugPrint('[CharchaController] fetchMessages error: $e');
    }
  }

  Future<void> sendMessage(String text) async {
    final channel = selectedChannel.value;
    if (channel == null || text.trim().isEmpty) return;

    final trimmed = text.trim();
    try {
      // Optimistic insert
      final tempMsg = CharchaMessageModel(
        id: DateTime.now().millisecondsSinceEpoch,
        channelId: channel.id,
        senderId: currentUserId,
        senderName: currentUserName,
        senderUsername: currentUserName.toLowerCase().replaceAll(' ', '_'),
        content: trimmed,
        insertedAt: DateTime.now(),
      );
      messages.add(tempMsg);

      final api = ApiService.to;
      await api.post('/api/v1/charcha/channels/${channel.id}/messages', data: {
        'sender_id': currentUserId,
        'content': trimmed,
        'message_type': 'text',
      });
    } catch (e) {
      debugPrint('[CharchaController] sendMessage error: $e');
    }
  }

  // --------------------------------------------------------------------------
  // Huddle & Voice/Video (Native Mediasoup / WebRTC)
  // --------------------------------------------------------------------------

  Future<void> startHuddle(CharchaChannelModel channel) async {
    isHuddleActive.value = true;
    try {
      if (!Get.isRegistered<HubService>()) {
        Get.put(HubService());
      }
      if (!Get.isRegistered<MediaController>()) {
        Get.put(MediaController());
      }

      // Hook up active speakers from RealtimeCommunicationService
      if (Get.isRegistered<RealtimeCommunicationService>()) {
        activeSpeakers.assignAll(RealtimeCommunicationService.to.activeSpeakers);
      }
    } catch (e) {
      debugPrint('[CharchaController] startHuddle setup error: $e');
    }
  }

  Future<void> toggleMic() async {
    try {
      if (Get.isRegistered<MediaController>()) {
        final mc = Get.find<MediaController>();
        await mc.toggleMic();
        isMicOn.value = mc.isMicOn.value;
      } else {
        isMicOn.value = !isMicOn.value;
      }
    } catch (e) {
      isMicOn.value = !isMicOn.value;
    }

    final meIdx = channelParticipants.indexWhere((p) => p.isMe);
    if (meIdx != -1) {
      channelParticipants[meIdx] = channelParticipants[meIdx].copyWith(
        isMicOn: isMicOn.value,
        isSpeaking: isMicOn.value,
      );
    }

    final channel = selectedChannel.value;
    if (channel != null && Get.isRegistered<RealtimeCommunicationService>()) {
      RealtimeCommunicationService.to.pushCharcha(
        'charcha:channel:${channel.id}',
        'update_voice_state',
        {
          'is_mic_on': isMicOn.value,
          'is_speaking': isMicOn.value,
        },
      );
    }
  }

  Future<void> toggleCam() async {
    try {
      if (Get.isRegistered<MediaController>()) {
        final mc = Get.find<MediaController>();
        await mc.toggleCam();
        isCamOn.value = mc.isCamOn.value;
      } else {
        isCamOn.value = !isCamOn.value;
      }
    } catch (e) {
      isCamOn.value = !isCamOn.value;
    }
  }

  void leaveHuddle() {
    isHuddleActive.value = false;
    isMicOn.value = false;
    isCamOn.value = false;
    activeSpeakers.clear();
    channelParticipants.clear();
  }

  // --------------------------------------------------------------------------
  // In-App Moderator Tools
  // --------------------------------------------------------------------------

  Future<void> fetchPendingGuests(int communityId) async {
    try {
      final api = ApiService.to;
      final res = await api.get('/api/v1/charcha/communities/$communityId/pending');
      if (res['guests'] is List) {
        pendingGuests.assignAll(
          (res['guests'] as List).map((g) => CharchaMemberModel.fromJson(g)).toList(),
        );
      }
    } catch (e) {
      debugPrint('[CharchaController] fetchPendingGuests error: $e');
    }
  }

  Future<void> fetchCommunityMembers(int communityId) async {
    try {
      final api = ApiService.to;
      final res = await api.get('/api/v1/charcha/communities/$communityId/members');
      if (res['members'] is List) {
        communityMembers.assignAll(
          (res['members'] as List).map((m) => CharchaMemberModel.fromJson(m)).toList(),
        );
      }
    } catch (e) {
      debugPrint('[CharchaController] fetchCommunityMembers error: $e');
    }
  }

  Future<void> approveGuest(int targetUserId) async {
    final community = selectedCommunity.value;
    if (community == null) return;

    try {
      final api = ApiService.to;
      final res = await api.post('/api/v1/charcha/communities/${community.id}/role', data: {
        'target_user_id': targetUserId,
        'role': CharchaRoles.member,
        'actor_user_id': currentUserId,
      });
      if (res['success'] == true) {
        pendingGuests.removeWhere((g) => g.userId == targetUserId);
        await fetchCommunityMembers(community.id);
        await fetchChannels(community.id);
        Get.snackbar(
          'Member Approved',
          'User is now a verified member of ${community.name}!',
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('[CharchaController] approveGuest error: $e');
    }
  }

  Future<void> updateMemberRole(int targetUserId, String newRole) async {
    final community = selectedCommunity.value;
    if (community == null) return;

    try {
      final api = ApiService.to;
      final res = await api.post('/api/v1/charcha/communities/${community.id}/role', data: {
        'target_user_id': targetUserId,
        'role': newRole,
        'actor_user_id': currentUserId,
      });
      if (res['success'] == true) {
        await fetchCommunityMembers(community.id);
        Get.snackbar(
          'Role Updated',
          'Member role updated to ${CharchaRoles.displayLabel(newRole)}.',
          backgroundColor: Colors.blue.shade800,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('[CharchaController] updateMemberRole error: $e');
    }
  }

  Future<void> submitReport(String reason, String details, {int? targetUserId}) async {
    final community = selectedCommunity.value;
    final channel = selectedChannel.value;

    try {
      final api = ApiService.to;
      await api.post('/api/v1/charcha/reports', data: {
        'community_id': community?.id,
        'channel_id': channel?.id,
        'reporter_user_id': currentUserId,
        'reported_user_id': targetUserId,
        'reason': reason,
        'details': details,
      });

      Get.snackbar(
        'Report Submitted',
        'Thank you. Our moderators will review this promptly.',
        backgroundColor: Colors.grey.shade900,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('[CharchaController] submitReport error: $e');
    }
  }
}
