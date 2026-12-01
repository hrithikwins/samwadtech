import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../auth/controllers/auth_controller.dart';
import '../../models/communication_models.dart';
import 'message_card.dart';
import 'voice_space_card.dart';
import 'announcement_card.dart';
import 'notification_card.dart';

class CommunicationFeedCard extends StatelessWidget {
  final CommunicationItem item;
  final bool isVoiceSpaceJoined;
  final VoidCallback onJoinVoice;
  final VoidCallback onLeaveVoice;

  const CommunicationFeedCard({
    super.key,
    required this.item,
    this.isVoiceSpaceJoined = false,
    required this.onJoinVoice,
    required this.onLeaveVoice,
  });

  @override
  Widget build(BuildContext context) {
    final myUserId = Get.isRegistered<AuthController>() ? AuthController.to.currentUserId : '1';
    switch (item.type) {
      case CommunicationType.message:
        return MessageCard(
          senderName: item.senderName ?? 'Unknown',
          content: item.content ?? '',
          isLocalUser: item.senderId == myUserId,
        );

      case CommunicationType.voiceSpace:
        final space = VoiceSpace(
          id: item.id,
          title: item.title ?? 'Voice Space',
          hostId: item.metadata['hostId'] ?? '',
          hostName: item.metadata['hostName'] ?? 'Host',
          listenerCount: item.metadata['listenerCount'] ?? 0,
          speakerCount: item.metadata['speakerCount'] ?? 0,
          createdAt: item.createdAt,
          participants: List<VoiceParticipant>.from(
            item.metadata['participants'] ?? [],
          ),
        );
        return VoiceSpaceCard(
          space: space,
          isJoined: isVoiceSpaceJoined,
          onJoin: onJoinVoice,
          onLeave: onLeaveVoice,
        );

      case CommunicationType.announcement:
        return AnnouncementCard(
          title: item.title ?? 'Announcement',
          content: item.content ?? '',
        );

      case CommunicationType.notification:
        return NotificationCard(
          content: item.content ?? '',
        );

      case CommunicationType.event:
        return AnnouncementCard(
          title: item.title ?? 'Event',
          content: item.content ?? '',
        );
    }
  }
}
