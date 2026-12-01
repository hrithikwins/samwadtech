import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/dharma_card.dart';

class AnnouncementCard extends StatelessWidget {
  final String title;
  final String content;
  final String? category;
  final String? date;

  const AnnouncementCard({
    super.key,
    required this.title,
    required this.content,
    this.category,
    this.date,
  });

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.campaign, color: AppColors.templeGold, size: 18),
              const SizedBox(width: 8),
              Text(
                'Announcement',
                style: AppTheme.goldLabelStyle.copyWith(fontSize: 10, letterSpacing: 1),
              ),
              const Spacer(),
              if (date != null)
                Text(date!, style: AppTheme.dataStyle.copyWith(fontSize: 9)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: AppTheme.subheadingStyle.copyWith(fontSize: 18),
          ),
          if (content.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(content, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
          ],
        ],
      ),
    );
  }
}
