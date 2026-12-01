import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../data/services/consultation/consultation_service.dart';
import '../controllers/consultation_room_controller.dart';
import 'widgets/consultant_chat_view.dart';

class ConsultationChatPage extends GetView<ConsultationRoomController> {
  const ConsultationChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ConsultationAggregateService>()) {
      Get.put(ConsultationAggregateService());
    }
    final controller = Get.isRegistered<ConsultationRoomController>()
        ? Get.find<ConsultationRoomController>()
        : Get.put(ConsultationRoomController());

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.governmentBlue),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              controller.providerName,
              style: DharmaTypography.title(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.governmentBlue,
              ),
            ),
            Obx(() {
              if (controller.isTyping.value) {
                return Text(
                  'typing...',
                  style: DharmaTypography.caption(
                    fontSize: 11,
                    color: const Color(0xFF198754),
                    fontWeight: FontWeight.w600,
                  ),
                );
              }
              return Text(
                controller.consultantType,
                style: DharmaTypography.caption(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              );
            }),
          ],
        ),
        actions: [
          Obx(() {
            if (controller.room.value?.status == 'active') {
              return PopupMenuButton(
                icon: const Icon(Icons.more_vert, color: AppColors.governmentBlue),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'archive',
                    child: Text('Archive Room'),
                  ),
                ],
                onSelected: (val) {
                  if (val == 'archive') {
                    controller.archiveRoom();
                  }
                },
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final room = controller.room.value;
        if (room == null) {
          return const Center(child: Text('Failed to load room.'));
        }

        return SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ConsultantChatView(
                  roomId: room.id,
                  providerName: controller.providerName,
                  isAnonymous: controller.isAnonymous,
                  userAlias: controller.userAlias,
                  isArchived: room.status == 'archived',
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
