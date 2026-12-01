import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../controllers/discovery_controller.dart';

class SearchSheet extends GetView<DiscoveryController> {
  const SearchSheet({super.key});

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
      const SearchSheet(),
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
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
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
              Text(
                'search_dharma_graph'.tr.toTitleCase(),
                style: DharmaTypography.h2(fontSize: 24, text: 'search_dharma_graph'.tr),
              ),
              const SizedBox(height: 16),
              DharmaSearchBar(
                hintText: 'search_hint_multilingual'.tr,
                onChanged: controller.search,
                autoFocus: true,
              ),
              const SizedBox(height: 16),
              Obx(() {
                // Show search history when query is empty
                if (controller.searchQuery.value.trim().isEmpty) {
                  if (controller.searchHistory.isEmpty) {
                    return Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.search,
                              size: 48,
                              color: AppColors.heritageBrownLight.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'search_placeholder_desc'.tr,
                              textAlign: TextAlign.center,
                              style: DharmaTypography.body(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Show recent searches
                  return Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'recent_searches'.tr.toTitleCase(),
                              style: DharmaTypography.mono(fontSize: 12, color: AppColors.templeGold, letterSpacing: 1),
                            ),
                            TextButton(
                              onPressed: controller.clearHistory,
                              child: Text('clear_all'.tr.toTitleCase(), style: DharmaTypography.small(color: AppColors.governmentBlue)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.builder(
                            controller: scrollController,
                            itemCount: controller.searchHistory.length,
                            itemBuilder: (_, i) {
                              final query = controller.searchHistory[i];
                              return DharmaCard(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(16),
                                onTap: () {
                                  controller.search(query);
                                },
                                child: Row(
                                  children: [
                                    const Icon(
                                      CupertinoIcons.clock,
                                      color: AppColors.heritageBrownLight,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        query,
                                        style: DharmaTypography.body(text: query),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        CupertinoIcons.xmark_circle,
                                        color: AppColors.heritageBrownLight,
                                        size: 20,
                                      ),
                                      onPressed: () => controller.removeFromHistory(query),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Show loading skeleton while searching
                if (controller.isSearching.value) {
                  return Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: 5,
                      itemBuilder: (_, __) => const SkeletonListTile(),
                    ),
                  );
                }

                // Show results
                if (controller.searchResults.isEmpty) {
                  final isOffline = controller.isOffline.value;
                  return Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isOffline ? CupertinoIcons.wifi_slash : CupertinoIcons.search,
                            size: 48,
                            color: AppColors.heritageBrownLight.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isOffline
                                ? 'you_are_offline'.tr
                                : 'no_results_found'.tr.toTitleCase(),
                            textAlign: TextAlign.center,
                            style: DharmaTypography.body(color: AppColors.heritageBrownLight, fontWeight: FontWeight.w600),
                          ),
                          if (isOffline) ...[
                            const SizedBox(height: 8),
                            Text(
                              'offline_desc'.tr,
                              textAlign: TextAlign.center,
                              style: DharmaTypography.small(color: AppColors.textTertiary),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }

                return Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: controller.searchResults.length,
                    itemBuilder: (_, i) {
                      final item = controller.searchResults[i];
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
                              child: const Icon(
                                CupertinoIcons.building_2_fill,
                                color: AppColors.templeGold,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (item['name']?.toString() ?? 'Unknown').toTitleCase(),
                                    style: DharmaTypography.title(
                                      fontSize: 16,
                                      text: item['name']?.toString(),
                                    ),
                                  ),
                                  Text(
                                    DharmaTypography.formatFolio(item['type']?.toString() ?? 'INSTITUTION'),
                                    style: DharmaTypography.mono(fontSize: 10, color: AppColors.textTertiary),
                                  ),
                                  if (item['address'] != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      item['address'].toString(),
                                      style: DharmaTypography.caption(
                                        fontSize: 11,
                                        color: AppColors.heritageBrownLight,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const Icon(
                              CupertinoIcons.chevron_right,
                              size: 16,
                              color: AppColors.heritageBrownLight,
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