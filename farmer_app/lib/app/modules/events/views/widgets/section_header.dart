import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';

class SectionHeader extends StatelessWidget {
  final String sectionKey;
  final String title;
  final IconData icon;
  final EdgeInsets padding;
  final RxMap<String, bool> collapsedSections;
  final VoidCallback? onViewAll;

  const SectionHeader({
    super.key,
    required this.sectionKey,
    required this.title,
    required this.icon,
    this.padding = const EdgeInsets.only(top: 28, bottom: 16),
    required this.collapsedSections,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isCollapsed = collapsedSections[sectionKey] ?? false;
      return Padding(
        padding: padding,
        child: GestureDetector(
          onTap: () {
            collapsedSections[sectionKey] = !isCollapsed;
          },
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: [
              Icon(icon, size: 22, color: AppColors.governmentBlue),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.governmentBlue,
                ),
              ),
              const Spacer(),
              if (onViewAll != null)
                GestureDetector(
                  onTap: onViewAll,
                  child: Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.governmentBlue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              AnimatedRotation(
                turns: isCollapsed ? -0.25 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.chevron_right,
                  size: 22,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
