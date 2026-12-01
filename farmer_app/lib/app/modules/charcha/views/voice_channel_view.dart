import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/data/models/charcha_channel_model.dart';
import 'package:dharma_kendra/app/data/models/charcha_participant_model.dart';
import '../controllers/charcha_controller.dart';
import 'widgets/report_modal.dart';

class VoiceChannelView extends StatefulWidget {
  final CharchaChannelModel channel;

  const VoiceChannelView({super.key, required this.channel});

  @override
  State<VoiceChannelView> createState() => _VoiceChannelViewState();
}

class _VoiceChannelViewState extends State<VoiceChannelView> {
  final controller = CharchaController.to;
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    controller.openChannel(widget.channel);
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.governmentBlue),
          onPressed: () {
            controller.leaveHuddle();
            Get.back();
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  widget.channel.isVerificationVc ? Icons.verified_user : Icons.volume_up,
                  color: AppColors.primaryOrange,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  '#${widget.channel.name}',
                  style: DharmaTypography.title(
                    fontWeight: FontWeight.w700,
                    color: AppColors.governmentBlue,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            Text(
              widget.channel.isVerificationVc
                  ? 'Voice Verification Gateway'
                  : 'Live Voice Huddle · Text-First',
              style: DharmaTypography.caption(
                color: AppColors.neutral600,
                fontSize: 11,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: AppColors.governmentBlue),
            onPressed: () {
              ReportModal.show(
                context,
                communityId: widget.channel.communityId,
                channelId: widget.channel.id,
                targetName: '#${widget.channel.name}',
                onSubmit: (reason, details) {
                  controller.submitReport(reason, details);
                },
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Top Bar: Active Huddle Participants (~22% height)
          _buildParticipantBar(context),

          const Divider(height: 1, color: AppColors.neutral200),

          // Main Area: Real-Time Text Messages (~60% height)
          Expanded(
            child: _buildMessagesList(context),
          ),

          // Bottom Area: Audio Controls & Persistent Text Input (~18% height)
          _buildBottomControlsAndInput(context),
        ],
      ),
    );
  }

  Widget _buildParticipantBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AppColors.neutral100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'LIVE HUDDLE PARTICIPANTS',
                style: DharmaTypography.caption(
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                  color: AppColors.neutral600,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              Obx(() => Text(
                    controller.isMicOn.value ? '🎙 Mic Live' : '🔇 Muted',
                    style: TextStyle(
                      color: controller.isMicOn.value ? Colors.green.shade800 : AppColors.neutral500,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  )),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 74,
            child: Obx(() {
              final participants = controller.channelParticipants;
              if (participants.isEmpty) {
                return Center(
                  child: Text(
                    'Connecting to voice huddle...',
                    style: DharmaTypography.caption(color: AppColors.neutral500),
                  ),
                );
              }
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: participants.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (ctx, index) {
                  final p = participants[index];
                  return _buildAvatarBubble(context, participant: p);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarBubble(
    BuildContext context, {
    required CharchaParticipantModel participant,
  }) {
    final isSpeaking = participant.isSpeaking || (participant.isMe && controller.isMicOn.value);
    final displayName = participant.isMe ? '${participant.name} (You)' : participant.name;
    final isModOrAdmin = participant.isModOrAdmin;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSpeaking ? Colors.green : Colors.transparent,
                  width: 2.5,
                ),
                boxShadow: isSpeaking
                    ? [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.4),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: participant.isMe
                    ? AppColors.primaryOrange.withOpacity(0.2)
                    : isModOrAdmin
                        ? AppColors.primaryOrange.withOpacity(0.12)
                        : AppColors.governmentBlue.withOpacity(0.12),
                child: Text(
                  participant.name.isNotEmpty ? participant.name[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: participant.isMe || isModOrAdmin
                        ? AppColors.primaryOrange
                        : AppColors.governmentBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            if (isModOrAdmin)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryOrange,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shield,
                    color: Colors.white,
                    size: 10,
                  ),
                ),
              ),
            if (!participant.isMicOn && !participant.isMe)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: AppColors.neutral200,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.mic_off,
                    color: AppColors.neutral600,
                    size: 10,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 68,
          child: Text(
            displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: DharmaTypography.caption(
              fontSize: 10,
              fontWeight: participant.isMe ? FontWeight.w700 : FontWeight.w600,
              color: AppColors.neutral800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMessagesList(BuildContext context) {
    return Obx(() {
      final msgs = controller.messages;

      if (msgs.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.chat_bubble_outline, size: 48, color: AppColors.neutral300),
              const SizedBox(height: 8),
              Text(
                'Start the conversation',
                style: DharmaTypography.caption(color: AppColors.neutral500),
              ),
              const SizedBox(height: 4),
              Text(
                'Messages sent here are visible to everyone in the voice huddle.',
                style: DharmaTypography.caption(color: AppColors.neutral400, fontSize: 11),
              ),
            ],
          ),
        );
      }

      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

      return ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: msgs.length,
        itemBuilder: (ctx, index) {
          final msg = msgs[index];
          final isMe = msg.senderId == controller.currentUserId;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isMe) ...[
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.governmentBlue.withOpacity(0.1),
                    child: Text(
                      msg.senderName.isNotEmpty ? msg.senderName[0].toUpperCase() : '?',
                      style: const TextStyle(color: AppColors.governmentBlue, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.governmentBlue : AppColors.neutral100,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isMe ? 16 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        if (!isMe)
                          Text(
                            msg.senderName,
                            style: DharmaTypography.caption(
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                              color: AppColors.primaryOrange,
                            ),
                          ),
                        Text(
                          msg.content,
                          style: DharmaTypography.body(
                            color: isMe ? Colors.white : AppColors.neutral900,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildBottomControlsAndInput(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Row 1: Audio Controls
            Row(
              children: [
                Obx(() => ActionChip(
                      avatar: Icon(
                        controller.isMicOn.value ? Icons.mic : Icons.mic_off,
                        size: 16,
                        color: controller.isMicOn.value ? Colors.white : AppColors.neutral700,
                      ),
                      label: Text(controller.isMicOn.value ? 'Mic On' : 'Unmute'),
                      backgroundColor: controller.isMicOn.value ? Colors.green.shade700 : AppColors.neutral200,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: controller.isMicOn.value ? Colors.white : AppColors.neutral800,
                      ),
                      onPressed: () => controller.toggleMic(),
                    )),
                const SizedBox(width: 8),
                Obx(() => ActionChip(
                      avatar: Icon(
                        controller.isCamOn.value ? Icons.videocam : Icons.videocam_off,
                        size: 16,
                        color: controller.isCamOn.value ? Colors.white : AppColors.neutral700,
                      ),
                      label: Text(controller.isCamOn.value ? 'Cam On' : 'Video'),
                      backgroundColor: controller.isCamOn.value ? AppColors.governmentBlue : AppColors.neutral200,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: controller.isCamOn.value ? Colors.white : AppColors.neutral800,
                      ),
                      onPressed: () => controller.toggleCam(),
                    )),
                const Spacer(),
                TextButton.icon(
                  icon: const Icon(Icons.call_end, color: AppColors.primaryRed, size: 16),
                  label: const Text('Leave Huddle', style: TextStyle(color: AppColors.primaryRed, fontSize: 12, fontWeight: FontWeight.bold)),
                  onPressed: () {
                    controller.leaveHuddle();
                    Get.back();
                  },
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Row 2: Persistent text input field
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.neutral100,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.neutral300),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: _textController,
                      decoration: const InputDecoration(
                        hintText: 'Message in voice huddle...',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                      onSubmitted: (val) {
                        if (val.trim().isNotEmpty) {
                          controller.sendMessage(val);
                          _textController.clear();
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send, color: AppColors.governmentBlue),
                  onPressed: () {
                    if (_textController.text.trim().isNotEmpty) {
                      controller.sendMessage(_textController.text);
                      _textController.clear();
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
