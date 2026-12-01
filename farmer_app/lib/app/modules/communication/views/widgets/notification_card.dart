import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/dharma_card.dart';

class NotificationCard extends StatelessWidget {
  final String content;
  final String? time;

  const NotificationCard({
    super.key,
    required this.content,
    this.time,
  });

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      radius: 8,
      color: AppColors.warmWhite,
      child: Row(
        children: [
          const Icon(Icons.circle, size: 6, color: AppColors.heritageBrownLight),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              content,
              style: AppTheme.bodyStyle.copyWith(
                fontSize: 13,
                color: AppColors.heritageBrownLight,
              ),
            ),
          ),
          if (time != null)
            Text(time!, style: AppTheme.dataStyle.copyWith(fontSize: 8)),
        ],
      ),
    );
  }
}
