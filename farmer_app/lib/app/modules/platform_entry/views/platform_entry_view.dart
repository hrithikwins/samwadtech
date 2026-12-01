import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../controllers/platform_entry_controller.dart';

class PlatformEntryView extends GetView<PlatformEntryController> {
  const PlatformEntryView({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialise the controller if not already done by routing
    Get.put(PlatformEntryController());

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 3),
            // Beautiful Hero Mandala / Dharma Logo area
            Hero(
              tag: 'app_logo',
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.warmWhite,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.templeGold.withOpacity(0.15),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 64,
                  color: AppColors.templeGold,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'dharma_kendra'.tr,
              style: AppTheme.headlineStyle.copyWith(
                fontSize: 32,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Obx(
              () => Text(
                controller.statusText.value,
                style: AppTheme.bodyStyle.copyWith(
                  fontSize: 14,
                  color: AppColors.heritageBrown.withOpacity(0.6),
                ),
              ),
            ),
            const Spacer(flex: 2),
            // Material 3/Cupertino activity indicator
            const CupertinoActivityIndicator(
              radius: 12,
              color: AppColors.templeGold,
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}
