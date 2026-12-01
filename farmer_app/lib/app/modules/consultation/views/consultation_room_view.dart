import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../controllers/consultation_room_controller.dart';
import '../../../data/services/consultation/consultation_service.dart';
import 'widgets/consultation_header_widget.dart';
import 'widgets/consultation_documents_widget.dart';
import 'widgets/consultation_recommendations_widget.dart';
import 'widgets/consultation_timeline_widget.dart';
import 'widgets/consultation_dakshina_widget.dart';
import 'widgets/consultant_chat_view.dart';
import '../../sangha/views/widgets/call_overlay_widget.dart';

class ConsultationRoomView extends GetView<ConsultationRoomController> {
  const ConsultationRoomView({super.key});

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
      appBar: DharmaAppBar(
        title: 'Consultation Room',
        actions: [
          IconButton(
            icon: const Icon(Icons.call, color: AppColors.governmentBlue),
            tooltip: 'Voice Consultation',
            onPressed: () {
              Get.to(() => CallOverlayWidget(
                    entityName: controller.providerName,
                    entityId: controller.providerId,
                    isVideo: false,
                    entityType: 'consultant',
                    role: CallRole.caller,
                  ));
            },
          ),
          IconButton(
            icon: const Icon(Icons.videocam, color: AppColors.governmentBlue),
            tooltip: 'Video Consultation',
            onPressed: () {
              Get.to(() => CallOverlayWidget(
                    entityName: controller.providerName,
                    entityId: controller.providerId,
                    isVideo: true,
                    entityType: 'consultant',
                    role: CallRole.caller,
                  ));
            },
          ),
          Obx(() {
            if (controller.room.value?.status == 'active') {
              return PopupMenuButton(
                icon:
                    const Icon(Icons.more_vert, color: AppColors.governmentBlue),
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

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConsultationHeaderWidget(
                room: room,
                providerName: controller.providerName,
                providerImageUrl: controller.providerImageUrl,
              ),
              const Divider(height: 1, color: AppColors.warmWhite),

              // Conversation takes a fixed height or we use a NeverScrollableScrollPhysics list inside
              Container(
                height:
                    400, // Fixed height for chat within scroll view to prevent conflicts
                color: Colors.white,
                child: ConsultantChatView(
                  roomId: room.id,
                  providerName: controller.providerName,
                  isAnonymous: controller.isAnonymous,
                  userAlias: controller.userAlias,
                  isArchived: room.status == 'archived',
                ),
              ),

              const SizedBox(height: 16),
              if (controller.recommendations.isNotEmpty)
                ConsultationRecommendationsWidget(
                    recommendations: controller.recommendations),

              const SizedBox(height: 16),
              ConsultationTimelineWidget(events: controller.events),

              const SizedBox(height: 16),
              ConsultationDocumentsWidget(
                documents: controller.documents,
                consultantType: room.consultantType,
              ),

              const SizedBox(height: 24),
              const ConsultationDakshinaWidget(),
              const SizedBox(height: 48),
            ],
          ),
        );
      }),
    );
  }
}
