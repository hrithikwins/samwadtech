import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../controllers/farmer_market_controller.dart';
import 'farmer_sell_sheet.dart';

class FarmerMarketView extends StatelessWidget {
  const FarmerMarketView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FarmerMarketController());

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.paddingHorizontal, 12, AppTokens.paddingHorizontal, 6),
              child: DharmaSearchBar(
                hintText: 'मंडी भाव व कृषि उत्पाद खोजें...',
                onTap: () {},
              ),
            ),
            _buildCategoryTabs(controller),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const SingleChildScrollView(
                    padding: EdgeInsets.all(AppTokens.paddingHorizontal),
                    child: Column(
                      children: [
                        SkeletonCard(),
                        SkeletonCard(),
                        SkeletonCard(),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.fetchMarket,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.paddingHorizontal,
                      8,
                      AppTokens.paddingHorizontal,
                      AppTokens.gapPage,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMandiTickerSection(controller.mandiTicker),
                        const SizedBox(height: AppTokens.gapCard),
                        _buildMarketCatalog(controller),
                      ],
                    ),
                  ),
                );
              }),
            ),
            _buildBottomSellCta(context, controller),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs(FarmerMarketController controller) {
    const filters = [
      {'id': 'all', 'label': 'सभी'},
      {'id': 'crop', 'label': 'फसलें'},
      {'id': 'forest', 'label': 'वनोपज'},
      {'id': 'equipment', 'label': 'यंत्र व उपकरण'},
      {'id': 'msme', 'label': 'उद्योग'},
      {'id': 'skill', 'label': 'कारीगर'},
    ];

    return Obx(() {
      final currentFilter = controller.selectedFilter.value;
      return Container(
        height: 42,
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.paddingHorizontal),
          child: Row(
            children: filters.map((f) {
              final isSelected = currentFilter == f['id'];
              return GestureDetector(
                onTap: () => controller.setFilter(f['id'] as String),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryTeal : AppColors.pureWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.primaryTeal : AppColors.border,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    f['label'] as String,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      );
    });
  }

  Widget _buildMandiTickerSection(List<Map<String, dynamic>> ticker) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'लाइव मंडी दरें',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
            ),
            Text(
              'मालवा संभाग',
              style: TextStyle(fontSize: 11, color: AppColors.primaryTeal, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: ticker.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final t = ticker[index];
              final aboveMsp = (t['modalPrice'] as num) >= (t['msp'] as num);
              return Container(
                width: 175,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            t['commodity'] ?? '',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          aboveMsp ? Icons.trending_up_rounded : Icons.trending_flat_rounded,
                          color: aboveMsp ? AppColors.success : AppColors.warning,
                          size: 16,
                        ),
                      ],
                    ),
                    Text(
                      '₹${t['modalPrice']}/क्विंटल',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.primaryTeal),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('एमएसपी: ₹${t['msp']}', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                        Text(t['mandi'] ?? '', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMarketCatalog(FarmerMarketController controller) {
    final list = controller.filteredItems;
    if (list.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Text('इस श्रेणी में कोई उत्पाद उपलब्ध नहीं है'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            'सत्यापित क्षेत्रीय उत्पाद व सेवाएं',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
          ),
        ),
        ...list.map((item) {
          final isOrganic = item['isOrganic'] == true;
          return DharmaCard(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item['title'] ?? '',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                    ),
                    if (isOrganic)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'जैविक प्रमाणित',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.success),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item['subtitle'] ?? '',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['priceDisplay'] ?? '',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.primaryTeal),
                        ),
                        Text(
                          item['benchmarkPrice'] ?? '',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    Text(
                      item['availableQuantity'] ?? '',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryTeal),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item['location'] ?? '',
                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBottomSellCta(BuildContext context, FarmerMarketController controller) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppTokens.paddingHorizontal, 10, AppTokens.paddingHorizontal, 12),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: DharmaButton(
        label: 'उपज या सेवा बेचें',
        icon: Icons.add_circle_outline_rounded,
        onPressed: () {
          FarmerSellSheet.show(context, controller.fetchMarket);
        },
      ),
    );
  }
}
