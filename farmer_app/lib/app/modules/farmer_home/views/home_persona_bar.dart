import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../controllers/farmer_home_controller.dart';

/// Horizontal scrollable persona/role switcher bar.
class HomePersonaBar extends StatelessWidget {
  const HomePersonaBar({super.key, required this.controller});

  final FarmerHomeController controller;

  static const _roles = [
    {'id': 'farmer', 'label': 'किसान', 'sub': 'Farmer', 'icon': Icons.agriculture_rounded},
    {'id': 'tribal', 'label': 'वनोपज', 'sub': 'Tribal', 'icon': Icons.forest_rounded},
    {'id': 'agritech', 'label': 'यंत्र', 'sub': 'Agritech', 'icon': Icons.precision_manufacturing_rounded},
    {'id': 'msme', 'label': 'उद्योग', 'sub': 'MSME', 'icon': Icons.storefront_rounded},
    {'id': 'skill', 'label': 'कारीगर', 'sub': 'Skills', 'icon': Icons.handyman_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentRole = controller.activeRole.value;
      return Container(
        height: 48,
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.paddingHorizontal),
          child: Row(
            children: _roles.map((r) {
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
                      Icon(r['icon'] as IconData, size: 18,
                          color: isSelected ? AppColors.pureWhite : AppColors.primaryTeal),
                      const SizedBox(width: 6),
                      Text(r['label'] as String,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? AppColors.pureWhite : AppColors.textPrimary,
                          )),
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
}
