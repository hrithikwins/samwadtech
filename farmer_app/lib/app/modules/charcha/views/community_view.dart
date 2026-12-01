import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/data/models/charcha_channel_model.dart';
import '../controllers/charcha_controller.dart';
import 'voice_channel_view.dart';
import 'text_channel_view.dart';
import 'mod_tools_view.dart';

class CommunityView extends GetView<CharchaController> {
  const CommunityView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.governmentBlue),
          onPressed: () => Get.back(),
        ),
        title: Obx(() {
          final community = controller.selectedCommunity.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                community?.name ?? 'Community',
                style: DharmaTypography.title(
                  fontWeight: FontWeight.w700,
                  color: AppColors.governmentBlue,
                  fontSize: 17,
                ),
              ),
              Text(
                community?.topic ?? 'Community Channels',
                style: DharmaTypography.caption(
                  color: AppColors.neutral600,
                  fontSize: 11,
                ),
              ),
            ],
          );
        }),
        actions: [
          Obx(() {
            final community = controller.selectedCommunity.value;
            if (community != null && community.isModOrAdmin) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextButton.icon(
                  icon: const Icon(Icons.shield, size: 16, color: AppColors.primaryOrange),
                  label: const Text(
                    'Mod Tools',
                    style: TextStyle(
                      color: AppColors.primaryOrange,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primaryOrange.withOpacity(0.1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => Get.to(() => const ModToolsView()),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      body: Obx(() {
        final community = controller.selectedCommunity.value;
        final channels = controller.channels;

        if (community == null) {
          return const Center(child: Text('No community selected'));
        }

        final verifChannels = channels.where((c) => c.isVerificationVc).toList();
        final voiceChannels = channels.where((c) => c.isVoiceChannel).toList();
        final textChannels = channels.where((c) => c.isTextChannel).toList();

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            if (community.isGuest) _buildGuestVerificationNotice(context, community.name),

            if (verifChannels.isNotEmpty) ...[
              _buildSectionHeader(context, 'VERIFICATION GATEWAY', Icons.verified_user_outlined),
              ...verifChannels.map((ch) => _buildChannelTile(context, ch)),
              const SizedBox(height: 16),
            ],

            if (voiceChannels.isNotEmpty) ...[
              _buildSectionHeader(context, 'VOICE HUDDLES · TALK & TEXT', Icons.volume_up_outlined),
              ...voiceChannels.map((ch) => _buildChannelTile(context, ch)),
              const SizedBox(height: 16),
            ],

            if (textChannels.isNotEmpty) ...[
              _buildSectionHeader(context, 'TEXT DISCUSSIONS', Icons.tag),
              ...textChannels.map((ch) => _buildChannelTile(context, ch)),
              const SizedBox(height: 16),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildGuestVerificationNotice(BuildContext context, String communityName) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.lock_clock, color: Colors.amber.shade900, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pending Voice Verification',
                  style: DharmaTypography.body(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: Colors.amber.shade900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Enter #verification-vc below to introduce yourself. Once a moderator approves you, all channels unlock!',
                  style: DharmaTypography.caption(
                    color: Colors.amber.shade900.withOpacity(0.85),
                    fontSize: 11,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.neutral500),
          const SizedBox(width: 6),
          Text(
            title,
            style: DharmaTypography.caption(
              fontWeight: FontWeight.w700,
              fontSize: 11,
              color: AppColors.neutral600,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChannelTile(BuildContext context, CharchaChannelModel channel) {
    final isLocked = channel.isLocked;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isLocked ? AppColors.neutral100.withOpacity(0.6) : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: channel.isVerificationVc
              ? AppColors.primaryOrange.withOpacity(0.3)
              : AppColors.neutral200,
        ),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: channel.isVerificationVc
                ? AppColors.primaryOrange.withOpacity(0.12)
                : isLocked
                    ? AppColors.neutral200
                    : AppColors.governmentBlue.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(
            channel.isVerificationVc
                ? Icons.mic
                : channel.isVoiceChannel
                    ? Icons.volume_up
                    : Icons.chat_bubble_outline,
            size: 18,
            color: channel.isVerificationVc
                ? AppColors.primaryOrange
                : isLocked
                    ? AppColors.neutral500
                    : AppColors.governmentBlue,
          ),
        ),
        title: Row(
          children: [
            Text(
              '#${channel.name}',
              style: DharmaTypography.body(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: isLocked ? AppColors.neutral500 : AppColors.neutral900,
              ),
            ),
            if (channel.isVerificationVc) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'GATEWAY',
                  style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
        subtitle: channel.description != null
            ? Text(
                channel.description!,
                style: DharmaTypography.caption(fontSize: 11),
              )
            : null,
        trailing: isLocked
            ? const Icon(Icons.lock_outline, size: 18, color: AppColors.neutral400)
            : channel.isVoiceChannel || channel.isVerificationVc
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Join Voice',
                          style: TextStyle(color: Colors.green.shade800, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  )
                : const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.neutral400),
        onTap: () {
          if (isLocked) {
            Get.snackbar(
              'Voice Verification Required',
              'Please enter #verification-vc first to introduce yourself and get approved by moderators.',
              backgroundColor: Colors.amber.shade900,
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
            );
            return;
          }

          if (channel.isVoiceChannel || channel.isVerificationVc) {
            Get.to(() => VoiceChannelView(channel: channel));
          } else {
            Get.to(() => TextChannelView(channel: channel));
          }
        },
      ),
    );
  }
}
