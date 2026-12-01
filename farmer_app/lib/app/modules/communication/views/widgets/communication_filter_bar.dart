import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../controllers/communication_controller.dart';
import '../../models/communication_models.dart';

class CommunicationFilterBar extends GetWidget<CommunicationController> {
  const CommunicationFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final filters = [
        _FilterOption(CommunicationType.message, 'All'),
        _FilterOption(CommunicationType.voiceSpace, 'Voice'),
        _FilterOption(CommunicationType.announcement, 'Chat'),
      ];
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: filters.map((f) {
            final isSelected = controller.selectedFilter.value == f.type;
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => controller.applyFilter(f.type),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.governmentBlue : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? AppColors.governmentBlue : AppColors.heritageBrownLight.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    f.label,
                    style: AppTheme.bodyStyle.copyWith(
                      fontSize: 13,
                      color: isSelected ? AppColors.white : AppColors.heritageBrownLight,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }
}

class _FilterOption {
  final CommunicationType type;
  final String label;
  const _FilterOption(this.type, this.label);
}
