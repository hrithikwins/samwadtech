import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../controllers/hub_controller.dart';
import '../controllers/media_controller.dart';
import '../services/hub_service.dart';

class ControlsBar extends StatelessWidget {
  const ControlsBar({super.key});

  @override
  Widget build(BuildContext context) {
    final hubController = Get.find<HubController>();
    final mediaController = Get.find<MediaController>();
    final hubService = HubService.to;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        border: Border(top: BorderSide(color: Colors.grey.shade800)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _MediaButton(
              icon: Icons.mic,
              activeIcon: Icons.mic_off,
              isActive: mediaController.isMicOn,
              onPressed: mediaController.toggleMic,
              activeColor: Colors.orange,
            ),
            _MediaButton(
              icon: Icons.videocam,
              activeIcon: Icons.videocam_off,
              isActive: mediaController.isCamOn,
              onPressed: mediaController.toggleCam,
              activeColor: Colors.orange,
            ),
            _MediaButton(
              icon: Icons.screen_share,
              activeIcon: Icons.stop_screen_share,
              isActive: mediaController.isScreenOn,
              onPressed: mediaController.toggleScreen,
              activeColor: AppColors.governmentBlue,
            ),
            Container(
              width: 1,
              height: 32,
              color: Colors.grey.shade700,
            ),
            // Connection status indicator
            Obx(() {
              final dialogConnected = hubService.protooConnected;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: dialogConnected
                      ? Colors.green.withAlpha(25)
                      : Colors.orange.withAlpha(25),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: dialogConnected ? Colors.green : Colors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dialogConnected ? 'Live' : 'Connecting...',
                      style: TextStyle(
                        color: dialogConnected ? Colors.green : Colors.orange,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              );
            }),
            _LeaveButton(onPressed: () {
              hubController.disconnectFromHub();
              Get.back();
            }),
          ],
        ),
      ),
    );
  }
}

class _MediaButton extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final RxBool isActive;
  final VoidCallback onPressed;
  final Color activeColor;

  const _MediaButton({
    required this.icon,
    required this.activeIcon,
    required this.isActive,
    required this.onPressed,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final active = isActive.value;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(active ? icon : activeIcon),
            color: active ? activeColor : Colors.white70,
            onPressed: onPressed,
          ),
          Container(
            width: 24,
            height: 2,
            decoration: BoxDecoration(
              color: active ? activeColor : Colors.transparent,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      );
    });
  }
}

class _LeaveButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _LeaveButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.exit_to_app, color: Colors.redAccent, size: 20),
      label: const Text(
        'Leave',
        style: TextStyle(color: Colors.redAccent, fontSize: 12),
      ),
    );
  }
}
