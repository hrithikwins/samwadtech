import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../controllers/farmer_tools_controller.dart';
import 'farm_management_view.dart';
import 'crop_monitoring_view.dart';
import 'crop_synthesis_view.dart';

class FarmerToolsHubView extends StatelessWidget {
  const FarmerToolsHubView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FarmerToolsController());

    const tabs = [
      {'title': 'खेत प्रबंधन', 'icon': Icons.assignment_rounded},
      {'title': 'फसल निगरानी', 'icon': Icons.remove_red_eye_rounded},
      {'title': 'फसल संश्लेषण', 'icon': Icons.science_rounded},
    ];

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text(
          'किसान उपकरण केंद्र',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Segmented Tab Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.paddingHorizontal, vertical: 8),
              child: Obx(
                () => Container(
                  height: 48,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: List.generate(tabs.length, (idx) {
                      final isSelected = controller.selectedToolIndex.value == idx;
                      final t = tabs[idx];
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => controller.selectedToolIndex.value = idx,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryTeal : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  t['icon'] as IconData,
                                  size: 14,
                                  color: isSelected ? Colors.white : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    t['title'] as String,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                      color: isSelected ? Colors.white : AppColors.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),

            // Tab Content
            Expanded(
              child: Obx(() {
                switch (controller.selectedToolIndex.value) {
                  case 0:
                    return const FarmManagementView();
                  case 1:
                    return const CropMonitoringView();
                  case 2:
                    return const CropSynthesisView();
                  default:
                    return const FarmManagementView();
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}
