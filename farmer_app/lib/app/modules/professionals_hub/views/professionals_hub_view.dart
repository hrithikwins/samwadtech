import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/professionals_hub_controller.dart';
import '../../../data/models/service_provider.dart';

class ProfessionalsHubView extends GetView<ProfessionalsHubController> {
  const ProfessionalsHubView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DharmaAppBar(title: 'Professionals Hub'),
      body: Column(
        children: [
          _buildCategoryFilter(),
          _buildSubFilters(),
          const Divider(height: 1),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CupertinoActivityIndicator());
              }
              if (controller.providers.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search_off, size: 64, color: AppColors.heritageBrownLight),
                      const SizedBox(height: 16),
                      Text('No professionals found with these filters', style: AppTheme.labelStyle),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: controller.providers.length,
                itemBuilder: (context, index) {
                  final provider = controller.providers[index];
                  return _buildProviderCard(provider);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: controller.categories.length,
        itemBuilder: (context, index) {
          final category = controller.categories[index];
          return Obx(() {
            final isSelected = controller.selectedCategory.value == category;
            return GestureDetector(
              onTap: () => controller.selectCategory(category),
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.templeGold : AppColors.warmWhite,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  category,
                  style: AppTheme.labelStyle.copyWith(
                    color: isSelected ? Colors.white : AppColors.heritageBrown,
                    fontSize: 12,
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildSubFilters() {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          _buildFilterChip('Location', controller.selectedLocation, controller.locations, controller.selectLocation),
          _buildFilterChip('Tradition', controller.selectedTradition, controller.traditions, controller.selectTradition),
          _buildFilterChip('Language', controller.selectedLanguage, controller.languages, controller.selectLanguage),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, RxString selectedValue, RxList<String> options, Function(String) onSelect) {
    return Obx(() => Container(
          margin: const EdgeInsets.only(right: 8),
          child: FilterChip(
            label: Text('${label}: ${selectedValue.value}', style: const TextStyle(fontSize: 10)),
            onSelected: (_) {
              Get.bottomSheet(
                Container(
                  color: Colors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text('Select $label', style: AppTheme.subheadingStyle),
                      ),
                      ...options.map((opt) => ListTile(
                            title: Text(opt),
                            onTap: () {
                              onSelect(opt);
                              Get.back();
                            },
                          )),
                    ],
                  ),
                ),
              );
            },
            selected: selectedValue.value != 'All',
            backgroundColor: AppColors.warmWhite,
            selectedColor: AppColors.templeGold.withOpacity(0.2),
          ),
        ));
  }

  Widget _buildProviderCard(ServiceProvider provider) {
    return DharmaCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      onTap: () => Get.toNamed('/provider-profile', arguments: provider.id),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: NetworkImage(provider.imageUrl),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.name,
                  style: AppTheme.headlineStyle.copyWith(fontSize: 18),
                ),
                Text(provider.expertise, style: AppTheme.labelStyle),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.verified, color: AppColors.libertyGreen, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'Verified Expert',
                      style: AppTheme.goldLabelStyle.copyWith(fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              const Icon(Icons.star, color: AppColors.templeGold, size: 18),
              Text(
                provider.rating.toString(),
                style: AppTheme.dataStyle.copyWith(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
