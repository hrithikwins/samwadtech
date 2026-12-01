import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';
import '../theme/dharma_typography.dart';
import '../../data/services/realtime_communication_service.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../modules/buddies/views/buddies_sheet.dart';
import '../../modules/discovery/views/nearby_sheet.dart';
import '../../modules/ask_dharma/views/ask_dharma_sheet.dart';

class FloatingActionCluster extends StatelessWidget {
  const FloatingActionCluster({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _FloatingButton(
          icon: Icons.view_in_ar,
          label: 'AR',
          color: AppColors.templeGold,
          onTap: () => Get.toNamed('/ar-view'),
        ),
        const SizedBox(height: 12),
        _FloatingButton(
          icon: Icons.people,
          label: 'buddies'.tr,
          color: AppColors.libertyGreen,
          onTap: () => BuddiesSheet.show(),
        ),
        const SizedBox(height: 12),
        _FloatingButton(
          icon: Icons.emergency,
          label: 'sos'.tr,
          color: Colors.redAccent,
          onTap: () => _showSOS(context),
        ),
        const SizedBox(height: 12),
        _FloatingButton(
          icon: Icons.layers,
          label: 'layers'.tr,
          color: AppColors.governmentBlue,
          onTap: () => _showLayers(context),
        ),
        const SizedBox(height: 12),
        _FloatingButton(
          icon: Icons.help_outline,
          label: 'ask_dharma'.tr,
          color: AppColors.governmentBlue,
          onTap: () => AskDharmaSheet.show(),
        ),
        const SizedBox(height: 8),
        _FloatingButton(
          icon: Icons.near_me_outlined,
          label: 'nearby'.tr,
          color: AppColors.governmentBlue,
          onTap: () => NearbySheet.show(),
        ),
      ],
    );
  }

  void _showSOS(BuildContext context) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('emergency_sos'.tr.toTitleCase(), style: DharmaTypography.h3(color: Colors.redAccent, fontSize: 18, text: 'emergency_sos'.tr)),
        content: Text('sos_warning'.tr, style: DharmaTypography.body()),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr.toTitleCase(), style: DharmaTypography.small(color: AppColors.textSecondary))),
          TextButton(
            onPressed: () {
              final currentUserId = Get.isRegistered<AuthController>() ? AuthController.to.currentUserId : '1';
              RealtimeCommunicationService.to.sendSOS(25.3176, 82.9739, currentUserId);
              Get.back();
              Get.snackbar(
                'sos_broadcast_active'.tr.toTitleCase(),
                'sos_broadcast_desc'.tr,
                backgroundColor: Colors.redAccent,
                colorText: Colors.white,
                duration: const Duration(seconds: 10),
                isDismissible: false,
                mainButton: TextButton(
                  onPressed: () => Get.closeCurrentSnackbar(),
                  child: Text('stop'.tr.toTitleCase(), style: DharmaTypography.small(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              );
            },
            child: Text('send_sos'.tr.toTitleCase(), style: DharmaTypography.small(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showLayers(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('map_layers'.tr.toTitleCase(), style: DharmaTypography.h3(fontSize: 18, text: 'map_layers'.tr)),
            const SizedBox(height: 16),
            _layerToggle('Temples', true),
            _layerToggle('Ashrams', false),
            _layerToggle('Events', true),
            _layerToggle('Sanghas', false),
          ],
        ),
      ),
    );
  }

  Widget _layerToggle(String label, bool defaultOn) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(Icons.layers_outlined, size: 18, color: AppColors.governmentBlue),
          const SizedBox(width: 12),
          Text(label.toTitleCase(), style: DharmaTypography.body(text: label)),
          const Spacer(),
          Switch.adaptive(value: defaultOn, onChanged: (_) {}),
        ],
      ),
    );
  }
}

class _FloatingButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _FloatingButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.heritageBrown.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}
