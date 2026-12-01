import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../../farmer_tools/controllers/farmer_tools_controller.dart';
import '../../farmer_tools/views/farmer_tools_hub_view.dart';
import '../controllers/farmer_plots_controller.dart';

class FarmerPlotsView extends StatelessWidget {
  const FarmerPlotsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FarmerPlotsController());

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text(
          'मेरी भूमि व संपत्तियां',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const SingleChildScrollView(
            padding: EdgeInsets.all(AppTokens.paddingHorizontal),
            child: Column(
              children: [
                SkeletonCard(),
                SkeletonCard(),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchPlots,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppTokens.paddingHorizontal),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildToolsAccessBanner(),
                const SizedBox(height: AppTokens.gapCard),
                _buildPlotCards(controller.assets),
                const SizedBox(height: AppTokens.gapCard),
                _buildSoilHealthCard(),
                const SizedBox(height: AppTokens.gapCard),
                _buildGrowthTimeline(controller.timeline),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildToolsAccessBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryTeal.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.handyman_rounded, color: AppColors.primaryTeal, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'स्मार्ट किसान उपकरण',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryTeal, letterSpacing: 0.5),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  final toolsCtrl = Get.put(FarmerToolsController());
                  toolsCtrl.selectedToolIndex.value = 0;
                  Get.to(() => const FarmerToolsHubView());
                },
                child: const Text('सभी देखें >', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryTeal)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildToolBtn(
                  title: 'खेत प्रबंधन',
                  icon: Icons.assignment_rounded,
                  color: AppColors.primaryTeal,
                  onTap: () {
                    final toolsCtrl = Get.put(FarmerToolsController());
                    toolsCtrl.selectedToolIndex.value = 0;
                    Get.to(() => const FarmerToolsHubView());
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildToolBtn(
                  title: 'फसल निगरानी',
                  icon: Icons.remove_red_eye_rounded,
                  color: const Color(0xFFD69E2E),
                  onTap: () {
                    final toolsCtrl = Get.put(FarmerToolsController());
                    toolsCtrl.selectedToolIndex.value = 1;
                    Get.to(() => const FarmerToolsHubView());
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildToolBtn(
                  title: 'फसल संश्लेषण',
                  icon: Icons.science_rounded,
                  color: const Color(0xFF319795),
                  onTap: () {
                    final toolsCtrl = Get.put(FarmerToolsController());
                    toolsCtrl.selectedToolIndex.value = 2;
                    Get.to(() => const FarmerToolsHubView());
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToolBtn({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildPlotCards(List<Map<String, dynamic>> assets) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'पंजीकृत खसरा खतौनी',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
        ),
        const SizedBox(height: 10),
        ...assets.map((asset) {
          return DharmaCard(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.terrain_rounded, color: AppColors.primaryTeal, size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              asset['title'] ?? '',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        asset['badge'] ?? 'सत्यापित',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.success),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'सर्वे: ${asset['codeOrSurvey']} • क्षेत्रफल: ${asset['areaOrSpec']}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primaryTeal),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  asset['detail'] ?? '',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSoilHealthCard() {
    return DharmaCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'मृदा स्वास्थ्य कार्ड',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              Text(
                'परीक्षण: 15 अक्टूबर 2026',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildSoilMetric('पीएच मान', '7.4', 'इष्टतम'),
              _buildSoilMetric('नाइट्रोजन (N)', 'मध्यम', '240 किग्रा/हे'),
              _buildSoilMetric('फॉस्फोरस (P)', 'उच्च', '28 किग्रा/हे'),
              _buildSoilMetric('जैविक कार्बन', '0.68%', 'मध्यम स्तर'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSoilMetric(String label, String value, String sub) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryTeal), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 9, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildGrowthTimeline(List<Map<String, dynamic>> timeline) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'शरबती गेहूं फसल समयरेखा',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
        ),
        const SizedBox(height: 12),
        ...timeline.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          final isCompleted = item['completed'] == true;
          final isCurrent = item['current'] == true;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted
                          ? AppColors.primaryTeal
                          : (isCurrent ? AppColors.templeGold : Colors.white),
                      border: Border.all(
                        color: isCompleted || isCurrent ? Colors.transparent : AppColors.border,
                        width: 2,
                      ),
                    ),
                    child: isCompleted
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : (isCurrent
                            ? const Center(
                                child: Text('●', style: TextStyle(color: Colors.white, fontSize: 10)),
                              )
                            : null),
                  ),
                  if (idx < timeline.length - 1)
                    Container(
                      width: 2,
                      height: 38,
                      color: isCompleted ? AppColors.primaryTeal : AppColors.border,
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item['stage'] ?? '',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                                color: isCurrent ? AppColors.primaryTeal : AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item['daysAgo'] ?? '',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
                              color: isCurrent ? AppColors.templeGold : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}
