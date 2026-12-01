import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../controllers/communication_controller.dart';

class StatusStrip extends GetWidget<CommunicationController> {
  const StatusStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.speakingUsers.isEmpty && !controller.isVoiceSpaceJoined.value) {
        return const SizedBox.shrink();
      }
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.governmentBlue.withOpacity(0.08),
          border: const Border(
            bottom: BorderSide(color: AppColors.governmentBlue, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            if (controller.speakingUsers.isNotEmpty) ...[
              const Icon(Icons.mic, size: 14, color: AppColors.libertyGreen),
              const SizedBox(width: 6),
              Text(
                '${controller.speakingUsers.join(", ")} speaking...',
                style: AppTheme.bodyStyle.copyWith(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (controller.isVoiceSpaceJoined.value) ...[
              if (controller.speakingUsers.isNotEmpty)
                const SizedBox(width: 16),
              const Icon(Icons.volume_up, size: 14, color: AppColors.governmentBlue),
              const SizedBox(width: 6),
              Text(
                controller.joinedVoiceSpace.value?.title ?? 'Voice Space',
                style: AppTheme.bodyStyle.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const Spacer(),
            if (controller.isVoiceSpaceJoined.value)
              Text(
                '${controller.activeVoiceSpaces.fold(0, (sum, s) => sum + s.listenerCount + s.speakerCount)} Online',
                style: AppTheme.dataStyle.copyWith(fontSize: 9),
              ),
          ],
        ),
      );
    });
  }
}
