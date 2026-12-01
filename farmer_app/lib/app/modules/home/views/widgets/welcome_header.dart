import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class WelcomeHeader extends StatelessWidget {
  final String name;
  final String level;
  final VoidCallback? onActivityTap;

  const WelcomeHeader({
    super.key,
    required this.name,
    required this.level,
    this.onActivityTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Namaste, $name',
                style: const TextStyle(
                  color: AppColors.charcoal,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                level,
                style: TextStyle(
                  color: AppColors.heritageBrownLight,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          if (onActivityTap != null)
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: AppColors.heritageBrown),
              onPressed: onActivityTap,
            ),
        ],
      ),
    );
  }
}
