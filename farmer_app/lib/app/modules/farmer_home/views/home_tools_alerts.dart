import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../farmer_tools/controllers/farmer_tools_controller.dart';
import '../../farmer_tools/views/farmer_tools_hub_view.dart';

/// Quick-access tools bar for farm management shortcuts.
class HomeToolsBar extends StatelessWidget {
  const HomeToolsBar({super.key});

  void _openTool(int index) {
    final ctrl = Get.put(FarmerToolsController());
    ctrl.selectedToolIndex.value = index;
    Get.to(() => const FarmerToolsHubView());
  }

  @override
  Widget build(BuildContext context) {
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
                  Text('स्मार्ट किसान उपकरण',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryTeal, letterSpacing: 0.5)),
                ],
              ),
              GestureDetector(
                onTap: () => _openTool(0),
                child: const Text('सभी देखें >', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryTeal)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _ToolItem(title: 'खेत प्रबंधन', icon: Icons.assignment_rounded, color: AppColors.primaryTeal, onTap: () => _openTool(0))),
              const SizedBox(width: 8),
              Expanded(child: _ToolItem(title: 'फसल निगरानी', icon: Icons.remove_red_eye_rounded, color: const Color(0xFFD69E2E), onTap: () => _openTool(1))),
              const SizedBox(width: 8),
              Expanded(child: _ToolItem(title: 'फसल संश्लेषण', icon: Icons.science_rounded, color: const Color(0xFF319795), onTap: () => _openTool(2))),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolItem extends StatelessWidget {
  const _ToolItem({required this.title, required this.icon, required this.color, required this.onTap});

  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
}

/// Regional broadcast alerts list section.
class HomeAlertsSection extends StatelessWidget {
  const HomeAlertsSection({super.key, required this.alerts});

  final List<dynamic> alerts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text('क्षेत्रीय सूचनाएं',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8)),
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
              border: Border.all(color: isWarn ? const Color(0xFFFDE68A) : const Color(0xFFBFDBFE)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(isWarn ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
                    color: isWarn ? AppColors.warning : AppColors.primaryTeal, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(alert['text'] ?? '',
                      style: TextStyle(fontSize: 13, color: isWarn ? const Color(0xFF92400E) : const Color(0xFF1E40AF), height: 1.35)),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
