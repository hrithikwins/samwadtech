import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/dharma_button.dart';
import '../controllers/hub_controller.dart';
import 'satellite_map.dart';
import 'people_sidebar.dart';
import 'chat_sidebar.dart';
import 'controls_bar.dart';
import 'video_grid.dart';

class HubScreen extends StatefulWidget {
  final String? hubId;

  const HubScreen({super.key, this.hubId});

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  @override
  void initState() {
    super.initState();
    final controller = Get.find<HubController>();
    final argId = Get.arguments is Map ? Get.arguments['hubId'] as String? : null;
    controller.connectToHub(widget.hubId ?? argId);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HubController>();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() {
        if (controller.connecting.value) {
          return _buildConnectingState(controller);
        }

        if (!controller.isConnected) {
          return _buildErrorState(controller);
        }

        return Column(
          children: [
            const _TabBar(),
            Expanded(child: _buildTabContent(controller)),
            const ControlsBar(),
          ],
        );
      }),
    );
  }

  Widget _buildConnectingState(HubController controller) {
    return Stack(
      children: [
        Positioned(
          top: 48,
          left: 16,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Get.back(),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppColors.templeGold),
              const SizedBox(height: 20),
              Obx(() {
                final state = controller.service.connectionState.value;
                final err = controller.service.error.value;
                return Column(
                  children: [
                    Text(
                      _stateLabel(state),
                      style: DharmaTypography.body(color: Colors.white70, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    if (err != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.error.withOpacity(0.3)),
                        ),
                        child: SelectableText(
                          err,
                          style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontFamily: 'monospace'),
                        ),
                      ),
                    ],
                  ],
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(HubController controller) {
    return Stack(
      children: [
        Positioned(
          top: 48,
          left: 16,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Get.back(),
          ),
        ),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: const Icon(Icons.wifi_off_rounded, color: AppColors.templeGold, size: 36),
                ),
                const SizedBox(height: 20),
                Text(
                  'Voice Space Offline',
                  style: DharmaTypography.h3(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'The WebRTC voice cluster for this sacred institution is currently inactive or unreachable. You can retry connecting or return to topics.',
                  style: DharmaTypography.body(color: Colors.white70, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 200,
                  child: DharmaButton(
                    label: 'Retry Connection',
                    isPrimary: true,
                    onPressed: () => controller.connectToHub(widget.hubId),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: 200,
                  child: DharmaButton(
                    label: 'Go Back',
                    isPrimary: false,
                    onPressed: () => Get.back(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _stateLabel(String state) {
    switch (state) {
      case 'connecting':
        return 'Connecting to WebRTC gateway...';
      case 'socket_connected':
        return 'Gateway connected · Synchronizing state...';
      case 'joining_hub':
        return 'Joining sacred institution voice room...';
      case 'hub_joined':
        return 'Connected · Initializing audio stream...';
      case 'dialog_connected':
        return 'Voice space active!';
      default:
        return 'Connecting...';
    }
  }

  Widget _buildTabContent(HubController controller) {
    switch (controller.selectedTab.value) {
      case 0:
        return const SatelliteMap();
      case 1:
        return const VideoGrid();
      case 2:
        return const PeopleSidebar();
      case 3:
        return const ChatSidebar();
      default:
        return const SatelliteMap();
    }
  }

  @override
  void dispose() {
    Get.find<HubController>().disconnectFromHub();
    super.dispose();
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HubController>();

    return Obx(() {
      final selected = controller.selectedTab.value;
      return Container(
        padding: const EdgeInsets.only(top: 48),
        decoration: BoxDecoration(
          color: Colors.grey.shade900,
          border: Border(bottom: BorderSide(color: Colors.grey.shade800)),
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 18),
              onPressed: () => Get.back(),
            ),
            _Tab(
              icon: Icons.map,
              label: 'Map',
              selected: selected == 0,
              onTap: () => controller.selectedTab.value = 0,
            ),
            _Tab(
              icon: Icons.videocam,
              label: 'Video',
              selected: selected == 1,
              onTap: () => controller.selectedTab.value = 1,
            ),
            _Tab(
              icon: Icons.people,
              label: 'People',
              selected: selected == 2,
              count: controller.participantCount,
              onTap: () => controller.selectedTab.value = 2,
            ),
            _Tab(
              icon: Icons.chat,
              label: 'Chat',
              selected: selected == 3,
              onTap: () => controller.selectedTab.value = 3,
            ),
          ],
        ),
      );
    });
  }
}

class _Tab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final int? count;
  final VoidCallback onTap;

  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.templeGold : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: selected ? AppColors.templeGold : Colors.grey, size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? AppColors.templeGold : Colors.grey,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              if (count != null && count! > 0) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.templeGold,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
