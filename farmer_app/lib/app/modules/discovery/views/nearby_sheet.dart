import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/discovery_controller.dart';

class NearbySheet extends GetView<DiscoveryController> {
  const NearbySheet({super.key});

  @override
  DiscoveryController get controller {
    if (!Get.isRegistered<DiscoveryController>()) {
      return Get.put(DiscoveryController());
    }
    return Get.find<DiscoveryController>();
  }

  static void show() {
    if (!Get.isRegistered<DiscoveryController>()) {
      Get.put(DiscoveryController());
    }
    Get.bottomSheet(
      const NearbySheet(),
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.4,
      minChildSize: 0.2,
      maxChildSize: 0.7,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.heritageBrownLight.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'nearby'.tr.toTitleCase(),
                    style: DharmaTypography.h2(fontSize: 22, text: 'nearby'.tr),
                  ),
                  TextButton(
                    onPressed: () {
                      Get.back();
                      Get.toNamed('/explore-listings');
                    },
                    child: Text('see_all_nearby'.tr.toTitleCase(), style: DharmaTypography.small(color: AppColors.templeGold, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Obx(() {
                if (controller.isLoading.value) {
                  return const Expanded(
                    child: Center(child: CupertinoActivityIndicator()),
                  );
                }

                final items = controller.nearbyInstitutions;
                if (items.isEmpty) {
                  final isOffline = controller.isOffline.value;
                  return Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isOffline ? CupertinoIcons.wifi_slash : CupertinoIcons.building_2_fill,
                            size: 40,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isOffline
                                ? 'you_are_offline'.tr
                                : 'no_institutions_nearby'.tr.toTitleCase(),
                            textAlign: TextAlign.center,
                            style: DharmaTypography.body(color: AppColors.textTertiary),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final item = items[i];
                      return DharmaCard(
                        margin: const EdgeInsets.only(bottom: 8),
                        onTap: () {
                          Get.back();
                          controller.navigateToInstitution(item);
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.templeGold.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(CupertinoIcons.building_2_fill, color: AppColors.templeGold),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (item['name']?.toString() ?? '').toTitleCase(),
                                    style: DharmaTypography.title(
                                      fontSize: 16,
                                      text: item['name']?.toString(),
                                    ),
                                  ),
                                  if (item['city'] != null)
                                    Text(
                                      '${item['city']}${item['state'] != null ? ', ${item['state']}' : ''}'.toTitleCase(),
                                      style: DharmaTypography.caption(fontSize: 12),
                                    ),
                                ],
                              ),
                            ),
                            if (item['deity'] != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.templeGold.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${item['deity']}'.toTitleCase(),
                                  style: DharmaTypography.mono(fontSize: 10, color: AppColors.templeGold),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
