import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../controllers/communication_controller.dart';
import 'widgets/communication_feed_card.dart';
import 'widgets/communication_filter_bar.dart';
import 'widgets/status_strip.dart';

class CommunicationView extends GetView<CommunicationController> {
  const CommunicationView({super.key});

  @override
  Widget build(BuildContext context) {
    final textController = TextEditingController();

    return Column(
      children: [
        const StatusStrip(),
        const CommunicationFilterBar(),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value && controller.feed.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.filteredFeed.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.forum_outlined, size: 48, color: AppColors.textTertiary.withOpacity(0.4)),
                    const SizedBox(height: 12),
                    Text(
                      'No messages yet',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Start a conversation below',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.textTertiary.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.horizontalPadding),
              itemCount: controller.filteredFeed.length,
              itemBuilder: (context, index) {
                final item = controller.filteredFeed[index];
                return FadeInEntrance(
                  delay: Duration(milliseconds: 50 * (index % 10)),
                  child: CommunicationFeedCard(
                    item: item,
                    isVoiceSpaceJoined: controller.isVoiceSpaceJoined.value,
                    onJoinVoice: () => controller.joinActiveVoiceSpace(item),
                    onLeaveVoice: () => controller.leaveVoiceSpace(),
                  ),
                );
              },
            );
          }),
        ),
        _buildInput(textController),
      ],
    );
  }

  Widget _buildInput(TextEditingController textController) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border.withOpacity(AppOpacity.divider))),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.searchBg,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: textController,
                  decoration: InputDecoration(
                    hintText: 'Join the conversation...',
                    hintStyle: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textTertiary,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                controller.sendMessage(textController.text);
                textController.clear();
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.governmentBlue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send_rounded, color: AppColors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
