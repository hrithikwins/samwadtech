import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../farmer_tools/controllers/farmer_tools_controller.dart';
import '../../farmer_tools/views/farmer_tools_hub_view.dart';

/// User greeting + weather hero card for the home screen.
class HomeUserWeatherCard extends StatelessWidget {
  const HomeUserWeatherCard({super.key, required this.user, required this.weather});

  final Map<String, dynamic> user;
  final Map<String, dynamic> weather;

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      padding: const EdgeInsets.all(18),
      child: Row(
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
                Text('${weather['tempC'] ?? 28}°C',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryTeal)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 3-item metrics row showing role-specific telemetry.
class HomeMetricsRow extends StatelessWidget {
  const HomeMetricsRow({super.key, required this.metrics});

  final List<dynamic> metrics;

  @override
  Widget build(BuildContext context) {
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
                Text(item['label'] ?? '',
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w500),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(item['value'] ?? '',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primaryTeal),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(item['hint'] ?? '',
                    style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Next-best-action recommendation card with primary CTA.
class HomeNextActionCard extends StatelessWidget {
  const HomeNextActionCard({super.key, required this.action});

  final Map<String, dynamic> action;

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      color: AppColors.pureWhite,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text('प्राथमिक परामर्श',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.success)),
          ),
          const SizedBox(height: 12),
          Text(action['title'] ?? 'शरबती गेहूं में दूसरी सिंचाई करें',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          Text(action['subtitle'] ?? 'ताज जड़ अवस्था (दिन 22)। शाम 04:00 बजे से पूर्व करें।',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4)),
          const SizedBox(height: 16),
          DharmaButton(
            label: 'विवरण देखें',
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              final toolsCtrl = Get.put(FarmerToolsController());
              toolsCtrl.selectedToolIndex.value = 1;
              Get.to(() => const FarmerToolsHubView());
            },
          ),
        ],
      ),
    );
  }
}
