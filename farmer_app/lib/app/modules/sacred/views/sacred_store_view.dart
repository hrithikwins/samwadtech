import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../controllers/sacred_store_controller.dart';

class SacredStoreView extends StatelessWidget {
  const SacredStoreView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SacredStoreController());

    return Scaffold(
      appBar: DharmaAppBar(title: 'sacred_store'.tr),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'civilizational_commerce'.tr.toTitleCase(),
              style: DharmaTypography.mono(fontSize: 12, color: AppColors.templeGold, letterSpacing: 2),
            ),
            const SizedBox(height: 24),
            _buildCategoryFilter(controller),
            const SizedBox(height: 32),
            _buildProductGrid(controller),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter(SacredStoreController controller) {
    return Obx(
      () => SizedBox(
        height: 40,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: controller.categories.length,
          itemBuilder: (context, index) {
            final category = controller.categories[index];
            return GestureDetector(
              onTap: () => controller.selectedCategory.value = category,
              child: Obx(
                () => Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: controller.selectedCategory.value == category
                        ? AppColors.templeGold
                        : AppColors.warmWhite,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    category.toTitleCase(),
                    style: DharmaTypography.small(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: controller.selectedCategory.value == category
                          ? Colors.white
                          : AppColors.heritageBrown,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProductGrid(SacredStoreController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final filteredProducts =
          controller.selectedCategory.value == 'All'
              ? controller.products
              : controller.products
                  .where(
                    (p) => p['category'] == controller.selectedCategory.value,
                  )
                  .toList();

      return Column(
        children: filteredProducts.asMap().entries.map((entry) {
          final product = entry.value;
          return DharmaCard(
            margin: const EdgeInsets.only(bottom: 24),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    product['imageUrl']?.toString() ?? '',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 100,
                      height: 100,
                      color: AppColors.warmWhite,
                      child: const Icon(
                        Icons.image,
                        color: AppColors.heritageBrownLight,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (product['name']?.toString() ?? '').toTitleCase(),
                        style: DharmaTypography.title(fontSize: 18, text: product['name']?.toString()),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product['description']?.toString() ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: DharmaTypography.caption(fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '₹${product['price']}',
                            style: DharmaTypography.h3(
                              fontSize: 16,
                              color: AppColors.templeGold,
                            ),
                          ),
                          MaterialButton(
                            color: AppColors.governmentBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onPressed: () => controller.addToCart(product),
                            child: Text(
                              'add'.tr.toTitleCase(),
                              style: DharmaTypography.small(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    });
  }
}
