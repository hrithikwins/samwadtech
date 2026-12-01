import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/theme/app_tokens.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_app_bar.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_button.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';
import 'package:dharma_kendra/app/core/widgets/skeleton_widgets.dart';
import 'package:dharma_kendra/app/modules/discover/controllers/discover_controller.dart';
import 'package:dharma_kendra/app/modules/discover/provider_hub_view.dart';
import 'package:dharma_kendra/app/modules/discover/vedic_societal_hub_view.dart';
import 'package:dharma_kendra/app/modules/discover/views/specialized_service_view.dart';
import 'package:dharma_kendra/app/modules/discover/views/stay_list_view.dart';
import 'package:dharma_kendra/app/modules/discover/views/yatra_list_view.dart';
import 'package:dharma_kendra/app/modules/kundli/kundli_view.dart';

class DiscoverView extends GetView<DiscoverController> {
  const DiscoverView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DharmaAppBar(title: 'discover'.tr),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.horizontalPadding,
          vertical: AppSpacing.pageGap,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DharmaButton(
              label: 'Enter Vedic Societal Hub',
              onPressed: () => Get.to(() => const VedicSocietalHubView()),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            _buildCategoryFilter(),
            const SizedBox(height: AppSpacing.sectionGap),
            Obx(() {
              if (controller.isLoading.value) {
                return const SkeletonFeed(itemCount: 3);
              }

              final category = controller.selectedCategory.value;
              if (category == 'stays') {
                return _buildNavigationButton(
                  'View Stays',
                  () => Get.to(() => const StayListView()),
                );
              }
              if (category == 'tours') {
                return _buildNavigationButton(
                  'View Yatras',
                  () => Get.to(() => const YatraListView()),
                );
              }
              if (category == 'yoga' || category == 'ayurveda') {
                return _buildNavigationButton(
                  'View Services',
                  () => Get.to(
                    () => SpecializedServiceListView(
                      serviceType: category.toUpperCase(),
                    ),
                  ),
                );
              }
              if (category == 'pandits' || category == 'astrologers') {
                return Column(
                  children: [
                    if (category == 'astrologers')
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.pageGap),
                        child: _buildNavigationButton(
                          'kundli_service'.tr,
                          () => Get.to(() => const KundliView()),
                        ),
                      ),
                    _buildProviderList(),
                  ],
                );
              }

              return _buildTempleList();
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Obx(
      () => SizedBox(
        height: 40,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: controller.categories.length,
          itemBuilder: (context, index) {
            final category = controller.categories[index];
            final isSelected = controller.selectedCategory.value == category;
            return GestureDetector(
              onTap: () => controller.selectCategory(category),
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      isSelected ? AppColors.templeGold : AppColors.warmWhite,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  category.tr,
                  style: AppTheme.labelStyle.copyWith(
                    color:
                      isSelected ? AppColors.white : AppColors.heritageBrown,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNavigationButton(String label, VoidCallback onPressed) {
    return DharmaButton(
      label: label,
      onPressed: onPressed,
      isPrimary: true,
    );
  }

  Widget _buildProviderList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
          controller.providers.asMap().entries.map((entry) {
            final provider = entry.value;
            return DharmaCard(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                onTap:
                    () => Get.to(
                      () => ProviderHubView(
                        providerName: provider.name,
                        providerType: provider.type.name,
                      ),
                    ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        provider.imageUrl,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, __, ___) => Container(
                              width: 60,
                              height: 60,
                              color: AppColors.warmWhite,
                              child: const Icon(
                                CupertinoIcons.person,
                                color: AppColors.heritageBrown,
                              ),
                            ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            provider.name,
                            style: AppTheme.headlineStyle.copyWith(
                              fontSize: 18,
                            ),
                          ),
                          Text(provider.expertise, style: AppTheme.labelStyle),
                          if (provider.sampradaya.isNotEmpty)
                            Text(
                              provider.sampradaya,
                              style: AppTheme.goldLabelStyle.copyWith(
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        const Icon(
                          CupertinoIcons.star_fill,
                          color: AppColors.templeGold,
                          size: 16,
                        ),
                        Text(
                          provider.rating.toString(),
                          style: AppTheme.dataStyle.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
            );
          }).toList(),
    );
  }

  Widget _buildTempleList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
          controller.temples.asMap().entries.map((entry) {
            final temple = entry.value;
            return DharmaCard(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                onTap: () {
                  final uid = temple['uid']?.toString() ?? temple['id']?.toString() ?? '';
                  if (uid.isNotEmpty) {
                    Get.toNamed('/hub/temple/$uid');
                  }
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            temple['name'].toString(),
                            style: AppTheme.headlineStyle.copyWith(
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            '${temple['city']}, ${temple['state']}',
                            style: AppTheme.labelStyle,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      CupertinoIcons.chevron_right,
                      color: AppColors.heritageBrownLight,
                    ),
                  ],
                ),
            );
          }).toList(),
    );
  }
}
