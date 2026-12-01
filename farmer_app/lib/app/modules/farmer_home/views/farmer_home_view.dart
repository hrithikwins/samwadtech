import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../../farmer_tools/controllers/farmer_tools_controller.dart';
import '../../farmer_tools/views/farmer_tools_hub_view.dart';
import '../controllers/farmer_home_controller.dart';

class FarmerHomeView extends StatelessWidget {
  const FarmerHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FarmerHomeController());

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            // Search-first design header
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.paddingHorizontal, 12, AppTokens.paddingHorizontal, 4),
              child: DharmaSearchBar(
                hintText: 'फसल, मंडी भाव, कृषि यंत्र खोजें...',
                onTap: () {},
              ),
            ),

            // Role / Persona Selector Bar
            _buildPersonaBar(controller),

            // Content Body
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

                final data = controller.dashboardData.value ?? {};
                final user = (data['user'] as Map<String, dynamic>?) ?? {};
                final weather = (data['weather'] as Map<String, dynamic>?) ?? {};
                final metrics = (data['metrics'] as List<dynamic>?) ?? [];
                final nextAction = (data['nextBestAction'] as Map<String, dynamic>?) ?? {};
                final alerts = (data['alerts'] as List<dynamic>?) ?? [];

                return RefreshIndicator(
                  onRefresh: controller.fetchDashboard,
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
                        // User Greeting & Weather Hero Card
                        _buildUserWeatherCard(user, weather),
                        const SizedBox(height: AppTokens.gapCard),

                        // Role Metrics Grid
                        _buildMetricsSection(metrics),
                        const SizedBox(height: AppTokens.gapCard),

                        // Smart Farmer Tools Quick Bar
                        _buildToolsSection(),
                        const SizedBox(height: AppTokens.gapCard),

                        // Next Best Action (High Authority CTA)
                        _buildNextActionCard(nextAction),
                        const SizedBox(height: AppTokens.gapCard),

                        // Regional Broadcast Alerts
                        if (alerts.isNotEmpty) _buildAlertsSection(alerts),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonaBar(FarmerHomeController controller) {
    const roles = [
      {'id': 'farmer', 'label': 'किसान', 'icon': Icons.agriculture_rounded},
      {'id': 'tribal', 'label': 'वनोपज', 'icon': Icons.forest_rounded},
      {'id': 'agritech', 'label': 'यंत्र', 'icon': Icons.precision_manufacturing_rounded},
      {'id': 'msme', 'label': 'उद्योग', 'icon': Icons.storefront_rounded},
      {'id': 'skill', 'label': 'कारीगर', 'icon': Icons.handyman_rounded},
    ];

    return Obx(() {
      final currentRole = controller.activeRole.value;
      return Container(
        height: 48,
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.paddingHorizontal),
          child: Row(
            children: roles.map((r) {
              final isSelected = r['id'] == currentRole;
              return GestureDetector(
                onTap: () => controller.switchRole(r['id'] as String),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryTeal : AppColors.pureWhite,
                    borderRadius: BorderRadius.circular(AppTokens.radiusChip),
                    border: Border.all(
                      color: isSelected ? AppColors.primaryTeal : AppColors.border,
                      width: 1.2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        r['icon'] as IconData,
                        size: 18,
                        color: isSelected ? AppColors.pureWhite : AppColors.primaryTeal,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        r['label'] as String,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? AppColors.pureWhite : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      );
    });
  }

  Widget _buildUserWeatherCard(Map<String, dynamic> user, Map<String, dynamic> weather) {
    return DharmaCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primaryTeal.withValues(alpha: 0.12),
                    child: const Icon(Icons.person_rounded, color: AppColors.primaryTeal, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            user['name'] ?? 'रामेश पाटीदार',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.verified_rounded, color: AppColors.success, size: 16),
                        ],
                      ),
                      Text(
                        user['location'] ?? 'हातोद, इंदौर (म.प्र.)',
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.wb_sunny_rounded, color: AppColors.templeGold, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${weather['tempC'] ?? 28}°C',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryTeal),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsSection(List<dynamic> metrics) {
    return Row(
      children: metrics.take(3).map((m) {
        final item = m as Map<String, dynamic>;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['label'] ?? '',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  item['value'] ?? '',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primaryTeal),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item['hint'] ?? '',
                  style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNextActionCard(Map<String, dynamic> action) {
    return DharmaCard(
      color: AppColors.pureWhite,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'प्राथमिक परामर्श',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.success),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            action['title'] ?? 'शरबती गेहूं में दूसरी सिंचाई करें',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            action['subtitle'] ?? 'ताज जड़ अवस्था (दिन 22)। शाम 04:00 बजे से पूर्व करें।',
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 16),
          DharmaButton(
            label: 'विवरण देखें',
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              final toolsCtrl = Get.put(FarmerToolsController());
              toolsCtrl.selectedToolIndex.value = 1; // open crop monitoring
              Get.to(() => const FarmerToolsHubView());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToolsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppColors.borderLight),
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
                child: _buildHomeToolItem(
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
                child: _buildHomeToolItem(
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
                child: _buildHomeToolItem(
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

  Widget _buildHomeToolItem({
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
          border: Border.all(color: color.withValues(alpha: 0.18)),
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

  Widget _buildAlertsSection(List<dynamic> alerts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            'क्षेत्रीय सूचनाएं',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
          ),
        ),
        ...alerts.map((a) {
          final alert = a as Map<String, dynamic>;
          final isWarn = alert['severity'] == 'warning';
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isWarn ? const Color(0xFFFFFBEB) : const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isWarn ? const Color(0xFFFDE68A) : const Color(0xFFBFDBFE),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isWarn ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
                  color: isWarn ? AppColors.warning : AppColors.primaryTeal,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    alert['text'] ?? '',
                    style: TextStyle(
                      fontSize: 13,
                      color: isWarn ? const Color(0xFF92400E) : const Color(0xFF1E40AF),
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
